#!/usr/bin/env bash
# Offline Kbuild and inspection only. No module installation or device access.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."
fail() { echo "ERROR: $*" >&2; exit 1; }
[[ $# == 1 ]] || fail 'Usage: bash scripts/build-imgsensor.sh out/kernel/rubens.XXXXXXXX'
base=$(realpath -e "$1")
[[ $base == "$PWD"/out/kernel/rubens.* ]] || fail "Use the output of build-rubens.sh image"
src=$PWD/kernel/rubens-s-oss
cam=drivers/misc/mediatek/imgsensor/src-v4l2
tc=$PWD/toolchain/clang-r416183b/bin
jobs=${JOBS:-4}
[[ $jobs =~ ^[1-9][0-9]*$ && -x $tc/clang ]] || fail 'Check JOBS and the Android Clang path'
export PATH="$tc:$PATH"
unset KCONFIG_CONFIG KCONFIG_ALLCONFIG KBUILD_OUTPUT KBUILD_MODPOST_WARN KBUILD_MODPOST_NOFINAL KBUILD_EXTMOD
grep -Fxq 270b84910b941bf75490fccdb5fb2b3021dd7cbf "$src/.micode-source-revision"
for f in .config vmlinux.symvers include/config/kernel.release arch/arm64/boot/Image; do
    [[ -s $base/$f ]] || fail "Missing kernel build input $f"
done
for key in TARGET_PRODUCT_RUBENS=y ARM64=y MODULES=y MTK_V4L2_IMGSENSOR=m CFI_CLANG=y; do
    grep -Fxq "CONFIG_$key" "$base/.config" || fail "Expected CONFIG_$key"
done
clang --version | grep -F r416183b
mkdir -p out/modules
out=$(mktemp -d "$PWD/out/modules/imgsensor.XXXXXXXX")
echo "Output: ${out#"$PWD"/}"
# A single-target modpost writes a partial Module.symvers. Keep it separate.
cp "$base/.config" "$base/vmlinux.symvers" "$out/"
release=$(cat "$base/include/config/kernel.release")
echo "Kernel release: $release"
# setlocalversion can pick up the enclosing BSP repo's latest documentation commit.
args=(-C "$src" O="$out" KERNELRELEASE="$release" ARCH=arm64 LLVM=1 LLVM_IAS=1
    CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_COMPAT=arm-linux-gnueabi- -j"$jobs")
make "${args[@]}" modules_prepare 2>&1 | tee "$out/prepare.log"
cmp "$base/.config" "$out/.config" || fail 'Kconfig changed, rebuild the kernel first'
cmp "$base/include/generated/utsrelease.h" "$out/include/generated/utsrelease.h" ||
    fail 'The generated release header differs from the base kernel'
targets=("$cam/imgsensor.ko" "$cam/imgsensor-glue/imgsensor-glue.ko")
# Only add providers built as modules. Built-in exports come from vmlinux.symvers.
provider() {
    if grep -Fxq "CONFIG_$1=m" "$out/.config"; then targets+=("$2.ko"); fi
}
provider V4L2_FWNODE drivers/media/v4l2-core/v4l2-fwnode
provider VIDEO_V4L2 drivers/media/v4l2-core/videodev
provider MEDIA_SUPPORT drivers/media/mc/mc
provider MTK_CCU_RPROC drivers/remoteproc/mtk_ccu
provider MTK_SMI drivers/memory/mtk-smi
provider INTERCONNECT_MTK_EXTENSION drivers/misc/mediatek/mtk-interconnect/mtk-icc-core
provider MTK_AEE_AED drivers/misc/mediatek/aee/aed/aee_aed
provider MTK_AEE_IPANIC drivers/misc/mediatek/aee/mrdump/mrdump
printf 'Target: %s\n' "${targets[@]}"
make "${args[@]}" "${targets[@]}" 2>&1 | tee "$out/modules.log"
cd "$out"
[[ -s Module.symvers ]] || fail 'No symbol table'
if grep -Ei 'undefined!|symbol version dump .*missing|no symbol version for|modpost:.*undefined' modules.log; then
    fail 'Unresolved module dependencies'
fi
ko=$cam/imgsensor.ko
for f in "${targets[@]}"; do
    [[ -s $f ]] || fail "Missing $f"
done
file "$ko"
llvm-readelf -h "$ko" > elf.txt
grep -E 'Class:.*ELF64' elf.txt
grep -E 'Type:.*REL ' elf.txt
grep -E 'Machine:.*AArch64' elf.txt
llvm-readelf -p .modinfo "$ko" > modinfo.txt
grep -E '(license|name|vermagic|depends)=' modinfo.txt
grep -Fq "vermagic=$release " modinfo.txt || fail 'Wrong module version'
grep -Eq 'name=imgsensor$' modinfo.txt || fail 'Unexpected module name'
llvm-nm --defined-only "$ko" > defined.txt
llvm-nm --undefined-only "$ko" > imports.txt
for sensor in rubensimx582 rubenss5k4h7 rubensgc02m1 rubensimx596; do
    grep -Ei " [a-z] ${sensor}_mipi_raw_entry([.]|$)" defined.txt ||
        fail "Missing $sensor entry in final module"
done
grep -E ' [Tt] init_module([.]|$)' defined.txt
# Resolve every strong ELF import against this Kbuild invocation's symbol table.
awk 'NR==FNR {owner[$2]=$3; next}
     $(NF-1)=="U" {if (!($NF in owner)) {print "Missing export: " $NF > "/dev/stderr"; bad=1}
                    else print $NF, owner[$NF]}
     END {exit bad}' Module.symvers imports.txt > providers.txt
[[ -s providers.txt ]] || fail 'No resolved imports'
echo "Resolved imports: $(wc -l < providers.txt)"
awk '{print $2}' providers.txt | sort | uniq -c
if grep -Fxq 'CONFIG_MODVERSIONS=y' .config; then
    llvm-readelf -SW "$ko" | grep -w '__versions'
fi
stat -c 'Module bytes: %s' "$ko"
sha256sum "$ko" | tee imgsensor.sha256
sha256sum -c imgsensor.sha256
echo "PASS imgsensor.ko"

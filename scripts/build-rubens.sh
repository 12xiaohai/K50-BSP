#!/usr/bin/env bash
# Build only the public kernel tree. Do not flash or package an Android boot image.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."
root=$PWD
src=$root/kernel/rubens-s-oss
cfg=$src/arch/arm64/configs
board=$cfg/mikrn_rubens_defconfig
tc=$root/toolchain/clang-r416183b
mode=${1:-objects}
jobs=${JOBS:-4}
case "$mode" in
    config|objects|image) ;;
    *) echo "Usage: bash scripts/build-rubens.sh [config|objects|image]" >&2; exit 2 ;;
esac
[[ $jobs =~ ^[1-9][0-9]*$ ]] || exit 2
grep -Fxq 270b84910b941bf75490fccdb5fb2b3021dd7cbf "$src/.micode-source-revision"
grep -Fxq 'BRANCH=android12-5.10' "$src/build.config.common"
grep -q '/clang-r416183b/bin$' "$src/build.config.common"
grep -Fxq 'CONFIG_BUILD_CONFIG_FILE="build.config.mtk.aarch64"' "$board"
[[ -s $cfg/gki_defconfig && -x $tc/bin/clang && -x $tc/bin/ld.lld ]] ||
    { echo "Missing gki_defconfig or Android toolchain under $tc" >&2; exit 1; }
export PATH="$tc/bin:$PATH"
version=$(clang --version | head -n 1)
echo "$version"
[[ $version == *r416183b* ]] || { echo 'Unexpected Android Clang' >&2; exit 1; }
ld.lld --version
unset KCONFIG_CONFIG KCONFIG_ALLCONFIG KBUILD_OUTPUT
mkdir -p out/kernel
out=$(mktemp -d "$root/out/kernel/rubens.XXXXXXXX")
echo "Output: ${out#"$root"/}"
cd "$out"
args=(-C "$src" O="$out" ARCH=arm64 LLVM=1 LLVM_IAS=1
      CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_COMPAT=arm-linux-gnueabi-)
build() {
    local stage=$1
    shift
    echo "Kbuild: $*"
    make "${args[@]}" -j"$jobs" "$@" 2>&1 | tee "$stage.log"
}
# Mirror the user build's GKI base + MTK project fragment, without vendor overlays.
bash "$src/scripts/kconfig/merge_config.sh" -m "$cfg/gki_defconfig" "$board" > merge.log 2>&1 ||
    { tail -n 15 merge.log; exit 1; }
cp .config requested.config
# Opt in to ThinLTO on memory-constrained machines. Keep CFI enabled.
case "${RUBENS_LTO:-full}" in
    full) lto=FULL ;;
    thin)
        lto=THIN
        bash "$src/scripts/config" --file .config -d LTO_CLANG_FULL -e LTO_CLANG_THIN
        ;;
    *) echo "RUBENS_LTO must be full or thin" >&2; exit 2 ;;
esac
build config olddefconfig
grep -Fxq "CONFIG_LTO_CLANG_$lto=y" .config
grep -Fxq 'CONFIG_CFI_CLANG=y' .config
grep -E '^(CONFIG_(ARM64|ARCH_MEDIATEK|MODULES|TARGET_PRODUCT_RUBENS|BUILD_PRODUCT_NAME|MTK_V4L2_IMGSENSOR|MTK_IMGSENSOR|CUSTOM_KERNEL_IMGSENSOR|CC_VERSION_TEXT|LTO_CLANG_FULL|LTO_CLANG_THIN|CFI_CLANG)=|# CONFIG_MTK_IMGSENSOR is not set)' .config | tee selected.txt
for opt in ARM64=y ARCH_MEDIATEK=y MODULES=y TARGET_PRODUCT_RUBENS=y MTK_V4L2_IMGSENSOR=m; do
    grep -Fxq "CONFIG_$opt" .config || { echo "Missing CONFIG_$opt"; exit 1; }
done
grep -Fxq "$(grep '^CONFIG_CUSTOM_KERNEL_IMGSENSOR=' "$board")" .config
if grep -Eq '^CONFIG_MTK_IMGSENSOR=[ym]' .config; then echo 'Legacy imgsensor enabled'; exit 1; fi
echo "PASS config"
[[ $mode != config ]] || exit 0
build prepare prepare
build core arch/arm64/kernel/head.o init/main.o
file arch/arm64/kernel/head.o init/main.o
llvm-readelf -h arch/arm64/kernel/head.o | grep 'Machine:.*AArch64'
llvm-nm init/main.o > main.symbols
grep -E ' [Tt] start_kernel$' main.symbols
echo "PASS core"
cam=drivers/misc/mediatek/imgsensor/src-v4l2/common/rubensimx582_mipi_raw/rubensimx582mipiraw_Sensor.o
build imx582 "$cam"
file "$cam"
llvm-nm "$cam" > imx582.symbols
grep -i 'rubensimx582.*entry' imx582.symbols
echo "PASS imx582"
[[ $mode == image ]] || exit 0
build image Image
test -s arch/arm64/boot/Image
llvm-readelf -h vmlinux | grep 'Machine:.*AArch64'
python3 - <<'CHECK_IMAGE'
from pathlib import Path
p = Path('arch/arm64/boot/Image')
with p.open('rb') as f:
    header = f.read(64)
if header[56:60].hex() != '41524d64' or p.stat().st_size < 4096:
    raise SystemExit('Invalid arm64 Image header')
print('Image bytes', p.stat().st_size, 'magic', header[56:60].hex())
CHECK_IMAGE
sha256sum arch/arm64/boot/Image
echo "PASS Image"

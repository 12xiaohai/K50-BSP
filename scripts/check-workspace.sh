#!/usr/bin/env bash
# Run from any directory. No device or firmware is needed.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

fail() { printf 'ERROR: %s\n' "$1" >&2; exit 1; }
[[ -e .git ]] || fail 'Run in a Git checkout of K50-BSP.'

directories=(
    docs/experiments manifests configs/kernel patches/kernel kernel toolchain
    firmware/{fastboot,recovery,extracted} modules/{vendor_dlkm,odm_dlkm}
    device-tree/{dts,overlays,extracted} drivers/{hello,platform,gpio,i2c,camera,sensor}
    camera/{imgsensor,eeprom,v4l2,hal} scripts tools/bin logs/{adb,kernel,camera}
    out/{kernel,modules,images} backups
)
for dir in "${directories[@]}"; do
    [[ -d "$dir" ]] || fail "Missing directory: $dir"
done

private=(
    backups/private.txt firmware/fastboot/metadata.txt kernel/upstream/Makefile
    logs/adb/report.txt modules/vendor_dlkm/modules.dep out/kernel/config
    toolchain/clang/bin/clang device-tree/extracted/stock.dts tools/bin/adb
    drivers/hello/hello.ko camera/capture.img adbkey kernel/rubens-s-oss
)
for path in "${private[@]}"; do
    git check-ignore --no-index -q -- "$path" || fail "Expected Git to ignore: $path"
done

sources=(
    drivers/hello/hello.c drivers/hello/Makefile configs/kernel/rubens.config
    device-tree/dts/lab.dts patches/kernel/demo.patch camera/hal/test.cpp
)
if ignored=$(git check-ignore --no-index -- "${sources[@]}"); then
    fail "Unexpected ignore rule for source: $ignored"
else
    [[ $? == 1 ]] || fail 'Git ignore check failed.'
fi
tracked=$(git ls-files -ci --exclude-standard)
[[ -z "$tracked" ]] || fail "Ignored files already in index: $tracked"
printf 'OK: %d directories, ignore rules and Git index checked.\n' "${#directories[@]}"

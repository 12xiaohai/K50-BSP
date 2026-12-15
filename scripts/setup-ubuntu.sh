#!/usr/bin/env bash
# Run as the regular Ubuntu user. Use sudo only for package management.
set -euo pipefail
export LC_ALL=C
umask 077
root=${K50_ROOT:-"$HOME/Desktop/K50-BSP"}
cd "$root" || exit 1
[[ -f scripts/check-workspace.sh && -d kernel ]] || {
    echo "Expected a K50-BSP checkout in $root" >&2
    exit 1
}
mkdir -p out/toolcheck
report=$(mktemp out/toolcheck/setup.XXXXXXXX)
mirror=${1:-}
if [[ -n "$mirror" ]]; then
    [[ "$mirror" =~ ^/mnt/hgfs/share/k50-setup-[a-zA-Z0-9-]+\.txt$ ]] || exit 2
    (set -C; : > "$mirror") || exit 2
fi
note() {
    printf '%s\n' "$*" | tee -a "$report"
    if [[ -n "$mirror" ]]; then printf '%s\n' "$*" >> "$mirror"; fi
}
phase=preflight
finish() {
    rc=$?
    if [[ -n ${apt_source:-} ]]; then unlink "$apt_source" || true; fi
    if (( rc )); then note "FAILED phase=$phase rc=$rc"; else note "PASS step=11"; fi
    echo "Local report: $report"
}
trap finish EXIT
source /etc/os-release
note "Host: $ID $VERSION_ID $(uname -m) $(uname -r)"
[[ "$ID" == ubuntu && "$VERSION_ID" == 22.04 && "$(uname -m)" == x86_64 && $EUID != 0 ]]
note "Project: $(git rev-parse --short HEAD)"
bash scripts/check-workspace.sh
note "Workspace check: OK"
src=kernel/rubens-s-oss
if [[ -f "$src/.micode-source-revision" ]] &&
   grep -qx '270b84910b941bf75490fccdb5fb2b3021dd7cbf' "$src/.micode-source-revision" &&
   [[ -s "$src/arch/arm64/configs/mikrn_rubens_defconfig" ]]; then
    note 'Source: rubens 270b8491, defconfig present'
else
    note 'Source: import marker or defconfig not confirmed'
fi

packages=(build-essential clang lld llvm bc bison flex device-tree-compiler
    libssl-dev libelf-dev libncurses-dev dwarves gcc-aarch64-linux-gnu
    gcc-arm-linux-gnueabi cpio rsync python3)
missing=()
for pkg in "${packages[@]}"; do
    if [[ $(dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null || true) != 'install ok installed' ]]; then
        missing+=("$pkg")
    fi
done
run_apt() {
    local result=0 log
    log=$(mktemp out/toolcheck/apt.XXXXXXXX)
    sudo apt-get "${opts[@]}" "$@" 2>&1 | tee "$log" |
        while IFS= read -r line; do
            printf '%s\n' "$line"
            if [[ "$line" =~ ^Get:([0-9]+)\  ]]; then
                count=${BASH_REMATCH[1]}
                if (( count == 1 || count % 10 == 0 )); then note "apt $1: fetching item $count"; fi
            fi
        done || result=$?
    if grep -Eq '^(E:|W: Failed to fetch|Err:|dpkg: error)' "$log"; then
        note "$(grep -E '^(E:|W: Failed to fetch|Err:|dpkg: error|  (Could not|Failed to|Temporary failure|Connection failed|Unable to)| .* : Depends:)' "$log" |
            sed -E 's#(https?|ftp)://[^[:space:]]+#<repository>#g' | tail -12)"
    fi
    note "apt $1: rc=$result"
    return "$result"
}
install_missing() {
    phase=update
    if ! run_apt update; then
        note 'Warning: index update failed, trying available package indexes'
    fi
    phase=install
    run_apt install --no-remove -y "${missing[@]}"
}
if (( ${#missing[@]} )); then
    note "Missing packages: ${missing[*]}"
    phase=sudo
    note "Waiting for Ubuntu sudo authentication on the local terminal"
    sudo -v
    phase=update
    note 'Updating apt package lists'
    opts=(-o Acquire::ForceIPv4=true -o Acquire::Retries=1 -o Acquire::http::Timeout=20 -o Acquire::https::Timeout=20 -o DPkg::Lock::Timeout=90)
    if [[ -n ${K50_APT_PROXY:-} ]]; then
        [[ "$K50_APT_PROXY" =~ ^http://127\.0\.0\.1:[0-9]{4,5}$ ]] || exit 2
        apt_lists=$(mktemp -d /tmp/k50-apt-lists-XXXXXXXX)
        chmod 755 "$apt_lists"
        opts+=(-o "Acquire::https::Proxy=$K50_APT_PROXY" -o "Acquire::http::Proxy=$K50_APT_PROXY"
            -o "Dir::State::lists=$apt_lists" -o APT::Update::Error-Mode=any)
        note 'Temporary localhost proxy enabled for this apt invocation only'
    fi
    if [[ -n ${K50_APT_PROXY:-} ]] || ! install_missing; then
        # Temporary per-invocation sources. Keep the normal source files and
        # their cached indexes intact. APT verifies the Ubuntu archive signature.
        keyring=/usr/share/keyrings/ubuntu-archive-keyring.gpg
        [[ -r "$keyring" ]] || exit 100
        apt_source=$(mktemp /tmp/k50-ubuntu-XXXXXXXX.list)
        opts+=(-o "Dir::Etc::sourcelist=$apt_source" -o Dir::Etc::sourceparts=- -o APT::Get::List-Cleanup=false -o Acquire::Languages=none)
        installed=no
        for mirror_url in https://mirrors.aliyun.com/ubuntu https://archive.ubuntu.com/ubuntu; do
            note "Retry with temporary Ubuntu source: $mirror_url"
            # Let dpkg pick all configured architectures, including i386 when enabled.
            printf 'deb [signed-by=%s] %s %s main universe restricted multiverse\n' \
                "$keyring" "$mirror_url" jammy \
                "$keyring" "$mirror_url" jammy-updates \
                "$keyring" "$mirror_url" jammy-security > "$apt_source"
            if install_missing; then installed=yes; break; fi
        done
        [[ "$installed" == yes ]] || exit 100
    fi
else
    note 'All requested packages already present'
fi
phase=verify
for tool in clang ld.lld llvm-ar llvm-readelf dtc aarch64-linux-gnu-gcc arm-linux-gnueabi-gcc make flex bison bc pahole; do
    if ! command -v "$tool" >/dev/null; then note "Missing command: $tool"; exit 1; fi
    version=$("$tool" --version 2>&1)
    note "$tool: ${version%%$'\n'*}"
done

phase=arm64-test
work=$(mktemp -d out/toolcheck/arm64.XXXXXXXX)
printf 'int rubens_test(void) { return 0; }\n' |
    clang --target=aarch64-linux-gnu -ffreestanding -c -x c - -o "$work/rubens-test.o"
llvm-ar rcs "$work/librubens.a" "$work/rubens-test.o"
ld.lld -r -o "$work/linked.o" "$work/rubens-test.o"
for obj in rubens-test.o linked.o; do
    hdr=$(llvm-readelf -h "$work/$obj")
    grep -q 'Class:.*ELF64' <<< "$hdr"
    grep -q 'Machine:.*AArch64' <<< "$hdr"
    note "$obj: ELF64 AArch64"
done
phase=dtc-test
printf '/dts-v1/;\n/ { compatible = "test,rubens"; };\n' |
    dtc -I dts -O dtb -o "$work/test.dtb" -
dtc -I dtb -O dts -o "$work/test.dts" "$work/test.dtb"
grep -q 'test,rubens' "$work/test.dts"
note "DTC round trip: OK"
note "Outputs: $work"

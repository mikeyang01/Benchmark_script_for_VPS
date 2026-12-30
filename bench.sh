#!/usr/bin/env bash
# One-click VPS benchmark. Usage: bash bench.sh [spec|light|full|network|cpu|gpu]
# https://github.com/mikeyang01/Benchmark_script_for_VPS

set -u
export LC_ALL=C

GB_VERSION=5.5.1
ALLOW_INSTALL=1
ALLOW_UPLOAD=1
WORKDIR=""
SUMMARY=()
FAILED=0

usage() {
    cat <<'USAGE'
Usage: bash bench.sh [mode] [options]

Modes (a menu is shown if omitted):
  spec      VPS specs only, a few seconds: compare them with the plan you ordered.
  light     Quick check, 1-2 min: specs, CPU, disk, network. Installs nothing.
  full      Everything, 10-20 min: Geekbench, stress test, fio, network, GPU.
  network   Latency, upload and download speed to several regions (up to ~700 MB traffic).
  cpu       Quick CPU test + Geekbench 5.
  gpu       GPU detection + OpenCL benchmark (skipped if there is no GPU).

Options:
  --no-install   Never install packages (tests needing them are skipped).
  --no-upload    Skip Geekbench, which publishes its result to a public web page.
  -h, --help     Show this help.
USAGE
}

have()  { command -v "$1" >/dev/null 2>&1; }
title() { printf '\n\033[1;36m== %s ==\033[0m\n' "$1"; }
row()   { printf '  %-22s %s\n' "$1" "$2"; }
cores() { nproc 2>/dev/null || getconf _NPROCESSORS_ONLN; }

cleanup() { [ -n "$WORKDIR" ] && rm -rf "$WORKDIR"; }
trap cleanup EXIT
trap 'echo; echo "Interrupted."; exit 130' INT TERM

# Not /tmp: it is often RAM-backed, which would invalidate disk results.
workdir() {
    [ -n "$WORKDIR" ] && return 0
    WORKDIR=$(mktemp -d "$HOME/.vps-bench.XXXXXX") || { WORKDIR=""; return 1; }
}

free_mb() { df -Pm "$HOME" | awk 'NR==2 {print $4}'; }

# A test returns 0 = OK, 2 = skipped, anything else = failed.
run() {
    local name=$1 rc; shift
    title "$name"
    "$@"; rc=$?
    case $rc in
        0) SUMMARY+=("OK    $name") ;;
        2) SUMMARY+=("SKIP  $name") ;;
        *) SUMMARY+=("FAIL  $name"); FAILED=1 ;;
    esac
}

# need <command> [package]
need() {
    local cmd=$1 pkg=${2:-$1} sudo=""
    have "$cmd" && return 0
    if [ "$ALLOW_INSTALL" = 0 ]; then
        echo "  $cmd is not installed (--no-install)."; return 2
    fi
    if [ "$(id -u)" != 0 ]; then
        have sudo || { echo "  Root is needed to install $pkg."; return 1; }
        sudo=sudo
    fi
    echo "  Installing $pkg ..."
    if have apt-get; then
        $sudo apt-get update -qq </dev/null >/dev/null 2>&1
        $sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$pkg" </dev/null >/dev/null 2>&1
    elif have dnf; then $sudo dnf install -y -q "$pkg" </dev/null >/dev/null 2>&1
    elif have yum; then $sudo yum install -y -q "$pkg" </dev/null >/dev/null 2>&1
    fi
    have "$cmd" || { echo "  Could not install $pkg."; return 1; }
}

cpuinfo() { awk -F': *' -v k="$1" '$1 ~ "^" k "[ \t]*$" {print $2; exit}' /proc/cpuinfo 2>/dev/null; }

# Everything needed to compare the machine with the plan that was ordered.
system_info() {
    local os cpu mhz mem vendor disks steal geo v4=no v6=no
    os=$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-}")
    cpu=$(cpuinfo "model name"); mhz=$(cpuinfo "cpu MHz")
    mem=$(awk '/^MemTotal/ {t=$2} /^SwapTotal/ {s=$2} END {printf "%d MB, swap %d MB", t/1024, s/1024}' /proc/meminfo 2>/dev/null)
    vendor=$(cat /sys/class/dmi/id/sys_vendor /sys/class/dmi/id/product_name 2>/dev/null | paste -sd ' ' -)
    row "Provider (hardware)" "${vendor:-unknown}"
    have systemd-detect-virt && row "Virtualization" "$(systemd-detect-virt)"
    row "OS" "${os:-$(uname -s)}"
    row "Kernel / arch" "$(uname -r) / $(uname -m)"
    row "CPU model" "${cpu:-unknown}"
    row "CPU cores" "$(cores)${mhz:+ @ ${mhz%.*} MHz}"
    case " $(cpuinfo flags) $(cpuinfo Features) " in
        *" aes "*) row "CPU AES support" "yes" ;; *) row "CPU AES support" "no" ;;
    esac
    # Time taken by other VMs since boot; a high value means an oversold host.
    steal=$(awk '/^cpu / {for (i=2; i<=9; i++) t+=$i; if (t) printf "%.2f%%", $9*100/t}' /proc/stat 2>/dev/null)
    row "CPU steal since boot" "${steal:-unknown}"
    row "Memory" "${mem:-unknown}"
    disks=$(lsblk -dno NAME,SIZE,TYPE 2>/dev/null | awk '$3 == "disk" && $1 !~ /^(zram|ram|fd)/ {printf "%s%s %s", (n++ ? ", " : ""), $1, $2}')
    row "Disks" "${disks:-unknown}"
    row "Home filesystem" "$(df -Ph "$HOME" | awk 'NR==2 {print $2 " total, " $4 " free"}')"
    row "TCP congestion" "$(cat /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null || echo unknown)"
    if have curl; then
        curl --noproxy '*' -4 -s -o /dev/null -m 5 https://speed.cloudflare.com/cdn-cgi/trace && v4=yes
        curl --noproxy '*' -6 -s -o /dev/null -m 5 https://speed.cloudflare.com/cdn-cgi/trace && v6=yes
        row "IPv4 / IPv6" "$v4 / $v6"
        geo=$(curl --noproxy '*' -fsS -m 5 https://ipinfo.io/json 2>/dev/null |
            awk -F'"' '$2 == "city" {c=$4} $2 == "country" {n=$4} $2 == "org" {o=$4} END {if (n) print c ", " n " (" o ")"}')
        row "Location / network" "${geo:-unknown}"
    fi
    return 0
}

openssl_rate() { # <algorithm> [extra openssl args]: prints MB/s
    local alg=$1; shift
    openssl speed "$@" -seconds 3 -bytes 16384 -evp "$alg" 2>/dev/null |
        awk '$NF ~ /^[0-9.]+k$/ {v=$NF} END {if (v == "") exit 1; sub("k","",v); printf "%.0f MB/s", v/1000}'
}

cpu_quick() {
    local alg one all n
    have openssl || { echo "  openssl is not installed."; return 2; }
    n=$(cores)
    for alg in sha256 aes-256-gcm; do
        one=$(openssl_rate "$alg") && all=$(openssl_rate "$alg" -multi "$n") || {
            echo "  openssl speed failed for $alg."; return 1; }
        row "$alg" "1 core: $one, $n cores: $all"
    done
}

cpu_geekbench() {
    local dir log rc
    if [ "$ALLOW_UPLOAD" = 0 ]; then echo "  Skipped (--no-upload)."; return 2; fi
    case $(uname -m) in
        x86_64)  dir=Geekbench-$GB_VERSION-Linux ;;
        aarch64) dir=Geekbench-$GB_VERSION-LinuxARMPreview ;;
        *) echo "  Geekbench does not support $(uname -m)."; return 2 ;;
    esac
    [ "$(free_mb)" -ge 1000 ] || { echo "  Needs 1 GB of free disk."; return 2; }
    workdir || return 1
    echo "  Downloading Geekbench $GB_VERSION. The result will be published online."
    curl -fsSL --retry 2 --connect-timeout 10 -m 300 "https://cdn.geekbench.com/$dir.tar.gz" |
        tar -xz -C "$WORKDIR" || { echo "  Download failed."; return 1; }
    log=$WORKDIR/geekbench.log
    timeout 900 "$WORKDIR/$dir/geekbench5" </dev/null >"$log" 2>&1; rc=$?
    if [ $rc != 0 ] || ! grep -q 'browser.geekbench.com/v5/cpu/' "$log"; then
        echo "  Geekbench failed (exit $rc). It may need more memory. Last lines:"
        tail -n 5 "$log"; return 1
    fi
    row "Result" "$(grep -oE 'https://browser.geekbench.com/v5/cpu/[0-9]+' "$log" | head -n 1)"
    echo "  Single-core and multi-core scores are on that page."
}

cpu_stress() {
    need stress-ng || return
    stress-ng --cpu "$(cores)" --timeout 60s --metrics-brief 2>&1 | sed 's/^/  /'
    return "${PIPESTATUS[0]}"
}

disk_quick() {
    local out
    [ "$(free_mb)" -ge 1024 ] || { echo "  Needs 1 GB of free disk."; return 2; }
    workdir || return 1
    out=$(dd if=/dev/zero of="$WORKDIR/dd" bs=1M count=512 conv=fdatasync 2>&1) || {
        echo "$out"; return 1; }
    row "Write 512 MB" "$(echo "$out" | awk -F', ' 'END {print $NF}')"
    # Some filesystems do not support direct I/O; a cached read would be meaningless.
    if out=$(dd if="$WORKDIR/dd" of=/dev/null bs=1M iflag=direct 2>&1); then
        row "Read 512 MB" "$(echo "$out" | awk -F', ' 'END {print $NF}')"
    fi
    rm -f "$WORKDIR/dd"
}

disk_fio() {
    local out rw
    [ "$(free_mb)" -ge 2048 ] || { echo "  Needs 2 GB of free disk."; return 2; }
    need fio || return
    workdir || return 1
    for rw in randrw:4k rw:1M; do
        out=$(fio --name=bench --filename="$WORKDIR/fio" --size=1G --rw="${rw%:*}" --bs="${rw#*:}" \
            --ioengine=libaio --direct=1 --iodepth=64 --runtime=30 --time_based --group_reporting 2>&1) || {
            echo "$out" | tail -n 5; return 1; }
        echo "  ${rw%:*}, ${rw#*:} blocks:"
        echo "$out" | grep -E '(read|write): IOPS=' | sed 's/^ */    /'
    done
    rm -f "$WORKDIR/fio"
}

# Reads "<http code> <bytes per second>", prints Mbit/s. Hitting the time limit is fine.
mbps() { awk '($1 == 200 || $1 == 206) && $2 > 0 {printf "%.1f Mbit/s", $2*8/1e6; ok=1} END {exit !ok}'; }

download() { curl --noproxy '*' -sL -o /dev/null --connect-timeout 5 -m 10 -w '%{http_code} %{speed_download}' "$1" | mbps; }

upload() {
    local out rc
    out=$(head -c 25000000 /dev/zero | curl --noproxy '*' -s -o /dev/null --connect-timeout 5 -m 15 \
        -w '%{http_code} %{speed_upload}' --data-binary @- "$1"); rc=$?
    # On a slow uplink the time limit hits before any status arrives; the speed is still valid.
    [ $rc = 28 ] && out="200 ${out#* }"
    echo "$out" | mbps
}

latency() { # best TCP connect time of 3
    local i
    for i in 1 2 3; do
        curl --noproxy '*' -s -o /dev/null --connect-timeout 5 -m 8 -r 0-0 -w '%{time_namelookup} %{time_connect}\n' "$1"
    done | awk '$2 > 0 {d=($2-$1)*1000; if (!n++ || d < m) m=d} END {if (!n) exit 1; printf "%.0f ms", m}'
}

net_quick() {
    local rc=0 v base=https://speed.cloudflare.com
    have curl || { echo "  curl is not installed."; return 1; }
    [ -z "${https_proxy:-}${HTTPS_PROXY:-}${all_proxy:-}${ALL_PROXY:-}" ] || echo "  Proxy settings are ignored: this measures the direct connection."
    v=$(latency "$base/cdn-cgi/trace") || { v=failed; rc=1; }
    row "Cloudflare latency" "$v"
    v=$(download "$base/__down?bytes=50000000") || { v=failed; rc=1; }
    row "Cloudflare download" "$v"
    v=$(upload "$base/__up") || { v=failed; rc=1; }
    row "Cloudflare upload" "$v"
    return $rc
}

net_regions() {
    local entry url ping speed rc=0
    for entry in Tokyo:hnd-jp Singapore:sgp "Los Angeles:lax-ca-us" "New Jersey:nj-us" Frankfurt:fra-de; do
        url=https://${entry#*:}-ping.vultr.com/vultr.com.100MB.bin
        ping=$(latency "$url") || { ping=failed; rc=1; }
        speed=$(download "$url") || { speed=failed; rc=1; }
        row "${entry%%:*}" "$ping, download $speed"
    done
    return $rc
}

gpu_test() {
    local dev vendor found=0
    for dev in /sys/bus/pci/devices/*; do
        case $(cat "$dev/class" 2>/dev/null) in 0x03*) ;; *) continue ;; esac
        # Other vendors are the virtual display adapters of ordinary VPSes.
        case $(cat "$dev/vendor" 2>/dev/null) in
            0x10de) vendor=NVIDIA ;; 0x1002) vendor=AMD ;; 0x8086) vendor=Intel ;; *) continue ;;
        esac
        row "GPU" "$vendor (PCI ${dev##*/})"; found=1
    done
    if [ $found = 0 ]; then
        echo "  No GPU found, which is normal for most VPSes."
        echo "  To test a desktop GPU, open https://cznull.github.io/vsbm in a browser."
        return 2
    fi
    if have nvidia-smi; then
        nvidia-smi --query-gpu=name,driver_version,memory.total,temperature.gpu --format=csv,noheader | sed 's/^/  /'
    fi
    need clpeak || return
    timeout 300 clpeak 2>&1 | sed 's/^/  /'
    return "${PIPESTATUS[0]}"
}

menu() {
    local choice
    # Opened explicitly so that the menu also works with: curl ... | bash
    if ! { exec 3</dev/tty; } 2>/dev/null; then usage >&2; exit 1; fi
    cat >&2 <<'MENU'

  VPS Benchmark
    1) VPS specs     (a few seconds)
    2) Light test    (1-2 min, installs nothing)
    3) Full test     (10-20 min)
    4) Network test
    5) CPU test
    6) GPU test
    0) Exit

MENU
    printf '  Choose [0-6]: ' >&2
    read -r choice <&3
    exec 3<&-
    case $choice in
        1) MODE=spec ;; 2) MODE=light ;; 3) MODE=full ;; 4) MODE=network ;; 5) MODE=cpu ;; 6) MODE=gpu ;;
        0) exit 0 ;; *) echo "  Invalid choice." >&2; exit 1 ;;
    esac
}

main() {
    MODE=""
    while [ $# -gt 0 ]; do
        case $1 in
            spec|light|full|network|cpu|gpu) MODE=$1 ;;
            --no-install) ALLOW_INSTALL=0 ;;
            --no-upload) ALLOW_UPLOAD=0 ;;
            -h|--help) usage; exit 0 ;;
            *) echo "Unknown argument: $1" >&2; usage >&2; exit 1 ;;
        esac
        shift
    done
    [ -n "$MODE" ] || menu
    [ "$(uname -s)" = Linux ] || echo "Warning: this script is made for Linux; some tests will fail."

    run "VPS specs" system_info
    case $MODE in light|cpu|full) run "CPU (openssl)" cpu_quick ;; esac
    case $MODE in cpu|full) run "CPU (Geekbench 5)" cpu_geekbench ;; esac
    case $MODE in full) run "CPU stress (60s)" cpu_stress ;; esac
    case $MODE in light) run "Disk (dd)" disk_quick ;; esac
    case $MODE in full) run "Disk (fio)" disk_fio ;; esac
    case $MODE in light|network|full) run "Network (nearest)" net_quick ;; esac
    case $MODE in network|full) run "Network (regions)" net_regions ;; esac
    case $MODE in gpu|full) run "GPU" gpu_test ;; esac

    title "Summary"
    printf '  %s\n' "${SUMMARY[@]}"
    exit $FAILED
}

main "$@"

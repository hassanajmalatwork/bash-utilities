#!/bin/bash
#
# system_info.sh
# --------------
# Prints a short, readable summary of the machine: OS, kernel, uptime,
# CPU, RAM, disk, and primary network address. Meant to be run when you
# SSH into a box and want to know what you're dealing with.
#
# Usage:
#   ./system_info.sh
#
# Arguments:
#   none.
#
# Notes:
#   Linux is the primary target. Most fields work on macOS too but the
#   memory and disk sections rely on Linux-style /proc and /sys layout.

set -e

print_section() {
    echo
    echo "## $1"
    printf -- '-%.0s' {1..50}; echo
}

# --- OS / Kernel ---
print_section "OS"

if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    echo "  Distribution : ${PRETTY_NAME:-unknown}"
fi
echo "  Kernel       : $(uname -srm)"
echo "  Hostname     : $(hostname)"
echo "  Uptime       : $(uptime -p 2>/dev/null || uptime)"
echo "  Now          : $(date '+%Y-%m-%d %H:%M:%S %Z')"

# --- CPU ---
print_section "CPU"

if [ -r /proc/cpuinfo ]; then
    model="$(awk -F: '/^model name/ {print $2; exit}' /proc/cpuinfo | sed 's/^ //')"
    cores="$(grep -c '^processor' /proc/cpuinfo)"
    echo "  Model        : ${model:-unknown}"
    echo "  Logical CPUs : $cores"
else
    echo "  /proc/cpuinfo not available"
fi

load="$(awk '{print $1, $2, $3}' /proc/loadavg 2>/dev/null || echo unknown)"
echo "  Load (1/5/15): $load"

# --- Memory ---
print_section "Memory"

if command -v free >/dev/null 2>&1; then
    free -h | awk 'NR==1 || NR==2 { printf "  %s\n", $0 }'
else
    echo "  'free' not installed"
fi

# --- Disk ---
print_section "Disk"
df -h --output=source,size,used,avail,pcent,target 2>/dev/null \
    | grep -E '^(/dev|tmpfs|Filesystem)' \
    | awk 'NR==1 { print "  " $0; next } { print "  " $0 }'

# --- Network ---
print_section "Network"

if command -v ip >/dev/null 2>&1; then
    # Pull the address of the default-route interface.
    default_iface="$(ip route 2>/dev/null | awk '/^default/ {print $5; exit}')"
    default_ip="$(ip -4 addr show "$default_iface" 2>/dev/null \
                  | awk '/inet /{print $2; exit}')"
    echo "  Iface (default): ${default_iface:-unknown}"
    echo "  IPv4           : ${default_ip:-unknown}"
fi

# All non-loopback addresses, in case the default-route interface isn't
# the one you care about.
echo "  All IPv4:"
ip -4 -o addr 2>/dev/null \
    | awk '$2 != "lo" {printf "    %-12s %s\n", $2, $4}' \
    || echo "    (ip command not available)"

echo
echo "Done."

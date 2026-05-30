#!/bin/bash
#
# log_analyzer.sh
# ---------------
# Quick-and-dirty stats from a web server access log. Assumes the
# Combined / Common log format - the kind nginx and apache produce by
# default. Outputs:
#   * total request count
#   * top unique client IPs
#   * top hit endpoints (the path part of the request line)
#   * status-code breakdown
#
# Usage:
#   ./log_analyzer.sh <log-file> [top-n]
#
# Arguments:
#   <log-file>   Path to the access log. Required.
#   [top-n]      How many rows to show in the top-IP and top-endpoint
#                tables. Default: 10.
#
# Examples:
#   ./log_analyzer.sh /var/log/nginx/access.log
#   ./log_analyzer.sh access.log 20
#
# Notes:
#   For gzipped logs, pipe in: zcat access.log.gz | ./log_analyzer.sh /dev/stdin

set -e

if [ "$#" -lt 1 ]; then
    echo "usage: $0 <log-file> [top-n]" >&2
    exit 2
fi

log_file="$1"
top_n="${2:-10}"

if [ ! -r "$log_file" ]; then
    echo "error: cannot read '$log_file'" >&2
    exit 1
fi

if ! [[ "$top_n" =~ ^[0-9]+$ ]] || [ "$top_n" -lt 1 ]; then
    echo "error: top-n must be a positive integer (got '$top_n')" >&2
    exit 1
fi

total_lines="$(wc -l < "$log_file")"

echo "================================================================"
echo " Log file : $log_file"
echo " Lines    : $total_lines"
echo " Top N    : $top_n"
echo "================================================================"
echo

# Top client IPs.
# The IP is column 1 in the standard format. sort/uniq for counts,
# sort -rn to put the biggest counts at the top.
echo "-- Top $top_n client IPs --"
awk '{print $1}' "$log_file" \
    | sort \
    | uniq -c \
    | sort -rn \
    | head -n "$top_n" \
    | awk '{ printf "  %6d  %s\n", $1, $2 }'
echo

# Top endpoints. The request line is field 6+7+... in quoted form;
# we just want the path, which is field 7 when the quotes are stripped.
echo "-- Top $top_n endpoints --"
awk -F\" '{print $2}' "$log_file" \
    | awk '{print $2}' \
    | sort \
    | uniq -c \
    | sort -rn \
    | head -n "$top_n" \
    | awk '{ printf "  %6d  %s\n", $1, $2 }'
echo

# Status code breakdown - useful at a glance for spotting error spikes.
echo "-- Status codes --"
awk '{print $9}' "$log_file" \
    | sort \
    | uniq -c \
    | sort -rn \
    | awk '{ printf "  %6d  %s\n", $1, $2 }'
echo

echo "Done."

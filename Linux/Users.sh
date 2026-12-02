#!/usr/bin/env bash
# By: Ranjith
# Date: 2DEC26
# Function: Create a monthly user login/logout report on the last day of the month
# Script: Users.sh
#
# Run as root so the report directory and files are protected from regular users:
#   sudo /path/to/Linux/Users.sh
#
# To run automatically near the end of each month, add this to root's crontab
# (replace the path with the absolute path to this script):
#   59 23 28-31 * * /path/to/Linux/Users.sh
# The script checks the date, so it only writes a report on the month's last day.
# Reports use `last -F` or Ubuntu's compatible `wtmpdb last` command.
# For protection against the workspace owner deleting the whole log directory,
# keep this Linux directory under a root-owned, non-writable parent directory.

set -Eeuo pipefail

if [[ ${EUID} -ne 0 ]]; then
    printf 'Error: run this script as root (for example, with sudo).\n' >&2
    exit 1
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
log_dir="${script_dir}/UserLogs"

if [[ -L ${log_dir} ]]; then
    printf 'Error: refusing to use a symbolic link as the log directory: %s\n' "${log_dir}" >&2
    exit 1
fi

install -d -o root -g root -m 0755 "${log_dir}"

today=$(date +%F)
tomorrow=$(date -d "${today} + 1 day" +%F)

if [[ ${today:0:7} == "${tomorrow:0:7}" ]]; then
    printf 'Today is not the last day of the month; no report was generated.\n'
    exit 0
fi

if command -v last >/dev/null 2>&1; then
    history_command=(last)
elif command -v wtmpdb >/dev/null 2>&1; then
    history_command=(wtmpdb last)
else
    printf 'Error: install util-linux (`last`) or Ubuntu `wtmpdb` to read login history.\n' >&2
    exit 1
fi

month_year=$(date -d "${today}" +%B%Y)
month_start=$(date -d "${today:0:7}-01 00:00:00" +%Y%m%d%H%M%S)
report_end=$(date -d "${tomorrow} 00:00:00" +%Y%m%d%H%M%S)
report_file="${log_dir}/${month_year}.log"
temporary_file=$(mktemp "${log_dir}/.${month_year}.XXXXXX")
trap 'rm -f -- "${temporary_file}"' EXIT

{
    printf 'Monthly user login/logout report\n'
    printf 'Period: %s through %s\n' "${today:0:7}-01" "${today}"
    printf 'Generated: %s\n\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')"
    printf 'Login history (%s; includes full login and logout times):\n' "${history_command[*]}"
    "${history_command[@]}" -F -s "${month_start}" -t "${report_end}"
} >"${temporary_file}"

chown root:root "${temporary_file}"
chmod 0644 "${temporary_file}"
mv -f -- "${temporary_file}" "${report_file}"
trap - EXIT

printf 'Report created: %s\n' "${report_file}"

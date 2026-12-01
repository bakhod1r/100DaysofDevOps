#!/usr/bin/env bash
# Usage: Day2/script/script.sh <server> <username> <YYYY-MM-DD>
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -eq 3 ] || die "Usage: $0 <server> <username> <YYYY-MM-DD>"
check_server "$1"; check_user "$2"
[[ $3 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || die "Date must be YYYY-MM-DD"

run_as_root "$1" "
set -e
if id '$2' >/dev/null 2>&1; then
  usermod -e '$3' '$2'
else
  useradd -e '$3' '$2'
fi
chage -l '$2'
"
echo "OK"

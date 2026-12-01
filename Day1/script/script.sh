#!/usr/bin/env bash
# Usage: Day1/script/script.sh <server> <username>
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -eq 2 ] || die "Usage: $0 <server> <username>"
check_server "$1"; check_user "$2"

run_as_root "$1" "
set -e
if id '$2' >/dev/null 2>&1; then
  usermod -s /sbin/nologin '$2'
else
  useradd -s /sbin/nologin '$2'
fi
getent passwd '$2'
getent passwd '$2' | grep -q ':/sbin/nologin\$'
"
echo "OK"

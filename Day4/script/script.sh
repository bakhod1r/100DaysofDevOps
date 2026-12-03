#!/usr/bin/env bash
# Usage: Day4/script/script.sh [server]   (default: stapp02)
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 1 ] || die "Usage: $0 [server]"
server=${1:-stapp02}
check_server "$server"

run_as_root "$server" "
set -e
test -f /tmp/xfusioncorp.sh
chmod a+rx /tmp/xfusioncorp.sh
ls -l /tmp/xfusioncorp.sh
stat -c %A /tmp/xfusioncorp.sh | grep -Eq '^-r.xr.xr.x'
"
echo "OK"

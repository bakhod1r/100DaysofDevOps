#!/usr/bin/env bash
# Usage: Day4/script/script.sh   (runs on App Server 2)
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -eq 0 ] || die "Usage: $0"

run_as_root stapp02 "
set -e
test -f /tmp/xfusioncorp.sh
chmod a+rx /tmp/xfusioncorp.sh
ls -l /tmp/xfusioncorp.sh
stat -c %A /tmp/xfusioncorp.sh | grep -Eq '^-r.xr.xr.x'
"
echo "OK"

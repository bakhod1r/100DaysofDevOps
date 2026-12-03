#!/usr/bin/env bash
# Usage: Day5/script/script.sh [server]   (default: stapp02)
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 1 ] || die "Usage: $0 [server]"
server=${1:-stapp02}
check_server "$server"

run_as_root "$server" "
set -e
yum install -y selinux-policy selinux-policy-targeted libselinux-utils policycoreutils
# Only the config file changes; no reboot, the running mode is left alone
sed -i -E 's/^SELINUX=.*/SELINUX=disabled/' /etc/selinux/config
grep -E '^SELINUX=' /etc/selinux/config
grep -qx 'SELINUX=disabled' /etc/selinux/config
"
echo "OK"

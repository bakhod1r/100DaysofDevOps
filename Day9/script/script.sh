#!/usr/bin/env bash
# Usage: Day9/script/script.sh
# Run on the jump host. Fixes mariadb on the database server (stdb01).
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -eq 0 ] || die "Usage: $0"

remote=$(cat <<'REMOTE'
set -e
echo "before: $(systemctl is-active mariadb || true)"
# the most common cause: the data directory is not owned by the mysql user
chown -R mysql:mysql /var/lib/mysql
if ! systemctl enable --now mariadb; then
  journalctl -xeu mariadb --no-pager -n 30
  exit 1
fi
systemctl is-active mariadb | grep -qx active
echo "after: active"
REMOTE
)

run_as_root stdb01 "$remote"
echo "OK"

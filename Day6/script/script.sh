#!/usr/bin/env bash
# Usage: Day6/script/script.sh [server]   (default: all app servers)
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 1 ] || die "Usage: $0 [server]"
if [ $# -eq 1 ]; then check_server "$1"; servers=("$1"); else servers=(stapp01 stapp02 stapp03); fi

remote=$(cat <<'REMOTE'
set -e
yum install -y cronie
systemctl enable --now crond
job='*/5 * * * * echo hello > /tmp/cron_text'
# drop an older copy of the job, then add it once
{ crontab -l -u root 2>/dev/null | grep -vF '/tmp/cron_text' || true; echo "$job"; } | crontab -u root -
crontab -l -u root
crontab -l -u root | grep -qxF "$job"
systemctl is-active crond
REMOTE
)

for server in "${servers[@]}"; do
  run_as_root "$server" "$remote"
done
echo "OK"

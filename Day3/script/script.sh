#!/usr/bin/env bash
# Usage: Day3/script/script.sh   (runs on all app servers)
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -eq 0 ] || die "Usage: $0"

remote=$(cat <<'REMOTE'
set -e
shopt -s nullglob
main=/etc/ssh/sshd_config
# remove the line added by a previous run, then comment out all other settings
sed -i '/^PermitRootLogin no$/d' "$main"
for f in "$main" /etc/ssh/sshd_config.d/*.conf; do
  sed -i -E 's/^[[:space:]]*PermitRootLogin[[:space:]].*/# &/I' "$f"
done
# sshd uses the first value it reads
sed -i '1i PermitRootLogin no' "$main"
/usr/sbin/sshd -t
systemctl restart sshd
/usr/sbin/sshd -T | grep -x 'permitrootlogin no'
REMOTE
)

for server in stapp01 stapp02 stapp03; do
  run_as_root "$server" "$remote"
done
echo "OK"

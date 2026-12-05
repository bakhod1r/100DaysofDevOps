#!/usr/bin/env bash
# Usage: Day7/script/script.sh [server]   (default: all app servers)
# Run from the jump host as thor.
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 1 ] || die "Usage: $0 [server]"
if [ $# -eq 1 ]; then check_server "$1"; servers=("$1"); else servers=(stapp01 stapp02 stapp03); fi

mkdir -p ~/.ssh && chmod 700 ~/.ssh
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519

opts=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
for server in "${servers[@]}"; do
  prefix=$(printf '%s' "$server" | tr '[:lower:]' '[:upper:]')
  user_var="${prefix}_USER"; pass_var="${prefix}_PASSWORD"
  [ -n "${!user_var:-}" ] && [ -n "${!pass_var:-}" ] || die "Set $user_var and $pass_var in .env"
  echo "== $server"
  SSHPASS="${!pass_var}" sshpass -e ssh-copy-id "${opts[@]}" -i ~/.ssh/id_ed25519.pub "${!user_var}@$server"
  # no password allowed: this fails if the key does not work
  ssh -o BatchMode=yes -o PasswordAuthentication=no "${opts[@]}" "${!user_var}@$server" hostname
done
echo "OK"

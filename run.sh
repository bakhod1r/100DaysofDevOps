#!/usr/bin/env bash
# One command: install tools, load .env, ping servers, run the day's playbook.
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage:
  ./run.sh 1 <server> <user>
  ./run.sh 2 <server> <user> <YYYY-MM-DD>
  ./run.sh 3
USAGE
  exit 1
}
die() { echo "$*" >&2; exit 1; }

case "${1:-}:$#" in
  1:3) target=$2; args=(-e "target=$2" -e "username=$3") ;;
  2:4) target=$2; args=(-e "target=$2" -e "username=$3" -e "expiry=$4")
       [[ $4 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || die "Date must be YYYY-MM-DD" ;;
  3:1) target=app; args=() ;;
  *) usage ;;
esac
if [ "$1" != 3 ]; then
  [[ $2 =~ ^stapp0[1-3]$ ]] || die "Server must be stapp01, stapp02 or stapp03"
  [[ $3 =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || die "Invalid username: $3"
fi

root="$(cd "$(dirname "$0")" && pwd)"
if [ ! -f "$root/.env" ]; then
  cp "$root/.env.example" "$root/.env"
  chmod 600 "$root/.env"
  die "Created $root/.env. Fill in the values and run again."
fi

install_pkg() {  # install_pkg <command> <package>
  command -v "$1" >/dev/null && return
  echo "== installing $2"
  if command -v brew >/dev/null; then brew install "$2"
  elif command -v dnf >/dev/null; then sudo dnf install -y "$2"
  elif command -v yum >/dev/null; then sudo yum install -y "$2"
  elif command -v apt-get >/dev/null; then sudo apt-get install -y "$2"
  else die "Install $2 manually"
  fi
}
if command -v brew >/dev/null; then install_pkg ansible-playbook ansible
else install_pkg ansible-playbook ansible-core; fi
install_pkg sshpass sshpass

set -a; source "$root/.env"; set +a
cd "$root/Day$1/ansible"

echo "== ping"
ansible "$target" -m ping
echo "== playbook"
# ${args[@]+...} keeps empty arrays safe on old bash
ansible-playbook playbook.yml ${args[@]+"${args[@]}"}

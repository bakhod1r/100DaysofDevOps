#!/usr/bin/env bash
# One command: install tools, load .env, ping servers, run the day's playbook.
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage:
  scripts/run.sh <day>                               # playbook's own servers
  scripts/run.sh <day> <server>                      # one server
  scripts/run.sh <day> <server> <user>
  scripts/run.sh <day> <server> <user> <YYYY-MM-DD>
USAGE
  exit 1
}
die() { echo "$*" >&2; exit 1; }

case $# in
  1) target=all; args=() ;;
  2) target=$2; args=(-e "target=$2")
     [[ $2 =~ ^stapp0[1-3]$ ]] || die "Server must be stapp01, stapp02 or stapp03" ;;
  3|4) target=$2; args=(-e "target=$2" -e "username=$3")
       [[ $2 =~ ^stapp0[1-3]$ ]] || die "Server must be stapp01, stapp02 or stapp03"
       [[ $3 =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || die "Invalid username: $3"
       if [ $# -eq 4 ]; then
         [[ $4 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || die "Date must be YYYY-MM-DD"
         args+=(-e "expiry=$4")
       fi ;;
  *) usage ;;
esac

[ -z "${PORT:-}" ] || { [[ $PORT =~ ^[0-9]{2,5}$ ]] || die "Invalid port: $PORT"; args+=(-e "app_port=$PORT"); }

root="$(cd "$(dirname "$0")/.." && pwd)"
[[ $1 =~ ^[0-9]+$ ]] && [ -f "$root/Day$1/ansible/playbook.yml" ] || die "No playbook for day: $1"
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

if [ "$1" != 8 ]; then  # Day 8 runs on the jump host only
  echo "== ping"
  ansible "$target" -m ping
fi
echo "== playbook"
# ${args[@]+...} keeps empty arrays safe on old bash
ansible-playbook playbook.yml ${args[@]+"${args[@]}"}

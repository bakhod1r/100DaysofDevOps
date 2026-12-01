#!/usr/bin/env bash
# Shared helpers. Source this file, do not run it.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ -f "$ROOT_DIR/.env" ] || { echo "Missing $ROOT_DIR/.env (copy .env.example)" >&2; exit 1; }
set -a; source "$ROOT_DIR/.env"; set +a
command -v sshpass >/dev/null || { echo "sshpass is not installed" >&2; exit 1; }

die() { echo "$*" >&2; exit 1; }

check_server() {
  [[ $1 =~ ^stapp0[1-3]$ ]] || die "Server must be stapp01, stapp02 or stapp03"
}

check_user() {
  [[ $1 =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || die "Invalid username: $1"
}

# run_as_root <server> <script>
run_as_root() {
  local server=$1 script=$2 prefix user_var pass_var
  prefix=$(printf '%s' "$server" | tr '[:lower:]' '[:upper:]')
  user_var="${prefix}_USER"
  pass_var="${prefix}_PASSWORD"
  [ -n "${!user_var:-}" ] && [ -n "${!pass_var:-}" ] || die "Set $user_var and $pass_var in .env"

  echo "== $server"
  # Lab only: hosts are ephemeral, so host key checking is disabled
  printf '%s\n' "${!pass_var}" |
    SSHPASS="${!pass_var}" sshpass -e ssh \
      -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR \
      "${!user_var}@$server" "sudo -S -k -p '' bash -c $(printf '%q' "$script")"
}

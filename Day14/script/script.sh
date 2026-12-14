#!/usr/bin/env bash
# Usage: Day14/script/script.sh [server] [port]   (any order; default: all app servers, 5004)
# Run on the jump host. Makes Apache run on the port on every app server:
# shows which host is faulty, frees the port, fixes Listen, starts httpd.
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 2 ] || die "Usage: $0 [server] [port]"
port=5004; servers=(stapp01 stapp02 stapp03)
for a in "$@"; do
  if [[ $a =~ ^[0-9]{2,5}$ ]]; then port=$a; else check_server "$a"; servers=("$a"); fi
done

remote=$(cat <<'REMOTE'
set -e
P=PORT
conf=/etc/httpd/conf/httpd.conf
rpm -q httpd >/dev/null || yum install -y httpd
command -v ss >/dev/null || yum install -y iproute

# the faulty host answers "failed" or "inactive" here
echo "httpd before: $(systemctl is-active httpd || true)"

# PIDs of programs other than httpd that listen on the port
squatters() {
  local pid
  for pid in $(ss -ltnpH "sport = :$P" | grep -o 'pid=[0-9]*' | cut -d= -f2 | sort -u); do
    [ "$(ps -o comm= -p "$pid" || true)" = httpd ] || echo "$pid"
  done
}

# 1. another program on the port? (often sendmail) stop it and keep it off
for pid in $(squatters); do
  name=$(ps -o comm= -p "$pid" || true)
  unit=$(ps -o unit= -p "$pid" | tr -d ' ' || true)
  echo "port $P is taken by $name (pid $pid, $unit)"
  if [[ $unit == *.service ]]; then systemctl stop "$unit"; systemctl disable "$unit" || true
  else kill "$pid"; fi
done
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -z "$(squatters)" ] && break; sleep 1; done
[ -z "$(squatters)" ] || { echo "port $P is still taken" >&2; exit 1; }

# 2. exactly one Listen line, on the port; a correct file is left alone
changed=0
if [ "$(grep -cE '^\s*Listen\s' "$conf")" != 1 ] || ! grep -qE "^\s*Listen\s+$P\s*$" "$conf"; then
  sed -i -E '/^\s*Listen\s/d' "$conf"
  echo "Listen $P" >> "$conf"
  changed=1
  echo "Listen set to $P"
fi
httpd -t

# 3. SELinux must allow httpd on the port
if [ "$(getenforce 2>/dev/null)" = Enforcing ]; then
  command -v semanage >/dev/null || yum install -y policycoreutils-python-utils
  semanage port -a -t http_port_t -p tcp "$P" 2>/dev/null || semanage port -m -t http_port_t -p tcp "$P" || true
fi

# 4. start httpd; a healthy server is left alone
systemctl enable httpd
if [ $changed -eq 1 ] || ! systemctl is-active -q httpd; then systemctl restart httpd; fi

# 5. check: service active and httpd itself on the port
systemctl is-active -q httpd
ss -ltnpH "sport = :$P" | grep httpd
echo "httpd now: $(systemctl is-active httpd), enabled: $(systemctl is-enabled httpd)"
REMOTE
)

for server in "${servers[@]}"; do
  run_as_root "$server" "${remote//PORT/$port}"
done

# only for information: the task asks for a running service, not for a page
for server in "${servers[@]}"; do
  code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "http://$server:$port/" || true)
  echo "jump-host -> $server:$port : HTTP $code"
done
echo "OK"

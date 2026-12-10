#!/usr/bin/env bash
# Usage: Day12/script/script.sh [server] [port]   (any order; default: all app servers, 3003)
# Run on the jump host. Makes Apache answer on the port on every app server:
# frees the port, fixes Listen, SELinux, starts httpd, opens only that port.
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 2 ] || die "Usage: $0 [server] [port]"
port=3003; servers=(stapp01 stapp02 stapp03)
for a in "$@"; do
  if [[ $a =~ ^[0-9]{2,5}$ ]]; then port=$a; else check_server "$a"; servers=("$a"); fi
done

remote=$(cat <<'REMOTE'
set -e
P=PORT
rpm -q httpd >/dev/null || yum install -y httpd

# 1. another program on the port? (often sendmail) stop it and keep it off
pids=$(ss -ltnpH "sport = :$P" | grep -o 'pid=[0-9]*' | cut -d= -f2 | sort -u)
for pid in $pids; do
  name=$(ps -o comm= -p "$pid" || true)
  [ "$name" = httpd ] && continue
  unit=$(ps -o unit= -p "$pid" | tr -d ' ' || true)
  echo "port $P is taken by $name ($unit)"
  if [[ $unit == *.service ]]; then systemctl stop "$unit"; systemctl disable "$unit" || true
  else kill "$pid"; fi
done

# 2. Apache config must listen on the port
# exactly one Listen line: two "Listen 3003" lines also stop httpd
sed -i -E '/^\s*Listen\s/d' /etc/httpd/conf/httpd.conf
echo "Listen $P" >> /etc/httpd/conf/httpd.conf
httpd -t

# 3. SELinux must allow httpd on the port
if [ "$(getenforce 2>/dev/null)" = Enforcing ]; then
  command -v semanage >/dev/null || yum install -y policycoreutils-python-utils
  semanage port -a -t http_port_t -p tcp "$P" 2>/dev/null || semanage port -m -t http_port_t -p tcp "$P" || true
fi

# 4. start httpd
systemctl enable httpd
systemctl restart httpd

# 5. firewall: open only this port, never stop or flush it
if systemctl is-active -q firewalld; then
  firewall-cmd -q --permanent --add-port="$P/tcp"
  firewall-cmd -q --reload
fi
if command -v iptables >/dev/null && iptables -S INPUT | grep -qE -- '-j (REJECT|DROP)|^-P INPUT DROP'; then
  # insert at the top, above the REJECT rule; same spec in -C, so a rerun adds nothing
  rule=(INPUT -p tcp -m conntrack --ctstate NEW -m tcp --dport "$P" -j ACCEPT)
  iptables -C "${rule[@]}" 2>/dev/null || iptables -I "${rule[0]}" 1 "${rule[@]:1}"
  if [ -f /etc/sysconfig/iptables ] || systemctl is-enabled -q iptables 2>/dev/null; then
    iptables-save > /etc/sysconfig/iptables
  fi
fi
iptables -L INPUT -n --line-numbers 2>/dev/null | head -8 || true

ss -ltnp "sport = :$P" | grep -q httpd
code=$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:$P/" || true)
echo "local HTTP $code"
REMOTE
)

for server in "${servers[@]}"; do
  run_as_root "$server" "${remote//PORT/$port}"
done

# the check from the jump host
fail=0
for server in "${servers[@]}"; do
  code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "http://$server:$port/" || true)
  echo "$server:$port -> HTTP $code"
  # 403 is fine: Apache answers, the site may have no index page
  [[ $code =~ ^(2..|3..|403)$ ]] || fail=1
done
[ $fail -eq 0 ] || die "Some servers do not answer"
echo "OK"

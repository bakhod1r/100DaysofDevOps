#!/usr/bin/env bash
# Usage: Day13/script/script.sh [server] [port]   (any order; default: all app servers, 6400)
# Run on the jump host. Installs iptables, lets only stlb01 reach the port,
# saves the rules to /etc/sysconfig/iptables and enables the iptables service.
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 2 ] || die "Usage: $0 [server] [port]"
port=6400; servers=(stapp01 stapp02 stapp03)
for a in "$@"; do
  if [[ $a =~ ^[0-9]{2,5}$ ]]; then port=$a; else check_server "$a"; servers=("$a"); fi
done

remote=$(cat <<'REMOTE'
set -e
P=PORT
# iptables gives the command, iptables-services gives the service and the saved file
yum install -y iptables iptables-services
# start first: the start loads /etc/sysconfig/iptables and would drop rules added before it
systemctl enable --now iptables

lbr=$(getent ahostsv4 stlb01 | awk 'NR==1{print $1}')
[ -n "$lbr" ] || { echo "cannot resolve stlb01" >&2; exit 1; }
echo "stlb01 = $lbr"

allow=(-p tcp --dport "$P" -s "$lbr/32" -j ACCEPT)
block=(-p tcp --dport "$P" -j REJECT --reject-with icmp-port-unreachable)
# remove old copies, so a rerun keeps exactly one of each, in the right order
while iptables -D INPUT "${allow[@]}" 2>/dev/null; do :; done
while iptables -D INPUT "${block[@]}" 2>/dev/null; do :; done
# rule 1: LBR may pass; rule 2: everyone else is rejected
iptables -I INPUT 1 "${block[@]}"
iptables -I INPUT 1 "${allow[@]}"

iptables-save > /etc/sysconfig/iptables
iptables -L INPUT -n --line-numbers | head -6
grep -q -- "--dport $P -j ACCEPT" /etc/sysconfig/iptables
grep -q -- "--dport $P -j REJECT" /etc/sysconfig/iptables
systemctl is-enabled -q iptables
systemctl is-active -q iptables
echo "saved and enabled"
REMOTE
)

for server in "${servers[@]}"; do
  run_as_root "$server" "${remote//PORT/$port}"
done

# from the jump host the port must be closed now
fail=0
for server in "${servers[@]}"; do
  code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "http://$server:$port/" || true)
  echo "jump-host -> $server:$port : HTTP $code (000 = blocked, expected)"
  [ "$code" = 000 ] || fail=1
done
[ $fail -eq 0 ] || die "The port is still open from the jump host"
echo "OK"

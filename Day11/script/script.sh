#!/usr/bin/env bash
# Usage: Day11/script/script.sh [server] [port]   (default: stapp03 3000)
#        Day11/script/script.sh http://stapp01:8088
# Run on the jump host. Installs tomcat, moves it to the port,
# deploys /tmp/ROOT.war from the jump host as the root app.
source "$(dirname "$0")/../../scripts/lib.sh"
# also accepts the URL from the task: http://stapp01:8088
if [ $# -eq 1 ] && [[ $1 == *:* ]]; then
  hp=${1#*://}; hp=${hp%/}; set -- "${hp%%:*}" "${hp##*:}"
fi
[ $# -le 2 ] || die "Usage: $0 [server] [port] | $0 http://server:port"
server=${1:-stapp03}; check_server "$server"
port=${2:-3000}; [[ $port =~ ^[0-9]{2,5}$ ]] || die "Invalid port: $port"
[ -f /tmp/ROOT.war ] || die "No /tmp/ROOT.war on this host"

prefix=$(printf '%s' "$server" | tr '[:lower:]' '[:upper:]')
user_var="${prefix}_USER"; pass_var="${prefix}_PASSWORD"
[ -n "${!user_var:-}" ] && [ -n "${!pass_var:-}" ] || die "Set $user_var and $pass_var in .env"

# 1. copy the war to the app server's /tmp (the user cannot write to webapps)
echo "== copy ROOT.war to $server"
SSHPASS="${!pass_var}" sshpass -e scp \
  -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR \
  /tmp/ROOT.war "${!user_var}@$server:/tmp/ROOT.war"

# 2. install, change the port, deploy, start
remote=$(cat <<'REMOTE'
set -e
rpm -q tomcat >/dev/null || yum install -y tomcat
# HTTP connector only (the one with protocol="HTTP/1.1"); works from 8080 or an old port
sed -i -E '/<Connector[^>]*protocol="HTTP\/1\.1"/ s/port="[0-9]+"/port="PORT"/' /etc/tomcat/server.xml
grep -q 'port="PORT"' /etc/tomcat/server.xml
# SELinux blocks tomcat on ports it does not know (6000 belongs to X11)
if [ "$(getenforce 2>/dev/null)" = Enforcing ]; then
  command -v semanage >/dev/null || yum install -y policycoreutils-python-utils
  semanage port -a -t http_port_t -p tcp PORT 2>/dev/null || semanage port -m -t http_port_t -p tcp PORT
fi
webapps=/var/lib/tomcat/webapps
systemctl stop tomcat || true
# an old ROOT folder would win over the new war: move it out of webapps
if [ -d "$webapps/ROOT" ]; then mv "$webapps/ROOT" "/tmp/ROOT.old.$(date +%s)"; fi
install -o tomcat -g tomcat -m 644 /tmp/ROOT.war "$webapps/ROOT.war"
systemctl enable --now tomcat
# wait until tomcat unpacks the war and answers
for _ in $(seq 1 30); do
  code=$(curl -s -o /dev/null -w '%{http_code}' http://localhost:PORT/ || true)
  [ "$code" = 200 ] && break
  sleep 2
done
echo "HTTP $code"
[ "$code" = 200 ] || { ss -ltnp | grep java || true; tail -20 /var/log/tomcat/catalina.*.log 2>/dev/null || journalctl -u tomcat -n 20 --no-pager; }
[ "$code" = 200 ]
REMOTE
)
run_as_root "$server" "${remote//PORT/$port}"

# 3. the check: from the jump host, base URL
curl -sf "http://$server:$port" | head -5
echo "OK"

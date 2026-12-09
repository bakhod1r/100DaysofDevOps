#!/usr/bin/env bash
# Usage: Day11/script/script.sh [server]   (default: stapp03)
# Run on the jump host. Installs tomcat, moves it to port 3000,
# deploys /tmp/ROOT.war from the jump host as the root app.
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 1 ] || die "Usage: $0 [server]"
server=${1:-stapp03}; check_server "$server"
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
# only the HTTP connector: the AJP/shutdown ports stay as they are
sed -i 's/port="8080"/port="3000"/' /etc/tomcat/server.xml
grep -q 'port="3000"' /etc/tomcat/server.xml
webapps=/var/lib/tomcat/webapps
systemctl stop tomcat || true
# an old ROOT folder would win over the new war: move it out of webapps
if [ -d "$webapps/ROOT" ]; then mv "$webapps/ROOT" "/tmp/ROOT.old.$(date +%s)"; fi
install -o tomcat -g tomcat -m 644 /tmp/ROOT.war "$webapps/ROOT.war"
systemctl enable --now tomcat
# wait until tomcat unpacks the war and answers
for _ in $(seq 1 30); do
  code=$(curl -s -o /dev/null -w '%{http_code}' http://localhost:3000/ || true)
  [ "$code" = 200 ] && break
  sleep 2
done
echo "HTTP $code"
[ "$code" = 200 ]
REMOTE
)
run_as_root "$server" "$remote"

# 3. the check: from the jump host, base URL
curl -sf "http://$server:3000" | head -5
echo "OK"

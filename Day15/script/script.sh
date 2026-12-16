#!/usr/bin/env bash
# Usage: Day15/script/script.sh [server]   (default: stapp02)
# Run on the jump host. Installs nginx, moves /tmp/nautilus.crt and .key to /etc/pki/tls,
# adds an HTTPS server, writes index.html and checks https://<server>/ with curl -k.
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -le 1 ] || die "Usage: $0 [server]"
server=${1:-stapp02}
check_server "$server"

remote=$(cat <<'REMOTE'
set -e
crt=/etc/pki/tls/certs/nautilus.crt
key=/etc/pki/tls/private/nautilus.key
docroot=/usr/share/nginx/html

# 1. nginx
command -v nginx >/dev/null || yum install -y nginx

# 2. move the certificate and the key; on a rerun they are already in place
mkdir -p "$(dirname "$crt")" "$(dirname "$key")"
if [ -f /tmp/nautilus.crt ]; then mv -f /tmp/nautilus.crt "$crt"; fi
if [ -f /tmp/nautilus.key ]; then mv -f /tmp/nautilus.key "$key"; fi
[ -s "$crt" ] || { echo "no certificate in /tmp or at $crt" >&2; exit 1; }
[ -s "$key" ] || { echo "no key in /tmp or at $key" >&2; exit 1; }
chown root:root "$crt" "$key"
chmod 644 "$crt"
chmod 600 "$key"
# mv keeps the /tmp SELinux label; nginx cannot read such a file
if command -v restorecon >/dev/null; then restorecon "$crt" "$key" || true; fi

# 3. HTTPS server; the default server on port 80 stays as it is
cat > /etc/nginx/conf.d/nautilus-ssl.conf <<CONF
server {
    listen 443 ssl;
    server_name _;
    root $docroot;
    index index.html;

    ssl_certificate $crt;
    ssl_certificate_key $key;
}
CONF

# 4. the page
echo 'Welcome!' > "$docroot/index.html"

# 5. start
nginx -t
systemctl enable nginx
systemctl restart nginx
systemctl is-active nginx
ls -l "$crt" "$key"
REMOTE
)

run_as_root "$server" "$remote"

# the check from the jump host: -k accepts the self signed certificate
curl -Ik -m 10 "https://$server/" || die "No HTTPS answer from $server"
body=$(curl -sk -m 10 "https://$server/")
echo "body: $body"
[ "$body" = 'Welcome!' ] || die "The page is not Welcome!"
echo "OK"

#!/usr/bin/env bash
# Usage: Day10/script/script.sh
# Run on the jump host. Installs zip on stapp01, gives tony a key for
# natasha@ststor01, puts media_archive.sh in /scripts and runs it once as tony.
source "$(dirname "$0")/../../scripts/lib.sh"
[ $# -eq 0 ] || die "Usage: $0"

for v in STAPP01_USER STAPP01_PASSWORD STSTOR01_USER STSTOR01_PASSWORD; do
  [ -n "${!v:-}" ] || die "Set $v in .env"
done
opts=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
app="$STAPP01_USER@stapp01"
stor="$STSTOR01_USER@ststor01"
app_ssh() { SSHPASS="$STAPP01_PASSWORD" sshpass -e ssh "${opts[@]}" "$app" "$@"; }

# 1. zip package, and folders tony can write to
run_as_root stapp01 "
set -e
command -v zip >/dev/null || yum install -y zip
mkdir -p /scripts /archives
chown $STAPP01_USER:$STAPP01_USER /scripts /archives
"
run_as_root ststor01 "mkdir -p /archives && chown $STSTOR01_USER:$STSTOR01_USER /archives"

# 2. key for tony on stapp01, and the storage server in tony's known_hosts
echo "== key for $app"
pubkey=$(app_ssh '
mkdir -p ~/.ssh && chmod 700 ~/.ssh
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519
ssh-keygen -F ststor01 >/dev/null || ssh-keyscan -t ed25519 ststor01 2>/dev/null >> ~/.ssh/known_hosts
cat ~/.ssh/id_ed25519.pub')

# 3. authorize that key for natasha on ststor01
echo "== authorize on $stor"
SSHPASS="$STSTOR01_PASSWORD" sshpass -e ssh "${opts[@]}" "$stor" "
mkdir -p ~/.ssh && chmod 700 ~/.ssh
touch ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys
grep -qxF '$pubkey' ~/.ssh/authorized_keys || echo '$pubkey' >> ~/.ssh/authorized_keys"

# 4. install the script
echo "== install /scripts/media_archive.sh"
app_ssh 'cat > /scripts/media_archive.sh && chmod 755 /scripts/media_archive.sh' \
  < "$(dirname "$0")/../media_archive.sh"

# 5. run it once as tony, the way the check does
echo "== run as $STAPP01_USER"
app_ssh "ssh -o BatchMode=yes $STSTOR01_USER@ststor01 true && /scripts/media_archive.sh"
SSHPASS="$STSTOR01_PASSWORD" sshpass -e ssh "${opts[@]}" "$stor" 'ls -l /archives/xfusioncorp_media.zip'
echo "OK"

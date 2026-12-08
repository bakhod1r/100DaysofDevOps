#!/bin/bash
# /scripts/media_archive.sh on App Server 1 (stapp01). Run as tony, no sudo.
# Zips the website media and copies the archive to the storage server.
set -euo pipefail

SRC=/var/www/html/media
ARCHIVE=/archives/xfusioncorp_media.zip
DEST=natasha@ststor01:/archives/

# -FS syncs an existing archive with the folder, so old files do not stay inside
zip -qr -FS "$ARCHIVE" "$SRC"
# the key from tony to natasha makes this run without a password
scp -o BatchMode=yes -o StrictHostKeyChecking=accept-new "$ARCHIVE" "$DEST"
echo "Archive saved in $ARCHIVE and copied to $DEST"

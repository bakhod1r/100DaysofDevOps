#!/usr/bin/env bash
# Usage: Day8/script/script.sh
# Run on the jump host as thor. Installs ansible 4.8.0 for all users with pip3.
set -euo pipefail

# sudo makes pip3 install into the system site-packages and /usr/local/bin,
# so every user gets the `ansible` command
sudo pip3 install ansible==4.8.0

pip3 show ansible | grep -q '^Version: 4.8.0$'
ansible --version
echo "OK"

#!/usr/bin/env bash
# Confirm both static checkouts are present. There is no package install.
set -euo pipefail

test -f index.html
test -f README.md
test -f /agent/repos/sable-play/index.html
test -f /agent/repos/sable-play/version.json

echo "sable and sable-play static sites are present"

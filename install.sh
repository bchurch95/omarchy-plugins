#!/bin/bash

# Omarchy Plugins Installer
# Quick launcher for new users and automated setups.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# If invoked directly from git clone:
if [[ -f "$SCRIPT_DIR/sync.sh" ]]; then
  exec "$SCRIPT_DIR/sync.sh" "$@"
fi

# If piped via curl (e.g. curl -fsSL https://.../install.sh | bash)
CLONE_DIR="${HOME}/.local/share/omarchy-plugins"
echo "==> Setting up Omarchy Plugins in $CLONE_DIR..."
if [[ -d "$CLONE_DIR/.git" ]]; then
  git -C "$CLONE_DIR" pull --ff-only || true
else
  git clone https://github.com/bchurch95/omarchy-plugins.git "$CLONE_DIR"
fi

exec "$CLONE_DIR/sync.sh" "$@"

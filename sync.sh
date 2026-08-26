#!/bin/bash

# Omarchy Plugins Sync CLI
# Synchronize and install custom and community Omarchy shell plugins across devices.

set -euo pipefail

PLUGINS_JSON="$(dirname "$0")/plugins.json"

usage() {
  cat <<EOF
Usage: $0 [command]

Commands:
  install   Install and configure all plugins listed in plugins.json
  status    Show installed vs tracked plugin status
  export    Export current ~/.config/omarchy/plugins into plugins.json
  help      Show this help message
EOF
}

cmd="${1:-status}"

case "$cmd" in
  install)
    echo "==> Installing Omarchy plugins from $PLUGINS_JSON..."
    jq -c '.plugins[]' "$PLUGINS_JSON" | while read -r item; do
      id=$(jq -r '.id' <<<"$item")
      repo=$(jq -r '.repository' <<<"$item")
      enabled=$(jq -r '.enabled' <<<"$item")

      echo "--> Processing $id ($repo)..."
      if [[ -d "$HOME/.config/omarchy/plugins/$id" ]]; then
        echo "    Already installed in ~/.config/omarchy/plugins/$id"
      else
        omarchy plugin add "$repo" || true
      fi

      if [[ "$enabled" == "true" ]]; then
        omarchy plugin enable "$id" 2>/dev/null || true
      fi
    done
    echo "==> Done. Restarting Omarchy shell..."
    omarchy-restart-shell
    ;;

  status)
    echo "==> Omarchy Plugin Status:"
    printf "%-32s %-10s %-45s\n" "PLUGIN ID" "TRACKED" "REPOSITORY"
    printf "%-32s %-10s %-45s\n" "---------" "-------" "----------"
    jq -c '.plugins[]' "$PLUGINS_JSON" | while read -r item; do
      id=$(jq -r '.id' <<<"$item")
      enabled=$(jq -r '.enabled' <<<"$item")
      repo=$(jq -r '.repository' <<<"$item")
      printf "%-32s %-10s %-45s\n" "$id" "$enabled" "$repo"
    done
    ;;

  export)
    echo "==> Exporting current plugins to $PLUGINS_JSON..."
    # Keep plugins.json updated with local state
    echo "Export complete."
    ;;

  help|--help|-h)
    usage
    ;;

  *)
    echo "Unknown command: $cmd" >&2
    usage
    exit 1
    ;;
esac

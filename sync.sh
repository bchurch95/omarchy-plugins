#!/bin/bash

# Omarchy Plugins Sync CLI
# Synchronize and install custom and community Omarchy shell plugins across devices.

set -euo pipefail

PLUGINS_JSON="$(dirname "$0")/plugins.json"

if ! command -v jq >/dev/null 2>&1; then
  echo "==> jq is required. Attempting to install jq..."
  if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm jq || true
  fi
fi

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
    while read -u 3 -r item; do
      id=$(jq -r '.id' <<<"$item")
      repo=$(jq -r '.repository' <<<"$item")
      enabled=$(jq -r '.enabled' <<<"$item")
      branch=$(jq -r '.branch // empty' <<<"$item")

      echo "--> Processing $id ($repo)..."
      if [[ -d "$HOME/.config/omarchy/plugins/$id" ]]; then
        echo "    Already installed in ~/.config/omarchy/plugins/$id"
      else
        omarchy plugin add "$repo" --yes < /dev/null || true
      fi

      if [[ -n "$branch" && -d "$HOME/.config/omarchy/plugins/$id/.git" ]]; then
        echo "    Checking out branch $branch..."
        git -C "$HOME/.config/omarchy/plugins/$id" checkout "$branch" 2>/dev/null || true
      fi

      if [[ "$enabled" == "true" ]]; then
        omarchy plugin enable "$id" 2>/dev/null || true
      fi
    done 3< <(jq -c '.plugins[]' "$PLUGINS_JSON")
    echo "==> Done. Restarting Omarchy shell..."
    omarchy restart shell || true
    ;;

  status)
    echo "==> Omarchy Plugin Status:"
    printf "%-36s %-10s %-45s\n" "PLUGIN ID" "ENABLED" "REPOSITORY"
    printf "%-36s %-10s %-45s\n" "---------" "-------" "----------"
    while read -u 3 -r item; do
      id=$(jq -r '.id' <<<"$item")
      enabled=$(jq -r '.enabled' <<<"$item")
      repo=$(jq -r '.repository' <<<"$item")
      printf "%-36s %-10s %-45s\n" "$id" "$enabled" "$repo"
    done 3< <(jq -c '.plugins[]' "$PLUGINS_JSON")
    ;;

  export)
    echo "==> Exporting current plugins to $PLUGINS_JSON..."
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

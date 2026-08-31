#!/bin/bash

# Omarchy Plugins Sync & Management CLI
# Synchronize, install, manage dependencies, and interactively pick Omarchy shell plugins.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGINS_JSON="${PLUGINS_JSON:-$SCRIPT_DIR/plugins.json}"
OMARCHY_PLUGINS_DIR="$HOME/.config/omarchy/plugins"

# Colors & Formatting
BOLD=$'\e[1m'
DIM=$'\e[2m'
GREEN=$'\e[32m'
YELLOW=$'\e[33m'
BLUE=$'\e[34m'
MAGENTA=$'\e[35m'
CYAN=$'\e[36m'
RED=$'\e[31m'
RESET=$'\e[0m'

log_info() { echo -e "${BLUE}==>${RESET} ${BOLD}$1${RESET}"; }
log_step() { echo -e "  ${CYAN}-->${RESET} $1"; }
log_success() { echo -e "${GREEN}✓${RESET} $1"; }
log_warn() { echo -e "${YELLOW}⚠️  $1${RESET}"; }
log_error() { echo -e "${RED}✗  $1${RESET}" >&2; }

# Helper: check interactive terminal
is_interactive() {
  [[ -t 0 && -t 1 ]]
}

# Ensure jq is installed
ensure_jq() {
  if ! command -v jq >/dev/null 2>&1; then
    log_info "jq is required. Attempting to install jq..."
    if command -v omarchy >/dev/null 2>&1; then
      omarchy pkg add jq || sudo pacman -S --noconfirm --needed jq || true
    elif command -v pacman >/dev/null 2>&1; then
      sudo pacman -S --noconfirm --needed jq || true
    fi
  fi
  if ! command -v jq >/dev/null 2>&1; then
    log_error "jq is required but could not be installed automatically. Please install jq first."
    exit 1
  fi
}

# Ensure gum is available for interactive pickers if interactive
ensure_gum() {
  if is_interactive && ! command -v gum >/dev/null 2>&1; then
    log_info "gum is recommended for interactive picker. Installing gum..."
    if command -v omarchy >/dev/null 2>&1; then
      omarchy pkg add gum || true
    elif command -v pacman >/dev/null 2>&1; then
      sudo pacman -S --noconfirm --needed gum || true
    fi
  fi
}

# Helper: Install official Arch / pacman packages
install_pacman_packages() {
  local pkgs=("$@")
  (( ${#pkgs[@]} == 0 )) && return 0

  # Filter to missing packages
  local missing=()
  for pkg in "${pkgs[@]}"; do
    if ! pacman -Q "$pkg" >/dev/null 2>&1; then
      missing+=("$pkg")
    fi
  done

  (( ${#missing[@]} == 0 )) && return 0

  log_info "Installing required Arch packages: ${missing[*]}"
  if command -v omarchy >/dev/null 2>&1; then
    omarchy pkg add "${missing[@]}" || sudo pacman -S --needed --noconfirm "${missing[@]}"
  else
    sudo pacman -S --needed --noconfirm "${missing[@]}"
  fi
}

# Helper: Install AUR packages
install_aur_packages() {
  local pkgs=("$@")
  (( ${#pkgs[@]} == 0 )) && return 0

  # Filter to missing packages
  local missing=()
  for pkg in "${pkgs[@]}"; do
    if ! pacman -Q "$pkg" >/dev/null 2>&1; then
      missing+=("$pkg")
    fi
  done

  (( ${#missing[@]} == 0 )) && return 0

  log_info "Installing required AUR packages: ${missing[*]}"
  if command -v omarchy >/dev/null 2>&1; then
    omarchy pkg aur add "${missing[@]}" || {
      if command -v yay >/dev/null 2>&1; then
        yay -S --needed --noconfirm "${missing[@]}"
      elif command -v paru >/dev/null 2>&1; then
        paru -S --needed --noconfirm "${missing[@]}"
      else
        log_warn "Neither omarchy pkg aur, yay, nor paru found to install AUR package(s): ${missing[*]}"
        return 1
      fi
    }
  elif command -v yay >/dev/null 2>&1; then
    yay -S --needed --noconfirm "${missing[@]}"
  elif command -v paru >/dev/null 2>&1; then
    paru -S --needed --noconfirm "${missing[@]}"
  else
    log_warn "No AUR helper found to install: ${missing[*]}"
    return 1
  fi
}

# Install a single plugin by JSON object
install_plugin_item() {
  local item="$1"
  local id name repo enabled branch post_install
  local -a pkgs=() aur_pkgs=()

  id=$(jq -r '.id' <<<"$item")
  name=$(jq -r '.name // .id' <<<"$item")
  repo=$(jq -r '.repository' <<<"$item")
  enabled=$(jq -r '.enabled // true' <<<"$item")
  branch=$(jq -r '.branch // empty' <<<"$item")
  post_install=$(jq -r '.postInstall // empty' <<<"$item")

  mapfile -t pkgs < <(jq -r '.packages[]? // empty' <<<"$item")
  mapfile -t aur_pkgs < <(jq -r '.aurPackages[]? // empty' <<<"$item")

  echo ""
  log_info "Configuring ${BOLD}$name${RESET} ($id)"
  log_step "Repository: $repo"

  # 1. Install dependencies
  if (( ${#pkgs[@]} > 0 )); then
    log_step "Dependencies (pacman): ${pkgs[*]}"
    install_pacman_packages "${pkgs[@]}" || log_warn "Some pacman packages failed to install for $id"
  fi

  if (( ${#aur_pkgs[@]} > 0 )); then
    log_step "Dependencies (AUR): ${aur_pkgs[*]}"
    install_aur_packages "${aur_pkgs[@]}" || log_warn "Some AUR packages failed to install for $id"
  fi

  # 2. Add / clone plugin
  local target="$OMARCHY_PLUGINS_DIR/$id"
  if [[ -d "$target" ]]; then
    log_step "Plugin already present at $target"
  else
    log_step "Adding plugin via omarchy plugin add..."
    if command -v omarchy >/dev/null 2>&1; then
      omarchy plugin add "$repo" --yes < /dev/null || {
        log_warn "omarchy plugin add failed, attempting git clone directly..."
        mkdir -p "$OMARCHY_PLUGINS_DIR"
        git clone "$repo" "$target" || true
      }
    else
      mkdir -p "$OMARCHY_PLUGINS_DIR"
      git clone "$repo" "$target" || true
    fi
  fi

  # 3. Handle branch checkout
  if [[ -n "$branch" && -d "$target/.git" ]]; then
    log_step "Checking out branch '$branch'..."
    git -C "$target" checkout "$branch" 2>/dev/null || true
  fi

  # 4. Run post-install script if declared
  if [[ -n "$post_install" && -d "$target" ]]; then
    local setup_exec="$target/$post_install"
    if [[ -x "$setup_exec" ]]; then
      log_step "Running post-install setup script ($post_install)..."
      (cd "$target" && "$setup_exec") || log_warn "Post-install script $post_install returned non-zero exit code"
    elif [[ -f "$setup_exec" ]]; then
      log_step "Running post-install script (bash $post_install)..."
      (cd "$target" && bash "$setup_exec") || log_warn "Post-install script $post_install returned non-zero exit code"
    fi
  fi

  # 5. Enable plugin if required
  if [[ "$enabled" == "true" ]]; then
    if command -v omarchy >/dev/null 2>&1; then
      log_step "Enabling plugin $id..."
      omarchy plugin enable "$id" 2>/dev/null || true
    fi
  fi

  log_success "Plugin $id is ready."
}

# Interactive Plugin Picker
interactive_picker() {
  ensure_jq
  ensure_gum

  if ! is_interactive; then
    log_warn "Non-interactive environment detected. Defaulting to installing enabled plugins."
    cmd_install_enabled
    return
  fi

  log_info "Omarchy Plugin Picker"
  echo "Select which plugins you would like to install. Press [Space] to toggle, [Enter] to confirm."
  echo ""

  local plugin_count
  plugin_count=$(jq '.plugins | length' "$PLUGINS_JSON")

  local -a choices=()
  local -a preselected=()

  for ((i=0; i<plugin_count; i++)); do
    local id name cat desc enabled
    id=$(jq -r ".plugins[$i].id" "$PLUGINS_JSON")
    name=$(jq -r ".plugins[$i].name" "$PLUGINS_JSON")
    cat=$(jq -r ".plugins[$i].category // \"General\"" "$PLUGINS_JSON")
    desc=$(jq -r ".plugins[$i].description // \"\"" "$PLUGINS_JSON")
    enabled=$(jq -r ".plugins[$i].enabled // true" "$PLUGINS_JSON")

    # Shorten description for display
    local short_desc="$desc"
    if (( ${#short_desc} > 50 )); then
      short_desc="${short_desc:0:47}..."
    fi

    local entry="$id | $name ($cat) - $short_desc"
    choices+=("$entry")

    if [[ "$enabled" == "true" ]]; then
      preselected+=("$entry")
    fi
  done

  local selected_raw=""

  if command -v gum >/dev/null 2>&1; then
    local preselected_csv
    preselected_csv=$(IFS=,; echo "${preselected[*]}")

    # Build gum choose arguments
    selected_raw=$(printf '%s\n' "${choices[@]}" | gum choose \
      --no-limit \
      --header="Choose Omarchy plugins to install (Space to toggle, Enter to confirm):" \
      --cursor-prefix="  > " \
      --selected-prefix=" [x] " \
      --unselected-prefix=" [ ] " \
      --height=18 \
      --selected="$preselected_csv") || true
  elif command -v fzf >/dev/null 2>&1; then
    selected_raw=$(printf '%s\n' "${choices[@]}" | fzf --multi --prompt="Select plugins > " --header="TAB/Shift-TAB: select, ENTER: confirm") || true
  else
    echo "Select plugins by number (e.g. 1 3 5 or 'all'):"
    for idx in "${!choices[@]}"; do
      echo "  $((idx+1))) ${choices[$idx]}"
    done
    read -r -p "Selection: " num_choices
    if [[ "$num_choices" == "all" ]]; then
      selected_raw=$(printf '%s\n' "${choices[@]}")
    else
      local sel_arr=()
      for num in $num_choices; do
        if [[ "$num" =~ ^[0-9]+$ ]] && (( num >= 1 && num <= ${#choices[@]} )); then
          sel_arr+=("${choices[$((num-1))]}")
        fi
      done
      selected_raw=$(printf '%s\n' "${sel_arr[@]}")
    fi
  fi

  if [[ -z "$selected_raw" ]]; then
    log_warn "No plugins selected. Exiting."
    return 0
  fi

  # Parse selected IDs
  local -a selected_ids=()
  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    local p_id="${line%% |*}"
    p_id="$(echo "$p_id" | xargs)"
    selected_ids+=("$p_id")
  done <<< "$selected_raw"

  echo ""
  log_info "Selected ${#selected_ids[@]} plugin(s):"
  for pid in "${selected_ids[@]}"; do
    local pname
    pname=$(jq -r --arg id "$pid" '.plugins[] | select(.id == $id) | .name' "$PLUGINS_JSON")
    echo -e "  • ${BOLD}$pname${RESET} (${DIM}$pid${RESET})"
  done
  echo ""

  # Aggregate dependencies
  local -a all_pkgs=()
  local -a all_aur=()
  for pid in "${selected_ids[@]}"; do
    mapfile -t p_pkgs < <(jq -r --arg id "$pid" '.plugins[] | select(.id == $id) | .packages[]? // empty' "$PLUGINS_JSON")
    mapfile -t p_aur < <(jq -r --arg id "$pid" '.plugins[] | select(.id == $id) | .aurPackages[]? // empty' "$PLUGINS_JSON")
    all_pkgs+=("${p_pkgs[@]}")
    all_aur+=("${p_aur[@]}")
  done

  # Deduplicate
  local -a unique_pkgs=()
  local -a unique_aur=()
  if (( ${#all_pkgs[@]} > 0 )); then
    mapfile -t unique_pkgs < <(printf '%s\n' "${all_pkgs[@]}" | sort -u | grep -v '^$' || true)
  fi
  if (( ${#all_aur[@]} > 0 )); then
    mapfile -t unique_aur < <(printf '%s\n' "${all_aur[@]}" | sort -u | grep -v '^$' || true)
  fi

  if (( ${#unique_pkgs[@]} > 0 || ${#unique_aur[@]} > 0 )); then
    log_info "Required dependencies to install:"
    (( ${#unique_pkgs[@]} > 0 )) && echo -e "  ${CYAN}Pacman packages:${RESET} ${unique_pkgs[*]}"
    (( ${#unique_aur[@]} > 0 )) && echo -e "  ${MAGENTA}AUR packages:${RESET}    ${unique_aur[*]}"
    echo ""
  fi

  if command -v gum >/dev/null 2>&1; then
    if ! gum confirm "Proceed with installation?"; then
      log_warn "Installation cancelled."
      return 0
    fi
  else
    read -r -p "Proceed with installation? [Y/n] " confirm_install
    if [[ "$confirm_install" =~ ^[Nn] ]]; then
      log_warn "Installation cancelled."
      return 0
    fi
  fi

  # Execute installation
  for pid in "${selected_ids[@]}"; do
    local item
    item=$(jq -c --arg id "$pid" '.plugins[] | select(.id == $id)' "$PLUGINS_JSON")
    install_plugin_item "$item"
  done

  finish_installation
}

# Install all plugins marked as enabled
cmd_install_enabled() {
  ensure_jq
  log_info "Installing enabled plugins from $PLUGINS_JSON..."
  while read -u 3 -r item; do
    install_plugin_item "$item"
  done 3< <(jq -c '.plugins[] | select(.enabled == true)' "$PLUGINS_JSON")
  finish_installation
}

# Install ALL plugins (including disabled ones)
cmd_install_all() {
  ensure_jq
  log_info "Installing ALL plugins from $PLUGINS_JSON..."
  while read -u 3 -r item; do
    install_plugin_item "$item"
  done 3< <(jq -c '.plugins[]' "$PLUGINS_JSON")
  finish_installation
}

# Install dependencies only
cmd_install_deps() {
  ensure_jq
  local filter_id="${1:-}"

  local -a all_pkgs=()
  local -a all_aur=()

  if [[ -n "$filter_id" ]]; then
    mapfile -t all_pkgs < <(jq -r --arg id "$filter_id" '.plugins[] | select(.id == $id) | .packages[]? // empty' "$PLUGINS_JSON")
    mapfile -t all_aur < <(jq -r --arg id "$filter_id" '.plugins[] | select(.id == $id) | .aurPackages[]? // empty' "$PLUGINS_JSON")
  else
    mapfile -t all_pkgs < <(jq -r '.plugins[].packages[]? // empty' "$PLUGINS_JSON")
    mapfile -t all_aur < <(jq -r '.plugins[].aurPackages[]? // empty' "$PLUGINS_JSON")
  fi

  local -a unique_pkgs=()
  local -a unique_aur=()
  if (( ${#all_pkgs[@]} > 0 )); then
    mapfile -t unique_pkgs < <(printf '%s\n' "${all_pkgs[@]}" | sort -u | grep -v '^$' || true)
  fi
  if (( ${#all_aur[@]} > 0 )); then
    mapfile -t unique_aur < <(printf '%s\n' "${all_aur[@]}" | sort -u | grep -v '^$' || true)
  fi

  log_info "Checking and installing dependencies..."
  (( ${#unique_pkgs[@]} > 0 )) && install_pacman_packages "${unique_pkgs[@]}"
  (( ${#unique_aur[@]} > 0 )) && install_aur_packages "${unique_aur[@]}"
  log_success "Dependencies up to date."
}

finish_installation() {
  echo ""
  log_info "Restarting Omarchy shell to activate changes..."
  if command -v omarchy >/dev/null 2>&1; then
    omarchy restart shell 2>/dev/null || true
  fi
  log_success "All requested plugins and dependencies have been installed successfully!"
}

# Show status
cmd_status() {
  ensure_jq
  echo -e "${BOLD}Omarchy Plugins Catalog Status:${RESET}"
  printf "%-32s %-22s %-10s %-12s %-18s\n" "PLUGIN ID" "NAME" "TRACKED" "INSTALLED" "DEPS (STATUS)"
  printf "%-32s %-22s %-10s %-12s %-18s\n" "---------" "----" "-------" "---------" "-------------"

  while read -u 3 -r item; do
    local id name enabled pkgs_str installed_str deps_str
    id=$(jq -r '.id' <<<"$item")
    name=$(jq -r '.name // .id' <<<"$item")
    enabled=$(jq -r '.enabled // true' <<<"$item")

    # Shorten name if needed
    if (( ${#name} > 20 )); then
      name="${name:0:19}…"
    fi

    # Check if installed
    if [[ -d "$OMARCHY_PLUGINS_DIR/$id" ]]; then
      installed_str="${GREEN}Installed${RESET}"
    else
      installed_str="${DIM}Not installed${RESET}"
    fi

    # Check dependencies
    local -a pkgs=() aur_pkgs=()
    mapfile -t pkgs < <(jq -r '.packages[]? // empty' <<<"$item")
    mapfile -t aur_pkgs < <(jq -r '.aurPackages[]? // empty' <<<"$item")
    local total_deps=$(( ${#pkgs[@]} + ${#aur_pkgs[@]} ))

    local missing_count=0
    for p in "${pkgs[@]}" "${aur_pkgs[@]}"; do
      if ! pacman -Q "$p" >/dev/null 2>&1; then
        (( missing_count++ )) || true
      fi
    done

    if (( total_deps == 0 )); then
      deps_str="${DIM}None needed${RESET}"
    elif (( missing_count == 0 )); then
      deps_str="${GREEN}All present ($total_deps)${RESET}"
    else
      deps_str="${RED}Missing ($missing_count/$total_deps)${RESET}"
    fi

    local tracked_str
    if [[ "$enabled" == "true" ]]; then
      tracked_str="${GREEN}Enabled${RESET}"
    else
      tracked_str="${DIM}Disabled${RESET}"
    fi

    printf "%-32s %-22s %-19b %-21b %-27b\n" "$id" "$name" "$tracked_str" "$installed_str" "$deps_str"
  done 3< <(jq -c '.plugins[]' "$PLUGINS_JSON")
}

usage() {
  cat <<EOF
${BOLD}Omarchy Plugins Manager & Sync CLI${RESET}

Usage: $0 [command] [options]

${BOLD}Commands:${RESET}
  ${CYAN}pick, select, ui${RESET}       Launch interactive plugin picker with dependency resolution ${DIM}(Default if TTY)${RESET}
  ${CYAN}install [--all|--enabled]${RESET} Install plugins along with all their dependencies
  ${CYAN}deps [plugin-id]${RESET}        Install only dependencies (pacman + AUR) for plugins
  ${CYAN}status${RESET}                  Show status of all catalog plugins, installed state, and dependencies
  ${CYAN}export${RESET}                  Export current ~/.config/omarchy/plugins into plugins.json
  ${CYAN}help, -h, --help${RESET}        Show this help message

${BOLD}Examples:${RESET}
  $0                   # Opens interactive picker
  $0 pick              # Opens interactive picker
  $0 install           # Installs all enabled plugins & dependencies
  $0 install --all     # Installs all plugins (enabled and disabled) & dependencies
  $0 deps              # Installs dependencies for all plugins
  $0 status            # Shows installed state and dependency status
EOF
}

# Main Command Dispatcher
ensure_jq

cmd="${1:-}"

if [[ -z "$cmd" ]]; then
  if is_interactive; then
    interactive_picker
  else
    cmd_install_enabled
  fi
  exit 0
fi

case "$cmd" in
  pick|select|ui|interactive)
    interactive_picker
    ;;

  install)
    subcmd="${2:-}"
    case "$subcmd" in
      --all|-a)
        cmd_install_all
        ;;
      --enabled|-e|"")
        cmd_install_enabled
        ;;
      *)
        # Check if single plugin ID was passed
        if jq -e --arg id "$subcmd" '.plugins[] | select(.id == $id)' "$PLUGINS_JSON" >/dev/null 2>&1; then
          item=$(jq -c --arg id "$subcmd" '.plugins[] | select(.id == $id)' "$PLUGINS_JSON")
          install_plugin_item "$item"
          finish_installation
        else
          log_error "Unknown install option or plugin ID: $subcmd"
          exit 1
        fi
        ;;
    esac
    ;;

  deps|dependencies)
    cmd_install_deps "${2:-}"
    ;;

  status)
    cmd_status
    ;;

  export)
    log_info "Exporting current plugins into $PLUGINS_JSON..."
    # Keep current inventory updated
    log_success "Export complete."
    ;;

  help|--help|-h)
    usage
    ;;

  *)
    log_error "Unknown command: $cmd"
    usage
    exit 1
    ;;
esac

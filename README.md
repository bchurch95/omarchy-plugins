# Omarchy Plugins & Extensions Collection

A curated collection, synchronization bundle, and repository index of custom, forked, and community plugins for the **[Omarchy Desktop Shell](https://github.com/basecamp/omarchy)**.

Includes automated **dependency installation** (Arch official & AUR packages), **post-install compilation/setup scripts**, and an **interactive per-plugin picker**.

---

## ⚡ Quick Install for New Users

### 1. One-Line Install & Interactive Picker
Launch the interactive installer directly in your terminal:
```bash
curl -fsSL https://raw.githubusercontent.com/bchurch95/omarchy-plugins/main/install.sh | bash
```

### 2. Or Clone and Run
```bash
git clone https://github.com/bchurch95/omarchy-plugins.git ~/omarchy-plugins
cd ~/omarchy-plugins
./install.sh
```

---

## 🛠️ CLI Usage & Features

The `sync.sh` tool handles interactive selection, dependency resolution, plugin cloning, branch checkout, post-install setup hooks, and shell restarting.

```bash
# Launch interactive plugin picker (Select plugins with Space, confirm with Enter)
./sync.sh pick

# Install all enabled plugins and their dependencies automatically
./sync.sh install

# Install all plugins (including optional / disabled ones)
./sync.sh install --all

# Install a specific plugin by ID along with its dependencies
./sync.sh install ben.media

# Check or install missing package dependencies for all plugins
./sync.sh deps

# View catalog status, installation state, and dependency health
./sync.sh status
```

---

## 📦 Curated Plugins & Required Dependencies

All dependencies are automatically detected and installed via `omarchy pkg add` (Pacman) and `omarchy pkg aur add` (AUR) during installation.

### 🚀 1. Custom & Forked First-Party Plugins

Enhanced and maintained forks of Omarchy's core shell plugins:

| Plugin | ID | Description | Dependencies | Repository |
| :--- | :--- | :--- | :--- | :--- |
| **My Bar** | `ben.bar` | Customized Omarchy status bar plugin with full screen-edge touch targets and corner clicks. | `jq` | [bchurch95/omarchy-bar](https://github.com/bchurch95/omarchy-bar) |
| **My Menu** | `ben.menu` | Quickshell-powered Omarchy command menu featuring an authentic Quake II emblem button. | *Core* | [bchurch95/omarchy-menu](https://github.com/bchurch95/omarchy-menu) |
| **My Network** | `ben.network` | Enhanced Wi-Fi bar & panel with physical Wi-Fi and local IP detection when VPN is active. | `networkmanager` | [bchurch95/omarchy-network](https://github.com/bchurch95/omarchy-network) |
| **My Media** | `ben.media` | MPRIS media widget with dedicated next track button (`󰒭`), enlarged hit targets, and hover pills. | `playerctl` | [bchurch95/omarchy-media](https://github.com/bchurch95/omarchy-media) |
| **Apple Music** | `ben.apple-music-button` | Compact top bar toggle and dropdown scratchpad controller for Apple Music. | *Core* | [bchurch95/omarchy-apple-music-button](https://github.com/bchurch95/omarchy-apple-music-button) |
| **My Agents** | `ben.agents` | Native Omarchy status bar panel tracking Claude Code, Codex, Antigravity, and Fireworks usage. | `jq`, `sqlite`, `curl` | [bchurch95/omarchy-agents-plugin](https://github.com/bchurch95/omarchy-agents-plugin) |

---

### 🌐 2. Third-Party & Community Plugins

Installed community plugins providing hardware control, network tools, and backups:

| Plugin | ID | Author / Description | Dependencies | Repository |
| :--- | :--- | :--- | :--- | :--- |
| **AirPods** | `io.github.thisisgm.omapods` | **GM**: AirPods battery levels, ANC/Transparency modes, and ear detection. | `cmake`, `ninja`, `qt6-connectivity`, `qt6-tools`, `qt6-declarative`, `pkgconf`, `libpulse`, `bluez` | [bchurch95/omarchy-pods](https://github.com/bchurch95/omarchy-pods) |
| **AirPlay & HomePods** | `io.github.etroll.omarchy-airplay` | **Erik Troll**: Apple HomePod AirPlay 2 synchronized multi-room streaming with live volume sliders & Wayland screen mirroring. | `avahi`, `jq`, `pipewire`, `pipewire-pulse`, `pulseaudio-utils`, `wireplumber`, `owntone-server` *(AUR)*, `doubletake` *(AUR)* | [bchurch95/omarchy-airplay](https://github.com/bchurch95/omarchy-airplay) |
| **Oma Cast** | `io.github.jainprashul.omacast` | **Prashul Jain**: Cast audio & screen to Chromecast, DLNA, and Miracast via FluxCast. | `wf-recorder`, `ffmpeg`, `fluxcast-git` *(AUR)* | [bchurch95/oma-cast](https://github.com/bchurch95/oma-cast) |
| **Monitor Studio** | `io.github.vuhungthang.monitor-studio` | **Thang Vu**: Visual multi-monitor layout, resolution, refresh rate, and profile manager. | `jq` | [bchurch95/omarchy-monitor-studio](https://github.com/bchurch95/omarchy-monitor-studio) |
| **Omamail** | `omamail` | **Jason Lee**: Native email client and status bar unread badge for Gmail, HEY, and IMAP. | `socat`, `libsecret`, `openssl`, `xdg-utils`, `curl` | [bchurch95/omamail](https://github.com/bchurch95/omamail) |
| **VPN Switcher** | `jkoestinger.vpn` | **Justin Koestinger**: Multi-tool VPN switcher across Proton VPN, Mullvad, Windscribe, and NM. | `wireguard-tools`, `networkmanager` | [bchurch95/omarchy-vpn-jkoestinger](https://github.com/bchurch95/omarchy-vpn-jkoestinger) |
| **Multi-Provider VPN** | `paulie420.vpn` | **paulie420**: Multi-provider VPN status and control for PIA, WireGuard, and CLI profiles. | `wireguard-tools` | [bchurch95/omarchy-vpn](https://github.com/bchurch95/omarchy-vpn) |
| **MX Control** | `io.github.zachwilke.mx` | **Zach Wilke**: Logi Options+ integration for Logitech MX Master mice and keyboards. | `solaar` | [zachwilke/mx](https://github.com/zachwilke/mx) |
| **Network Shares** | `isaact135.network-shares` | **Isaac**: Mount, browse, and manage SMB/CIFS network shares from status bar. | `gvfs-smb`, `libsecret`, `cifs-utils`, `smbclient` | [isaact135/network-shares](https://github.com/isaact135/network-shares) |
| **Omasend** | `nosignal.omasend` | **Gavin Nugent**: LocalSend-compatible LAN and tailnet file transfer and messaging. | `go`, `zenity` | [bchurch95/omasend-quattro](https://github.com/bchurch95/omasend-quattro) |
| **Time Machine** | `jankeesvw.time-machine` | **Jankees**: Scheduled restic backups with snapshot browser and destination selector. | `restic` | [jankeesvw/time-machine](https://github.com/jankeesvw/time-machine) |

---

## 📁 Repository Structure

```
omarchy-plugins/
├── plugins.json             # Machine-readable inventory with dependencies & post-install hooks
├── sync.sh                  # Core CLI: interactive picker, dependency installer & sync
├── install.sh               # Quick-start entry point for curl/bash and new users
└── README.md                # Documentation and quick installation guide
```

---

## 📄 License
MIT License

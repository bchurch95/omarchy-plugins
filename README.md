# Omarchy Plugins & Extensions Collection

A curated collection, synchronization bundle, and repository index of custom, forked, and community plugins for the **[Omarchy Desktop Shell](https://github.com/basecamp/omarchy)**.

---

## ⚡ Quick Sync & Installation

### Install all tracked plugins on a new machine
```bash
git clone https://github.com/bchurch95/omarchy-plugins.git ~/omarchy-plugins
cd ~/omarchy-plugins
./sync.sh install
```

---

## 📦 Installed & Custom Plugins

### 🚀 1. Custom & Forked First-Party Plugins

Enhanced and maintained forks of Omarchy's core shell plugins:

| Plugin | ID | Description | Repository / Install |
| :--- | :--- | :--- | :--- |
| **My Network** | `ben.network` | Enhanced Wi-Fi bar & panel with physical Wi-Fi and local IP detection when an active VPN tunnel routes default traffic. | [bchurch95/omarchy-network](https://github.com/bchurch95/omarchy-network)<br>`omarchy plugin add https://github.com/bchurch95/omarchy-network --enable` |
| **My Media** | `ben.media` | Enhanced MPRIS media widget featuring a dedicated wide Next Track button (`󰒭`), enlarged play/pause hit targets, and hover pill highlights. | [bchurch95/omarchy-media](https://github.com/bchurch95/omarchy-media)<br>`omarchy plugin add https://github.com/bchurch95/omarchy-media --enable` |
| **Apple Music Button** | `ben.apple-music-button` | Compact top bar toggle and dropdown scratchpad controller for the Apple Music web app. | [bchurch95/omarchy-apple-music-button](https://github.com/bchurch95/omarchy-apple-music-button)<br>`omarchy plugin add https://github.com/bchurch95/omarchy-apple-music-button --enable` |
| **My Agents** | `ben.agents` | Native Omarchy status bar panel tracking Claude Code, Codex, and Fireworks token limits, pacing, and costs. | [bchurch95/omarchy-agents-plugin](https://github.com/bchurch95/omarchy-agents-plugin)<br>`omarchy plugin add https://github.com/bchurch95/omarchy-agents-plugin --enable` |

---

### 🌐 2. Third-Party & Community Plugins

Installed community plugins providing hardware control, network tools, and backups:

| Plugin | ID | Author / Description | Repository / Install |
| :--- | :--- | :--- | :--- |
| **AirPods** | `io.github.thisisgm.omapods` | **GM**: AirPods battery levels (individual pods & case), listening mode controls (ANC, Adaptive, Transparency), and ear detection. | [bchurch95/omarchy-pods](https://github.com/bchurch95/omarchy-pods) *(fork)*<br>`omarchy plugin add https://github.com/bchurch95/omarchy-pods --enable` |
| **VPN Switcher** | `jkoestinger.vpn` | **Justin Koestinger**: Multi-tool VPN switcher across Proton VPN, Mullvad, Windscribe, and NetworkManager connections from one bar icon. | [bchurch95/omarchy-vpn-jkoestinger](https://github.com/bchurch95/omarchy-vpn-jkoestinger) *(fork)*<br>`omarchy plugin add https://github.com/bchurch95/omarchy-vpn-jkoestinger --enable` |
| **Multi-Provider VPN** | `paulie420.vpn` | **paulie420**: Multi-provider VPN status and control supporting PIA, WireGuard, and custom CLI profiles. | [bchurch95/omarchy-vpn](https://github.com/bchurch95/omarchy-vpn) *(fork)*<br>`omarchy plugin add https://github.com/bchurch95/omarchy-vpn --enable` |
| **MX Control** | `io.github.zachwilke.mx` | **Zach Wilke**: Logi Options+ integration for Logitech MX Master mice and keyboards directly from the bar. | [zachwilke/mx](https://github.com/zachwilke/mx)<br>`omarchy plugin add https://github.com/zachwilke/mx --enable` |
| **Network Shares** | `isaact135.network-shares` | **Isaac**: Mount, browse, and manage SMB/CIFS network shares from a status bar popup. | [isaact135/network-shares](https://github.com/isaact135/network-shares)<br>`omarchy plugin add https://github.com/isaact135/network-shares --enable` |
| **Omasend** | `nosignal.omasend` | **Gavin Nugent**: LocalSend-compatible LAN and tailnet file sharing and messaging integrated into the desktop shell. | [bchurch95/omasend-quattro](https://github.com/bchurch95/omasend-quattro)<br>`omarchy plugin add https://github.com/bchurch95/omasend-quattro --enable` |
| **Time Machine** | `jankeesvw.time-machine` | **Jankees**: Scheduled restic backups with snapshot browser and destination selector. | [jankeesvw/time-machine](https://github.com/jankeesvw/time-machine)<br>`omarchy plugin add https://github.com/jankeesvw/time-machine --enable` |

---

## 📁 Repository Structure

```
omarchy-plugins/
├── plugins.json             # Machine-readable inventory of all added Omarchy plugins
├── sync.sh                  # Automation script to install and verify plugins
└── README.md                # Documentation and quick installation guide
```

---

## 📄 License
MIT License

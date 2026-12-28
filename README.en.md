<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/logo-light.png">
    <img alt="LinoVPN" src="docs/logo-light.png" width="240">
  </picture>

  <h1>LinoVPN for Android, Android TV &amp; Windows</h1>
  <p><b>Fast, Smart &amp; Censorship-Resistant VPN Client — Powered by Xray-core v26.12.27, Aether 2.5.1 (WARP/MASQUE), Psiphon &amp; Tor</b></p>

  <p>
    <a href="README.md">🇮🇷 فارسی (Default)</a> •
    <a href="README.en.md"><b>🇬🇧 English</b></a>
  </p>

  <p>
    <a href="https://github.com/HamidOffline/linovpn/releases/latest">
      <img src="https://img.shields.io/github/v/release/HamidOffline/linovpn?label=Latest%20Release&color=D4A017&style=for-the-badge" alt="Latest Release">
    </a>
    <a href="https://t.me/LinoVPN">
      <img src="https://img.shields.io/badge/Telegram%20Channel-%40LinoVPN-00B4E6?style=for-the-badge&logo=telegram&logoColor=white" alt="Telegram Channel">
    </a>
    <a href="https://t.me/LinoVPNSup">
      <img src="https://img.shields.io/badge/Support-%40LinoVPNSup-00A878?style=for-the-badge&logo=telegram&logoColor=white" alt="Support">
    </a>
  </p>
</div>

---

## 📥 Direct Download (`v3.1.0`)

### 📱 Android &amp; Android TV

> **Seamless In-App &amp; In-Place Upgrades:** All official **LinoVPN** Android builds are signed with our permanent release keystore. Existing users on `v3.0.4`, `v3.0.5`, or `v3.0.6` can download and install `v3.1.0` directly in-app **without uninstalling or losing subscriptions**.

| Architecture / Variant | Recommended For | Direct Download |
| :--- | :--- | :---: |
| **ARM64 (`arm64-v8a` — v8)** | ✅ **Recommended** for modern 64-bit Android phones &amp; Android TVs (~81 MB) | [⬇️ Download (arm64-v8a)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_arm64-v8a.apk) |
| **ARMv7 (`armeabi-v7a` — v7)** | Older 32-bit Android phones, tablets &amp; TV boxes | [⬇️ Download (armeabi-v7a)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_armeabi-v7a.apk) |
| **Universal** | Works across all 32-bit &amp; 64-bit Android architectures | [⬇️ Download (Universal)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_universal.apk) |

### 💻 Windows (Windows 10 / 11 — 64-bit)

| Windows Package | Description | Direct Download |
| :--- | :--- | :---: |
| **Installer (`Setup.exe`)** | ✅ **Recommended** — Full installer with desktop shortcut, custom System Tray &amp; in-app updates | [⬇️ Download Windows Installer](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_Windows_x64_Setup.exe) |
| **Portable (`Portable.zip`)** | No installation required — extract anywhere and launch `LinoVPN.exe` | [⬇️ Download Windows Portable](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_Windows_x64_Portable.zip) |

> 📦 Browse all releases and changelogs on the [GitHub Releases](https://github.com/HamidOffline/linovpn/releases) page.

---

## ✨ What's New in LinoVPN `v3.1.0`

### 🎨 Luxury Royal Gold Theme, Vazirmatn Typography &amp; Compact Config Cards
- **New Royal Gold Theme + Classic Lino Blue:** Full Light &amp; Dark mode support across Android, Android TV, and Windows.
- **Embedded Vazirmatn Font &amp; Persian-First Menus:** Crisp typography across every menu, dialog, and setting out of the box.
- **Compact Framed Server Cards:** Custom space-saving card borders compatible with both Gold and Blue palettes so nearly twice as many configs fit on screen.
- **Custom Windows System Tray &amp; Android Quick Settings Tile Icons:** Dedicated LinoVPN ribbon `L` + leaf status icons beside the Windows clock and in the Android notification shade.
- **Proxy-First In-App Updater:** Download and install updates directly inside the app on Phone, Android TV, and Windows.

### ⚡ Smart Connection &amp; Unified Experience (Phone, Android TV &amp; Windows)
- **Zero-Friction Onboarding &amp; Smart Auto-Connect:** Import your subscription URL or config on first launch to automatically ping and connect to the lowest-latency server.
- **Floating Capsule Status Bar &amp; Main-Screen Subscription Card:** Live ping, exit country &amp; IP, real-time Download/Upload speeds, session volume, quota progress bar, expiry date, one-tap refresh, and batch ping.
- **Complete 8-Stage Android TV Overhaul (2.4.9 Base):** Full D-pad remote support across profile editors, subscriptions, routing rules, per-app proxy, QR import, backup, and in-app updates.
- **Modern Windows Desktop (8.0.6 Base):** Avalonia UI with Drag &amp; Drop sorting, Automated Subscription Workflows, Domain Pre-Resolve, Insecure Node Cleanup, WebUI/WebAPI, System Proxy, and **TUN Mode (`wintun` with independent `Xray routeOnly`)**.

### 🚀 Latest Anti-Censorship Cores (`Xray v26.12.27` + `Aether 2.5.1`)
- `VLESS` (`Reality`, `XHTTP`, **`xDrive`**, `ML-KEM 768`, `Vision`, `HTTPUpgrade`, `WebSocket`, `gRPC`, `TCP`), `MASQUE (+WARP)`, `VMess`, `Trojan`, `Shadowsocks`, `Hysteria2`, `WireGuard`, `SOCKS5`, `HTTP`.
- **Per-Profile Mux Settings**, **SNI-Spoofing (zero copy)**, `dialMode` presets (`oob.0,0`, `ttl.10`, `Decoy222.auto.chatgpt.com`), **FinalMask**, **TLS Fragment**, **UDP Noise**, **ECH**, **CurvePreferences**, **Proxy Chains**, and **Policy Groups**.
- Built-in **Aether `v2.5.1`** with optimized MASQUE SNI defaults, **Psiphon** handshake chaining (IPv4/IPv6), **Tor / Lyrebird** pluggable transports, endpoint scanner, and one-click WARP key enrollment.

---

## 📞 Community &amp; Support
- **Official Telegram Channel:** [@LinoVPN](https://t.me/LinoVPN)
- **Customer Support:** [@LinoVPNSup](https://t.me/LinoVPNSup)
- **Bug Reports &amp; Feature Requests:** [GitHub Issues](https://github.com/HamidOffline/linovpn/issues)

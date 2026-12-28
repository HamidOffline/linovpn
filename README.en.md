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

## 📥 Direct Download — LinoVPN `v3.1.0`

### 📱 Android & Android TV

> **Seamless In-App & In-Place Upgrades:** All official LinoVPN Android builds are signed with the permanent release keystore. Existing users on `v3.0.4`, `v3.0.5`, or `v3.0.6` can install `v3.1.0` directly over their existing installation without uninstalling the app. Subscription preservation depends on app compatibility and the signing key remaining unchanged.

| Architecture / Variant | Recommended For |
| :--- | :--- |
| **ARM64 (`arm64-v8a`)** | ✅ **Recommended** — Modern 64-bit Android phones and Android TVs (~81 MB) |
| **ARMv7 (`armeabi-v7a`)** | Older 32-bit Android phones, tablets, and TV boxes |
| **Universal** | Compatible with supported 32-bit and 64-bit Android architectures |

<div align="center">

[![Download ARM64](https://img.shields.io/badge/DOWNLOAD-ARM64-D4A017?style=for-the-badge&logo=android&logoColor=white)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_arm64-v8a.apk)

[![Download ARMv7](https://img.shields.io/badge/DOWNLOAD-ARMV7-B8860B?style=for-the-badge&logo=android&logoColor=white)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_armeabi-v7a.apk)

[![Download Universal](https://img.shields.io/badge/DOWNLOAD-UNIVERSAL-8B6914?style=for-the-badge&logo=android&logoColor=white)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_universal.apk)

</div>

---

### 💻 Windows — Windows 10 / 11 (64-bit)

| Windows Package | Description |
| :--- | :--- |
| **Installer (`Setup.exe`)** | ✅ **Recommended** — Full installation with desktop shortcut, custom System Tray, and in-app updates |
| **Portable (`Portable.zip`)** | No installation required — Extract and launch `LinoVPN.exe` |

<div align="center">

[![Windows Installer](https://img.shields.io/badge/DOWNLOAD-WINDOWS%20INSTALLER-D4A017?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_Windows_x64_Setup.exe)

[![Windows Portable](https://img.shields.io/badge/DOWNLOAD-WINDOWS%20PORTABLE-243447?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_Windows_x64_Portable.zip)

<br>

[![All Releases](https://img.shields.io/badge/VIEW-ALL%20RELEASES-D4A017?style=for-the-badge&logo=github&logoColor=white)](https://github.com/HamidOffline/linovpn/releases)

</div>

---

## ✨ What's New in LinoVPN `v3.1.0`

### 🎨 Luxury Royal Gold Theme, Vazirmatn Typography & Compact Config Cards

- **New Royal Gold Theme + Classic Lino Blue:** Full Light and Dark mode support across Android, Android TV, and Windows.
- **Embedded Vazirmatn Font & Persian-First Menus:** Crisp typography across every menu, dialog, and setting out of the box.
- **Compact Framed Server Cards:** Custom space-saving card borders compatible with both Gold and Blue palettes, allowing nearly twice as many configurations to fit on screen.
- **Custom Windows System Tray & Android Quick Settings Tile Icons:** Dedicated LinoVPN ribbon `L` and leaf status icons beside the Windows clock and in the Android notification shade.
- **Proxy-First In-App Updater:** Download and install updates directly inside the app on Android phones, Android TV, and Windows.

### ⚡ Smart Connection & Unified Experience

- **Zero-Friction Onboarding & Smart Auto-Connect:** Import a subscription URL or configuration on first launch, automatically ping available servers, and connect to the lowest-latency server.
- **Floating Capsule Status Bar & Main-Screen Subscription Card:** Live ping, exit country and IP, real-time download/upload speeds, session traffic, quota progress, expiry date, one-tap refresh, and batch ping.
- **Complete 8-Stage Android TV Overhaul (2.4.9 Base):** Full D-pad remote support across profile editors, subscriptions, routing rules, per-app proxy, QR import, backup, and in-app updates.
- **Modern Windows Desktop (8.0.6 Base):** Avalonia UI with drag-and-drop sorting, automated subscription workflows, domain pre-resolve, insecure node cleanup, WebUI/WebAPI, System Proxy, and **TUN Mode (`wintun` with independent `Xray routeOnly`)**.

### 🚀 Latest Anti-Censorship Cores — `Xray v26.12.27` + `Aether 2.5.1`

- **Supported Protocols:** `VLESS` (`Reality`, `XHTTP`, `xDrive`, `ML-KEM 768`, `Vision`, `HTTPUpgrade`, `WebSocket`, `gRPC`, `TCP`), `MASQUE (+WARP)`, `VMess`, `Trojan`, `Shadowsocks`, `Hysteria2`, `WireGuard`, `SOCKS5`, and `HTTP`.
- **Advanced Connection Controls:** Per-profile Mux settings, SNI spoofing (zero copy), `dialMode` presets (`oob.0,0`, `ttl.10`, `Decoy222.auto.chatgpt.com`), FinalMask, TLS Fragment, UDP Noise, ECH, CurvePreferences, Proxy Chains, and Policy Groups.
- **Built-in Aether `v2.5.1`:** Optimized MASQUE SNI defaults, Psiphon handshake chaining (IPv4/IPv6), Tor/Lyrebird pluggable transports, endpoint scanner, and one-click WARP key enrollment.

---

## 📞 Community & Support

- **Official Telegram Channel:** [@LinoVPN](VPN)
- **Customer Support:** [@LinoVPNSup](https://t.me/LinoVPNSup)
- **Bug Reports &amp; Feature Requests:** [GitHub Issues](https://github.com/HamidOffline/linovpn/issues)

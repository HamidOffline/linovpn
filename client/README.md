# LinoVPN Flutter client

This directory contains the shared Persian-first Flutter UI preview for the Android and Windows clients. The CI pipeline treats SDK deprecation notices as informational while failing on analyzer warnings and errors.

## Build locally

Install the Flutter stable SDK and platform toolchains, then:

```powershell
cd client
flutter create --platforms=android,windows --org com.linovpn --project-name linovpn_client --no-pub .
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build windows --release
```

The CI workflow creates missing platform runner scaffolding, runs analysis/tests, and publishes preview artifacts.

## Current scope

- Responsive dashboard, server list, subscription entry, and settings screens.
- Persian RTL layout.
- Light/dark modes and seven semantic accent palettes.
- Versioned platform-channel API boundary.
- Explicit disconnected/unsupported states; no fake servers, latency, or connection success.

## Not yet integrated

The native Android VPN service and Windows ServiceLib are pinned in `../vendor` as official upstream submodules, but the Flutter platform handlers and production migration have not yet been connected. The preview app is therefore a UI/build artifact, not a working VPN client. Use the existing native app builds for engine functionality until the bridge integration and acceptance gates are complete.

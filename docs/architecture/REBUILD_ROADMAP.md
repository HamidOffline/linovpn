# LinoVPN Next-Generation Rebuild Roadmap

Status: implementation baseline / not yet release-ready

## Product objective

Deliver one LinoVPN product for Android and Windows with a shared Flutter presentation layer, while retaining the platform-native VPN lifecycle and the complete feature set of the official upstream clients.

## Authoritative upstreams

- Android engine and platform integration: https://github.com/2dust/v2rayNG
- Windows engine and platform integration: https://github.com/2dust/v2rayN

Before importing either upstream, record the exact upstream commit SHA, release/tag, license files, submodule state, bundled core versions, and all local patches in `docs/architecture/UPSTREAM_BASELINES.md`. Do not track a moving default branch as a production dependency.

## Architecture decisions

### Shared presentation

- Flutter/Dart owns the primary user experience on both platforms.
- A shared design system provides typography, spacing, motion, icons, components, accessibility, localization, and theme tokens.
- Persian is the default locale with genuine RTL layout; English is supported.
- Bundle Vazirmatn locally. Do not require Google Fonts or other runtime font downloads.
- Support light/dark appearance and named palettes through semantic tokens. Do not hard-code palette colors inside feature screens.
- Provide Simple, Professional, and Advanced presentation levels. These levels may organize access but must never remove engine capabilities.

### Android

- Retain the official v2rayNG Kotlin Android VPN service, foreground-service lifecycle, permission flow, notification handling, core process management, configuration conversion, and platform-specific integrations.
- Flutter communicates through a versioned, typed platform bridge (Pigeon or an equivalent generated contract).
- Keep VPN establishment, consent, service ownership, and process lifecycle in native Android code.
- Preserve Android TV support and D-pad navigation.
- Do not change `applicationId`, signing identity, data locations, or downgrade behavior until the installed production APK certificate and migration path have been verified.

### Windows

- Retain the official v2rayN ServiceLib/core orchestration and Windows-specific system integration.
- Flutter owns the primary UI; a Windows host implemented in .NET owns native lifecycle and privileged operations.
- Flutter-to-host communication uses an authenticated local IPC contract (for example, named pipes), with explicit schemas, request IDs, timeouts, cancellation, and version negotiation.
- Preserve system proxy, TUN/Wintun, tray, autorun, elevation boundaries, local listeners, core lifecycle, and existing user-data paths.
- Do not replace native system integration with a web-only approximation.

### Subscription and automatic connection workflow

1. Accept a subscription URL through paste, clipboard, or explicit entry.
2. Fetch using the supported headers, User-Agent, proxy, timeout, cancellation, and fallback behavior.
3. Parse and validate every supported profile without silently discarding unknown or unsupported data.
4. Run real connection probes through the selected core; ICMP-only ping is not a successful connectivity test.
5. Measure handshake/connectivity, latency, and stability separately.
6. Select a healthy candidate using configurable policy and hysteresis.
7. Reconnect/fail over with cooldown and anti-flapping safeguards.
8. Refresh subscriptions on a configurable schedule and preserve the last known-good configuration on update failure.

### Feature parity rule

The official upstream implementation is the compatibility contract. Before replacing any UI, produce a machine-readable inventory of protocols, configuration fields, core versions, routing, DNS, TUN/VPN, proxy modes, subscriptions, import/export, groups/balancing, statistics, logs, backup/restore, tray/TV features, and platform permissions.

Every inventory item must be classified as:
- preserved unchanged,
- adapted behind a native bridge,
- intentionally unsupported with a documented reason (requires product-owner approval).

No feature is considered complete based only on a visible UI control. It requires an integration test against the actual platform service/core.

## Compatibility and migration gates

### Android direct update

- Keep `com.linovpn.pro` only if the installed production app's signing certificate is proven identical.
- The release APK must be signed with the original production key; never fall back to debug signing for a distributable release.
- Verify strictly increasing versionCode, package ID, certificate SHA-256, database/preferences migration, subscription retention, and rollback behavior.
- Never commit keystores, signing properties, passwords, tokens, or production secrets. Use protected CI secrets only after the owner has configured them.

### Windows in-place update

- Inventory installer identity, executable identity, AppData paths, service names, registry keys, scheduled tasks, firewall rules, and updater behavior before changing them.
- Back up user data before migration and test both upgrade and rollback from the currently installed release.

## Quality gates

A platform is not ready for handoff until all applicable gates pass:

- upstream baseline and license audit recorded;
- feature inventory has no unexplained omissions;
- clean reproducible build from a fresh checkout;
- unit tests and static analysis pass;
- Android install/upgrade tests pass on supported API levels and Android TV;
- Windows install/upgrade/uninstall tests pass on supported Windows versions;
- real core connection tests pass for each supported protocol family;
- subscription parsing, refresh, malformed input, offline, timeout, and cancellation tests pass;
- RTL/LTR, accessibility, scaling, keyboard/controller navigation, light/dark, and all palettes are reviewed;
- release artifacts are signed correctly and accompanied by checksums and a software bill of materials.

## Security and repository hygiene

- Never commit user subscriptions, private server endpoints, API keys, signing material, local databases, logs, or personal data.
- Keep secrets out of build logs and crash reports.
- Treat subscription content and imported JSON as untrusted input.
- Pin dependencies and upstream revisions; review licenses before redistribution.
- Keep development work on `nextgen/official-upstream-rebuild`; do not commit to `main` directly.

## Current implementation state

This document records the approved architecture and acceptance gates. It does not claim that the upstream code has already been imported, that Flutter UI has been implemented, or that Android/Windows installers have been built. Those claims require corresponding source changes and successful build/test evidence.

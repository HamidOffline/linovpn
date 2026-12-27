# Native bridge contract v1

Status: contract defined; native handlers are not yet integrated.

The Flutter client uses one versioned logical API on both platforms. No UI action may report success until the native host confirms it.

## Transport

- Android: Flutter platform channel `com.linovpn/platform/v1`, implemented in the Android host process. VPN permission prompts and foreground service lifecycle remain native.
- Windows: authenticated named pipe `\\.\pipe\LinoVPN.Platform.v1`, owned by the signed desktop host. The pipe must use a per-user ACL, reject remote clients, validate message sizes, and bind each request to a request ID.
- Payload encoding: UTF-8 JSON, one request/response per message.
- Every response includes `requestId`, `ok`, `apiVersion`, and either `data` or a stable `error` object.
- Reject unknown methods, oversized payloads, malformed JSON, and incompatible major versions.

## Required methods

| Method | Input | Result |
|---|---|---|
| `getCapabilities` | none | platform, engine version, supported features, permission state |
| `getConnectionState` | none | stopped / starting / connected / stopping / error |
| `listProfiles` | optional group ID | profile IDs, display names, protocol family, health |
| `importSubscription` | URL + optional headers and user-agent | subscription ID, parsed/imported profile count |
| `refreshSubscription` | subscription ID | update result, retained last-known-good state |
| `testProfiles` | profile IDs + timeout policy | real core probe results; ICMP-only results are not success |
| `connect` | profile ID or auto-select policy | accepted request and operation ID |
| `disconnect` | none | accepted request and operation ID |
| `getTrafficStats` | none | bytes up/down, current rates, uptime |
| `getLogs` | cursor + limit | sanitized log records |

## Events

- `connectionStateChanged`
- `profileHealthChanged`
- `trafficStatsChanged`
- `subscriptionRefreshCompleted`
- `engineLog`

## Safety and compatibility

1. Native code owns all OS VPN/TUN permission and service lifecycle.
2. Do not send subscription URLs, credentials, imported configs, or server addresses to telemetry.
3. Do not silently drop fields when converting profiles between Flutter and native DTOs.
4. Unknown profile fields must be retained in the native source of truth or explicitly reported as unsupported.
5. Cancellation must propagate to HTTP downloads, profile tests, and connect operations.
6. All mutating methods must be idempotent where possible and return an operation ID.
7. The UI must keep a disconnected/unsupported state if the bridge is missing. It must never simulate a successful connection.

## Integration gates

- Android handler must call the existing native VPN service and profile/subscription managers, with VPN consent and foreground service managed by Android.
- Windows handler must call the pinned v2rayN ServiceLib and preserve system proxy, TUN, tray, core lifecycle, and existing data directories.
- Both handlers must pass contract tests, real Xray/sing-box connectivity tests, subscription tests, and upgrade/migration tests before the Flutter client is promoted to the default launcher.

This contract is not evidence that the handlers already exist. The current Flutter preview deliberately returns an explicit unsupported result when no host implementation is registered.

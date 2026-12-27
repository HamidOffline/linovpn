# Official upstream baseline pins

Audit date: 2026-12-27

These are immutable source references observed from the official repositories. Integration must use these exact SHAs as the starting point for the audit, rather than silently following a moving branch.

| Platform | Official repository | Default branch | Baseline commit | Upstream release evidence | License |
|---|---|---|---|---|---|
| Android | https://github.com/2dust/v2rayNG | `master` | `49a17b3da81381fd7e22a23617f71a6bb4988831` | Commit message: `up 2.4.9` (2026-12-25) | GPL-3.0 |
| Windows | https://github.com/2dust/v2rayN | `master` | `78a52fa24dd3baab1af822a341eb3047ee13d792` | Commit dated 2026-12-26; signed commit | GPL-3.0 |

## Identity and migration warnings

- The official Android upstream currently declares package ID `com.v2ray.ang`; the existing LinoVPN Android app declares `com.linovpn.pro`. The Lino package ID must remain the production application ID for direct upgrades unless a separately approved migration strategy is implemented.
- The existing LinoVPN Android Gradle configuration contains a release-signing fallback to the debug signing config when no release keystore is configured. This must be removed for release distribution. Debug-signed CI artifacts are not production update packages.
- The production signing certificate has not been verified by this repository audit. Do not claim in-place Android update compatibility until the installed production certificate SHA-256 is compared with the release signer.
- Preserve the existing Android data and preference locations through a tested migration. Do not overwrite the old application with an APK signed by a different key.
- The Windows upstream is a C# client with reusable service/core layers. Its Windows-specific service integration and system proxy/TUN behavior must remain native even when Flutter becomes the presentation layer.

## Required import procedure

1. Import the Android and Windows upstreams from the pinned SHAs above into isolated integration directories/branches.
2. Preserve their license texts, copyright notices, attribution, and corresponding-source obligations. Audit bundled cores and every third-party dependency independently.
3. Produce complete protocol/configuration/feature inventories from both pinned trees before adapting or replacing UI.
4. Keep platform-specific code native; define versioned bridge contracts and integration tests before connecting Flutter.
5. Record every Lino patch as a small, reviewable commit on the next-generation branch.
6. Re-run the upstream diff audit whenever either pin changes.

## Provenance

The pins were read from the GitHub commit endpoints for the two official repositories on the audit date above. The Android commit response reported an unsigned commit; the Windows commit response reported a valid signature. This provenance note is not a substitute for independent signature verification in the release pipeline.

# Android production signing

The production Android workflow intentionally does not store a signing key in the repository. It reads an owner-managed keystore from GitHub Actions secrets.

Create these repository secrets under **Settings → Secrets and variables → Actions**:

- `LINO_KEYSTORE_BASE64`: Base64 encoding of the release `.jks` or `.keystore` file.
- `LINO_KEYSTORE_PASSWORD`: keystore password.
- `LINO_KEY_ALIAS`: signing key alias.
- `LINO_KEY_PASSWORD`: signing key password.

If this is the first LinoVPN production release, generate a new keystore locally (do not commit it):

```powershell
keytool -genkeypair -v -keystore "$HOME\linovpn-release.jks" -alias "linovpn-release" -keyalg RSA -keysize 4096 -validity 10000
```

Set the repository secret LINO_KEY_ALIAS to linovpn-release. Keep both passwords in a password manager.

On Windows PowerShell, copy the Base64 value without exposing the keystore itself:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\to\linovpn-release.jks")) | Set-Clipboard
```

Then run **Actions → LinoVPN Android production release → Run workflow** on `nextgen/official-upstream-rebuild`.

The workflow signs the Play Store APK and AAB, verifies both signatures, and uploads SHA-256 checksums. The keystore is not included in build artifacts.

**Important:** If a production LinoVPN package has already been distributed, keep using its original keystore. Replacing the signing key prevents Android from installing future builds as updates over that package. Store a secure offline backup of the keystore and passwords. Never paste the keystore or passwords into a chat, issue, or commit.

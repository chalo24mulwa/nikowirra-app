# Windows packaging (MSIX)

This app is packaged as an MSIX installer for sideloading — this is **not** a
Microsoft Store submission, so it's signed with a self-signed test
certificate rather than a CA-issued or Store code-signing certificate.

## Building the package

```
dart run msix:create
```

Output: `build/windows/x64/runner/Release/nikowirra.msix`

Config lives in `pubspec.yaml` under `msix_config:`. No `certificate_path` is
set, so the `msix` tool signs with its own bundled, publicly-known test
certificate (`test_certificate.pfx`, password `1234` — this ships inside the
`msix` package itself and is the same certificate every Flutter developer's
sideload builds use; it is not a secret and not unique to this app).

## Installing on a machine for the first time

Because the certificate isn't from a trusted CA, Windows won't install the
MSIX until that machine trusts it. On each new machine, run once (as the
signed-in user, no admin needed — `CurrentUser\Root` doesn't require
elevation):

```powershell
$certPath = "<path to msix pub cache>\msix-3.18.0\lib\assets\test_certificate.pfx"
Import-PfxCertificate -FilePath $certPath -Password (ConvertTo-SecureString -String "1234" -AsPlainText -Force) -CertStoreLocation Cert:\CurrentUser\Root
```

(Find the exact pub cache path with `dart pub cache list | findstr msix`, or
just reuse the one printed by `dart run msix:create` the first time it runs.)

Then install the package itself:

```powershell
Add-AppxPackage -Path "build\windows\x64\runner\Release\nikowirra.msix"
```

## Why this step can't be automated by Claude

Trusting a certificate into the Windows certificate store is treated as a
security-sensitive action regardless of how well-known the certificate is,
so it's intentionally left as a manual step for whoever owns the machine.

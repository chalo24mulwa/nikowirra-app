# Android release signing

NikoWirra is signed for release with its own keystore (`android/app/nikowirra-release.jks`),
not the Flutter debug key. Neither the keystore nor `android/key.properties`
is committed — both are gitignored, as `key.properties` holds the keystore
password in plain text.

## Where the keystore lives

- Keystore file: `android/app/nikowirra-release.jks`
- Credentials: `android/key.properties` (storePassword, keyPassword, keyAlias, storeFile)

**Back these up somewhere safe outside this repo (e.g. a password manager)
now.** If this keystore is lost after the app's first Play Store release,
Google will not let future updates be signed with a different key — the
app would need to ship as a brand-new listing, losing all reviews/installs.

## Building a signed release

```
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab` — this is what
gets uploaded to Play Console when the user is ready to submit (a separate,
explicit decision — this project never submits to a store on its own).

If `android/key.properties` is missing (e.g. a fresh checkout without the
keystore), the release build falls back to the Flutter debug signing key
automatically, so `flutter build apk/appbundle --release` still works for
local testing — it just won't be acceptable for a real Play Store upload.

## Verifying a signed build installs

```
flutter build apk --release
```

Then install the APK on a test device/emulator the same way as any APK
(`adb install build/app/outputs/flutter-apk/app-release.apk`) to confirm it
launches correctly before trusting the `.aab` for submission.

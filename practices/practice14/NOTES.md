# Practice 14 notes

## Version and identity

`1.0.1` is the version users read. `2` is the build number Android uses to
order updates. Increase it for each store upload. Gradle reads both numbers
from Flutter. The class APKs use the same build number as the AAB. The AAB
is the artifact for store distribution.

## Signing

If someone gets the signing key and its password, they can sign a malicious
APK that Android may accept as an update for the same application ID. With
Play App Signing, Google holds the app-signing key. The developer uses a
separate upload key, which can be reset if it is lost or compromised.

If a signing file was committed, rotate the compromised key. An example of
removing a file from history and publishing the rewrite, after coordinating
with collaborators:

```sh
git filter-repo --sensitive-data-removal --invert-paths --path android/key.properties
git push --force --all origin
```

The local upload key uses alias `upload`. The off-device backup has been confirmed.
The release APK and AAB were signed locally with the same certificate.

`keytool -printcert -jarfile app-arm64-v8a-release.apk` reported:

```text
Owner: CN=Bassarbek Shynggyskhan, O=Practice 14, C=KZ
SHA256: A2:3F:D4:89:2E:A7:BF:40:61:23:B3:A5:70:0F:C4:A3:47:11:78:00:67:84:C1:CA:5D:0A:FE:34:62:53:6A:CC
```

`apksigner verify` verified the APK. `jarsigner -verify` verified the AAB.

## Environments

`String.fromEnvironment` reads a compile-time declaration. Debug testers
can change the host at runtime because the override comes from shared
preferences. The release build neither reads the preference nor shows the
developer control. The users cache is separated by API host.

## Symbols

An obfuscated stack trace uses shortened Dart symbol names. Use the file
from the same build and ABI as the crash:

```sh
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/apk/app.android-arm64.symbols
```

The Android Studio debug APK is 75,774,227 bytes (72.26 MiB). The signed
ARM64 release APK is 17,908,696 bytes (17.08 MiB). The signed AAB is
49,166,324 bytes (46.89 MiB). The APK and AAB have separate symbol folders.

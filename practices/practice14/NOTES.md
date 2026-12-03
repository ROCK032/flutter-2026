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

Keystore backup location and certificate output are recorded after the
owner's signing key has been created and used.

## Environments

`String.fromEnvironment` reads a compile-time declaration. Debug testers
can change the host at runtime because the override comes from shared
preferences. The release build neither reads the preference nor shows the
developer control. The users cache is separated by API host.

## Symbols

An obfuscated stack trace uses shortened Dart symbol names. Use the file
from the same build and ABI as the crash:

```sh
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

Record the debug APK and arm64 release APK sizes after building.

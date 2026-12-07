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

# Practice 15: Interview Day

## Prepared on 2026-12-07

- The author clarified that this is individual work. Partner exercises and external-review activities are adapted to solo rehearsal and self-review; this is an adaptation of the brief, not a claim that other people supplied feedback.
- Project: Users from Practice 14.
- CV facts supplied by the author: Bassarbek Shynggyskhan, Almaty, `s_bassarbek@kbtu.kz`, KBTU, expected graduation 2027; no LinkedIn supplied.
- Existing public [Release v1.0.1](https://github.com/ROCK032/flutter-2026/releases/tag/v1.0.1): `Users 1.0.1 (2)`, ARM64 APK and AAB confirmed through GitHub.
- Local all-refs added-file audit returned no `.jks`, `.keystore` or `key.properties` paths; `git ls-files build` returned no tracked build files.
- That audit covers refs present in this clone; it does not prove anything about deleted remote refs.
- The original lecture question bank is unavailable; INTERVIEW is provisional, with numbers 10 and 14 confirmed by the brief.
- Warm-ups are Codex-assisted reference implementations, not independent timed attempts.

## Level 1: ninety-second reviews

### My public profile

Assisted review of [the profile](https://github.com/ROCK032) on 2026-12-07; no student stopwatch measurement or private-window session is claimed.

- Visible: real account name; bio `Flutter developer · KBTU · Class of 2027`; Almaty; a direct Users project link; two pinned repositories.
- Pinned repositories: `flutter-2026` first and `SmartCampus-Practice14` second; the saved UI confirmed both.
- Repository presentation: description, direct Practice 15 website link and the three topics `flutter`, `dart`, `provider` are saved.
- Missing: a personal photo; the current avatar is a default identicon. No LinkedIn was supplied.
- A useful first interview question: “How does your offline cache differ from fake mode, and what happens if the cached file is malformed?”
- The initial contribution view showed 114 contributions in the year, including 31 on December 1 and 21 on December 3, plus activity on several November dates. The visible work is clustered, rather than one final green square; the graph alone does not prove steady implementation work, and its counts cover the account rather than only Flutter.

Preparation finding: Users was hard to discover from the coursework landing page. This was corrected by featuring [Practice 15](https://github.com/ROCK032/flutter-2026/tree/main/practices/practice15), its CV, screenshots and APK link in the default README.

The saved presentation is listed in [PRACTICE15](PRACTICE15.md#github-presentation-completed). Publication, bio, location, direct project link, two pins, repository description and topics are complete.

### Individual review conclusion

The profile now identifies the author and leads directly to the Users project instead of leaving a reviewer to search course branches. The README exposes the app, screenshots, offline run command, architecture, test count and signed APK link. The next improvement is a personal profile photo and confident explanations of the cache and simulated sign-in.

## Level 2: individual CV review

Reviewed artifact: `docs/cv.pdf`. The supplied name, city, university email and expected graduation match the author's answers; the PDF is one page with working project and release links.

| Self-review perspective | Finding | First question to rehearse |
| --- | --- | --- |
| Technical | Skills map to source files; 13 tests pass; simulated sign-in is disclosed; the existing release predates the new lifetime fix | How did you reproduce and prevent notifications after model disposal? |
| General reader | Name, city, graduation year, the app's purpose and a clickable Android release are easy to find | What can a person do in the app when the Internet is unavailable? |

These are documented self-review perspectives prepared with assistance, not quotations from two outside reviewers. Before presenting the CV, explain each retained skill with its corresponding file open.

## Level 3: answers and recording

- Original lecture cross-check: pending.
- Ten timed solo answers with randomly selected question numbers: pending.
- Starred question numbers and actual durations: none recorded.
- Five question numbers recorded on a phone: pending.
- First change noticed after listening: pending.
- Second change noticed after listening: pending.

## Level 4: genuine warm-up attempts

| Attempt | Date | Actual minutes | Working behavior at the timer stop | Blocking point | Commit |
| --- | --- | --- | --- | --- | --- |
| Counter | Not attempted | Not measured | Pending | Pending | Pending |
| Repository, first | Not attempted | Not measured | Pending | Pending | Pending |
| Form | Not attempted | Not measured | Pending | Pending | Pending |
| Repository, repeat after at least two days | Not attempted | Not measured | Pending | Pending | Pending |

Exercise 2 time difference: **not measured**; after both attempts calculate `first minutes - repeat minutes`.

Minute-18 speaking prompts, to adapt to the real state:

- Counter: “The shared count works; next I would test navigating back.”
- Repository: “Loading and retry work; next I would test empty data and disposal during a delayed request.”
- Form: “Both validators run; next I would add boundary cases to the plain-function test.”

These are prompts, not a report of a timed attempt.

## Level 5: story delivery

- Recalled semester bug: none; the author could not recall one during preparation.
- Real bug investigation completed with Codex on 2026-12-07: late load/create results notified a disposed UsersModel.
- The error-path hypothesis was ruled out by the successful-load case; all three new regression cases failed before the guard and passed after it.
- Evidence and a speaking version: [bug investigation](docs/bug-investigation.md). This is a current collaborative debugging exercise, not a remembered unaided discovery.
- Review and personalize the two other speaking drafts: pending.
- Story recorded individually, date and actual duration: pending.
- On listening back, can the author identify the habit clearly without adding an explanation: pending.

## Final submission checklist

Local preparation verification:

- Users: all 13 tests passed after reproducing and fixing the lifetime bug; analyzer clean.
- Reference warm-ups: 8 tests passed in total; analyzer clean in each package.
- CV: one page, contact and graduation data checked, clickable project and release links verified, rendered page visually inspected.
- README images: actual UsersScreen widgets rendered in the Flutter test engine, with fake data and a controlled connection failure; both screenshots visually inspected.
- Interview structure: 20 numbered answers, three sentence lines per answer, referenced Dart files and local document links checked.
- Published through the GitHub API in [commit 91384ba](https://github.com/ROCK032/flutter-2026/commit/91384ba02c036e8524bba6279b689e959f8c57b1), branch `codex/practice15`, folder `practices/practice15`.
- Featured the project on the default landing page in [commit f6ac98d](https://github.com/ROCK032/flutter-2026/commit/f6ac98dfaecd4d0efee6f49e73ceb7fdbc89119a).
- No messages to reviewers or classmates were sent. Local files remain in `practice14`; publication did not require changing the local Git branch.

- [x] Review CV facts, links, layout and source evidence.
- [x] Complete technical and general-reader self-review of the CV.
- [ ] Explain retained skills aloud with the files open.
- [ ] Cross-check the original lecture bank.
- [x] Save and check bio, location, project link and two pinned repositories.
- [x] Save repository description and three topics.
- [ ] Supply a personal profile photo if required.
- [x] Publish README, images and practice materials.
- [x] Link Users from the default GitHub landing page.
- [x] Record an assisted review of the author's own profile.
- [ ] Complete solo timed answers and five phone recordings.
- [ ] Save three independent attempts at the 20-minute stop.
- [ ] Repeat exercise 2 after two days and record the time difference.
- [x] Prepare a real bug investigation with reproduction and a verified fix.
- [ ] Understand the collaborative bug investigation and record one story in under 90 seconds.


## Submission location

The current submission is [practices/practice15 on main](https://github.com/ROCK032/flutter-2026/tree/main/practices/practice15). The earlier codex/practice15 branch preserves the initial preparation history.

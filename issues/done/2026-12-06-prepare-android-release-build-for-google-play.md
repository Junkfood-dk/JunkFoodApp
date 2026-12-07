---
id: 2026-12-06-prepare-android-release-build-for-google-play
title: "Prepare Android release build for Google Play"
kind: chore
status: done
assignee: skovsen
created: 2026-12-06
updated: 2026-12-07
branch: issue/2026-12-06-prepare-android-release-build-for-google-play
host: "Jakobs-MacBook-Pro"
agent:
  sessions:
    - id: "4e634a02-5555-4c05-b8fa-722b4bb37b41"
      started: "2026-12-07T17:05:03Z"
      turns: 1
      tool_calls: 103
      minutes: 65.1
      output_tokens: 43141
      model: "claude-opus-5-5"
      remote: "session_01XvQyV6VCisXDAaAqd3rR7H"
  turns: 1
  tool_calls: 103
  minutes: 65.1
  output_tokens: 43141
  lines_added: 90
  lines_removed: 26
  models: ["claude-opus-5-5"]
---

## Summary

The Android build cannot be uploaded to Google Play as it stands: the application ID is still `com.example.userapp` (Play refuses `com.example`), release builds are signed with the debug key, and the main manifest has no `INTERNET` permission, so a release build cannot reach Supabase. Make the Android project produce an uploadable, signed app bundle.

## User value

As the person publishing JunkFood, I want `flutter build appbundle --release` to give a bundle Play Console accepts, so that the app can be put in the Play Store.

## Acceptance criteria

- [ ] Given the Android project, when its `applicationId` and `namespace` are read, then both are `dk.junkfood.userapp` (the iOS bundle ID), and `MainActivity` lives in that package.
- [ ] Given `android/app/src/main/AndroidManifest.xml`, when it is read, then it declares `android.permission.INTERNET`.
- [ ] Given an `android/key.properties` file (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`), when `flutter build appbundle --release` runs, then the bundle is signed with that upload key.
- [ ] Given no `android/key.properties`, when `flutter build apk --debug` or `flutter run --release` runs, then the build still succeeds (release falls back to the debug key), so worktrees and checks without the keystore keep working.
- [ ] Given a release build made with `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`, when `flutter build appbundle --release` finishes, then it exits 0 and writes `build/app/outputs/bundle/release/app-release.aab`.
- [ ] Given the README, when a person follows its new "Android release" section, then they can create the upload keystore, write `key.properties` and build the bundle with the commands shown.
- [ ] `flutter analyze` and `flutter test` pass.

## Notes

- `android/.gitignore` already ignores `key.properties`, `*.jks` and `*.keystore`. Never commit a keystore or passwords; creating the real upload keystore is a person's step (document the `keytool` command, do not run it for them).
- The application ID is permanent once the first bundle is uploaded.
- `pubspec.yaml` is at `1.1.1+1`; the version code must rise with every upload.
- Supabase settings come from `String.fromEnvironment` in `lib/utilities/constants.dart`, so a release build without the two `--dart-define` flags starts with empty values.
- Upload to Play Console and Play App Signing enrolment are done by a person and are not part of this issue.

## Resolution (2026-12-07)

## What changed

- The Android app is now `dk.junkfood.userapp` (application ID and namespace, same as the iOS bundle ID); `MainActivity` moved to that package. This ID is permanent once the first bundle is uploaded.
- The main Android manifest declares `INTERNET`, so release builds can reach Supabase (before, only debug and profile builds had it).
- Release builds are signed with the upload key from `android/key.properties` when that file exists; without it they fall back to the debug key, so `flutter run --release` and checkouts without the keystore keep working.
- README has a new "Android release" section: `keytool` command for the upload keystore, the `key.properties` format, raising the version code, and the `flutter build appbundle` command with the two `--dart-define` flags.
- `flutter analyze` and `flutter test` failed on `main` already (8 analyzer findings, 19 failing tests). Since the issue requires both to pass, a second commit fixes that: `publishableKey` instead of the deprecated `anonKey` in `Supabase.initialize` (same key, the env var is still `SUPABASE_ANON_KEY`), `string_cache` now exports its English/Danish localizations so the app no longer imports its `src/`, analyzer auto-fixes (trailing commas, a `final` field), a stale setter removed from a generated mock (`RatingRepository.database` is final now), and the widget tests get the `SupabaseLocalizations.delegate` the app switched to.

## How to test

1. Without `android/key.properties`: `flutter build apk --debug` succeeds.
2. With a real or throwaway keystore and `android/key.properties` as in the README: `flutter build appbundle --release --dart-define=SUPABASE_URL=<url> --dart-define=SUPABASE_ANON_KEY=<key>` exits 0 and writes `build/app/outputs/bundle/release/app-release.aab`; `jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab` shows your upload certificate's CN.
3. `/issues:run` on Android with the real Supabase dart-defines and `--release`: the dish of the day loads (proves INTERNET in release).

## Checks that ran

- `issues verify`: `flutter analyze` (no issues) and `flutter test` (72 passed).
- `flutter build apk --debug` without key.properties: built.
- `flutter build appbundle --release` with a throwaway scratch keystore (deleted afterwards) and dummy Supabase values: exit 0, `app-release.aab` written, `jarsigner` shows `CN=Throwaway Test`; the bundle's manifest has package `dk.junkfood.userapp`, `dk.junkfood.userapp.MainActivity` and `android.permission.INTERNET`.
- `flutter build apk --release` without key.properties: built, signed `CN=Android Debug`.
- Not done: running the release build against the real Supabase (no Supabase URL/key in the worktree).

## Decisions and notes

- `storeFile` in `key.properties` may be absolute or relative to `android/`.
- `dart run build_runner build` crashes with the current SDK (`Missing implementation of visitDotShorthandPropertyAccess`, a generator older than the SDK's dot-shorthand syntax), so the mock was fixed by hand to match what regeneration would produce. Upgrading the generator packages is left for a separate issue.
- Builds warn that the app and `sign_in_with_apple` apply the Kotlin Gradle Plugin, which future Flutter versions will refuse ("migrate to Built-in Kotlin"). Not needed now; worth its own issue.
- No keystore was created for real and nothing was uploaded; Play Console steps are a person's.

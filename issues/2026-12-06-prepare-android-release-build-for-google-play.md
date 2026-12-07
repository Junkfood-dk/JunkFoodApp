---
id: 2026-12-06-prepare-android-release-build-for-google-play
title: "Prepare Android release build for Google Play"
kind: chore
status: ongoing
assignee: skovsen
created: 2026-12-06
updated: 2026-12-07
branch: issue/2026-12-06-prepare-android-release-build-for-google-play
host: "Jakobs-MacBook-Pro"
agent:
  sessions:
    - id: "4e634a02-5555-4c05-b8fa-722b4bb37b41"
      started: "2026-12-07T17:05:03Z"
      turns: 0
      tool_calls: 11
      minutes: 2.8
      output_tokens: 4738
      model: "claude-opus-5-5"
      remote: "session_01XvQyV6VCisXDAaAqd3rR7H"
  turns: 0
  tool_calls: 11
  minutes: 2.8
  output_tokens: 4738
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

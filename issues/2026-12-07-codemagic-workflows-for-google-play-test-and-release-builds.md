---
id: 2026-12-07-codemagic-workflows-for-google-play-test-and-release-builds
title: "Codemagic workflows for Google Play test and release builds"
kind: chore
status: open
assignee: ~
created: 2026-12-07
updated: 2026-12-07
after: ["2026-12-06-prepare-android-release-build-for-google-play"]
---

## Summary

Nothing builds JunkFood for Google Play outside a developer's machine. Add a `codemagic.yaml` with three manually started Android workflows, modelled on Benchly's (`~/src/benchly/codemagic.yaml`) but without Shorebird: a debug-signed APK for testing, an upload-key-signed `.aab` as an artifact, and the same `.aab` uploaded to the Play internal track. JunkFood has no upload keystore yet, so the issue also documents how a person creates one and loads it into Codemagic.

## User value

As the person publishing JunkFood, I want to start a Codemagic build that produces a test APK or a signed bundle and puts it on the Play internal track, so that releases do not depend on one laptop holding the keystore.

## Acceptance criteria

- [ ] Given `codemagic.yaml` at the repository root, when it is parsed as YAML (e.g. `python3 -c 'import yaml,sys; yaml.safe_load(open("codemagic.yaml"))'`), then it parses and defines exactly the workflows `android-debug`, `android-bundle` and `android-release`, none with a push trigger.
- [ ] Given each workflow, when its scripts are read, then they run `flutter pub get` and `flutter analyze` before building, pin `flutter:` to the version used locally (3.47.9), and pass `--dart-define=SUPABASE_URL="$SUPABASE_URL"` and `--dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"` from a variable group `junkfood`.
- [ ] Given `android-debug`, when it runs, then it builds `flutter build apk --release` without `key.properties` (debug-key fallback) and publishes the APK as an artifact.
- [ ] Given `android-bundle`, when it runs with the secure group `junkfood_android_signing` (`CM_KEYSTORE` base64, `CM_KEYSTORE_PASSWORD`, `CM_KEY_ALIAS`, `CM_KEY_PASSWORD`), then it writes the keystore outside the checkout, writes `android/key.properties`, runs `flutter build appbundle --release`, and fails if `keytool -printcert -jarfile` on the bundle does not show the upload key's SHA-1 (`UPLOAD_KEY_SHA1` var), so a silent debug-key fallback can never reach Play.
- [ ] Given `android-release`, when it runs, then it runs the same steps as `android-bundle` (YAML anchors, not copies) and publishes to Google Play with `credentials: $GCLOUD_SERVICE_ACCOUNT_CREDENTIALS` from group `junkfood_google_play`, `track: internal`, `submit_as_draft: true`.
- [ ] Given `docs/codemagic.md` (or a section in the README), when a person follows it, then they can: create the upload keystore with `keytool` and store it in the password manager; find its SHA-1 and put it in `UPLOAD_KEY_SHA1`; create the three Codemagic variable groups; make the first upload by hand from the `android-bundle` artifact (the Play API cannot upload to an app with no release); create a Google Cloud service account, invite it in Play Console with release rights, and put its JSON key in `junkfood_google_play`; bump `version:` in `pubspec.yaml` before every upload.
- [ ] `flutter analyze` and `flutter test` pass.

## Notes

- Builds on `2026-12-06-prepare-android-release-build-for-google-play`, which adds `key.properties` signing with debug fallback and the `dk.junkfood.userapp` application ID.
- Single-package repo: unlike Benchly, no `cd packages/...`. Benchly's `java: 21` / `JAVA_HOME` pin exists for maplibre_gl; JunkFood's Gradle targets Java 17, so check whether a pin is needed at all.
- `UPLOAD_KEY_SHA1` stays a clearly marked placeholder until the keystore exists; do not create a keystore or invent the value. Creating the keystore, setting up Codemagic and Play Console, and the first real build are a person's steps.
- No iOS/TestFlight and no Shorebird in this issue (decided when filing).
- Email recipients: copy Benchly's pattern but ask/leave a placeholder rather than guessing addresses for JunkFood.

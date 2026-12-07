# Junkfood

This repository holds the source code for the Junkfood app, a Flutter application for displaying daily dishes from Junkfood restaurant. The app shows the dish of the day with nutritional information, allows users to rate dishes and leave comments, and supports multiple languages (Danish and English).

App Store Link: https://apps.apple.com/dk/app/junkfood/id6741114178

### About Junkfood

JunkFoodApp is a Flutter application for displaying daily dishes from Junkfood, a non-profit organization in Copenhagen that provides free, nutritious evening meals to homeless and vulnerable people. Founded during COVID-19 by Michelin-star chef Rasmus Munk, Junkfood serves meals using donated surplus food to "gadens folk" (people on the street), having served over 313,500 meals targeting Copenhagen's 1,387 people living on the streets.

### Riverpod

```sh
# Run this when creating or updating Riverpod providers
dart run build_runner watch -d
```

### Android release

Google Play needs an app bundle signed with the upload key. The application ID is `dk.junkfood.userapp`; it can never change once the first bundle is uploaded.

1. Create the upload keystore once, and keep it and its passwords somewhere safe outside the repository (`*.jks` and `key.properties` are gitignored; never commit them):

   ```sh
   keytool -genkey -v -keystore ~/junkfood-upload.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `android/key.properties`. `storeFile` is an absolute path, or a path relative to `android/`:

   ```properties
   storeFile=/Users/<you>/junkfood-upload.jks
   storePassword=<keystore password>
   keyAlias=upload
   keyPassword=<key password>
   ```

3. Raise `version:` in `pubspec.yaml` for every upload: the number after `+` is the Android version code and must be higher than any bundle already in Play Console.

4. Build the bundle. Without the two `--dart-define` flags the app starts with no Supabase settings:

   ```sh
   flutter build appbundle --release \
     --dart-define=SUPABASE_URL=<url> \
     --dart-define=SUPABASE_ANON_KEY=<anon key>
   ```

   The bundle is written to `build/app/outputs/bundle/release/app-release.aab`. Upload that file in Play Console.

Without `android/key.properties`, release builds are signed with the debug key, so `flutter run --release` still works; such a bundle is refused by Play.

Co-authored-by: 
- Omar <mailto:omse@itu.dk>
- Markus <mailto:mbrh@itu.dk>
- Lukas <mailto:lupa@itu.dk>
- Jonas <mailto:kram@itu.dk>
- Johan <mailto:jsbe@itu.dk>
- Lauritz <mailto:lana@itu.dk>
- Allan <mailto:asia@itu.dk>"


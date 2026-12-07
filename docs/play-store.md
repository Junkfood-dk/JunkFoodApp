# Google Play listing

What to enter in Play Console for the Junkfood app (`dk.junkfood.userapp`). The listing texts and graphics are in `android/fastlane/metadata/android/` in the layout fastlane `supply` reads; until fastlane is set up, copy them in by hand.

Items marked **OPEN** could not be found in the repository and must be filled in by a person. Everything under "Proposed answers" is a proposal based on what the code does today: read it through before submitting, and update it when the app starts collecting something new.

## Store listing

| Field | Value | Source |
| --- | --- | --- |
| App name | `title.txt` | `android/fastlane/metadata/android/<lang>/` |
| Short description | `short_description.txt` | same |
| Full description | `full_description.txt` | same |
| App icon (512×512) | `images/icon.png` | made from the iOS 1024 px app icon |
| Feature graphic (1024×500) | `images/featureGraphic.png` | the app icon centred on its own background colour (#202020) |
| Phone screenshots | `images/phoneScreenshots/1.png`–`3.png` | dish of the day, rating sheet, message page; taken on a Pixel 8 Pro emulator on 2026-12-07, status bar and navigation bar cropped off so the ratio stays within 2:1 |

Languages: Danish (`da-DK`) as default language, English (`en-US`) as a translation. The app itself starts in the phone's language and can be switched in the app.

## Store settings

| Field | Value |
| --- | --- |
| App or game | App |
| Free or paid | Free |
| Category | Food & Drink |
| Tags | Optional; pick from the Food & Drink tags Play Console offers, if any fit |
| Contact e-mail | **OPEN**: an address Junkfood reads; it is shown publicly on the listing |
| Contact website | **OPEN**: proposed `https://junkfood.dk` |
| Contact phone | Optional; leave empty |
| Privacy policy URL | `https://junkfood.dk/en/privacy-policy/` (check that it mentions the app's ratings and messages, see below) |

## What the app sends and stores

The basis for every answer below. Checked against the code on 2026-12-07.

- **Ratings** (`lib/data/rating_repository.dart`): when someone rates a dish, the app inserts a row in the Supabase table `Ratings` with the rating (sad, neutral or happy) and the dish id, and may later update that rating. No user id, device id, name or other identifier is sent (a `user_guid` field exists only as a comment in `lib/domain/model/rating_model.dart`).
- **Messages** (`lib/data/comments_repository.dart`): the message page inserts a row in `Comments` with the free text (up to 500 characters) and today's date. Nothing else is attached. The text is not shown to other users. Because it is free text, a person could write their own name or other personal details in it.
- **Reads**: dishes, allergens, app strings and settings are read from Supabase. Dish photos are loaded from their image URLs.
- **On the phone only** (`shared_preferences`): the chosen language and which dishes have been rated, so the same dish is not rated twice. This never leaves the phone.
- **No** sign-in or account (Supabase Auth is initialised but no screen signs in), no analytics, no crash reporting, no ads, no location, no contacts, no camera. The only Android permission is `INTERNET`.
- All traffic goes to Supabase over HTTPS.
- Like any web service, Supabase sees the IP address of each request in its logs. The app does not read or store it.

## Proposed answers

### Data safety

1. **Does your app collect or share any of the required user data types?** Yes (it sends ratings and messages off the phone, which Google counts as collecting).
2. **Is all of the user data collected by your app encrypted in transit?** Yes.
3. **Which of the following methods of account creation does your app support?** None; the app has no accounts.
4. **Do you provide a way for users to request that their data is deleted?** No. Ratings and messages are anonymous, so a person's entries cannot be found. Mention in the privacy policy that messages are anonymous and that people should not write personal details in them.
5. **Data types collected**, under *App activity*:

   | Data type | Collected | Shared | Processed ephemerally | Required or optional | Purpose |
   | --- | --- | --- | --- | --- | --- |
   | Other user-generated content (messages to the kitchen, dish ratings) | Yes | No | No | Optional (users choose to rate and to write) | App functionality |

   Nothing under Personal info, Financial info, Location, Contacts, Photos and videos, Audio, Files, Calendar, Health and fitness, Messages (this category means e-mails/SMS on the device), Web browsing, Device or other IDs, or App info and performance.

   Not "shared": Supabase stores the data on Junkfood's behalf, which Google counts as a service provider, not sharing.

   **To decide**: whether Junkfood counts the ratings as *Analytics* as well (the app says ratings "help us choose the favourites of the future"). Adding *Analytics* as a second purpose is the cautious choice.

### Content rating (IARC questionnaire)

- Category: **All other app types** (it is not a game, a social or communication app, or a news app).
- Violence, sexuality, language, controlled substances, gambling, crude humour: **No** to all.
- Can users interact or exchange content with each other? **No**: messages go only to Junkfood and are not shown to other users.
- Does the app share the user's current location with other users? **No**.
- Can users buy digital goods? **No**.
- Expected result: the lowest rating in every region (for example PEGI 3, ESRB Everyone).

### Target audience and content

- Target age groups: **18 and over**. The app is made for adults who come for the evening meal; choosing younger groups pulls the app under the Families policy, which the app was not built for.
- Could the app unintentionally appeal to children? **No**.

### Ads

- Does your app contain ads? **No**.

### Other app content declarations

- App access: **All functionality is available without special access** (no login).
- News app: **No**.
- Government app: **No**.
- Health apps: **Not a health app**; calories are shown as part of a menu, not for tracking.
- Financial features: **None**.
- Data safety and privacy policy: as above.

## Steps only a person can do

1. Create the upload keystore and `android/key.properties` (see "Android release" in the README).
2. Create the app in Play Console (default language Danish), and accept Play App Signing.
3. If the developer account is a new personal account (made after November 2023), run a closed test with at least 12 testers for 14 days before production access can be requested. An organisation account does not have this requirement.
4. Fill in the **OPEN** items above, then the store listing, store settings and app content forms from this file.
5. Check that the privacy policy at the URL above covers the app (anonymous ratings and messages, stored with Supabase).
6. Build the bundle (README) and upload `app-release.aab` to a testing track, then to production.

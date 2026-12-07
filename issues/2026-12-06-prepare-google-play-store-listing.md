---
id: 2026-12-06-prepare-google-play-store-listing
title: "Prepare Google Play store listing"
kind: chore
status: test
assignee: skovsen
created: 2026-12-06
updated: 2026-12-07
branch: issue/2026-12-06-prepare-google-play-store-listing
host: "Jakobs-MacBook-Pro"
agent:
  sessions:
    - id: "4e634a02-5555-4c05-b8fa-722b4bb37b41"
      started: "2026-12-07T17:05:03Z"
      turns: 0
      tool_calls: 101
      minutes: 26.3
      output_tokens: 41087
      model: "claude-opus-5-5"
      remote: "session_01XvQyV6VCisXDAaAqd3rR7H"
  turns: 0
  tool_calls: 101
  minutes: 26.3
  output_tokens: 41087
  lines_added: 166
  lines_removed: 17
  models: ["claude-opus-5-5"]
---

## Summary

Play Console needs a store listing before the app can be published: texts in Danish and English, graphics, a privacy policy URL and the answers to its app content forms. None of this exists in the repository. Write it down in the repository so that it is reviewed and versioned, and so that filling in Play Console is copy and paste.

## User value

As the person publishing JunkFood, I want the listing texts, graphics and form answers ready in one place, so that I can complete the Play Console listing quickly and keep it in step with the app.

## Acceptance criteria

- [ ] Given `android/fastlane/metadata/android/da-DK/` and `en-US/`, when their files are read, then each has `title.txt` (at most 30 characters), `short_description.txt` (at most 80) and `full_description.txt` (at most 4000), describing what the app does today: the dish of the day with nutrition and allergens, ratings and comments, Danish and English.
- [ ] Given the same folders, when `images/` is listed, then it holds a 512x512 PNG icon made from the existing launcher icon, a 1024x500 feature graphic, and at least two phone screenshots per language taken from the running app.
- [ ] Given `docs/play-store.md`, when it is read, then it gives the app category, contact e-mail and privacy policy URL to enter, and proposed answers for the Data safety, content rating, target audience and ads forms, each based on what the code actually collects and sends (ratings and comments to Supabase; say whether anything identifies a user).
- [ ] Given `docs/play-store.md`, when a value could not be found in the repository (contact e-mail, privacy policy URL), then it is marked as open for a person to fill in, not invented.
- [ ] Given the texts, when a Danish speaker reads them, then the Danish reads naturally and matches the English in content.

## Notes

- The folder layout is the one fastlane `supply` uses, so the listing can be uploaded by tool later; setting up fastlane is not part of this issue.
- Junkfood is a non-profit in Copenhagen serving free evening meals to homeless and vulnerable people; see CLAUDE.md for the background the description can draw on.
- Screenshots need a device or emulator and a build that reaches Supabase.
- Entering the listing in Play Console is done by a person.

## Resolution (2026-12-07)

## What changed

- `android/fastlane/metadata/android/da-DK/` and `en-US/` (fastlane `supply` layout) hold the store listing:
  - `title.txt`: "Junkfood – Dagens ret" (21 chars) / "Junkfood – Dish of the Day" (26).
  - `short_description.txt`: 75 chars each.
  - `full_description.txt`: about 1,000 chars each: what Junkfood is, dish of the day (photos, descriptions, allergens, calories when added, yesterday's dish until today's menu is out), rating with a smiley, messages to the kitchen, Danish/English, no account and anonymous.
  - `images/icon.png` 512×512 (from the 1024 px iOS app icon), `images/featureGraphic.png` 1024×500 (the icon centred on its own #202020 background), and three `phoneScreenshots/` per language (dish of the day, rating sheet, message page), taken from the app against the cloud Supabase on a Pixel 8 Pro emulator, cropped to 1344×2688 because Play refuses screenshots longer than 2:1.
- `docs/play-store.md`: store settings (Food & Drink, free, Danish default), what the app actually sends and stores (with file references), proposed answers for Data safety, content rating, target audience, ads and the other declarations, and the steps only a person can do.
- As you asked, the privacy policy URL is `https://junkfood.dk/en/privacy-policy/`. Contact e-mail is marked **OPEN**; the website is marked OPEN with `https://junkfood.dk` proposed.
- This branch also holds a cherry-pick of the "Make flutter analyze and flutter test pass" commit from the release-build issue, because `issues verify` fails on main without it. Whichever issue lands second, git drops the duplicate on rebase.

## How to test

1. Open `docs/play-store.md` and read "What the app sends and stores" and the Data safety table: they should match what you know of the app and the Supabase tables.
2. Look at the images in `android/fastlane/metadata/android/*/images/`: icon, feature graphic, three screenshots per language, with the app in the right language in each set.
3. Have a Danish speaker read `da-DK/*.txt` next to `en-US/*.txt`.

## Checks that ran

- `issues verify`: `flutter analyze` and `flutter test` pass (with the cherry-picked fix).
- Character counts with `wc -m`; image sizes with `sips` (icon 512×512, feature graphic 1024×500, screenshots 1344×2688).
- Description claims were checked against the code (`dish_of_the_day_page.dart` yesterday fallback, `dish_display_widget.dart` calories only when > 0, `rating_repository.dart`, `comments_repository.dart`, `locale_controller.dart`).

## Decisions and things to decide

- Data safety: ratings and messages declared as "Other user-generated content", collected, not shared, optional, purpose App functionality; Analytics as a second purpose is listed as a choice for Junkfood.
- Target audience 18+, to stay out of the Families policy.
- Description says "founded during COVID-19 by chef Rasmus Munk" (from CLAUDE.md) but leaves out meal counts, which go out of date.
- Screenshots show the real dish of 2026-12-07 (Fiskepasta). No rating or message was submitted to the production database while taking them.
- The dish title and description in the screenshots are in Danish in both languages, because that is how they are stored in the database.

## Outside the repository

Nothing irreversible. Two test builds (`com.example.userapp` profile, `dk.junkfood.userapp` release) were installed on the local emulator only.

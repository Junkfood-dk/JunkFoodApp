---
id: 2026-12-06-prepare-google-play-store-listing
title: "Prepare Google Play store listing"
kind: chore
status: ongoing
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
      tool_calls: 60
      minutes: 19.6
      output_tokens: 22194
      model: "claude-opus-5-5"
      remote: "session_01XvQyV6VCisXDAaAqd3rR7H"
  turns: 0
  tool_calls: 60
  minutes: 19.6
  output_tokens: 22194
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

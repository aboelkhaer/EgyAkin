---
name: upload-to-testflight
description: Builds the EgyAkin iOS app, raises its build or version number from what App Store Connect already has, uploads it to TestFlight and makes sure the "EgyAkin Testers" group gets it. Use when the user writes /upload-to-testflight or asks to upload, send or release a version or build to TestFlight.
---

# Upload to TestFlight

Everything fragile is in `scripts/testflight.py`. Run it, do not redo its steps by hand. Run it from the project root:

```bash
T=.cursor/skills/upload-to-testflight/scripts/testflight.py
python3 $T plan      # read only
python3 $T build     # sets the number, builds, signs and validates; nothing is sent
python3 $T upload    # sends it, waits for Apple, checks the testers
```

## Which number

The script reads the numbers from App Store Connect. `ios/Runner/Info.plist` and `pubspec.yaml` can be old, so never take the next number from them.

| The user asks for | Options | Result |
|---|---|---|
| "a new build", or nothing about it | none | Same version, build + 1. When that version is already approved or live: next version, build 1 |
| "a new version" | `--new-version` | Last number of the version + 1, build 1 |
| a version by name | `--version 1.1.0` | That version, with its next free build |

Give the same options to `plan` and `build`. `upload` takes none: it sends what `build` made.

## Steps

1. Run `plan`. Tell the user in one line: the last upload, the new number, the server, and whether there are uncommitted changes. The build contains the files as they are now, committed or not. Then continue: the request to upload is the permission. Stop and ask only when the script stops, or when the plan does not fit what the user asked for.
2. Run `build` in the background and follow its output. A build takes about 20 minutes, and Apple's validation can be quiet for up to 10 minutes after it.
3. Run `upload` in the background. Apple's processing can take a while after the file is sent.
4. Report the version and build, the server it uses, and that EgyAkin Testers have it. Say that `ios/Runner/Info.plist` now has the new number and is not committed.

If `upload` stops after the file was sent, never build or send again. Run `python3 $T check` to continue the wait and the tester check.

## Rules

- The group is exactly **EgyAkin Testers** (internal, gets builds without a review). **EgyAkin T** is another group, with outside testers and Apple's beta review: do not touch it unless the user names it.
- Never submit a version for App Store review here.
- Never change `baseUrl` in `lib/app/constants/api_end_point.dart`. The user chooses the server by hand. When the script says the server does not have the API version, stop and tell the user.
- Never print, copy or commit the `.p8` key. It stays in `~/keys`, with its IDs in `~/keys/egyakin-asc.json`.
- Do not commit or push unless the user asks.
- Do not stop the user's running `flutter run`.

## When it stops

- **No Apple Distribution certificate**: the user adds it in Xcode, Settings, Accounts, DAKAHLIA KIDNEY PATIENTS CARE ASSOCIATION, Manage Certificates, +, Apple Distribution.
- **Sandbox not in sync with Podfile.lock**: run `pod install` in `ios`, then `build` again.
- **Not enough disk space**: tell the user how much is free. Do not delete their files.
- **Number already used**: someone uploaded in the meantime. Run `plan` and `build` again.

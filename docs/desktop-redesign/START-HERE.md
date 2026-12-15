# START HERE: EGYAKIN desktop redesign handoff

> لمحمد: افتح Claude Code من الحساب التاني في فولدر `/Users/mohamedibrahim/Projects/EgyAkin` وقوله: "اقرا docs/desktop-redesign/START-HERE.md وكمّل من batch 5". كل اللي محتاجه موجود هنا، من غير لينكات.

You are continuing the desktop/web redesign of the EGYAKIN Flutter app (package `egy_akin`). Read these files in this order:

1. This file: the rules, setup and how to work.
2. `PLAN.md`: the original plan (Arabic), with the rules every desktop change must follow.
3. `REMAINING-WORK.md`: what is left, grouped into batches 5 to 8. Batch 5 is next.
4. `BATCHES-HANDOFF.md`: what batches 1 to 4 built, what they left out and why, with file paths.
5. `DESIGN-NOTES.md` and `designs/`: the approved designs (HTML boards) and Mohamed's Arabic notes for each one.
6. `screenshots/`: how the built desktop screens look now (01 to 13), taken with mock data.

## What exists

- Desktop applies at 900px and wider: `context.isDesktopLayout` (`lib/app/responsive/breakpoints.dart`). Below that, the phone layout is unchanged and must stay unchanged.
- Shell and sidebar: `lib/app/responsive/desktop_app_shell.dart`, `desktop_sidebar.dart`, `desktop_shell_controller.dart`, wired in `MaterialApp.builder` in `lib/main.dart`.
- Tokens: `lib/app/constants/app_tokens.dart` (use `context.tokens`, light and dark).
- Desktop widget kit: `lib/app/shared/widgets/desktop/` (`desktop.dart` exports all). Overlays: `app_overlays.dart` (`showAppDialog`, `showAppSidePanel`, `showAppMenu`, `showAppConfirmDialog`). Debug gallery route: `/dev/components`.
- Page widths: `lib/app/routes/route_layout.dart` (`_maxWidths` for framed pages, `_desktopFullWidth` for pages with their own desktop layout).
- Per-feature desktop widgets live in `lib/features/<feature>/presentation/widgets/desktop/`. Copy that pattern.

## Rules (from Mohamed; do not break them)

- Desktop only. Every new layout is behind `context.isDesktopLayout`. Take a phone screenshot before and after.
- Re-layout only: no changes to cubits, use cases, models, API calls or the Laravel backend. If a design needs data the app doesn't have, leave it out and list it in your report.
- Fixed px from `AppTokens` in desktop widgets: no `.w`, `.h`, `.sp`, no hard-coded colours.
- Buttons size to their content. Questions: 2 or 3 options = segmented, 4+ = dropdown, multiple = chips.
- A screen with no approved design gets a design first: add an HTML board to `designs/` in the same style and get Mohamed's approval before writing code.
- Work on the local `development` branch. One clear commit per screen (plus one for any shared widget added first). Plain descriptive messages, no `Co-Authored-By`, no mention of AI or Claude. The repo's git identity is already Mohamed Ibrahim `<32494528+mohamedco96@users.noreply.github.com>`.
- No push, no PR, unless Mohamed asks. The remote is the other developer's repo (aboelkhaer/EgyAkin).
- **Never commit `lib/app/api_services/api_services.g.dart`.** See the API URL section below.

## Setup

- Flutter: the project needs Flutter 3.44 or newer. Use **only** `fvm spawn 3.47.5 <command>` (for example `fvm spawn 3.47.5 analyze`, `fvm spawn 3.47.5 test`). Never run `fvm use`, `fvm global` or `flutter upgrade`: the Mac's default Flutter (3.16.9) and the Osool project (pins 3.47.5) must not change.
- Run locally: `fvm spawn 3.47.5 run -d chrome --web-port 5000 --web-browser-flag "--disable-web-security"`.
- Build web: `fvm spawn 3.47.5 build web --release --no-tree-shake-icons`.

### API URL (important)

`lib/app/constants/api_end_point.dart` points at staging (`https://test.egyakin.com`), but the hand-maintained `lib/app/api_services/api_services.g.dart` hardcodes `https://api.egyakin.com` (production) about 147 times. Its generator is disabled in `build.yaml`, so do not run build_runner on it.

- To run against staging, replace `https://api.egyakin.com` with `https://test.egyakin.com` in that file temporarily, and never commit it.
- On 2026-12-14 the working tree already has that swap uncommitted (148 lines). Leave it as is; `git status` will show the file as modified.
- `scripts/deploy_web.sh` does the swap itself and restores the file, but it refuses to run if the file has uncommitted changes. Run `git stash push lib/app/api_services/api_services.g.dart` first, then `git stash pop` after the deploy.

## Testing

- Widget tests: `test/features/<feature>/desktop_*_test.dart`. They run at 652, 1000 and 1440 wide (652 = a 900px window minus the 248px sidebar) and use `responsiveDesignSize(...)` for ScreenUtil, like `main.dart`. Add tests for each new desktop screen in the same style.
- Run `fvm spawn 3.47.5 analyze` on changed files and the affected tests. In the full suite, `test/widget_test.dart` ("Counter increments") fails on every run; it is the old template test, not a regression.
- Screenshots with mock data: `screenshot-harness/` (Playwright, no real login, no network to the real API).
  1. Build web first (see above).
  2. Run `cd docs/desktop-redesign/screenshot-harness && npm install` once.
  3. Run `node shots.js` for all shots, or `ONLY=09 node shots.js` for one.
  4. Options: `DARK=1`, `W=900`, `PREFIX=...`. `node run.js` takes one probe shot.
  5. Shots go to `build/desktop-screenshots/`; mock API data is in `mock.js` and the click positions are in `shots.js`.
  6. The paths in `run.js` are absolute to this Mac.
  - `node design.js Main Chats` screenshots design boards. Outside the canvas app the boards' `{{…}}` placeholders stay unfilled. Read the sample data in the `<script type="text/x-dc">` block at the end of each `.dc.html` file for the real content.
- Look at every screenshot yourself before reporting.

## Deploy to the dev site (only when Mohamed asks)

`scripts/deploy_web.sh dev` builds the app against staging and uploads it to https://app-dev.egyakin.com over `ssh hostinger`. Production (`app.egyakin.com`) is not set up yet, and the script refuses `prod`.

## Reporting

End each batch with a short report: the commit hashes and what each changed, the test results, the screenshots you checked, what you left out and why, and anything Mohamed must decide.

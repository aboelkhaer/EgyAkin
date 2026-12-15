# Remaining desktop work (as of 2026-12-14)

Branch `development` at `c508bc66`. All 4 planned batches are done and committed; this is what is left. Details and file paths for each item are in `BATCHES-HANDOFF.md` (sections 1 to 6). The suggested order is batch 5, then 6, then 7; batch 8 needs backend decisions from Mohamed.

## Batch 5: screens that only sit in a frame or card (desktop only, no backend)

No approved design exists for these. Design each one first: write a short HTML board in `designs/` in the same style as the existing boards, and get Mohamed's approval before coding (plan rule 7).

| # | Screen | Where it is now | Target |
|---|---|---|---|
| 1 | Create post, create poll | 720px centred card, phone form inside | Composer layout from `designs/Community.dc.html` (bigger composer, Photo / Poll / Share a case / Hashtag) |
| 2 | Create group, invite members | 720px card | Two-column form; invite = searchable list with checkboxes |
| 3 | Edit profile (`doctor_profile_view`) | 720px card, one column | Two-column form, same fields |
| 4 | Group members | List in a 460px side panel | `AppDataTable` with role and actions |
| 5 | Saved posts, all doctor posts | 680px feed column | Feed column + right rail, like Community |
| 6 | Patient comments | 680px feed column | List rows, or the discussion card from `designs/Patient.dc.html` |
| 7 | Score history, poll voters | 460px side panel | Tables |
| 8 | Achievements | Phone list in the doctor profile tab | Grid of cards |
| 9 | Post details (legacy article) | 680px column, image `160.h` too short | Article layout with fixed image height |
| 10 | Change password, email verification, contact us, about us | 600 / 720px card | Probably fine as is; check only |

## Batch 6: bottom sheets that still slide up from the bottom on desktop

Switch each direct `showModalBottomSheet` to `showCustomBottomSheet`, `showAppDialog`, `showAppSidePanel` or `showAppMenu` (from `lib/app/shared/widgets/desktop/app_overlays.dart`) on desktop only, and hide the drag handle.

- `lib/features/patient_section_details/presentation/widgets/build_dose_section.dart` (3 calls)
- `lib/features/patient_section_details/presentation/pages/patient_section_details_screen.dart`
- `lib/features/patient_section_details/presentation/widgets/add_repeatable_reading_sheet.dart`
- `lib/features/inbox/presentation/widgets/inbox_chat_more_sheet.dart`
- `lib/features/doctor_info_view/presentation/widgets/full_screen_image.dart`
- `lib/features/doctor_info_view/presentation/widgets/achievements_tab.dart`
- `lib/features/chat_room/presentation/pages/chat_info_screen.dart` (2 calls)
- Also: the long-press menu on a chat message and the toasts (design: `designs/Components2.dc.html`).

## Batch 7: review passes over every desktop screen

- Dark mode: some older widgets inside the new frames still use `HomeDashboardColors` or fixed colours.
- Arabic RTL: sidebar, side panels (open from the left in RTL), tables, breadcrumbs, chevrons.
- 900 to 1100px: consultations, chats, group details (340px About card) and settings get tight.
- Keyboard: tab order, focus rings, Esc closes panels and dialogs, Enter submits; check the browser doesn't take Ctrl+K / ⌘K before the app in the web build.
- Delete or replace the template test `test/widget_test.dart` ("Counter increments"); it fails on every run.
- Known rough edges: consultation lock/unlock doesn't update the list label until refresh; profile Posts tab reloads the shared posts cubit.

## Batch 8: needs backend or model changes (ask Mohamed first; out of scope so far)

Outcome kidney card and the patient's hospital and age; notification rich text; consultation reply count and doctors in the list; "New consultation" without a patient; gender and marked icon in the patients table; sort for marked patients; pinned chat message; comment time on the clinical discussion card; a 4th GFR equation. Paths are in `BATCHES-HANDOFF.md` sections 1 and 2.

## Pages with no desktop code yet and not listed above

A grep on 2026-12-14 found no `isDesktopLayout` in these pages or their feature folders. They show inside the desktop shell at the generic width from `route_layout.dart`. Open each at 1440px and add any that look wrong to batch 5:

send consultation, consultation from AI, community search, profile patients, current doctor patients, blocked users, show single feed, inbox sub-pages (archived, global search, group create, member search), chat room sub-pages (add members, forward picker, info, media gallery, search, starred), AI form upload, record, webview.

## Not touched on purpose

Splash, welcome, onboarding and reset password keep their own layouts; sign in and register use `lib/app/responsive/auth_split_layout.dart`.

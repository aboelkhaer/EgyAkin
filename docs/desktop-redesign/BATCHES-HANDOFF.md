# Desktop redesign: handoff notes

For: aboelkhaer
Branch: local `development` (not pushed)
Scope: the desktop layout applies at 900px and wider. Inside the desktop
shell, `context.isDesktopLayout` is true. The phone layout is unchanged.

Shared pieces to reuse:

- Desktop kit: `lib/app/shared/widgets/desktop/desktop.dart`. It holds the
  cards, buttons, pills, tabs, `AppPageHeader`, `AppDataTable` and
  `AppEmptyState`.
- Overlays: `lib/app/shared/widgets/desktop/app_overlays.dart`. Use
  `showAppDialog`, `showAppSidePanel`, `showAppMenu` and
  `showAppConfirmDialog`.
- Page widths: `lib/app/routes/route_layout.dart` and `ContentWidth` in
  `lib/app/responsive/breakpoints.dart`.
  - `_maxWidths` frames a page as a centred card.
  - `_desktopFullWidth` gives the whole area to pages that have their own
    desktop layout.
- Bottom sheets: `showCustomBottomSheet` already opens a 460px side panel on
  desktop. A direct `showModalBottomSheet` call does not; see section 4.

Tests: the desktop widget tests are in `test/`, next to each feature. They
run at 652, 1000 and 1440 wide. 652 is a 900px window minus the 248px
sidebar. They use `responsiveDesignSize(...)` for ScreenUtil, the same as
`main.dart`.

## 1. Left out because the data or API is missing

These need backend or model changes, which were out of scope.

| What | Why | Where it belongs |
|---|---|---|
| Outcome: kidney card | No kidney data comes with the outcome. | `lib/features/outcome/presentation/widgets/desktop/desktop_outcome.dart` |
| Outcome: hospital and age on the patient line | The outcome route only receives the patient name. Add them to `AppRoutesArgs.outcomeRouteArgs`, or load the patient. | same file, plus `outcome_screen.dart` |
| Notifications: right-hand column, bold names and quote lines in rows | A notification has only one text field. | `lib/features/notification/presentation/widgets/desktop/desktop_notifications_view.dart` |
| Consultation rows: reply count and doctor list | The list data doesn't include them. | `lib/features/consultation/presentation/widgets/desktop/desktop_consultations_view.dart` |
| "New consultation" button | It needs a patient, and there is no flow to start one without a patient. | same file |
| Patients table: gender in the patient line, a marked icon per row | The list data doesn't include them. | `lib/features/home/presentation/widgets/desktop/desktop_patients_table.dart` and `.../patients/desktop/desktop_patients_list.dart` |
| Sort on the Marked tab and on the Marked patients page | `MarkedPatientsCubit` doesn't support sort. | `lib/features/marked_patients/presentation/cubit/marked_patients_cubit.dart` |
| Pinned message in chats | There is no pin feature; `chat_pinned_banner.dart` is empty. | `lib/features/chat_room/presentation/widgets/chat_pinned_banner.dart` |
| Time on the patient page's "Clinical discussion" card | The comment model has no `created_at`. | the patient comments model, then `desktop_patient_discussion_card.dart` |

## 2. Left out because it needs a design decision

| What | Why | Where it belongs |
|---|---|---|
| GFR: 3 equations, not the 4 in the design | The app calculates only 3. Adding a 4th is a clinical decision. | `lib/features/gfr_calculator/presentation/widgets/desktop/desktop_gfr_calculator.dart` |
| In-place chat search | Search stays a separate page; the search box opens it. | chats desktop layout |
| Chat filters | The app's 6 filters are kept; the design shows 3. | chats desktop layout |
| Profile verification card | On desktop the Verified badge replaces it. The email and syndicate notices are still shown. | `lib/features/profile/presentation/widgets/desktop/desktop_profile_view.dart` |

## 3. Not converted in batch 4 (only framed or in a panel; the brief already gives the design)

These work on desktop but still use the phone layout inside a frame or panel.

| What | How it shows on desktop now | Where it belongs |
|---|---|---|
| Group members | A list in a 460px side panel, not a table. | `lib/features/group_members/presentation/pages/group_members_screen.dart` |
| Create post, create poll, create group, invite members | A centred 720px card (only from 900px). The insides are the phone form. | `lib/features/create_post_in_community/presentation/pages/`, `create_group_in_community/...`, `invite_member_to_group_in_community/...` |
| Edit profile | A centred 720px card. Still one column, not the two-column form. | `lib/features/doctor_profile_view/presentation/pages/doctor_profile_view_screen.dart` |
| Change password, email verification, contact us, about us | Own desktop pages (AccountPages board): `AppPageBody` + cards; contact us has the support card beside the form, about us has grids. | `presentation/widgets/desktop/` in each feature |
| Saved posts, all doctor posts, patient comments | The 680px feed column. Not list rows or tables. | `saved_posts/`, `all_doctor_posts/`, `patient_comments/` |
| Score history, poll voters | Opened with `showCustomBottomSheet`, so a 460px side panel. Not tables. | `score_history/`, `poll_voters/` |
| Achievements | Phone list in the doctor profile tab; its sheet is still a bottom sheet (section 4). | `lib/features/doctor_info_view/presentation/widgets/achievements_tab.dart` |
| Post details (legacy article page) | The 680px feed column. Its image is 160.h tall, which can look short. | `lib/features/post_details/presentation/pages/post_details_screen.dart` |

Auth, onboarding, splash and welcome were left as they are, on purpose.

## 4. Bottom sheets still opened directly with `showModalBottomSheet`

On desktop these still slide up from the bottom. To fix one, switch it to
`showCustomBottomSheet`, `showAppDialog`, `showAppSidePanel` or `showAppMenu`.
On desktop, also hide the drag handle.

- `lib/features/patient_section_details/presentation/widgets/build_dose_section.dart` (3 calls)
- `lib/features/patient_section_details/presentation/pages/patient_section_details_screen.dart`
- `lib/features/patient_section_details/presentation/widgets/add_repeatable_reading_sheet.dart`
- `lib/features/inbox/presentation/widgets/inbox_chat_more_sheet.dart`
- `lib/features/doctor_info_view/presentation/widgets/full_screen_image.dart`
- `lib/features/doctor_info_view/presentation/widgets/achievements_tab.dart`
- `lib/features/chat_room/presentation/pages/chat_info_screen.dart` (2 calls)
- Not in this list: `chat_reactions_bottom_sheet.dart`, `chat_seen_by_sheet.dart`
  and `chat_delete_messages_sheet.dart`. They already
  open as dialogs on desktop (batch 1); the remaining
  `showModalBottomSheet` call is the phone path.

The long-press menu on a chat message and the toasts are unchanged.

## 5. Known rough edges

- Locking or unlocking a consultation in the details pane doesn't update
  its Open/Closed label in the list until a refresh.
- The profile Posts tab reloads your posts in the shared posts cubit, which
  other pages also use.
- At a 900px window, the chat pane is narrow; it looks right from about
  1200px.
- Ctrl+K / ⌘K opens search. The tests cover only the app; check that the
  browser doesn't take the shortcut first in the web build.

## 6. Optional follow-ups

- **Keyboard and focus pass:** tab order, visible focus rings, Esc to close
  panels and dialogs, Enter to submit, more shortcuts beyond Ctrl+K.
- **Dark mode check:** go through every new desktop screen in dark mode.
  The kit uses `context.tokens`; some older widgets inside the new frames
  still use `HomeDashboardColors` or fixed colours.
- **Arabic RTL on desktop:** check the sidebar, side panels (they should open
  from the left in RTL), tables, breadcrumbs and chevrons.
- **900 to 1100px pass:** two-column pages get tight here (consultations,
  chats, group details with the 340px About card, settings).
- **Old failing test:** `test/widget_test.dart` "Counter increments smoke
  test" is the Flutter template test and fails on every run. Delete it or
  replace it with a real smoke test.

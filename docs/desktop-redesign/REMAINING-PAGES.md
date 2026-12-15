# Remaining desktop pages (inventory 2026-12-15, corrected)

Checked every route in app_routes.dart plus direct pushes and bottom sheets.

## Phase 9: no board needed
- profile_patients (a doctor's patients): same PatientHomeDataModel as the patients table -> DesktopPatientsList with title + breadcrumb, full width
- style gate added to chk.sh (no .w/.h/.sp/Color(0x)/Colors. in changed desktop files)

## Phase 10: boards first
- show_single_feed: the post page with its comments. On desktop this is where Comment on any post goes. No board shows it.
- chat_room opened from outside the inbox (doctor profile, group, patient, push): phone chat in a column
- chat_info page (only its sheets were done in batch 6)
- chat sub-pages: search, media gallery, forward picker, add members
- inbox sub-pages: archived, global search, new group, member search
- blocked users

## Phase 11: boards first
- consultation_from_ai, ai_form_upload, record (voice), webview

## Phase 12: review (dark, RTL, 900-1100px, Esc/Enter) + summary

## Skipped, with reason
- 14 direct showSnackBar: 7 have Undo/Retry actions the toast can't do; desktop theme already floats them; 4 are in unreachable screens
- current_doctor_patients, all_doctors_patients: only opened from YourPatientSection/AllPatientSection, used nowhere
- post_details: only opened from commented-out code
- chat_starred_messages_screen.dart: empty file
- consultation_details: already has DesktopConsultationDetailsPane
- achievements: full width already (no max width for its route)
- splash, welcome, onboarding, reset password, sign in, register: own layouts on purpose
- change password, email verification, contact us, about us: own desktop pages (AccountPages board), done

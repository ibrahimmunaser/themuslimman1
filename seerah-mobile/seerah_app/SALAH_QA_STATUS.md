# Salah QA status

Last updated: Dec 10, 2026 (clean-up pass: item 5 fixed, whole matrix re-run). Scope: Salah home, Salah Settings, and every screen they open.
Legend: PASS = verified, FAIL = found a defect (all fixed, see "Fixed"), TODO = come back to this, BLOCKED = can't be tested in this environment.

## Come back to these (TODO / BLOCKED)

| # | Item | Status | Why / what's needed |
|---|------|--------|---------------------|
| 1 | Live prayer alarm firing on the new build | TODO | Not seen yet. Asr (14:42) is the next chance. Leave the phone screen on and check that the call screen opens by itself. Earlier deliveries on Dec 6 and Dec 8 worked. |
| 2 | iOS on a real device or simulator | BLOCKED | Windows host, no Mac or Xcode. Only the iOS-only Settings rows are covered, in the Windows tests. |
| 3 | The other 14 languages and 16 other themes on a physical phone | TODO | Covered only by the test matrix. Phone checked in Indonesian + Black & Gold. Emulator checked in English. |
| 4 | Real-device check of every Android permission state | TODO | Overlay, full-screen intent, and exact-alarm toggles were checked on and off in tests. On devices, only the "on" state was seen. |
| 5 | Unused code and imports (39 analyzer warnings) | FIXED | Dead code and unused imports removed (including the old spotlight tour code in `app_tour.dart` and unused cards in `part_screen.dart`, `intro_screen.dart`, `quran_hub_screen.dart`). The lint-level notes (missing braces, `??`, final field) were fixed too. `flutter analyze` now reports **0 issues** for `lib` and `test`. |
| 6 | Qibla banner gradient (text on surface-to-accent gradient) | FIXED | Now uses the same `AppColors.bannerGradient` as the Quran banners, so its text reaches 4.5:1 in all 17 themes (`quran_audit_logic_test.dart`). |

## Automated results

| Check | Result |
|-------|--------|
| Full test suite without the matrix files (`flutter test`) | PASS, 501 tests (all four sections' logic, string and regression tests) |
| Analyzer | PASS, 0 issues (`lib` and `test`) |
| Render matrix, 15 languages x 17 themes (255 combos per case) | PASS, 0 findings in all 31 cases (re-run Dec 10 after the shared colour helper change) |

Matrix cases, all PASS (0 findings):
- Home: `home_normal`, `home_big_text`, `home_small_phone`, `home_banners`, `home_no_location`
- Settings: `settings_default`, `settings_all_off`, `settings_android_on`, `settings_android_off`, `settings_ios_authorized`, `settings_ios_notDetermined`, `settings_ios_denied`
- Incoming call: `incoming_fajr`, `incoming_dhuhr`, `incoming_asr`, `incoming_maghrib`, `incoming_isha`, `incoming_duha`, `incoming_qiyam`
- Other screens: `qibla`, `qibla_no_location`, `mosques_results`, `mosques_empty`, `mosques_error`, `mosques_no_location`, `hijri_calendar`, `athan_picker`, `app_guard`, `manual_city`, `manual_coordinates`, `privacy_policy`

Each combo is checked for exceptions, off-screen content, low contrast, RTL layout (ar, ur, fa) and leaked English.

## Device results

| Check | Device | Result |
|-------|--------|--------|
| Preview call screen is full screen (no tab bar, no blank strip) | Phone (Indonesian), emulator | PASS |
| Decline from the preview returns to Settings, app stays in front | Phone, emulator | PASS |
| Qiyam shows its own supporting line | Emulator | PASS |
| Hijri subtitle matches the other subtitles | Phone, emulator | PASS |
| Android rows (notifications, display over apps, full-screen, adhan sound) render | Phone, emulator | PASS |
| Release build keeps the beep sound (R8 shrinking fix) | Phone, emulator | PASS |
| "Next reminder" shows a time, not "None scheduled" | Phone, emulator | PASS |
| iOS | none | BLOCKED |

## Fixed (found failing, now passing, each has a regression test)

| Defect | Fix | Test |
|--------|-----|------|
| "Next reminder: None scheduled" while alarms were set. Release shrinking stripped the `seerah_beep` sound and scheduling threw. | `android/app/src/main/res/raw/keep.xml`. Follow-ups and the refresh reminder are scheduled best-effort, so the schedule is always saved. | `test/next_reminder_test.dart` |
| Qiyam reused Isha's supporting line | New line, translated into all 14 other languages | `test/salah_incoming_flow_test.dart` |
| Preview call screen showed the tab bar and a blank strip | Previews open on the root navigator | `test/salah_regression_test.dart` |
| A failed snooze or answer could leave the call screen stuck | Both are wrapped so the screen always closes. The "snoozed" message only shows if it worked. | `test/salah_incoming_flow_test.dart` |
| Hijri subtitle dimmer than other subtitles | Uses the same colour as the other subtitles | `test/salah_regression_test.dart` |
| Home countdown ring overflowed by 2px at 160% text in Chinese | Ring label scales down to fit | `test/salah_regression_test.dart` |

## How to re-run

- All tests: `flutter test`
- Matrix only: `flutter test test/salah_audit_matrix_test.dart`
- Narrow it with env vars: `AUDIT_CASE=settings_android_on`, `AUDIT_LANGS=en,ar,id`, `AUDIT_THEMES=0,5`, `AUDIT_SHOTS=0` (no screenshots)
- Summary of results: `python tool/summarize_audit.py [case ...]` (reads `build/audit_results/*.json`; screenshots in `build/audit_shots`)
- Harness: `test/support/salah_audit_harness.dart`
- Phone screenshot helper: `python tool/adb_shot.py NAME` (set `ANDROID_SERIAL` first)

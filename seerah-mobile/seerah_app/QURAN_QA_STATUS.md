# Quran QA status

Last updated: Dec 10, 2026 (clean-up pass: items 6, 7, 8, 11 fixed; whole matrix re-run). Scope: Quran hub, Quran text settings, surah reader, Juz reader, Full Quran, and every sheet or dialog they open.
Legend: PASS = verified, FIXED = defect found and fixed (with a test), TODO = come back to this, BLOCKED = can't be tested here.

## Come back to these (TODO / BLOCKED)

| # | Item | Status | Why / what's needed |
|---|------|--------|---------------------|
| 1 | iOS (device or simulator) | BLOCKED | Windows host, no Mac or Xcode. |
| 2 | Real audio (reciter playback, stop on leaving the page) | BLOCKED in tests | Plugins are mocked in the matrix. Not driven on a device in this pass. Needs a phone with sound and a network. |
| 3 | Tafsir on a device, 15 languages | BLOCKED/TODO | Needs network and, for ms/de/sw, ML Kit model downloads. Only the CDN editions were checked by script (see below). |
| 4 | Real Arabic glyphs in the test renders | BLOCKED | The test engine cannot draw the bundled colour font, and Scheherazade New is downloaded at run time. The matrix draws Arabic in Segoe UI instead, so Arabic layout is checked, the typeface is not. Typeface was checked on the emulator only (English UI). |
| 5 | The other 14 languages x 16 other themes on a physical phone | TODO | Covered by the render matrix only. Phone/emulator were checked in English. |
| 6 | Banner text on the surface-to-gold gradient | FIXED | New `AppColors.bannerGradient` / `bannerEnd`: the far end is pulled back toward the surface only as far as needed, so the dimmest banner line reaches 4.5:1 across the middle of the gradient. Used by the goal card, surah header, juz banner, verse popup and the Qibla banner. Icons on the far end use `readableOn`. `quran_audit_logic_test.dart` checks all 17 themes. |
| 7 | Dead code: `_buildContinueCard` and the `continueReading` string | FIXED (card). String kept | The card and its `_lastRead` field are gone. `continueReading` stays because the home-screen widget uses it. |
| 8 | Juz reader: no Retry button after a load error; language change while open does not reload | FIXED | Retry button (same look as the surah reader) and a reload when the Quran language changes. Matrix `quran_juz_reader_load_failed`; Retry seen working on the emulator (offline, then online). |
| 9 | Full Quran and Juz reader do not record reading time or sessions | TODO (product question) | Only the surah reader does. Verse counting works in all three. |
| 10 | Verse popup in Full Quran needs a 1.5 s hold and has no visible hint | TODO (UX) | Works, but not discoverable. |
| 11 | Surah reader app bar: title is cut ("Al-Ikhla...") once a verse is counted and the clear icon appears | FIXED | With five buttons on a screen under 480 dp wide the buttons use compact spacing. Matrix `quran_reader_counted_narrow` (360 dp) fails with "APP BAR TITLE CUT" without the fix and passes with it; the title shows whole on the 411 dp emulator. |
| 12 | Turkish "tafsir" edition on the CDN is the verse translation, not commentary | NOTE | The app's 80-character floor rejects it, so Turkish always falls back to translated English. Chinese entries for short verses are also rejected by the same floor. Works as designed; the floor is not script-aware. |
| 13 | Live Asr alarm check from the Salah list | TODO | Still open from `SALAH_QA_STATUS.md`. |

## Defects found and fixed

| # | Defect | Fix | Regression test |
|---|--------|-----|-----------------|
| 1 | Week row letters were English for most languages (and a mix of English and Urdu for Urdu) | `quranWeekdayLetters` in `quran_l10n.dart`; Urdu table | `quran_audit_logic_test.dart` (all 15 languages) and the matrix |
| 2 | Offline: a failed surah load threw an unhandled `HttpException` | `onError` in `surah_reader_screen.dart` `_setFuture` | matrix `quran_reader_load_failed` |
| 3 | Persian/Urdu popular-surah chips showed Latin names before the surah list loaded | Arabic names for all right-to-left languages in `quran_hub_screen.dart` | matrix `quran_hub_lists_offline` |
| 4 | Hub overflowed at 320 px wide with 1.3x text | "All Surahs" row uses `Expanded` + shorter period labels | matrix `quran_hub_small_big_text` |
| 5 | Many contrast failures across themes: hints, transliteration, counter text, week day numbers, surah/juz number badges, tab labels, segmented buttons, tafsir panel text in light themes, go-to-ayah error text | `AppColors.textReadable`, `AppColors.onGold`, new `AppColors.readableOn`, `readableErrorColor()` | matrix, all contrast checks |
| 6 | Goal card edit pencil invisible (gold on gold) and "Goal reached" low contrast | `onGold` / `textPrimary` | seen fixed on the emulator |
| 7 | Verse popup close icon white on gold | `onGold` | matrix screenshots |
| 8 | Clear-all phrase was English in 14 languages | `clearAllPhrase` translated, typed phrase matching | `quran_audit_logic_test.dart` |
| 9 | Hasanat count ignored the alef wasla (U+0671) | regex in `quran_progress_service.dart` | `quran_audit_logic_test.dart` |
| 10 | History older than 60 days dropped from the "All" totals | pruned days archived | `quran_audit_logic_test.dart` |
| 11 | Banner text 4.2:1 mid-gradient in 3 themes (come-back item 6) | `AppColors.bannerGradient` | `quran_audit_logic_test.dart` (17 themes) |
| 12 | `AppColors.readableOn` sent mid-tone backgrounds (luminance 0.18 to 0.4) to white, which could not reach 4.5:1 (found by the new icon test in ivory) | Picks whichever of black and white contrasts more | `quran_audit_logic_test.dart`, whole matrix re-run |
| 13 | Juz reader had no Retry and ignored a language change | Retry view; reload on language change | matrix `quran_juz_reader_load_failed` |
| 14 | Surah reader title cut with five app bar buttons on narrow phones | Compact button spacing under 480 dp | matrix `quran_reader_counted_narrow` |

## Automated results

| Check | Result |
|-------|--------|
| Full test suite without the matrix files (`flutter test`) | PASS, 501 tests |
| Analyzer | PASS, 0 issues |
| Render matrix `test/quran_audit_matrix_test.dart`, 33 cases x 15 languages x 17 themes (255 combos each), re-run Dec 10 | PASS, 0 real findings. Remaining reports (543 combos in 3 cases) are the checker false positives below. |
| Tafsir CDN editions (`tool/check_tafsir_editions.py`) | 11 editions exist; individual verses 404 for ru, bn, fr, es, hi, zh. The app falls back to translated English. |

Matrix cases:
- Hub: `quran_hub_new`, `_progress`, `_small_big_text`, `_by_juz`, `_lists_offline`, `_saved_verses`, `_saved_empty`, `_edit_goal`
- Text settings: `quran_text_settings`, `quran_text_settings_small`
- Surah reader: `quran_reader_stacked`, `_side_by_side`, `_fatihah`, `_surah_with_bismillah`, `_verse_mode`, `_verse_mode_big_text`, `_tafsir_open`, `_counted_verse`, `_go_to_ayah`, `_go_to_ayah_invalid`, `_clear_chapter_dialog`, `_load_failed`, `_text_settings`
- Juz reader: `quran_juz_reader`, `quran_juz_reader_load_failed` (new)
- Surah reader, narrow phone (new): `quran_reader_counted_narrow`
- Full Quran: `quran_full`, `_selected`, `_surah_list`, `_go_to_ayah`, `_clear_all_dialog`, `_verse_popup`, `_big_text`

Each combo is checked for exceptions, off-screen content, low contrast, RTL layout (ar, ur, fa), leaked English, wrong week letters, and the expected text for the state.

Known checker false positives (looked at, not defects):
- `quran_full_surah_list`: "RTL-ALIGN" on text of the page behind the sheet.
- `quran_full_clear_all_dialog`: hint text measured against the black phrase box.
- `quran_full_verse_popup`: the header sits on a gradient; the checker reads it as 1.0:1. By hand it is 10 to 17:1 at the left, and the close icon is 6 to 11:1 on the gold end.

## Device results (Android emulator, Pixel 9 API, release build, English)

| Check | Result |
|-------|--------|
| Quran tab opens; week row, stats, quick access render | PASS |
| Surah reader opens from a chip; Arabic, transliteration, translation, tafsir row render | PASS |
| Tap verse number: "+300 hasanat", hub shows 1 of 10, 300 hasanat, today ticked | PASS |
| Recently read chip appears; progress survives closing and reopening the app | PASS |
| Goal edit pencil visible after the fix | PASS |
| Dec 10, Arabic + ivory theme: goal card with the new banner gradient, pencil visible | PASS |
| Dec 10: Juz 8 offline shows the error with Retry; back online, Retry loads the juz and its banner | PASS |
| Dec 10: Al-Ikhlas with a counted verse (5 app bar buttons): title shows whole | PASS |
| Physical phone (Galaxy S24 Ultra) | Not driven this pass |
| iOS | BLOCKED |

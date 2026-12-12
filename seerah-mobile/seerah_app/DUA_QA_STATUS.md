# Dua QA status

Last updated: Dec 10, 2026 (clean-up pass: items 8 (partly), 9, 10 fixed; whole matrix re-run). Scope: Dua tab home, search, Dua for Myself (topics, guided walk, everything walk, settings), For Loved Ones (people, reminders, the "Make dua now" card), Duas & Dhikr (sections, categories, subcategories, entry reader), Names of Allah (list, search, detail), Tasbeeh (counter, goal sheet, custom goal, dhikr sheet, reset, undo), the Dua feature intro, and every sheet or dialog they open.
Legend: PASS = verified, FIXED = defect found and fixed (with a test), TODO = come back to this, BLOCKED = can't be tested here, NOTE = works as written, worth knowing.

## Come back to these (TODO / BLOCKED)

| # | Item | Status | Why / what's needed |
|---|------|--------|---------------------|
| 1 | iOS (device or simulator) | BLOCKED | Windows host, no Mac or Xcode. |
| 2 | The other 14 languages on a physical phone | TODO | Phone not driven this pass. The emulator was driven in English, Arabic and Bengali; the other 12 are covered by the render matrix only. |
| 3 | Real glyphs in the test renders | BLOCKED | The test engine has no Bengali, Hindi or Chinese font, so some app bar titles draw as boxes in the matrix screenshots. On the emulator the same Bengali screens draw correctly. Layout is checked in the matrix, typeface on the emulator. |
| 4 | Mark as read cannot be undone | TODO (product question) | `Mark as read` only adds. There is no way to un-mark an entry. |
| 5 | The tap count on a repeating entry (for example "33 times") is not saved | TODO (product question) | It lives in the reader page only and resets when you leave. Tasbeeh is the saved counter. |
| 6 | Own-words dua for yourself does not count toward Today's heart | TODO (product question) | Only the guided and everything walks do. |
| 7 | Two transliteration preferences exist (dua library and Salah) | NOTE | They are separate settings. |
| 8 | Dead code: `DuaMyselfEverythingScreen` entry points and the `hideAmeen*` helpers | PARTLY FIXED | The `hideAmeen` / `hideGuidedAmeen` helpers and their two keys are removed. `DuaMyselfEverythingScreen` is kept on purpose: it is the single-page version of the "everything" walk, the matrix renders it (`dua_myself_everything_page`), and removing a whole screen is your call (wire it up or delete it). The live walk is `openDuaForYourselfEverything`. |
| 9 | `needs_healing` appears twice in the "everything" walk | FIXED | `duaMyselfEverythingItems()` shows each entry once. Feeling sick and Health share the healing du'a; the feeling's heading is kept. Tests in `dua_myself_test.dart`. |
| 10 | `loadDuaPeople`: one malformed saved person drops the whole list | FIXED | A person that cannot be read is skipped, the rest stay. `givePeopleTheirOwnDuaMode` (the migration) no longer throws on a bad item either. Test in `dua_audit_logic_test.dart`. |
| 11 | `setGoal` resets the current count | NOTE | Intended: a new goal starts a new round. The reset dialog is not shown. |
| 12 | Narrator names stay in Latin script inside non-Latin citations (for example "narrated by Hudhayfah" written in Arabic or Urdu around a Latin name) | TODO (content) | The book names and gradings are translated; narrator names are not. |
| 13 | Indonesian "Wudu" | NOTE | Matches KBBI. Some readers expect "Wudhu". |
| 14 | Live Asr alarm check from the Salah list | TODO | Still open from `SALAH_QA_STATUS.md`. |
| 15 | Morning adhkar (new): 18 items, Arabic recordings play the stated number of times | PASS (automated + phone) | `DuaMorningAdhkarScreen`, opened from the new Morning adhkar card on Du'a for Myself. Data: `tool/adhkar/morning_adhkar.json` -> `morning_adhkar.dart`. 21 clips (the non-Quran items) in `assets/audio/adhkar/`, voice from ElevenLabs, each transcribed back and compared to its text (1.00 word match). The four Quran items (Ayat al-Kursi, Al-Ikhlas, Al-Falaq, An-Nas) stream Mishary Alafasy's recitation from the same islamic.network CDN the Quran section uses, verse by verse, instead of a bundled clip. Tests: `dua_morning_adhkar_test.dart`, matrix `dua_morning_adhkar*`, `dua_for_yourself*`. Verified live on a connected Galaxy S24 Ultra: visuals and audio both correct. |
| 16 | Morning adhkar: tashkeel and tajweed of the recitation | PASS | Resolved by switching the four Quran items to the official `quran-uthmani` text (same source as the Quran section) and to the app's own Mishary Alafasy audio, rather than an AI voice. The speech-to-text check for the other 21 items proves the words, not the vowel marks; a human reciter's file can still replace any of those, same name in `assets/audio/adhkar/`. |
| 17 | Morning adhkar: counts for the two items with two narrations (Tahlil 1x or 10x, tasbih 100x) | NOTE | Each wording is its own card part with its own count. Headings, labels and the intro are translated in 15 languages; the du'a text itself is also translated (see row 20). |
| 18 | Morning adhkar: the 100x parts play for several minutes | NOTE | Stop button on each part; leaving the page stops the audio. When a part finishes on its own, the next one starts and scrolls into view until the last. Verified on a physical phone. |
| 19 | Morning adhkar: the four Quran passages look and sound like the Quran section | PASS (phone) | `_QuranPassage` in `dua_morning_adhkar_screen.dart`: a gold-bordered card, one numbered circular badge per verse, Arabic in the reader's own Quran font and text-size preference (`quranTextStyle`/`watchQuranReadingMetrics`), with the bismillah on its own centered line above the card, mirroring `surah_reader_screen.dart`. Audio is the same CDN-streamed Mishary Alafasy recitation as the Quran section, played verse by verse each repeat round. Requires network connectivity on the device (streamed, not bundled). |
| 20 | Morning adhkar: written and spoken translation in the app language | PASS (automated; phone pending) | Every part has a translation in the 14 non-Arabic app languages (`part.translations` in `tool/adhkar/morning_adhkar.json`): the supplications are written in `tool/adhkar/tr_part1.py`/`tr_part2.py`, the four Quran passages are the published alquran.cloud translations (`add_translations.py`). It is shown under the Arabic panel. Each translation also has a bundled ElevenLabs clip, `assets/audio/adhkar/<lang>/<id>.mp3` (350 clips, about 52 MB; `generate_translation_audio.py`; `eleven_multilingual_v2` for 10 languages, `eleven_v3` for sw/ur/bn/fa), each transcribed back and compared with its text. An Arabic app has no translation (Arabic is the original). A test checks every translation, its clip and its manifest text. |
| 21 | Morning adhkar settings: three switches (play Arabic, show the app language, play the app language) | PASS (automated; phone pending) | `DuaMorningAdhkarSettingsScreen` (tune icon in the Morning adhkar app bar), saved with `adhkar_prefs.dart`. The Arabic text itself is always shown -- it is the original, not a setting. The two app-language labels name the language in that language (for example "Tampilkan zikir dalam bahasa Indonesia"). Defaults: Arabic played, translation shown, translation not played. Each repeat plays the Arabic, then the translation. With no audio switched on, Listen explains where to turn it on. An Arabic app shows only the one Arabic switch (play). Matrix cases `dua_morning_adhkar*` (including `dua_morning_adhkar_settings`). |
| 22 | Morning adhkar: the non-Quran clips match the Quran's loudness | PASS | `tool/adhkar/normalize_adhkar_audio.py` brings every clip (Arabic and translations) to about -17 LUFS; the streamed Quran measures about -16. Short peaky clips get light compression or a gain with a limiter. |
| 23 | Morning adhkar: the Quran passages are only ever recited in Arabic, never in a translation language | PASS | `AdhkarAudioController._sources` never adds a translation clip for a part where `quran` is true, regardless of the Play translation setting. The written translation under the Arabic is unaffected -- only the spoken audio is Arabic-only. With the Arabic recitation switched off and no other audio chosen, a Quran item's Listen plays nothing (consistent with every other item). |

## Defects found and fixed

| # | Defect | Fix | Regression test |
|---|--------|-----|-----------------|
| 1 | Dua feature intro was English in every language | Phrases added in `salah_phrases_extra.dart` | matrix `dua_feature_intro`, `dua_audit_logic_test.dart` (key audit) |
| 2 | `repetitionSource` (for example "Sahih Muslim 597") was never localized | `localizeDuaSource` used in `dua_entry_detail_screen.dart` | matrix `dua_entry_*` |
| 3 | Latin hadith citations shown in non-Latin languages | Book names per language in `dua_citation.dart` | `dua_audit_logic_test.dart` (citations) |
| 4 | Composite citations and gradings half-translated ("Musnad Ahmad", "graded Sahih by al-Albani", "An-Nasa'i", "al-Kubra", "Abu Dawud", "Ibn Majah") | `_bareNames` and `_gradings` in `dua_citation.dart`, with a lookbehind so "Sunan ..." titles are not doubled | `dua_audit_logic_test.dart` |
| 5 | Small text below 4.5:1 on many screens and themes (hints, source lines, section labels, search hint) | `AppColors.textReadable` across the dua_library screens and widgets | matrix, all contrast checks |
| 6 | Black text on dark-gold buttons ("Make dua now", intro) | `AppColors.onGold` | matrix contrast |
| 7 | Dua card source line low contrast | `readableOn` | matrix contrast |
| 8 | "NEW" badge on the intro at 4.1 to 4.4:1 in 6 accent themes | `readableOn(goldFaded over background, gold)` | matrix `dua_feature_intro*` |
| 9 | Tasbeeh dhikr sheet: selected row's transliteration at 4.05 to 4.4:1 | `readableOn` against the selected tint | matrix `dua_tasbeeh_dhikr_sheet` |
| 10 | Custom goal field rejected digits of the user's language (Arabic-Indic, Persian, Devanagari, Bengali) | `AsciiDigitsFormatter` in `tasbeeh_screen.dart` | `dua_regression_widget_test.dart`, `dua_audit_logic_test.dart` |
| 11 | Custom goal field opened with the old goal not selected, so typing "12" gave "3312" (found on the emulator) | The current goal is selected on open | `dua_regression_widget_test.dart`; verified on the emulator |
| 12 | Names of Allah: a search with no match left a blank page (found on the emulator; the old matrix check passed it by mistake because the banner text counted as a message) | Empty-state message, translated in 14 languages (`No names match your search.`), key `names-search-empty`; matrix check now requires it | `dua_regression_widget_test.dart` (en, ar, fr, bn), matrix `dua_names_search_none`; verified on the emulator |
| 13 | French taxonomy label "Guidance" was English | "Direction" in `dua_taxonomy_strings.dart` | `dua_audit_logic_test.dart` |
| 14 | Malay "Back" was "belakang" (the place, not the button) | "Kembali" in `assets/i18n/ms.json` | `dua_audit_logic_test.dart` |
| 15 | Bengali "Back" was a transliteration ("ব্যাক") | "পেছনে" in `assets/i18n/bn.json` | `dua_audit_logic_test.dart` |
| 16 | The "everything" walk read the healing du'a twice | One page per entry; the feeling's heading wins | `dua_myself_test.dart` |
| 17 | One unreadable saved person emptied the whole loved-ones list | Skip that person only (also in the dua-mode migration) | `dua_audit_logic_test.dart` |
| 18 | Unused `hideAmeen` / `hideGuidedAmeen` settings helpers | Removed | analyzer, `dua_myself_test.dart` |

## Automated results

| Check | Result |
|-------|--------|
| Full test suite without the matrix files (`flutter test`) | PASS, 501 tests (Dec 10) |
| Analyzer | PASS, 0 issues for `lib` and `test` (Dec 10; the older infos and warnings are cleaned up) |
| Static and logic tests `test/dua_audit_logic_test.dart` | PASS, 44 tests: string coverage in 15 languages (literals, `t`/`tv` keys, taxonomy, citations), content integrity, tasbeeh counter, custom goal, favorites, read state, loved ones |
| Widget regression tests `test/dua_regression_widget_test.dart` | PASS, 6 tests |
| Render matrix `test/dua_audit_matrix_test.dart`, 61 cases x 15 languages x 17 themes (255 combos each, 15,555 total) | PASS, 0 findings. Re-run Dec 10 (without screenshots) after the shared colour helper change. |

Matrix cases:
- Intro and home: `dua_feature_intro`, `_small_big_text`; `dua_home`, `_favorites`, `_small_big_text`
- Search: `dua_search_empty`, `_results`, `_localized_query`, `_none`
- Dua for Myself: `dua_for_yourself`, `_small_big_text`, `dua_myself_feelings`, `dua_own_words`, `dua_guided`, `_small_big_text`, `dua_myself_everything_page`, `dua_myself_settings`, `_saved`, `_small_big_text`
- Loved ones: `dua_reminders_empty`, `_people`, `_add_person_dialog`, `_small_big_text`; `dua_card_loved_ones`, `_no_people`, `_own_words`; `dua_card_self`, `_small_big_text`
- Duas & Dhikr: `dua_sections`, `dua_section_categories`, `dua_category`, `dua_subcategory_entries`, `dua_subcategory_coming_soon`, `dua_entry_single`, `_several`, `_repeating_tapped`, `_menu_open`, `_favorited_menu`, `_names_in_dua`, `_small_big_text`
- Names of Allah: `dua_names_list`, `_small_big_text`, `dua_names_search_hit`, `dua_names_search_none`, `dua_name_detail`, `_small`, `_with_duas`
- Tasbeeh: `dua_tasbeeh_new`, `_tapped_3`, `_mid`, `_complete`, `_huge_count`, `_no_limit`, `_undo`, `_reset_dialog`, `_goal_sheet`, `_custom_dialog`, `_custom_goal_set`, `_dhikr_sheet`, `_pick_other_dhikr`, `_small_big_text`

Each combo is checked for exceptions, off-screen or clipped content, low contrast, RTL layout (ar, ur, fa), leaked English, and the expected text and controls for the state.

Checker allowances (looked at, not defects): text that is the same in English and in the other language on purpose. These are Latin transliterations of Arabic, the names of Allah, hadith-book citations with their numbers, and the words "Dua" (Turkish, Swahili), "Wudu" (Indonesian), "Protection", "Gratitude" and "1 minute" (French), "Subhanallah." and "Alhamdulillah." (Swahili). Disabled controls, the "Ameen" heart word, numerals on name badges, and the selected "Mother" chip are skipped for contrast because they sit on a different surface than the checker measures.

## Device results (Android emulator, release build, Pixel-class 1080x2424)

| Check | Result |
|-------|--------|
| Dua tab opens; five cards render; search field | PASS |
| Tasbeeh: 5 taps count 1 to 5, Undo gives 4, goal ring and beads follow | PASS |
| Tasbeeh count survives force-stop and relaunch | PASS |
| Tasbeeh goal sheet and custom goal dialog | PASS (after fix 11) |
| Duas & Dhikr to Sleep & Waking to Before sleeping: entry renders, menu offers Add / Remove from favorites | PASS |
| Favorite shows in "Favorites" on the Dua home and survives force-stop | PASS |
| Names of Allah list; search with no match | PASS (after fix 12) |
| Today's heart sheet from the top-right heart | PASS |
| Arabic: Dua home and Names render right-to-left, Arabic-Indic digits on badges | PASS |
| Bengali: Dua home and For Loved Ones render with real glyphs; reminders card and "Make dua now" button readable | PASS |
| Language switch back to English | PASS |
| Physical phone (Galaxy S24 Ultra) | Not driven this pass |
| iOS | BLOCKED |

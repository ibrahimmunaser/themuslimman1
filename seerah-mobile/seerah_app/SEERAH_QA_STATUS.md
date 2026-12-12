# Seerah QA status

Last updated: Dec 10, 2026. Scope: the Seerah tab and every screen or flow it opens: welcome intro, hub, lessons list, part screen (Watch, Listen, Read, Visuals, Flashcards, Quiz), Prophet facts, resources, reference library (all 9 sections), progress, quiz history, certificate, profiles, landing and pricing paywalls, locked-part prompts.
Legend: PASS = verified, FIXED = defect found and fixed (with a test), TODO = come back to this, BLOCKED = can't be tested here, NOTE = works as written, worth knowing.

## Come back to these (TODO / BLOCKED)

| # | Item | Status | Why / what's needed |
|---|------|--------|---------------------|
| 1 | iOS (device or simulator) | BLOCKED | Windows host, no Mac or Xcode. `BackIcon` / `ForwardChevronIcon` iOS glyph branches are covered only by code review. |
| 2 | Real purchase, restore, renewal, refund | BLOCKED | Needs Play Store / App Store sandbox accounts. Covered only with fakes (`FakeIap` in the matrix). On the emulator the store is unavailable, so both plan prices show as grey placeholder blocks (loading/unavailable state, seen working). |
| 3 | Populated slides / infographics / mind-map decks | BLOCKED (partly emulator-verified) | They load network images, which the test engine cannot fetch. Slides "Detailed" deck was seen rendering on the emulator (part 15). Infographics and mind map were not driven on the device. |
| 4 | Video and audio playback in tests | BLOCKED in tests | Emulator: video starts (00:05 and counting, pause button, fullscreen button), audio screen renders with speed chips. Audio focus is requested on play and abandoned on leaving the screen (adb `dumpsys audio`). Emulator media session reports a Bluetooth error, which is an emulator artifact. Real sound and lock-screen controls were not heard or seen. |
| 5 | Parts 1-14 and 16-100 content on a device | TODO | Guest build only unlocks part 15 (`AppConstants.kFreePartNumber`). Paid content is covered by the matrix with fixtures, not with real server data. |
| 6 | The other 12 languages on a phone | TODO | The emulator was driven in English and Arabic (dark and an ivory light theme). The rest are covered by the render matrix only. The physical phone was not used this pass. |
| 7 | Native-speaker review of translations | TODO | About 130 short labels were reviewed by hand. The roughly 5,600 other pack strings are checked for presence, script and leaks, not for accuracy. |
| 8 | Real glyphs in test renders | BLOCKED | Test engine has no Bengali, Hindi or Chinese font (boxes in screenshots) and `RichText` without a theme font (for example `SubscriptionLegalText`) draws as blocks. Layout is checked in the matrix, typeface on the emulator. |
| 9 | Account tab English leftovers (`faqAPayment`, `lifetimeAccess`, `cancelsOn`, `renewsOn`, `billedViaPlayStore`, `billedViaAppStore`) | FIXED | The leftover was wider than first noted: 11 languages (ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa) showed these six lines in English; only en, ar, fr and id had them. Added to the 11 packs (`tool/add_account_billing_i18n.py`). Test: `seerah_audit_strings_test.dart` (15 languages, `{date}` kept, no English words in non-Latin scripts). Wording should still get a native-speaker read (item 7). |
| 10 | Intro tour (`_TourAsk` in `intro_screen.dart`) is hardcoded English in every language | NOT A BUG | The literals go through the phrase tables, which already have all 14 translations ("Watch the tour?", "Watch", "Skip", "App tour" and the two descriptions). Now covered by a test so it stays that way. |
| 11 | Paywall wording: the locked-part screen and the "continue the course" card used to say "monthly subscription" while the paywall sells Lifetime first | FIXED, confirm | See defect 12-14. The locked-part screen is now neutral ("choose a plan"); the card quotes the lifetime price. Confirm this is the wording you want. |
| 11b | The website pricing pages (`app/pricing`, Stripe country pricing) | TODO | Not audited. This report covers the mobile app only. |
| 11c | Unused strings that still contradict the offer (`faqMonthlyVsLifetimeA` says "New purchases are lifetime only", `refundInstantCancel` says "One-time payment" for every plan) | FIXED | Removed from `app_strings.dart` and all 13 packs. A test asserts they stay gone. |
| 11d | `unlockFullAccessBody` / `unlockFullAccessBodyPlain` (the "continue the course" card copy) are now unused | NOTE | The only widget that showed them (`_ContinueCTA`) was dead code and is removed, so no screen shows this card today. Copy is correct (one-time, lifetime price). If you want that card back it needs to be wired in; the guard test makes sure it gets the lifetime price. |
| 12 | Dead code in `part_screen.dart` (`_SectionLabel`, `_AssetHero`, `_AssetCard`, `_ContinueCTA`, `_UpNextCard`) and unused imports in `seerah_hub_screen.dart`, `flashcards_tab.dart`, `quiz_tab.dart` | FIXED | Removed, with the other unused code and imports in the app. `flutter analyze` is at 0 issues. |
| 13 | Latin names in zh / fa / ur lineage lines and in Latin-script languages | NOTE | Proper nouns, kept on purpose. |
| 14 | Selected `FilterChip` fill is not visible to the contrast checker | NOTE | Checked by eye in screenshots. "All" chip contrast is skipped in the checker for the same reason. |
| 15 | `dart format` was run on whole folders earlier in the session and rewrote unrelated files | NOTE | Format-only churn in `lib/core` and `test`; not reversible. Check the diff before committing. |

## Defects found and fixed

| # | Defect | Fix | Regression test |
|---|--------|-----|-----------------|
| 1 | Resources: badge text overflowed its pill in long languages | Max width 84 with ellipsis (`resources_screen.dart`) | matrix `seerah_resources_*` |
| 2 | Reference detail: tags overflowed; subtitle on the coloured header was low contrast; fa/ur lineage lines fell back to Latin; timeline line drew on the wrong side in RTL; search ignored the language | Tag max width, `textOn` subtitle, Arabic chain fallback, `PositionedDirectional`, localized search (`reference_detail_screen.dart`) | matrix `seerah_reference_*`, `seerah_audit_strings_test.dart` |
| 3 | Chinese pack: two names untranslated | `zh.json` | `seerah_audit_strings_test.dart` |
| 4 | Video "Fullscreen" / "Exit fullscreen" were English in 12 languages | New `fullscreen` / `exitFullscreen` keys in 12 packs and `app_strings.dart` (`tool/add_fullscreen_i18n.py`) | `seerah_audit_strings_test.dart` (each language ensured in the loop) |
| 5 | Profiles grid: tiles overflowed at large text and in long languages | Fixed-extent grid (`mainAxisExtent`, scaled for text size 1.5) | matrix `seerah_profiles_*` |
| 6 | Pricing and landing: trust badges, "What's included" header and plan badge overflowed | `Flexible` wraps in `pricing_screen.dart`, `landing_screen.dart` | matrix `seerah_pricing_*`, `seerah_landing_*` |
| 7 | Small muted text under 4.5:1 across Seerah screens and themes (legal text, UI kit, nav labels, 23 further files) | `AppColors.textReadable`, `goldText` on the selected nav label, `readableOn` / `textOn` for text on accent fills | all matrix contrast checks |
| 8 | Read, Prophet facts, Video, Audio and Flashcards tabs: overflow and contrast problems in long languages and some themes | Wrap rows, constrained badges, readable colours | matrix `seerah_tab_*`, `seerah_prophet_facts` |
| 9 | Flashcards: the "ANSWER" label had low contrast on the flipped card | Readable colour | matrix `seerah_tab_flashcards_flipped` |
| 10 | Flashcards (found on the emulator): the "Hard" level chip dropped to a second line on a normal 411 dp phone because the level chips and the card count each got half the row | `flex: 4` for the chips, `flex: 1` for the count (`flashcards_tab.dart`) | matrix `seerah_tab_flashcards*` re-run, 0 findings. Not yet re-checked on the device. |
| 11 | Part screen, progress screen, part card: contrast and overflow items found in the first pass | See `part_screen.dart`, `progress_screen.dart`, `part_card.dart` | matrix `seerah_part_*`, `seerah_progress_*` |
| 12 | Reported by the owner: Indonesian customers saw the MONTHLY store price (Rp 18.000) described as a one-time payment ("sekali bayar") on the "Continue the full course" card. The card read the monthly product, while 12 language packs described a one-time (lifetime) payment | The card now read the lifetime product (`part_screen.dart`, `_ContinueCTA`; that unreferenced widget was deleted in the Dec 10 clean-up). English, Arabic and French copy (`app_strings.dart`) now say "one time" like the 12 packs. In the current source this card is no longer on screen (the part hub was redesigned and the widget is unreferenced), so the store build that showed it is older than this code | `seerah_audit_strings_test.dart`: "lifetime price says one-time, never monthly" (15 languages) and "copy that says one time is fed the lifetime price" (source check) |
| 13 | Locked-part screen (`requiresFullAccessBody`) told customers a monthly subscription was required, and the French pack said "accès à vie" | Neutral "choose a plan" wording in all 15 languages | same test; matrix `seerah_part_locked_*` re-run, 0 findings |
| 14 | Plan names that were literal renderings: de "Lebensdauer", es "Vida", fr "Durée de vie", ru "Продолжительность жизни", zh "寿命", fa "طول عمر", hi Monthly "महीने के". Also Indonesian: "Anda memiliki pembelian {n} yang tertunda", "semua bagian {parts} di era {eras}", "Akses penuh tidak terkunci", and unlockAllPartsBody said "seumur hidup" where English did not | Corrected in the packs (`tool/fix_price_i18n.py`) | `seerah_audit_strings_test.dart`: "plan names are real words" |

## Automated results

| Check | Result |
|-------|--------|
| Full test suite without the matrix files | PASS, 501 tests (includes the Salah, Quran, Dua suites) |
| Analyzer | PASS, 0 issues for `lib` and `test` (Dec 10 clean-up) |
| `test/seerah_audit_logic_test.dart` | PASS, 21 tests: part catalog, free-part rule, `ProgressState`, guest progress (local only), signed-in progress (server sync, quiz answers sent for re-grading, offline failure), `ForwardChevronIcon` mirroring |
| `test/seerah_audit_strings_test.dart` | PASS, 19 tests (3 price-copy tests, plus 2 on Dec 10: Account billing lines in 15 languages, intro-tour phrases): Seerah strings present and localized in 15 languages, no English leaks, new keys |
| Render matrix `test/seerah_audit_matrix_test.dart`, 87 cases x 15 languages x 17 themes (22,185 combinations) | PASS, 0 findings. Re-run in full on Dec 10 after the clean-up and the shared colour helper change (all four sections, 212 cases, 54,060 combinations). Checks per combination: overflow, clipping, RTL alignment, contrast (4.5:1 text), English leaks, empty text, error widgets. |

Matrix cases:
- Hub, lessons: `seerah_hub_guest`, `_signed_in`, `_paid_progress`, `_small_large_text`; `seerah_lessons_guest`, `_paid_progress`, `_paid_complete`, `_search_hit`, `_search_none`, `_small_large_text`
- Part: `seerah_part_free_guest`, `_locked_guest`, `_locked_signed_in`, `_paid_assets`, `_paid_no_assets`, `_100_paid`, `_paid_small_large_text`
- Tabs: `seerah_tab_video_none`, `_audio_small_large_text`, `_audio_unreachable`, `_read_briefing`, `_read_studyguide`, `_read_empty`, `_read_small_large_text`, `_flashcards`, `_flashcards_flipped`, `_flashcards_empty`, `_flashcards_small_large_text`, `_quiz`, `_quiz_option_selected`, `_quiz_correct_revealed`, `_quiz_wrong_revealed`, `_quiz_results_pass`, `_quiz_results_fail`, `_quiz_empty`, `_quiz_small_large_text`, `_slides_empty`, `_infographics_empty`; `seerah_tab_visuals_*`, `seerah_prophet_facts`
- Resources, reference: `seerah_resources_guest`, `_paid`, `_small_large_text`; `seerah_reference_list` and one case for each of the 9 sections (battles, family-household, important-terms, key-people, miracles, places-maps, timeline, tribes-lineage), plus small/large text variants
- Progress, history, certificate, profiles: `seerah_progress_guest`, `_signed_in`, `_paid_mid`, `_paid_full`, `_small_large_text`; `seerah_quiz_history_*`; `seerah_certificate_*`; `seerah_profiles_single`, `_three`, `_small_large_text`
- Paywalls and welcome: `seerah_landing_loading`, `_ready`, `_partial`, `_unavailable`, `_paid`, `_small_large_text`; `seerah_pricing_*` (same states plus `_signed_in`); `seerah_welcome_ready`, `_small_large_text`

Checker allowances: de "Briefing" and "Expedition", the tribes-lineage "→" lines, and the fixture names "QA One / Two / Three" are allowed as non-leaks. Language names in their own script are allowed.

## Device results (Android emulator-5554, release build, 1080x2424)

Languages: English, Arabic. Themes: Black & Gold, Ivory & Forest (light). Guest account.

| Check | Expected | Actual | Result |
|-------|----------|--------|--------|
| Seerah tab, welcome intro | Headline, three feature rows, "Watch the First Revelation - Free", "Start Full Course", "Sign in" | As expected | PASS |
| Free part CTA | Opens part 15 hub with six tiles, "Get the full course" bar | As expected | PASS |
| Read, Briefing | Real notes render; Briefing / Key Facts switch; "Jump to section" | As expected | PASS |
| Flashcards | Level chips, count, 1/13, flip card, Prev / Next | Works. "Hard" chip wrapped under the others and the count floated mid-row | FIXED (see defect 10); re-checked on the emulator Dec 10 in Arabic (ivory): chips and card count share one row. PASS |
| Quiz | Question 1 of 14, four options, Submit disabled until selected | As expected | PASS |
| Visuals, Slides | Slide deck with Presented / Detailed / Key Facts, Prev / Next | Detailed deck renders and navigates | PASS |
| Listen | Player, 00:00 / 07:53, speed chips | Renders. Real sound not heard | PASS (render) / BLOCKED (sound) |
| Watch | Poster, play starts, time advances, fullscreen button | Plays, 00:05 counting | PASS |
| Leave Listen screen | Audio stops and focus is released | Focus abandoned in `dumpsys audio` after back | PASS |
| "Get the full course" | Opens the landing paywall; "Get Lifetime Access" default, Monthly option, legal text, Restore, Sign in | As expected. Prices are placeholders (store unavailable on the emulator) | PASS / BLOCKED (real prices) |
| Account, language sheet | 15 languages, tick on the current one | As expected | PASS |
| Arabic: whole Seerah flow | RTL layout, mirrored tab bar, back arrow right, forward chevron left, Arabic content for lessons and quiz, progress bar fills from the right | As expected. The first look at the CTA chevron seemed wrong; a pixel-level zoom showed it correctly points left. No change made | PASS |
| Light theme (Ivory & Forest) in Arabic | Readable text, gold/green buttons, quiz options | As expected | PASS |
| iOS | Same flows | Not run | BLOCKED |

## Expected behavior and ambiguities noted

- Guests can open only part 15; every other part shows a locked prompt that leads to the landing paywall (not-signed-in) or `/pricing` (signed-in without access). Tested in the matrix (`seerah_part_locked_*`) and in the logic tests.
- Progress is stored locally for guests and synced to the server for signed-in users; quiz answers are sent so the server can re-grade. A failed sync keeps the local copy and shows no crash (tested offline).
- Audio and video stop when the screen is left; no background playback was found. Playback position is not saved between visits (NOTE, not specified anywhere).
- Ambiguity: wording of the paywall legal line (TODO 11).

## Reproduction steps for fixed defects

1. Flashcards chip wrap (defect 10): open any phone around 411 dp wide, Seerah > Watch the First Revelation - Free > Flashcards. Before the fix "Hard" sat on a second line with "13 cards" floating next to it. Now the three chips share a row.
2. Fullscreen label (defect 4): set the language to any of de, es, id, ms, ru, tr, sw, hi, bn, ur, fa, zh; open a part with video; the fullscreen button's tooltip was English.
3. Profiles overflow (defect 5): the profiles screen (`/profiles`) with three profiles at font scale 1.3 in a long language; tiles showed a 6.8 px overflow.
4. Contrast defects (7-9): switch to any of the 17 themes and open the screen; small grey labels were below 4.5:1. The matrix prints the exact element, ratio and theme.

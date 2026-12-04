# Translation audit: check coverage

Static audit of `seerah-mobile/seerah_app` for 15 languages (en, ar, fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa). Nothing in the app was modified or run. "Passed" = the check was executed and found nothing; "Failed (n)" = executed, n hits (see `findings.md`); "Blocked" = could not be executed, with the reason.

## How to re-run

From `qa-crawl/translations/scripts` (Python 3, no dependencies; every script writes UTF-8 files, never Arabic/Bengali to the console):

```
python extract.py        # parses the Dart tables + JSON packs  -> work/data.json, work/extract_report.txt
python checks.py         # per key/language checks              -> work/issues*.txt/json, work/summary.txt, ../string-inventory.json
python usage.py          # t()/tv()/tq() usage, dead keys       -> work/usage.txt/json
python fallback_live.py  # live keys that show English          -> work/fallback_live.txt
python literals.py       # hard-coded literals in lib/          -> work/literals*.txt/json
python literals_view.py  #   screens-only view                  -> work/literals_screens.txt
python layout_rtl.py     # physical left/right, arrows          -> work/layout_rtl.txt/json
python layout_compact.py #   file:line lists                    -> work/layout_compact.txt
python mt_artifacts.py   # leaked tokens, added punctuation     -> work/mt_artifacts.txt/json
python numerals.py       # digit-rewrite side effects           -> work/numerals.txt/json
python review_dump.py    # side-by-side dump for reading        -> work/review_app.txt, review_salah.txt, review_quran.txt
python build_report.py   # tables + findings_body.md            -> ../findings.md
```

Helpers: `dartlit.py` (Dart literal tokenizer/parser), `units.py` (fallback-chain resolver mirroring `t()`/`tv()`/`tq()`/`locField`/`DuaEntry.textFor`), `show.py`, `compact.py`, `dump_missing.py`, `ref_missing.py`, `length_top.py`, `peek_facts.py`.

Parser sanity (from `work/extract_report.txt`): `_kStrings` 629 keys; packs 13 × (503 `ui`, 727 `phrases`); `_p` 94, `morePhrases` 117, `extraPhrases` 247, `notifPhrases` 7 (all lists length 14); `quran_strings` 59 keys × 15; `surahNames` 4 × 114; taxonomy 120 labels / 120 nodes; composed du'a 14 wordings, 16 relations; 95 du'a entries (61 `citedDua`); facts 300/50/50 × (en, ar, fr) + 12 i18n maps of 487.

## Sources

A = `app_strings` (`_kStrings` + `assets/i18n` `ui`), P = `assets/i18n` `phrases` consumed by parts/reference data, S = Salah phrase tables + templates (`salah_phrases*.dart`), Q = `quran_strings` + `surah_names`, T = `dua_taxonomy_strings`, C = `dua_composed_phrases`, D = du'a library entries, F = facts JSON, L = hard-coded literals in `lib/` (screens, services, models), N = notification text, X = layout code.

| Check | A | P | S | Q | T | C | D | F | L / N / X |
|---|---|---|---|---|---|---|---|---|---|
| Missing translation + exact fallback | Failed (46 live keys × 12 langs, +2 in fr; 6 dead keys) | Passed (0 missing; ar dates: Failed 27) | Failed (templates: `_ah` 9 langs, Hijri months es/de, 3 AM/PM unreachable) | Passed | Passed | Passed | Failed (21 entries × 13 langs) | Passed | Failed (L: 9 finding groups, all 14 langs) |
| Identical to English | Failed (triaged: `guest`, `welcomeTitleLine1`, `navSeerah`, … TR-031) | Passed (names/cognates only, 1 real: de `Expedition` is a cognate) | Passed (loanwords only) | Passed | Passed | n/a | n/a | Passed | n/a |
| Empty / whitespace-only | Passed | Passed | Passed | Passed | Passed | Passed | Passed | Passed | n/a |
| Significant whitespace lost / kept | Failed (5 keys × 12-13 langs, TR-002/018/032) | Passed | Passed | Passed | Passed | Passed | Passed | Passed | n/a |
| Markers (TODO, `[xx]`, `??`, `{{`, HTML, mojibake, literal `\n`, markdown) | Passed (2 English double-space only) | Passed | Passed | Passed | Passed | Passed | Passed | Passed | n/a |
| Unbalanced quotes / brackets | Passed | Passed | Passed | Passed | Passed | Passed | Failed (1: tr quotes) | Failed (4: fr #35/#222/#226, sw #74) | n/a |
| Leaked MT tokens | Failed (44: sw 33, hi 4, ru 3, es 1, fa 1, ur 1, id 2) | Failed (id 5) | Passed | Passed | Passed | Passed | Passed | Failed (id 14, bn 1; + corrupted honorifics fa/bn/zh) | n/a |
| Placeholder set vs English (`{x}`, `%s`, `$x`) | Passed (0 set mismatches; position errors counted under leaked tokens) | Passed | Passed | Passed | n/a | Passed (`{R}`, `{x\|y}`, `[x\|y]` syntax balanced) | n/a | n/a | n/a |
| Wrong script / Latin fragments / foreign script | Failed (script-wrong on fallbacks; Latin fragments ar 132, zh 172, ur 142, fa 153, ru 37, hi 27, bn 37 across all sources, mostly brands and English fallbacks) | Failed (honorific corruption bn) | Failed (1: zh entry is Swahili-like, TR-003; references Latin TR-041) | Failed (1: bn "by") | Passed | Passed | Passed | Failed (fa/bn/zh honorifics) | n/a |
| Arabic vs Persian/Urdu letter forms | Passed | Failed (fa 3 titles with Arabic ي/ة) | Passed | Passed | Passed | Passed | Passed (not applied to scripture) | Failed (fa 5, same honorific strings) | n/a |
| Digit systems stored (mixed / wrong system) | Passed | Passed | Passed | Passed | Passed | Passed | Passed | Passed | n/a |
| Digit rewrite at runtime (e-mail, versions, %, refs, zh numerals) | Failed (82 strings; TR-004, TR-042) | n/a | Failed (references, TR-041) | Passed | n/a | n/a | n/a | n/a | n/a |
| RTL string risks (Latin runs, arrows, edge punctuation/placeholders, ASCII `? , ;`) | Failed (ar 390, ur 388, fa 421 hits incl. P/S/F; triaged in TR-043) | Failed | Failed | Passed | Passed | Passed | n/a | Failed | X: Failed (179 layout hits, TR-044) |
| Length > 1.6× for English < 25 chars | Failed (397) | n/a | Failed (163) | Failed (26) | Failed (63) | n/a | n/a | n/a | Blocked for actual clipping: needs a device |
| Wording read by a speaker (nav, buttons, dialogs, errors, paywall, notifications, onboarding) | Failed (read 212 most visible keys × 15; TR-006…TR-036) | Sampled (titles, fact categories; not all 727 × 13 read) | Read: all `_p`, `notifPhrases`, templates, 60 short entries: Failed (TR-037, TR-038) | Read all short keys: Failed (TR-040) | Sampled 26 of 120 | Not read line by line (structure only) | Not reviewed (scripture; flagged structure only) | Sampled (categories + 6 facts): Failed (TR-029, TR-030) | n/a |
| Consistency: same English, different translation | Failed (288 label/lang pairs across A/S/Q) | n/a | (included) | (included) | n/a | n/a | n/a | n/a | n/a |
| Consistency: different English, same translation | Failed (107 value collisions in A; real ones: tr/fa resources = references) | n/a | n/a | n/a | n/a | n/a | n/a | n/a | n/a |
| Duplicate keys | Passed (Dart map + JSON object pairs) | Passed | Passed | Passed | Passed | Passed | Passed (ids unique) | Passed | n/a |
| Dead keys | Failed (73 + 2 orphan pack keys) | Failed (~24 identifier-named phrases) | Not run (phrase tables are looked up by sentence; unused entries not enumerated) | Failed (1) | Passed (ids = taxonomy nodes) | n/a | n/a | n/a | n/a |
| Keys used in code but missing from table | Passed (0; 24 dynamic call sites checked by hand) | n/a | n/a | Passed (0) | Passed | n/a | n/a | n/a | n/a |
| Hard-coded literals vs phrase tables | n/a | n/a | n/a | n/a | n/a | n/a | n/a | n/a | L: Failed (905 literals inspected in screens/services/models; 213 translated at runtime, the rest triaged by hand into findings TR-008…TR-015, TR-022, TR-039, TR-047, TR-052) |
| Notification titles/bodies/actions | n/a | n/a | n/a | n/a | n/a | n/a | n/a | n/a | N: Passed for titles/bodies/action buttons (all present in tables/templates for 14 langs); Failed for channel names, ticker, iOS AlarmKit title/prayer name (TR-015, TR-022); language-switch reschedule: Blocked (needs device, TR-046) |
| Paywall / pricing text | Failed (TR-016, TR-018, TR-020, TR-021) | n/a | n/a | n/a | n/a | n/a | n/a | n/a | Store price strings come from the stores: Blocked (runtime) |
| Auth validation / error messages | Failed (forgot/change-password flows English, TR-007); validation messages `enterValidEmail`, `passwordMinChars` present in 15 langs | n/a | n/a | n/a | n/a | n/a | n/a | n/a | Server-side error strings (`auth_provider.dart` passes API messages through): Blocked (server content) |
| Help/FAQ, legal, contact | Failed (FAQ payment Q/A English ×12; legal body English-only by design, TR-047; contact e-mail digits, TR-004) | n/a | n/a | n/a | n/a | n/a | n/a | n/a | n/a |

## Blocked items

- Course content served by the API (`?lang=`): briefing, key facts, flashcards, quiz questions, slides, infographics, audio/video. Not present in the repository; cannot be audited statically.
- Qur'an translations/tafsir fetched or bundled per language (`assets/tafsir/surah_001`, on-device translation for de/ms/sw): scripture, out of scope for wording; not checked.
- Anything that needs rendering: real clipping/wrapping, bidi order on screen, mirrored icons, the text Android/iOS actually shows for already scheduled notifications after a language switch.
- Store-provided strings (price, currency, subscription period) and OS permission dialogs (`android/`, `ios/` resource files were not in the requested source list and were not scanned).

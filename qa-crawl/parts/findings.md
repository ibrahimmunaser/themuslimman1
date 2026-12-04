# Findings - Seerah course, 100 parts x 15 languages

Crawl date: 30 Nov 2026. Findings only; nothing in the repository, the database or production was changed.

## How to read this

- **Production = `origin/main` (commit `db25089`)**. The free part (15) served by `https://themuslimman.com` is byte-identical to `origin/main` for lesson text, key facts, quiz and flashcards in all 15 languages (60 of 60 comparisons). The working tree is one unpushed commit ahead ("Save the in-progress Seerah app work locally") and matches production in only 44 of 60. So "repository" below means `origin/main` unless it says "working tree". Each finding says whether the working tree already changes it.
- **Live** means an anonymous GET against production returned it. Only part 15 is free, so live evidence exists for part 15 only. Everything said about the other 99 parts comes from the repository data that the API reads, and is marked **source**; confirming it on production needs a paid session.
- **Code review** means read from the code and not executed.
- Titles and subtitles are bundled in the app. The API does not supply them.
- Reproduce any number here with `scripts/run_all.py --offline`; raw evidence is in `cache/` (`evidence.txt`, `brief.txt`, `live_report.txt`, `issues_summary_prod.txt`, `titles_review.txt`).

## Summary

| ID | Severity | What | Where |
|---|---|---|---|
| PART-001 | Critical (code review) | Mobile quiz attempts in any language except English are re-graded against the English quiz, so they cannot pass | 100 parts x 14 languages |
| PART-002 | High | Turkish and Bengali quizzes with blank questions and blank options | tr 28, 31; bn 46, 76, 83, 84 |
| PART-003 | High | Quiz questions with two identical options or the wrong answer marked | sw 20; zh 3, 15, 19 |
| PART-004 | High | Flashcards with an empty side | id 10; tr 28, 29, 32, 35, 52, 53 |
| PART-005 | High | Turkish lesson 31 lost about 40% of its text | tr 31 |
| PART-006 | High | Free lesson in Indonesian contains serious mistranslations, live | id 15 (and 16) |
| PART-007 | High | Recurring machine-translation meaning errors (Hijrah, Isra, revelation, Hijri years) | hi, zh, ur, fa, es, de, id, sw; 100+ part/language pairs |
| PART-008 | High | Placeholder `XSawsx` shown instead of the honorific | id: title of part 100, UI strings, 9 parts |
| PART-009 | Medium | Honorific markers `[pbuh]`, `[R]`, `[r]`, `[as]` shown as literal text | 42 parts, all languages incl. English |
| PART-010 | Medium | Key facts run together on production (line breaks lost) | 12 languages, 96 parts each, incl. free part |
| PART-011 | Medium | Section headings that do not render (`##IV.`, full-width `＃＃`) | 10 languages, 234 part/language pairs, incl. free part |
| PART-012 | Medium | A whole paragraph renders as a heading | parts 18 and 98 x 12 languages |
| PART-013 | Medium | Corrupted characters (U+FFFD) | fr flashcards 56-60; sw flashcards 78-79; sw key facts 78, 79, 100 |
| PART-014 | Medium | Correct answer is always the first option | 13 parts x 15 languages |
| PART-015 | Medium | 81 mistranslated or untranslated part titles | 12 languages |
| PART-016 | Medium | Translated slides and infographics are served as 3-55 MB PNG files | fr + 12 languages (live for part 15) |
| PART-017 | Medium | English key facts in the app differ from every other language on production | 99 parts x 14 languages |
| PART-018 | Medium (code review) | Every sync adds one quiz attempt per part | all users |
| PART-019 | Medium (code review) | Part screen is laid out left-to-right for Urdu and Persian | ur, fa |
| PART-020 | Medium (code review) | Opening a locked part marks it viewed and moves "Continue learning" | unpaid users |
| PART-021 | Medium | List items and table rows glued together; Swahili tables broken | 12 languages, about 73 parts each |
| PART-022 | Medium (code review) | Progress that is lost offline or at sign-in | all users |
| PART-023 | Low | Section labels mistranslated in every lesson ("Important Terms", "Key Takeaways") | 10 languages |
| PART-024 | Low | Bold markers and invisible characters left in the text | 12 languages |
| PART-025 | Low | Slide decks differ in length between languages | part 15: sw 10, fr 13, en/ar 14, others 15 |
| PART-026 | Low | Part number is parsed loosely and out-of-range parts answer 401 | all endpoints |
| PART-027 | Low | Unknown or upper-case `lang` silently returns English | all endpoints |
| PART-028 | Low | Signed-URL endpoint signs any key that contains "Part 15" | `/api/assets/signed-url`, `/api/r2/asset` |
| PART-029 | Low | Untranslated subtitle; titles left partly in Latin letters | ms 69; zh 70, 73, 85, 86, 90 |
| PART-030 | Info | Access control held everywhere it was tested | 3,960 requests |

---

## PART-001 - Mobile quiz attempts outside English are graded against the English quiz

- **Severity:** Critical. Code review plus offline simulation; not executed against production (no account was created).
- **Parts / languages:** all 100 parts; ar, fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa.
- **Source:** `app/api/mobile-progress/track/route.ts` (`quiz_completed`), `app/api/mobile-progress/bulk-sync/route.ts`, `lib/progress.ts` `computeQuizScore`, `seerah_app/lib/features/course/widgets/quiz_tab.dart`, `lib/core/providers/progress_provider.dart`.
- **Steps (by reading):**
  1. Set the course language to anything but English and finish a quiz. `quiz_tab.dart` sends `answers: {questionId: <text of the chosen option in that language>}`. No language is sent.
  2. `/api/mobile-progress/track` loads the quiz with `getPartPageData(partNumber)`. The language argument defaults to `"en"`.
  3. `computeQuizScore` compares each submitted text with the English `correct_answer`. A translated option only matches when it happens to be spelt exactly like the English one (a name or a number).
- **Observed vs expected:** A learner who answers every question correctly is stored with `quizBestScore` near 0 and `quizPassed = false`. The part never enters `completedParts`, which the app takes from the server only. Expected: grade against the quiz in the language the learner used, as the website does (`app/actions/quiz.ts` passes `lang`).
- **Evidence:** Simulation of a perfect attempt for every part, using the same normalisation as the server. Pass mark is 80.

  | Language | Median score | Best part | Parts at 0% | Parts at 80%+ |
  |---|---:|---:|---:|---:|
  | en | 100 | 100 | 0 | 100 |
  | ar | 0 | 15 | 99 | 0 |
  | fr | 8 | 71 | 37 | 0 |
  | id | 9 | 58 | 26 | 0 |
  | ms | 16 | 64 | 16 | 0 |
  | zh | 0 | 15 | 92 | 0 |
  | ru | 0 | 15 | 97 | 0 |
  | sw | 8 | 67 | 26 | 0 |
  | es | 15 | 58 | 15 | 0 |
  | de | 20 | 67 | 9 | 0 |
  | tr | 0 | 25 | 66 | 0 |
  | hi, ur, bn, fa | 0 | 15 | 95-97 | 0 |

  Free part, perfect attempt: ar 0%, bn 0%, de 14%, fr 21%.
- **Knock-on effects (same code):** the device keeps showing its own score because the merge takes the higher of local and server, so the learner sees "93%" and a part that never completes; another device or the website shows the low server score; the course can never reach 100% and the certificate stays out of reach.
- **Working tree:** unchanged.

## PART-002 - Turkish and Bengali quizzes with blank questions and options

- **Severity:** High. Source (paid parts).
- **Parts / languages:** tr 28, 31; bn 46, 76, 83, 84.
- **Source:** `data/i18n/tr.json`, `data/i18n/bn.json` -> `parts[n].quiz`; served by `GET /api/quiz/part-28?lang=tr` and so on.
- **Observed vs expected:** Questions and options are empty strings. Expected: every question has text and four non-empty options.
- **Evidence:**
  - tr 28: 13 questions; 5 have no question text (Q9-Q13), 14 options are empty, 3 have an empty `correct_answer`. Q12 is `question: "", options: ["", "", "", ""]`. English Q9: "During which times did the Prophet continue to pray at the Kaabah?".
  - tr 31: Q11 and Q12 each have one empty option; Q12's `correct_answer` is empty, so the API marks the blank option as correct.
  - bn 46: 9 empty options across Q3, Q7, Q8, Q10. Q7 is `["উমর ইবনুল খাতাব", "", "সা'দ ইবনে মুয়াদ", ""]` with an empty `correct_answer`; the English answer is "Bilāl".
  - bn 76 Q3, bn 83 Q13, bn 84 Q13: one empty option each; in bn 84 the empty option is the one marked correct.
- **Working tree:** unchanged.

## PART-003 - Identical options and a wrong answer key

- **Severity:** High. zh 15 is live (free part); the others are source.
- **Parts / languages:** sw 20; zh 3, 15, 19.
- **Request:** `GET https://themuslimman.com/api/quiz/part-15?lang=zh` -> 200.
- **Observed vs expected:** Two options carry the same text. In zh 3 and sw 20 one of the pair is the correct answer, so the same text is right in one position and wrong in the other. Expected: four distinct options and the same correct position as English.
- **Evidence:**
  - zh 15 Q13 (live): `["杜哈章", "古兰经", "古兰经", "玛利亚古兰经"]`. English: Surah al-Duha / al-Mulk / al-Kahf / Maryam. Two surah names became "古兰经" (the Qur'an).
  - zh 3 Q10: `["古兰经", "考萨古兰经", "古莱什古兰经", "古兰经"]`, correct answer "古兰经", which appears twice. English: Surah al-Fil / al-Kawthar / Quraysh / al-Nasr.
  - zh 19 Q2: `["法蒂赫章", "Sūrah ash-Shuʿarā’", "古兰经", "古兰经"]`.
  - sw 20 Q7: `[..., "Kwamba alikuwa mchawi", "Kwamba alikuwa mchawi"]`. English options 3 and 4 are "a soothsayer" and "a sorcerer", and the right one is option 4. Swahili gives both the same word and the API marks option 3, so a learner who picks option 4 is told it is wrong.
- **Working tree:** unchanged.

## PART-004 - Flashcards with an empty side

- **Severity:** High. Source (paid parts).
- **Parts / languages:** id 10; tr 28, 29, 32, 35, 52, 53.
- **Source:** `data/i18n/id.json`, `data/i18n/tr.json` -> `parts[n].flashcards`; served by `GET /api/flashcards/part-10?lang=id`.
- **Observed vs expected:** Cards flip to a blank side, or are blank on both sides. Expected: question and answer on every card.
- **Evidence (full deck):** id 10: 6 of 19 cards have no answer, for example front "Apa yang berulang kali mengganggu kegiatan perekonomian di Arab?", back `""`. tr 32: 6 of 45 cards blank on both sides. tr 28: 1 blank front, 2 blank backs. tr 35: 2 blank backs. tr 52 and 53: 1 blank back each. tr 29: blank cards in the medium deck.
- **Working tree:** unchanged.

## PART-005 - Turkish lesson 31 is missing about 40% of its text

- **Severity:** High. Source (paid part).
- **Part / language:** tr 31 (The Journey to Taif).
- **Source:** `data/i18n/tr.json` -> `parts["31"].briefingText` and `.statementOfFactsText`; `GET /api/part/31/content?lang=tr`.
- **Observed vs expected:** 4,413 characters and 56 lines against 7,846 characters and 86 lines in English (56%; the Turkish median is 98%). The text stops after "Kur'an şunu kaydeder:" and is followed by runs of blank lines. The last two sections, "## Önemli Şartlar" and "## Temel Çıkarımlar", have headings and no text. Key facts: 26 against 40. Expected: the full lesson.
- **Evidence:** tail of the text: `...Kur'an şunu kaydeder:\n\n\n\n\n\n\n\n\n\n---\n\n...\n\n---\n\n## Önemli Şartlar\n\n\n\n---\n\n## Temel Çıkarımlar\n\n`. It is the same part whose quiz has blank options (PART-002).
- **Working tree:** unchanged.

## PART-006 - The free lesson in Indonesian has serious mistranslations, live

- **Severity:** High. Live.
- **Part / language:** id 15 (free); the same errors in id 16.
- **Request:** `GET https://themuslimman.com/api/part/15/content?lang=id` -> 200, field `briefingText`.
- **Observed vs expected:**

  | Served text | English source | What it says |
  |---|---|---|
  | "khitan Nabi SAW" | "the Prophet's ﷺ seclusion" | the Prophet's circumcision |
  | "muncullah bidadari" | "an angel appeared" | a nymph appeared |
  | "## AKU AKU AKU. Dampak Segera..." | "## III. Immediate Aftermath..." | Roman numeral III read as "I I I" |
  | "##IV. Dimulainya Kembali Wahyu" | "## IV. The Resumption..." | not rendered as a heading (PART-011) |

  "AKU AKU AKU" is in 29 Indonesian parts on production; "bidadari" also in the id 16 flashcards.
- **Note:** `read_tab.dart` in the working tree replaces the first three on screen for Indonesian. That only helps app builds that contain the patch, and the website serves the same text. The working tree also corrects the data for these three; "##IV." stays.

## PART-007 - Recurring machine-translation meaning errors

- **Severity:** High. Live for part 15 (es, zh, ur, fa); source for the rest.
- **Source:** `data/i18n/<lang>.json`; `GET /api/part/{n}/content?lang=xx`, also quiz and flashcards.
- **Method:** the reviewer read parts 15, 50 and 88 in every language, then searched all parts for each error found. Hits where the English text really says the same thing were excluded.

  | Language | Error | Parts | Example |
  |---|---|---|---|
  | hi | Hijrah written "हिजड़ा" (hijra, a slur for a eunuch) instead of हिजरत | 21 parts, 38 times: 17, 23, 24, 27, 32, 33, 35-39, 43, 50, 52, 82, 86, 87, 92, 94, 95, 97, and the title of part 32 | p50: "यह पाठ हिजड़ा के बाद दूसरे वर्ष की..." |
  | zh, hi, ur | "Isra" (the Night Journey) rendered as Israel | zh 18, 34; hi 18, 34; ur 18, 34 | zh p34 heading "夜间旅程（以色列）"; hi p18 "नाइट जर्नी (अल-इज़राइल वाल-मिराज)"; zh p18 quiz option "他没有在《以色列报》面前祈祷" |
  | hi, tr | "Mount Isrāʾ" (a place near Khaybar) rendered as Mount Israel | hi 78; tr 78 | hi p78: "माउंट इज़राइल के माध्यम से मार्च किया" |
  | es | "revelation" rendered "Apocalipsis" | 15 (free, live), 16, 18, 26, 47, 89 | p15 H1: "El inicio del Apocalipsis" |
  | zh | "revelation" rendered "启示录" (the Book of Revelation) | 15 (live), 16, 17, 18, 24, 26, 47, 89, 95 | p15 H1: "启示录的开始" |
  | ur, fa | "revelation" rendered مکاشفہ / مکاشفه instead of وحی | ur 15 (live), 16, 26, 68, 93; fa 15 (live), 16, 17, 21, 47, 62, 68, 93 | ur p15 H1: "مکاشفہ کا آغاز" |
  | de | Hijri year "A.H." rendered "n. Chr." (AD) | 29 parts: 5, 39, 44, 48, 51-53, 55, 60-62, 66-69, 78, 80-82, 84, 85, 87-91, 95, 98, 99 | p88 H1: "im neunten Jahr n. Chr." for "in the Ninth Year A.H." |
  | id, hi, ur, sw | "callers" (to Islam) rendered as telephone callers | id 34, 40, 88; hi 40, 62, 88; ur 34, 88; sw 88 | sw p88: "wapigaji simu"; id p40: "Seorang penelepon ditunjuk untuk mengumumkan waktu shalat" |
  | zh | Stray web text inside a reference table | 75 | "WahooArt.com 4/273" |

- **Expected:** a reviewed translation; these are the terms a Muslim reader notices first.
- **Working tree:** the key-facts hits are mostly gone (key facts were rewritten); the lesson, quiz and flashcard hits remain.

## PART-008 - Placeholder `XSawsx` shown instead of ﷺ

- **Severity:** High. App bundle (all Indonesian users) and source.
- **Parts / languages:** id. Title of part 100; UI strings; lesson data of parts 21, 25, 29, 44, 58, 87, 96, 99, 100.
- **Source:** `seerah_app/assets/i18n/id.json` -> `phrases["The Household of the Prophet ﷺ"] = "Rumah Tangga Nabi XSawsx"`, `ui.welcomeTagline = "Pelajari kehidupan\nNabi Muhammad XSawsx\ndalam 100 bagian terstruktur"`, `ui.wivesChildrenHousehold`; `data/i18n/id.json`; the website's `data/i18n/shell/id.json` has it in 37 phrases.
- **Steps:** set the language to Bahasa Indonesia and open the course list, or the welcome screen.
- **Observed vs expected:** the token `XSawsx` in place of ﷺ. Expected: ﷺ. The same family of leftovers exists on the website only: `XRadiallahx` (bn), `[[САВ]]` (ru), `[[তারিখ]]`, `[[एन]]` and others in `data/i18n/shell/*.json`.
- **Working tree:** unchanged.

## PART-009 - Honorific markers shown as literal text

- **Severity:** Medium. Source (paid parts). Starts in the English text.
- **Parts:** `[pbuh]` in 28 parts (38, 40, 42, 44, 46, 48, 49, 51-55, 57, 59, 60, 63-66, 68, 72, 75, 77-79, 81, 83, 85); `[R]` in 37, 38, 40, 43-46; `[r]` in 65, 78-83; `[as]` in 65. All languages that kept the marker; Indonesian turned it into `[SAW]` (17 parts) and `[saw]`, Spanish into `[saw]` (23 parts), Swahili into `[SAW]` (27 parts).
- **Source:** `lib/part-content-data.ts` (English key facts and lessons), R2 quiz and flashcard files, and every translation of them.
- **Observed vs expected:** "At midday the Prophet [pbuh] went, with his face covered, to the house of Abu Bakr [R]". Neither the server (`lib/text-formatter.ts`) nor the app replaces these markers, so they show as typed. English part 38 has 54 in the key facts (22 `[pbuh]`, 32 `[R]`) and 36 `[R]` in the lesson. Expected: ﷺ and رضي الله عنه, as in the other parts.
- **Working tree:** `[pbuh]` in 26 parts, `[R]` in 6; essentially unchanged.

## PART-010 - Key facts run together on production

- **Severity:** Medium. Live for part 15; source for the rest.
- **Parts / languages:** id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa; 96 parts each (1,151 part/language pairs).
- **Request:** `GET https://themuslimman.com/api/part/15/content?lang=id` -> `statementOfFactsText`.
- **Observed vs expected:** English has 25 facts for part 15, each language pack has 23: two facts were joined to the previous line with no space. The app shows one card per line, so two facts share a card. Across the course 386 facts are affected in each language (4,120 lines against 4,506 in English, Arabic and French).
- **Evidence:** id 15: "...dengan bekalnya.Menurut riwayat Aisyah dalam dua Shahih, beliau akan kembali kepada...". id 1: "...dengan wilayah sekitarnya.Pesisir dan rute karavan...".
- **Working tree:** fixed; all 15 languages have the same 1,072 facts.

## PART-011 - Section headings that do not render

- **Severity:** Medium. Live for part 15 in id, sw, es, tr.
- **Parts / languages:** 234 part/language pairs in all: zh 60, sw 31, ur 30, es 29, tr 28, id 27, hi 14, bn 7, fa 7, ru 1. Two causes: no space after the `#` marks (186 pairs, 336 heading lines, of which sw 97 and es 95) and, in Chinese, full-width "＃＃" (61 lines).
- **Request:** `GET https://themuslimman.com/api/part/15/content?lang=es`.
- **Observed vs expected:** "##II. La Primera Revelación en la Cueva de Hira", "##III. ...", "##IV. ..." (es 15); "##IV. Dimulainya Kembali Wahyu" (id 15); "＃＃ 概述" (zh 3). Markdown needs a space after `##`, so the app shows these lines as plain text with the `#` marks visible, and the "jump to section" menu, which looks for `## `, skips them. Expected: "## II. ...".
- **Working tree:** unchanged.

## PART-012 - A whole paragraph renders as a heading

- **Severity:** Medium. Source (paid parts).
- **Parts / languages:** 18 and 98 in id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa (24 pairs).
- **Source:** `data/i18n/<lang>.json` -> `parts["18"].briefingText`.
- **Observed vs expected:** the "Executive Summary" heading and the paragraph after it are on one line: "## Resumen ejecutivoEsta lección describe puntos clave..." (1,267 characters). The whole paragraph is displayed in heading style. Expected: the heading on its own line.
- **Working tree:** unchanged.

## PART-013 - Corrupted characters

- **Severity:** Medium. Source (paid parts).
- **Parts / languages:** fr flashcards 56-60; sw flashcards 78, 79; sw key facts 78, 79, 100.
- **Source:** `lib/fr-flashcards/batch-51-75.ts`; `data/i18n/sw.json`.
- **Observed vs expected:** the replacement character U+FFFD, in French followed by a control character. fr 56: "Qui Hanzala ibn Abî ʿ\ufffd\u001amir atteignit-il au combat ?" (12 in part 56; the name is ʿĀmir). sw 78 flashcard back: "\ufffdAli ibn Abi Ṭālib [r]." sw 78 key facts: a line of 31 replacement characters where the Arabic verse was; sw 79: 22.
- **Working tree:** the Swahili key facts are fixed; the flashcards (French and Swahili) are unchanged.

## PART-014 - The correct answer is always the first option

- **Severity:** Medium. Source; the same in every language because translations keep the English order.
- **Parts / languages:** 5, 10, 11, 14, 16, 21, 28, 65, 74, 76, 84, 96, 98 x all 15 languages (195 pairs). Parts 19 and 52 are close to it (12 of 15 answers on B; 10 of 14 on C).
- **Source:** English quiz files in R2 (local copy `scripts/ar-source/en-quizzes.json`); `GET /api/quiz/part-5`.
- **Observed vs expected:** part 5: 13 questions, correct positions `AAAAAAAAAAAAA`; part 16: 15 of 15 on A. Over the whole course the fourth option is correct in 20 of 1,363 questions (A 335, B 518, C 490, D 20). The app does not shuffle options. Expected: answers spread over the four positions.
- **Working tree:** unchanged.

## PART-015 - Mistranslated or untranslated part titles

- **Severity:** Medium. App bundle; reviewer judgement from reading all 1,500 titles.
- **Parts / languages (81 pairs):** id 26, 39, 40, 55, 94, 97, 100; ms 39, 40, 55, 91, 94, 97; zh 16, 39, 40, 58, 63, 66, 70, 72, 73, 76, 77, 85, 86, 90, 94; ru 39, 40, 51, 57, 91; sw 19, 27, 55, 57, 61, 94; es 32, 61; de 32, 55, 82, 94; tr 26, 39, 40, 51, 55, 61, 77, 82, 88, 94; hi 9, 15, 16, 26, 32, 72, 76, 91, 94; ur 26, 55, 61; bn 15, 16, 26, 40, 55, 61, 72, 76, 94; fa 15, 21, 26, 55, 94. Arabic and French: none.
- **Source:** `seerah_app/assets/i18n/<lang>.json` -> `phrases[<English title>]`; full list with a reason per title in `scripts/manual_review.py`.
- **Not found:** no title shifted to a neighbouring part, no title reused for two different parts, no title missing, in any language.
- **Examples:**
  - Part 94 "The Mass Embrace of Islam": sw "Misa ya Kukumbatia Uislamu" (a church Mass of hugging Islam); de "Die Massenumarmung des Islam"; id "Pelukan Islam Secara Massal"; zh, tr, hi, bn, fa likewise a physical hug.
  - Part 66 "...in 6 AH": zh "战后 六 小时的战略和外交行动" (six hours after the war).
  - Part 32: hi "मक्का में हिजड़ा से पहले का दावा" (see PART-007); es and de left in English: "Pre-Hijrah Da'wah en La Meca".
  - Part 55 "Force Dispositions at Uhud": tr "Kuvvet Mevzuatı" (force legislation); ms "Perangai Paksa" (forced temperament); fa "انحرافات زور"; bn and ur English in local letters; de "Force-Dispositionen".
  - Parts 39 and 40 "The Foundation of...": id and ms "Yayasan", zh "基金会", ru "Фонд", tr "Vakfı" - all mean a charitable foundation.
  - Part 15 (free) "The First Revelation": fa "اولین مکاشفه", hi "पहला रहस्योद्घाटन", bn "প্রথম উদ্ঘাটন". The website preview returns the same Bengali title: `GET /api/preview/part1?lang=bn` -> `"title":"প্রথম উদ্ঘাটন"`.
  - Part 82: de "im 8. Jahr n. Chr" (year 8 AD). Part 51: ru "на третьем курсе хиджры" (in the third year of university).
  - Part 26: bn "হামজাহ এবং উমর رضي الله عنهMA এর ধর্মান্তর" (Latin "MA" inside the Arabic honorific).
- **Working tree:** unchanged.

## PART-016 - Translated slides and infographics are served as very large PNG files

- **Severity:** Medium. Live for part 15; the same code path serves every part.
- **Languages:** fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa.
- **Request:** `GET /api/slides/part-15?lang=bn` and `GET /api/infographics/15?lang=bn`, then a 1-byte ranged GET of each returned URL.
- **Observed vs expected:**

  | | English | Arabic | Other 13 languages |
  |---|---|---|---|
  | One slide ("medium") | WebP, 14-115 KB | WebP, 44-110 KB | PNG, 2.7-15.4 MB |
  | Slide thumbnail | WebP, 1-6 KB | WebP, 2-6 KB | the same PNG as "medium" |
  | Infographic | WebP, 1.4-1.7 MB | WebP, 0.46 MB | PNG, 32-55 MB (id 54.8 MB) |

  The part-15 deck adds up to 79-126 MB per language (English 1.0 MB, Arabic 0.9 MB), and the thumbnail strip downloads the same files. `lib/files.ts` says so: "No WebP variants - sign the watermarked PNGs". Expected: resized WebP as for English and Arabic.
- **Evidence:** `bengali/slidedecks/Part 15/part_015_page_001_image_001_watermarked.png` -> 206, `image/png`, 3,304,072 to 8,791,342 bytes over the deck; `Indonesian/infographics/Part 15_watermarked.png` -> 54,771,472 bytes. English `videos/Part 15.mp4` is 699 MB against 58-131 MB for the other languages.

## PART-017 - English key facts in the app differ from every other language on production

- **Severity:** Medium. App source (working tree) plus live data.
- **Parts / languages:** 99 parts x 14 languages show a different number of facts from English (1,386 pairs).
- **Source:** `seerah_app/lib/features/course/data/revised_key_facts.dart` and `_prepareFacts` in `read_tab.dart`.
- **Observed vs expected:** for English the app throws away the server's key facts and shows a revision bundled in the app (1,072 facts). Every other language shows what the server sends, which on production is the older set (4,506 facts; 4,120 in the language packs). Part 15: English 10 facts with bold labels, Arabic and French 25, the other languages 23. Part 6: 21 against 81. Expected: the same facts in every language. It ends when the working-tree data is deployed.
- **Side effect:** the bundle contains the English key facts of all 100 parts (298 KB), so the paid text of 99 parts ships inside every install.

## PART-018 - Every sync adds one quiz attempt per part

- **Severity:** Medium. Code review.
- **Source:** `progress_provider.dart` `_syncFromServer` -> `_pushToServer`; `app/api/mobile-progress/bulk-sync/route.ts`.
- **Steps (by reading):** every sync (app start, sign-in change, profile switch, pull to refresh) posts the full `quizScores` map to `bulk-sync`, including scores that came from the server. For each part with a score the route runs `"quizAttempts" = "quizAttempts" + 1` and overwrites `quizScore`, in both the verified and the unverified branch.
- **Observed vs expected:** a learner with 30 quiz scores gains 30 attempts each time the app starts. The route's own comment says "purely additive and idempotent". Expected: no change when nothing new is sent.

## PART-019 - Part screen is left-to-right for Urdu and Persian

- **Severity:** Medium. Code review.
- **Source:** `seerah_app/lib/features/course/screens/part_screen.dart` line 276: `final isRtl = currentLang == 'ar';` wrapped in `Directionality`.
- **Observed vs expected:** `main.dart` sets right-to-left for ar, ur and fa with `isRtlCourseLang`, but the part screen overrides it and is right-to-left for Arabic only. Urdu and Persian get the part screen mirrored the wrong way. Expected: `isRtlCourseLang(currentLang)`.

## PART-020 - Opening a locked part marks it viewed and moves "Continue learning"

- **Severity:** Medium. Code review.
- **Source:** `part_screen.dart` `initState` calls `markPartViewed(widget.partNumber)` before the paywall check; `progress_provider.dart` `markPartViewed`; `app/api/mobile-progress/get/route.ts` (`lastPartNumber = Math.max(...)`).
- **Observed vs expected:** a user without access who taps part 100 sees the paywall, but the part is added to the local viewed list and `lastPartNumber` becomes 100. The server refuses the event (403), so only this device believes it. `lastPartNumber` never goes down, locally or on the server, so "Continue learning" then points at the highest part ever opened, paid or not. Expected: no progress for a part the user could not open, and a resume point that follows real study.

## PART-021 - List items and table rows glued together; Swahili tables broken

- **Severity:** Medium. Source.
- **Parts / languages:** list items glued to the previous line in id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa, 72-76 parts each (882 pairs). Swahili tables broken in parts 2, 6, 34, 45, 47, 53, 56.
- **Source:** `data/i18n/<lang>.json` -> `briefingText`.
- **Observed vs expected:** id 3: "...yang terkait dengan “insiden Gajah”.- Bantuan Persia mengakhiri..." (two bullets on one line). Table rows joined as "... (termasuk 'Abs dan Dhubyān) || Ilyas bin Muḍar | Tamim..." in part 2 of every language. sw 6: the separator row is replaced by ">>" (`| Ukoo | Wajibu |\n>>\n| Banu Jumah | ...`), so the table is shown as raw pipes. Expected: the English line structure.
- **Working tree:** unchanged.

## PART-022 - Progress that is lost offline or at sign-in

- **Severity:** Medium. Code review.
- **Source:** `progress_provider.dart`, `signup_screen.dart`, `login_screen.dart`.
- **What can be lost:**
  1. `trackAssetOpened` (lesson read, flashcards reviewed, slides, infographic, audio, mind map) posts once and keeps nothing locally. Offline, or on any failed request, the event is gone, and `bulk-sync` does not carry it. "Briefing opened" and "flashcards reviewed" count toward completion and mastery.
  2. Progress made while signed out is stored under the placeholder profile `unknown`. On the next sync the server's profile id does not match, the local data is discarded and the placeholder is deleted. `pushLocalToServer()` is called from the sign-up screen only, not from the login screen, and on sign-up it races with that sync.
  3. Logging out clears all local progress, including anything not yet synced.
  4. Changing the course language during a quiz reloads the questions while the score and answers so far are kept, so one attempt mixes two languages.
- **Not a problem:** profile attribution. The server takes the profile from the session cookie, the local cache is keyed by profile id, and a mismatch drops local data instead of merging it.

## PART-023 - Section labels mistranslated in every lesson

- **Severity:** Low. Live for part 15.
- **Languages:** "Important Terms" became "important conditions" in id (Ketentuan Penting), ms (Syarat Penting), zh (重要条款), ru (Важные условия), sw (Masharti Muhimu), tr (Önemli Şartlar), hi (महत्वपूर्ण शर्तें), ur (اہم شرائط), bn (গুরুত্বপূর্ণ শর্তাবলী), fa (شرایط مهم). "Key Takeaways" in Hindi is "चाबी छीनना" (snatching the key) in 77 parts; Bengali has the English word in Bengali letters.
- **Request:** `GET /api/part/15/content?lang=hi`.
- **Also:** Roman numerals in headings are inconsistent inside one lesson, for example hi 15: "I.", "द्वितीय.", "तृतीय.", "चतुर्थ.", "वी."; zh 15: "I.", "二.", "三.", "四.", "V.".

## PART-024 - Bold markers and invisible characters left in the text

- **Severity:** Low. Source.
- **Languages / parts:** bold markers that do not close or have inner spaces: ur 20 parts, bn 23, fa 20, sw 4, id 2, ms 2, hi 2, de 1, tr 1 (75 pairs). Zero-width spaces (U+200B): 194 lessons and 106 key-facts texts across the 12 language packs.
- **Evidence:** ms 30: "- ** Syafaat (Shafā‘ah)**: ..."; bn 6: "- **কাবা*: মক্কার পবিত্র ঘর..."; id 17: "Umat \u200b\u200b\u200b\u200bMuslim awal". The asterisks are displayed; the zero-width spaces can break search and copy.

## PART-025 - Slide decks differ in length between languages

- **Severity:** Low. Live, part 15.
- **Request:** `GET /api/slides/part-15?lang=sw`.
- **Observed:** presented deck: sw 10 slides, fr 13, en 14, ar 14, the other eleven languages 15. English also has "detailed" (10) and "facts" (13) decks that no other language has. Mind map: English only (by design, the tab is hidden elsewhere). Whether the Swahili deck is complete could not be judged without viewing the slides.

## PART-026 - Part number is parsed loosely; out-of-range parts answer 401

- **Severity:** Low. Live.
- **Requests and responses:**

  | Request | Response |
  |---|---|
  | `/api/part/15abc/content`, `/api/part/15.9/content`, `/api/part/015/content`, `/api/part/%2015/content` (same for `/assets` and `/api/infographics/`) | 200, part 15 |
  | `/api/part/0/content`, `/101/`, `/-1/`, `/1e2/`, `/99999999999999999999/` (and `/assets`) | 401 `{"error":"Authentication required"}` |
  | `/api/infographics/0`, `/101`, `/-1` | 400 `{"error":"Invalid partNumber"}` |
  | `/api/part/abc/content` | 400 `{"error":"Invalid part number"}` |
  | `/api/slides/part-0`, `part-101`, `part-abc`, `15`, `part-015`, `PART-15`, `part-15abc` (same for flashcards and quiz) | 404 `{"error":"Part not found"}` |
  | `/api/part/15%00/content` | 400 from the platform, plain text |

- **Observed vs expected:** `parseInt` accepts trailing text, and the content and assets routes have no 1-100 range check, so a part that does not exist answers "sign in". Three different answers for the same mistake across endpoints. `16abc` is still refused (401), so nothing leaks. Expected: 400 or 404 everywhere. What a paying user gets for part 0 or 101 on these two routes is blocked.

## PART-027 - Unknown or upper-case `lang` silently returns English

- **Severity:** Low. Live.
- **Requests:** `/api/part/15/content?lang=xx`, `?lang=AR`, `?lang=Fr`, `?lang=en-US`, `?lang=zh-CN`, `?lang=`, `?lang=ar%20`, `?lang=ar,en`, a 300-character value - on all six endpoints.
- **Observed vs expected:** always 200 with the English payload; no error and no field saying which language was served (only `/api/preview/part1` returns `lang`). `?lang=ar&lang=en` returns Arabic, `?lang=en&lang=ar` English (first value wins). The app only sends the 15 lower-case codes, so users are not affected today; a client sending `zh-CN` or `AR` would get English without knowing. Paid parts stay refused whatever `lang` is.
- **Server fallback rules (from `lib/files.ts`):** Arabic text falls back to R2, then nothing. French returns `null` when a part is missing. The 12 language packs fall back silently to English when a part is missing from the pack; all 100 parts are present today. `studyGuideText` is `null` for part 15 in every language; `reportText` is English only. Translated audio falls back to the English track when the dubbed file is missing; for part 15 every language has its own file.

## PART-028 - Signed-URL endpoint signs any key that contains "Part 15"

- **Severity:** Low. Live.
- **Request:** `GET /api/assets/signed-url?key=videos/Part%2015%20Part%2016.mp4&partNumber=15` -> 200 with a signed URL for that key. `GET /api/r2/asset?key=videos/Part%2015%20Part%2016.mp4` -> 307 to a signed URL.
- **Observed vs expected:** the part is taken from the first "Part N" in the key (`extractPartNumberFromR2Key`), and the route signs without checking that the object exists. No real object is exposed: genuine paid keys are refused (`key=videos/Part%2016.mp4&partNumber=16` -> 401, `partNumber=15` -> 400, `../` -> 400/403). It becomes a leak only if a stored object ever has "Part 15" earlier in its path than its real part number. Expected: match the key against the known patterns for that part.

## PART-029 - Untranslated subtitle; titles partly in Latin letters

- **Severity:** Low. App bundle.
- **Parts / languages:** ms 69 subtitle is English ("Islam Goes Global"). zh titles 70, 73, 85, 86, 90 keep names in Latin letters ("与 al-Bahrayn 的通信", "al-Ji'ranah 的分配"). Uhud is spelt seven ways across the Chinese titles of parts 52-61. Subtitles were machine-checked only; they were not read one by one.

## PART-030 - Access control held everywhere it was tested

- **Severity:** Info.
- **Free part:** `kFreePartNumber = 15` in the app and `FREE_PART_NUMBER = 15` on the server agree. Part 15 returned 200 on all six endpoints in all 15 languages (90 of 90).
- **Paid parts:** 3,960 anonymous requests (99 parts; six endpoints in en, ar, fr, ur, bn; the content endpoint in the other ten languages) all returned 401 with the 35-byte body `{"error":"Authentication required"}`. No difference between languages, no content in any refusal.
- **Sibling routes:** `/api/thumbnails/16`, `/api/part/16/warm`, `/api/assets/signed-url` and `/api/r2/asset` for part-16 keys -> 401. `/api/media/video/16`, `/audio/16`, `/image` -> 410. `/api/debug/part-content`, `/api/stress-test/all-parts` -> 403. `/api/access/check`, `/api/mobile-progress/get` -> 401.
- **URL pattern:** media URLs are presigned R2 links (`https://seerah-media.<account>.r2.cloudflarestorage.com/<key>?X-Amz-...`), valid for 2 hours (images) or 4 hours (video, audio). Keys are predictable (`videos/Part 16.mp4`, `bengali/videos/Final_Part_16_Full.mp4`), but the bucket is private: the part-15 URL without its query string -> 400 `InvalidArgument: Authorization`; the guessed part-16 key unsigned -> 400 (HEAD); the part-15 signature moved onto the part-16 key -> 403 (HEAD). Paid media was only ever touched with HEAD. A HEAD on a valid signed URL also returns 403 because the signature covers GET, so the last test cannot tell a rejected signature from a rejected method; the unsigned tests are the conclusive ones.
- **Not tested:** a signed-in but unpaid account, an unverified account, an expired subscription.
- **Also seen:** `/api/health` is public and returns `{"status":"ok","database":"connected"}`.

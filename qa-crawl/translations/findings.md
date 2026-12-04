# Translation QA findings: The Muslim Man (static audit, 15 languages)

Scope: every user-facing string source under `seerah-mobile/seerah_app` (`lib/l10n/*`, `assets/i18n/*.json`, `assets/facts/**`, du'a library content, parts/reference data, notification/paywall/auth/error text, hard-coded literals in `lib/`). Static only: the app was not run, nothing under `lib/`, `assets/`, `android/`, `ios/`, `test/` was modified. All numbers below are produced by the scripts in `qa-crawl/translations/scripts/` (re-run order in `coverage.md`); wording findings come from reading the strings.

What "shown" means here: the value after the app's own fallback chain. For `t(lang,key)` that is: hand-written `_kStrings[key][lang]` (only if non-empty and different from English) → `assets/i18n/<lang>.json` `ui[key]` → `phrases[<English text>]` → `_kStrings[key][lang] ?? English ?? raw key`. `ar` and `en` never read the packs, so a missing `ar` value is English. `tv()` is the same without the `phrases` step. Placeholders are `{name}` and are substituted after lookup; numbers are rewritten to native digits (ar/fa/ur/hi/bn) or spoken Chinese numerals (zh) by `localizeNumerals`/`formatCourseNumber`. Screens that import `material.dart hide Text` + `localized_text.dart` (69 files) additionally pass every `Text(...)` string through `translateSalah()` (exact English-sentence lookup in `_p`/`morePhrases`/`extraPhrases`/`notifPhrases` + ~30 regex templates); `hintText:`, `tooltip:`, `label:` strings, `TextSpan`, and the 5 du'a-library screens (plain `Text`) get no lookup.

Not verified at runtime (static audit): actual clipping/wrapping, bidi rendering, which notification text the OS shows after a language switch. Those items are marked "confirm on device".

## Summary

| Severity | Findings |
|---|---:|
| Critical | 5 |
| High | 17 |
| Medium | 26 |
| Low | 4 |
| **Total** | **52** |

### Per-source coverage (missing = user sees English or a raw fallback; `=EN` = value stored but identical to English)

| Source | Keys | en | ar | fr | id | ms | zh | ru | sw | es | de | tr | hi | ur | bn | fa |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `app_strings` | 629 | 0 | 0 | **2** (+10=EN) | **52** (+8=EN) | **52** (+9=EN) | **51** (+3=EN) | **51** (+3=EN) | **52** (+11=EN) | **52** (+8=EN) | **52** (+19=EN) | **51** (+4=EN) | **51** (+3=EN) | **51** (+3=EN) | **51** (+3=EN) | **51** (+3=EN) |
| `salah._p` | 94 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `salah.morePhrases` | 117 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `salah.extraPhrases` | 247 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `salah.notifPhrases` | 7 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `salah.templates` | 48 | 0 | 0 | **3** | **3** | **3** | 0 | 0 | **3** | **13** | **15** | **1** | **1** | 0 | **1** | 0 |
| `quran_strings` | 59 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `surah_names` | 114 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `dua_taxonomy` | 120 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `dua_composed` | 23 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `dua_entries` | 95 | 0 | 0 | **21** | **21** | **21** | **21** | **21** | **21** | **21** | **21** | **21** | **21** | **21** | **21** | **21** |
| `parts_data` | 208 | 0 | 0 | 0 | 0 | 0 (+1=EN) | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `reference_data` | 353 | 0 | **27** | 0 (+48=EN) | 0 (+17=EN) | 0 (+50=EN) | 0 (+2=EN) | 0 | 0 (+79=EN) | 0 (+51=EN) | 0 (+54=EN) | 0 (+6=EN) | 0 | 0 | 0 (+7=EN) | 0 |
| `facts.facts` | 317 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `facts.miracles` | 67 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `facts.prophecies` | 100 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `facts.headings` | 3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `pack.phrases` | 727 | 0 | n/a | 0 (+81=EN) | 0 (+35=EN) | 0 (+74=EN) | 0 (+2=EN) | 0 (+1=EN) | 0 (+104=EN) | 0 (+72=EN) | 0 (+96=EN) | 0 (+11=EN) | 0 (+2=EN) | 0 (+3=EN) | 0 (+11=EN) | 0 (+8=EN) |
| `pack.ui-orphan` | 2 | **2** | **2** | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

Cell = number of keys missing for that language (bold when non-zero); `(+n=EN)` = additional keys whose stored value equals the English text (mostly proper nouns/loanwords, see TR-031 for the ones that are not).

Source notes:

- `app_strings`: lib/l10n/app_strings.dart `_kStrings` + assets/i18n/<lang>.json#ui (resolved exactly like `t()`)
- `salah._p`: lib/l10n/salah_phrases.dart `_p`
- `salah.morePhrases`: salah_phrases_more.dart `morePhrases`
- `salah.extraPhrases`: salah_phrases_extra.dart `extraPhrases`
- `salah.notifPhrases`: salah_phrases_more.dart `notifPhrases`
- `salah.templates`: dynamic templates/units/prayer names/Hijri months in the three salah_phrases files
- `quran_strings`: lib/l10n/quran_strings.dart (`tq`)
- `surah_names`: surah_names.dart (zh/ru/hi/bn only; ar/ur/fa use Arabic, Latin languages use the API transliteration by design)
- `dua_taxonomy`: dua_taxonomy_strings.dart `kDuaTaxonomyLabels`
- `dua_composed`: dua_composed_phrases.dart (wording + relations)
- `dua_entries`: lib/features/dua_library/data/content/*.dart (missing = UI shows the English meaning + "translation pending" note)
- `parts_data`: lib/core/data/parts_data.dart displayed fields only (part title/subtitle, era name); ar=*Ar fields, fr=parts_titles_fr.dart, others=phrase pack
- `reference_data`: lib/features/reference/data/reference_data.dart via `locField`/phrase pack
- `facts.facts`: assets/facts/facts*.json + assets/facts/i18n
- `facts.miracles`: assets/facts/miracles*.json
- `facts.prophecies`: assets/facts/prophecies*.json
- `facts.headings`: three card headings
- `pack.phrases`: assets/i18n/<lang>.json#phrases (727 English-keyed phrases; ar never uses the pack)
- `pack.ui-orphan`: pack `ui` keys with no `_kStrings` entry (unreachable)

### Per-language totals

| Lang | Table keys missing (English shown) | Stored but identical to English | Leaked MT tokens | Whitespace lost (glued sentences) | Script: Latin fragments | Script: wrong/foreign | RTL string risks | Length risk (>1.6x) | Added final punctuation | Lower-case initial |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| ar | 27 | 0 | 0 | 0 | 132 | 15 | 390 | 30 | 0 | 0 |
| fr | 26 | 58 | 0 | 3 | 0 | 0 | n/a | 104 | 1 | 2 |
| id | 76 | 25 | 21 | 5 | 0 | 0 | n/a | 50 | 0 | 0 |
| ms | 76 | 60 | 0 | 5 | 0 | 0 | n/a | 68 | 0 | 15 |
| zh | 72 | 5 | 0 | 5 | 172 | 17 | n/a | 22 | 0 | 0 |
| ru | 72 | 3 | 3 | 5 | 37 | 19 | n/a | 114 | 44 | 0 |
| sw | 76 | 90 | 33 | 5 | 0 | 0 | n/a | 69 | 1 | 0 |
| es | 86 | 59 | 1 | 5 | 0 | 0 | n/a | 78 | 29 | 13 |
| de | 88 | 73 | 0 | 5 | 0 | 0 | n/a | 133 | 2 | 1 |
| tr | 73 | 10 | 0 | 5 | 0 | 0 | n/a | 34 | 5 | 2 |
| hi | 73 | 3 | 4 | 5 | 27 | 23 | n/a | 42 | 2 | 0 |
| ur | 72 | 3 | 1 | 5 | 142 | 32 | 388 | 52 | 196 | 0 |
| bn | 73 | 10 | 1 | 5 | 37 | 45 | n/a | 43 | 1 | 0 |
| fa | 72 | 3 | 1 | 5 | 153 | 40 | 421 | 49 | 0 | 0 |

"Table keys missing" excludes the hard-coded English literals of TR-008, TR-009, TR-010, TR-012, TR-013, TR-014, TR-015, TR-022 and TR-039, which are missing in **all 14** non-English languages on top of these numbers, and excludes `pack.phrases` rows (already counted through `parts_data`/`reference_data`).

### Raw scan sizes

- String literals inspected in screens/services/models (data tables excluded): 905 — NOT-IN-TABLE: 385, IN-TABLE-BUT-CHECK-CALLSITE: 307, TRANSLATED: 213
- `t()/tv()/tq()` keys used but undefined: 0; dead `_kStrings` keys: 73; dead `tq` keys: 1; dynamic-key call sites reviewed: 24
- Layout-level RTL hits: 179 (directional icon: 37, Alignment.*Left/Right: 34, MainAxisAlignment/Row with physical order: 23, arrow glyph in string: 23, EdgeInsets.only(left/right): 16, TextDirection.ltr forced: 14, toUpperCase() on UI text: 10, Positioned(left/right): 9, EdgeInsets.fromLTRB (asymmetric): 6, TextAlign.left/right: 4, BorderRadius.only(…Left/Right): 2, Border(left/right): 1)
- Numeral-rewrite risk strings: 82 (ur: 17, hi: 17, bn: 17, fa: 15, ar: 9, zh: 7)

---

## Critical

### TR-001 [Critical] Machine-translation placeholder tokens leaked into shipped strings (`XPNX`, `XSawsx`, `XPPCTX`, `एक्सपीएचएनएक्स`, `ایکس پی ایچ این ایکس` …)
- Languages: sw (33 keys), id (21), hi (4), ru (3), es (1), fa (1), ur (1), bn (1): 65 strings.
- Source: `assets/i18n/<lang>.json` (`ui`, `phrases`) and `assets/facts/i18n/id.json`, `bn.json`. Full list: `work/mt_artifacts.txt` section `leaked-token`.
- English → current:
  - `nPartsSuffix` "{n} parts" → sw "Sehemu za XPNX {n}", hi "एक्सपीएचएनएक्स भाग {n}"
  - `watchPartN`, `readPartN`, `quizPartN`, `audioPartN`, `listenPartN`, `briefingPartN`, `keyFactsPartN`, `flashcardsPartN`, `slidesPartN`, `infographicsPartN`, `mindmapPartN` "… — Part {n}" → sw "Tazama - Sehemu ya XPNX {n}" etc. (every tab title of a part)
  - `partNotAvailable` "Part {n} isn't available right now. Please try again." → sw "Sehemu ya XPNX haipatikani kwa sasa. Tafadhali jaribu tena. {n}" (number lands after the sentence)
  - `assetNotAvailableGeneric` → sw "XPTITLEX haipatikani kwa sasa. Tafadhali jaribu tena. {title}"; `sectionNotAvailable` → sw "XPSECTIONX haipatikani kwa sehemu hii {section}"
  - `scoreLabel` "Score: {n}" → sw "Alama: XPNX {n}", hi "स्कोर: एक्सपीएचएनएक्स {n}"; `countCards` → sw "XPNX kadi {n}", hi "एक्सपीएचएनएक्स कार्ड {n}"; `nPassed` → hi "एक्सपीएचएनएक्स उत्तीर्ण हुआ {n}"
  - `passedWithPct` "You passed with {pct}%" → ru "Вы прошли с XPPCTX% {pct}", sw "Umefaulu kwa XPPCTX% {pct}", es "Pasaste con XPPHPCTX% {pct}"
  - `scoreOutOfCorrect` "{score} out of {total} correct" → fa "XPHSOREX از {total} درست است {score}"
  - `slideN` "Slide {n}" → ur "سلائیڈ ایکس پی ایچ این ایکس {n}", sw "Telezesha XPNX {n}"
  - `resourceTypesStat`, `unlockFullProgressBody` → ru "…XPPARTSX является частью каждого {parts}", "Получите доступ ко всем частям XPPARTSX всех эпох {eras}…"
  - `versionLabel` → sw "Toleo la XPVX {v}"; `motherLabel` → sw "Mama: XPNAMEX {name}"; `avatarLabelSuffix` → sw "XPLABELX avatar {label}"; `percentComplete` → sw "XPNX% imekamilika {n}"; `hasSuccessfullyCompleted` (certificate text) → sw "imekamilisha sehemu zote za XPNX\nya Sirah ya Mtume Muhammad ﷺ {n}"
  - id: the ﷺ sign became a token: `welcomeTagline` → "Pelajari kehidupan\nNabi Muhammad XSawsx\ndalam 100 bagian terstruktur"; Part 100 title "Rumah Tangga Nabi XSawsx"; reference section "Istri, anak, dan rumah tangga Nabi XSawsx"; 13 facts (`facts#23, 38, 100, 133, 149, 208, 212, 213, 219, 250, 282, 284`, `miracles#16`) "Nabi XSawsx …"
  - bn `facts#125`: "নবী ﷺ এবং আয়েশা XRadiallahxa এক পাত্র থেকে…"
- What is wrong: the translation pipeline masked `{n}`/`ﷺ`/honorifics with tokens and failed to restore them. The real placeholder was appended at the end, so the number/name appears in the wrong place next to a garbage token. The placeholder set check passes (the `{n}` is present), which is why this was not caught.
- Where: Welcome screen tagline (id), every Part screen tab title and quiz result (sw/hi/ru/es/fa/ur), Resources stats (ru), certificate (sw), Profile version line (sw), "Did you know" cards (id/bn).
- Fix: re-translate these 65 strings by hand. Examples: sw "Sehemu {n}", "Tazama — Sehemu ya {n}", "Alama: {n}", "Umefaulu kwa {pct}%", "Toleo {v}", "Slaidi {n}"; hi "{n} भाग", "स्कोर: {n}", "{n} कार्ड", "{n} उत्तीर्ण"; ru "Вы прошли с результатом {pct}%"; es "Aprobaste con {pct} %"; fa "{score} از {total} درست"; ur "سلائیڈ {n}"; id replace `XSawsx` with `ﷺ`; bn replace `XRadiallahxa` with "রাদিয়াল্লাহু আনহা". Add a CI check for `\bX[A-Z]{1,10}X\b|X[A-Z][a-z]+x[a-z]*` and its transliterations.

### TR-002 [Critical] Sign-up consent sentence is glued together and mistranslated in 13 languages
- Languages: fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa (correct only in en, ar).
- Source: `lib/l10n/app_strings.dart` `byContinuingYouAgreeToOur` (L1272), `andConnector` (L1277); values from `assets/i18n/<lang>.json#ui`; built in `lib/features/auth/screens/signup_screen.dart:337-348` as four `TextSpan`s with no separators.
- English: "By continuing you agree to our " + "Terms of Use (EULA)" + " and " + "Privacy Policy".
- Current (pack values have no leading/trailing spaces and were translated as stand-alone sentences): fr "En continuant, vous acceptez notre" + "Conditions d'utilisation (CLUF)" + "et" + "politique de confidentialité" → "…acceptez notreConditions d'utilisation (CLUF)etpolitique de confidentialité"; de "Indem Sie fortfahren, stimmen Sie unserem zu" + … + "Und" + …; tr "Devam ederek şunları kabul etmiş olursunuz:" + … + "Ve"; id "Dengan melanjutkan, Anda menyetujui kami" ("you approve us") + … + "Dan"; hi "जारी रखकर आप हमारी बात से सहमत हैं" ("you agree with what we say"); ur "جاری رکھ کر آپ ہماری بات سے اتفاق کرتے ہیں۔" (ends with a full stop before the links); bn "…আপনি আমাদের সাথে সম্মত হন"; fa "با ادامه دادن با ما موافقت می کنید" ("you agree with us"); sw "Kwa kuendelea unakubali yetu"; es "Al continuar aceptas nuestra"; ru "Продолжая, вы соглашаетесь с нашими"; zh "继续即表示您同意我们的" + … + "和" (zh is the only one that reads correctly).
- What is wrong: the legally relevant consent line renders as run-together or nonsensical text; `whitespace-lost` check: 5 keys × 12-13 languages.
- Where: Create Account screen, under the form.
- Fix: stop concatenating. Use one sentence per language with markers, e.g. key `agreeTermsPrefix` already exists and is correct in every language ("By continuing you agree to our Terms of Use (EULA) and Privacy Policy.") but is unused; split it on `{terms}`/`{privacy}` placeholders: fr "En continuant, vous acceptez nos {terms} et notre {privacy}.", de "Mit dem Fortfahren stimmen Sie unseren {terms} und unserer {privacy} zu.", tr "Devam ederek {terms} ve {privacy} belgelerini kabul etmiş olursunuz.", hi "जारी रखकर आप हमारी {terms} और {privacy} से सहमत होते हैं।", ur "جاری رکھ کر آپ ہماری {terms} اور {privacy} سے اتفاق کرتے ہیں۔", fa "با ادامه، {terms} و {privacy} ما را می‌پذیرید."

### TR-003 [Critical] Chinese shows Swahili-like garbage for "Remind me to make du'a"
- Language: zh.
- Source: `lib/l10n/salah_phrases_extra.dart:2030` (`extraPhrases`, 13th list item).
- English: "Remind me to make du'a". Current zh: "Tumezee kuomba dua" (sw slot holds the correct "Nikumbushe kuomba dua").
- What is wrong: wrong language/script in the zh position (only entry in the three phrase tables with zero CJK characters).
- Where: Du'a for loved ones → settings switch.
- Fix: zh "提醒我做祈祷" (or "提醒我为亲人祈祷").

### TR-004 [Critical] Support e-mail address is rewritten with native/Chinese numerals
- Languages: ar, fa, ur, hi, bn, zh.
- Source: `lib/features/profile/screens/contact_us_screen.dart:112` `tv(lang, 'couldNotOpenEmailApp', {'email': 'themuslimman77@gmail.com'})`; `lib/l10n/app_strings.dart` `tv()` (L4067-4081) localizes every string variable and the whole result; also `lib/features/profile/screens/legal_text_screen.dart:226,306` (legal paragraphs rendered through the numeral-localizing `Text`).
- English: "Could not open an email app. Please email us at {email}."
- Current: ar "…themuslimman٧٧@gmail.com", fa/ur "themuslimman۷۷@gmail.com", hi "themuslimman७७@gmail.com", bn "themuslimman৭৭@gmail.com", zh "themuslimman七十七@gmail.com". (In id…fa the sentence itself is also English, see TR-010.) The Contact card itself is protected (`forceLtrSubtitle`), the error snackbar and the Privacy/Terms paragraphs are not; the English legal text also becomes "٧-Day Clarity Guarantee", "children under ١٣".
- What is wrong: the user is given an address that does not exist as typed; digits inside identifiers must not be localized.
- Where: Contact Us → snackbar when no mail app; Privacy Policy §10 and Terms §11.
- Fix: do not run `localizeNumerals` on string variables in `tv()` (only on `num`), and render e-mail/URL/version/legal text with the plain `material.Text`.

### TR-005 [Critical] Corrupted honorifics inside Persian, Bengali and Chinese fact texts
- Languages: fa, bn, zh.
- Source: `assets/facts/i18n/fa.json`, `bn.json`, `zh.json`; `assets/i18n/bn.json#phrases`.
- English: "…Aisha رضي الله عنها…", "The Conversions of Hamzah and Umar رضي الله عنهما".
- Current: fa `facts#33`, `#86` "عایشه رضي الله عنهA", `#82`, `#125` "رضي الله عنهa"; bn `facts#33`, `#82` "رضي الله عنهa/عنهA", Part 26 title "হামজাহ এবং উমর رضي الله عنهMA এর ধর্মান্তর"; zh `facts#82` "艾莎·رضي الله عنهā", `#86` "عنهA", `#125` "عنهâ".
- What is wrong: the last Arabic letters of the honorific were replaced by Latin "A/a/MA/ā/â" (script mixing, visibly broken in an RTL run). Not altering the wording, only flagging the corruption.
- Where: Seerah hub "Did you know?" card; Lessons list (Part 26, bn).
- Fix: restore "رضي الله عنها" / "رضي الله عنهما" (or the language's own form: fa "رضی‌الله‌عنها", bn "রাদিয়াল্লাহু আনহা/আনহুমা").

---

## High

### TR-006 [High] "Watch" translated as wristwatch on the Part menu and tab title
- Languages: fr, id, zh, tr, hi, bn (key `watch`); zh, ru, fa (key `watchPartN`).
- Source: `assets/i18n/<lang>.json#ui`; used at `lib/features/course/screens/part_screen.dart:380`.
- English: "Watch"; "Watch — Part {n}".
- Current: fr "Montre", id "Jam tangan", zh "手表", tr "Kol saati", hi "घड़ी", bn "ঘড়ি"; `watchPartN` zh "手表 — {n} 部分", ru "Часы — часть {n}", fa "ساعت - قسمت {n}".
- Fix: fr "Regarder", id "Tonton", zh "观看" / "观看 — 第{n}部分", tr "İzle", hi "देखें", bn "দেখুন", ru "Смотреть — часть {n}", fa "تماشا — بخش {n}".

### TR-007 [High] 46 live UI keys have no translation in 12 languages (English shown)
- Languages: id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa (each 51-52 `app_strings` keys missing; ar and fr have them). `markAsRead` and `tapToCount` are missing in fr as well.
- Source: `lib/l10n/app_strings.dart` (only en/ar/fr inline) and absent from every `assets/i18n/<lang>.json#ui`. List with screens: `work/fallback_live.txt`.
- Keys and where they appear:
  - Forgot-password flow (`login_screen.dart`): `forgotPasswordPrompt` "Enter your email and we'll send you a reset link", `sendResetLink` "Send Reset Link", `resetLinkSent`, `resetLinkHint`, `backToSignIn` "Back to Sign In", `resetEmailFailed`.
  - Change Password screen (entire form): `currentPassword`, `enterCurrentPassword`, `newPasswordField`, `atLeast8Chars`, `confirmNewPassword`, `reenterNewPassword`, `passwordsMatch`, `passwordsDontMatch`, `updatePasswordButton`, `passwordUpdatedSuccess`, `saving`, `couldNotUpdatePassword`.
  - Account/Billing (`profile_screen.dart`): `currentPlan`, `individualPlan`, `familyPlan`, `lifetimeAccess`, `renewsOn` "Renews {date}", `cancelsOn` "Cancels {date}", `billedViaAppStore`, `billedViaPlayStore`, `exitGuestMode`, `exitGuestModeQuestion`, `welcomeTour`, `guest` (pack value is the English word "Guest"), `accountSettings` (profiles screen).
  - Home/Seerah: `continuePartNamed` "Continue Part {n}: {title}", `prayerTimesUnavailable` "Set your location to see prayer times", `nOfNCompleted` "{done} of {total} parts completed", `welcomeTitleLine1` "Complete Seerah", `freePartStartDescription`, `freeSample` "Free sample", `getTheFullCourse` "Get the full course", `alreadyLearningPrompt`.
  - Dialogs/other: `lockedNavBody` (locked-tab dialog body), `appearance` (theme row label), `faqQPayment`/`faqAPayment` (Help & FAQ), `legalLastUpdated` "Last updated: {date}", `couldNotOpenEmailApp`, `markAsRead`, `tapToCount` (du'a card).
- What is wrong: English sentences inside otherwise translated screens; for ar/fa/ur/hi/bn/zh the digits inside the English are still localized ("Part ۱۵", "At least 八 characters").
- Fix: add the 46 keys to the 12 packs (or inline). Not rescued by the `Text` wrapper: none of these English strings exist in the salah phrase tables (only `navQuran`/`navSalah` are rescued, by an explicit `translateSalah()` at `app_shell.dart:153-163`).

### TR-008 [High] "What's New" du'a spotlight screen is English in all 14 languages
- Languages: all except en.
- Source: `lib/features/onboarding/screens/dua_feature_intro_screen.dart:66,134,146,187,201` (file has the localized `Text`, but none of the literals is in `_p`/`morePhrases`/`extraPhrases`).
- English/current: "What's New", "Du'a for Your Loved Ones", "Add the people you love — parents, siblings, children, and more — and get a gentle reminder to make du'a for them. When it's time, …", "Try It Now", "Maybe Later".
- Note: `extraPhrases` has "What's New in This Update" and "Du'a for your loved ones" (different wording/case), so the lookup misses.
- Fix: add these five sentences to `extraPhrases` (or reuse the existing entries verbatim).

### TR-009 [High] Onboarding feature page "Du'a for Your Loved Ones" is English in all 14 languages
- Source: `lib/features/onboarding/screens/intro_screen.dart:159-165` (`_FeaturePage` title + description). The four sibling pages (lines 140-184) are in the tables and translate.
- Where: first-run / "What's New in This Update" funnel, page 4.
- Fix: add the title-case title and this exact description to `extraPhrases`.

### TR-010 [High] Du'a library detail screen: counter, favorites menu, source and repetition labels are English
- Languages: all except en.
- Source: `lib/features/dua_library/screens/dua_entry_detail_screen.dart` (plain `material.Text`, no lookup): L120 `'${_index + 1} of ${entries.length}'`, L273-274 "Remove from favorites" / "Add to favorites", L318 `entry.source` ("Sahih Muslim 597", "Sahih al-Bukhari 6324 (narrated by Hudhayfah)"), L328 `repetitionSource`, L227 `repetitionLabel` (e.g. "100 times daily"), L94 app-bar title falls back to the English `entry.title`; plus `markAsRead`/`tapToCount` (TR-007).
- Fix: add keys (`duaXofY`, `addToFavorites`, `removeFromFavorites`), translate `repetitionLabel`, localize collection names in `source`.

### TR-011 [High] 21 du'a entries have a meaning only in Arabic and English
- Languages: fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa.
- Source: `lib/features/dua_library/data/content/after_salah_content.dart` (L244 `after_salah_istighfar`, L269 `after_salah_tahlil`, L299 `after_salah_ayatul_kursi`, L321 `after_salah_three_quls`, L341 `after_salah_other_forms_note`), `daily_life_content.dart` (L40 `daily_life_before_sleeping`, L61 `upon_waking`, L85 `waking_during_night`, L123 `after_frightening_dream`, L462 `getting_dressed`, L490 `wearing_new_clothes`, L696 `forgot_bismillah`, L819 `someone_feeds_you`, L843 `breaking_the_fast`, L1111 `stopping_somewhere`), `morning_evening_content.dart` (L197, L229, L274, L319 `sayyid_al_istighfar`, L357, L381).
- Behaviour: `DuaEntry.textFor()` returns the English meaning plus the note `duaTranslationPending` ("Showing English — this translation hasn't been through our verified-source pipeline yet…", translated in all 15 languages). The other 74 entries carry all 15 languages. No language is "present but unverified".
- Fix: source verified translations for these 21 (scripture: do not machine-translate).

### TR-012 [High] Du'a-for-loved-ones screen: five visible literals are not in the phrase tables
- Languages: all except en.
- Source: `lib/features/salah/screens/dua_reminders_screen.dart:80` "Make dua now" (primary button), `:90` "Your loved ones" (section header), `:129` "Your list stays on this phone.", `:140` "Off", `:883` and `:194` "Living" (segment label and person subtitle). The table only has the longer sentence "Du'as of forgiveness are for Muslim loved ones. … Your list stays on this phone." (`salah_phrases_extra.dart:2334`), while the screen (L874) uses the shorter "Du'as of forgiveness are for Muslim loved ones. For anyone else, ask Allah for guidance." which is also not found.
- Fix: add the six strings to `extraPhrases`.

### TR-013 [High] Home dashboard countdown shows "in 5 minutes" / "in 2 hours" in English
- Languages: all except en.
- Source: `lib/features/dashboard/screens/dashboard_screen.dart:218-247` builds `'in ${_friendlyCountdown(…)}'` → "in 1 hour", "in 2 hours", "in 1 minute", "in 5 minutes". `translateSalah` only handles `^in [\dhms ]+$` (`salah_phrases.dart:1434`), so only "in 1h 14m" / "in 45s" translate.
- Where: Home → next-prayer card.
- Fix: return the compact form always, or extend the regex/table for "N minutes"/"N hours".

### TR-014 [High] App tour: four step titles stay English
- Source: `lib/features/tour/app_tour.dart:53` "Prayer times", `:65` "Du'a", `:71` "Seerah", `:77` "Account" (rendered by `Text(spec.title)` L260; the four other titles and all eight bodies are in the tables).
- Fix: add to `extraPhrases` (or use `t(lang,'account')`, `'navSeerah'`, `'duaTabTitle'`).

### TR-015 [High] iOS AlarmKit prayer alarm: title and prayer name are sent untranslated
- Source: `lib/features/salah/services/ios_alarmkit_service.dart:212-213` (`'prayerDisplayName': prayer.displayName`, `'title': AppStrings.incomingCallTitle` = "Allah Is Calling") while the two button labels on L218-219 are translated; fallback `'$prayerName Prayer'` at L37.
- Where: iOS 26+ system prayer alarm (lock screen).
- Fix: wrap both in `translateSalah(salahLang, …)` like the notification path (`local_notification_service.dart:621-627`).

### TR-016 [High] Paywall plan name "Lifetime" mistranslated
- Languages: zh, ru, es, de, fa (ms lower-case).
- Source: `assets/i18n/<lang>.json#ui.planLifetime`; shown by `t(lang, plan.nameKey)` in `pricing_screen.dart:817` and `landing_screen.dart:868`.
- Current: zh "寿命" (lifespan), ru "Продолжительность жизни" (life expectancy), es "Vida" (life), de "Lebensdauer" (service life), fa "طول عمر" (longevity), ms "seumur hidup".
- Fix: zh "终身", ru "Навсегда", es "De por vida", de "Lebenslang", fa "مادام‌العمر", ms "Seumur hidup". (`lifetimeAccessCaption` in the same languages is already right: "终身访问", "Доступ навсегда".) Also `planMonthly` hi "महीने के" → "मासिक".

### TR-017 [High] Welcome screen "Sign in" link shows a stale "Returning?" translation
- Languages: id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa.
- Source: `welcomeReturning` (app_strings.dart L405); English is now "Sign in" (ar/fr updated), packs still translate the old text: id/ms "Kembali?", zh "回来了？", ru "Возвращаешься?", sw "Unarudi?", es "¿Volviendo?", de "Rückkehr?", tr "Geri mi dönüyorsun?", hi "लौट रहे हैं?", ur "لوٹ رہے ہیں؟", bn "ফিরছেন?", fa "بازگشت؟". Used at `welcome_screen.dart:179`.
- Fix: id "Masuk", ms "Log masuk", zh "登录", ru "Войти", sw "Ingia", es "Iniciar sesión", de "Anmelden", tr "Giriş yap", hi "साइन इन करें", ur "سائن ان کریں", bn "সাইন ইন করুন", fa "ورود".

### TR-018 [High] Paywall subscription disclosure: glued to the links and out of date
- Languages: id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa (fr glued only).
- Source: `subLegalCompact` (L3382), `subLegalFull` (L3390); `lib/core/widgets/subscription_legal_text.dart:66-81` appends the "Privacy Policy" link directly after the text, relying on the trailing space that exists only in en/ar/fr hand strings.
- Current: pack text ends without a space → "…account settings.Privacy Policy · Terms"; pack text also still contains the sentence "Lifetime plans are one-time purchases." (e.g. de, id, zh "终身计划是一次性购买。") that the current English/Arabic/French disclosure no longer has.
- Fix: add the separator in code, re-translate from the current English.

### TR-019 [High] Bottom-nav "Account" means "bill/ledger" in Russian and Bengali
- Languages: ru, bn.
- Source: `account` (pack `ui`), used for the 5th tab label at `app_shell.dart:189`. ru "Счет" (invoice/bank account), bn "হিসাব" (calculation/ledger); `noAccountYet` bn "এখনো কোনো হিসাব নেই".
- Fix: ru "Аккаунт" (or "Профиль"), bn "অ্যাকাউন্ট".

### TR-020 [High] Course "parts" translated as spare parts / components
- Languages: ru, es, zh, fa, ur, tr.
- Source: pack `ui`: `nPartsSuffix`, `parts`, `partN`, `searchPartsEllipsis`, `noPartsFound`, `passQuizForNParts`.
- Current: ru `partN` "Деталь {n}", `nPartsSuffix` "Запчасти {n}", `searchPartsEllipsis` "Поиск запчастей…", `noPartsFound` "Запчасти не найдены"; es "Piezas {n}", "Buscar piezas…", "No se encontraron piezas", `parts` "regiones"; zh "{n}零件", "搜索零件...", "没有找到零件", "{n} 部件测验"; fa "قطعات {n}", "جستجوی قطعات …", "هیچ قطعه ای یافت نشد"; ur "کوئی پرزہ نہیں ملا"; tr `partN` "Parça {n}" (the rest of tr uses "Bölüm").
- Where: Lessons list header/search/empty state, part titles, progress.
- Fix: ru "Часть {n}", "{n} частей", "Поиск по частям…", "Части не найдены"; es "Parte {n}", "{n} partes", "Buscar partes…"; zh "第{n}部分", "共{n}部分", "搜索章节…", "未找到章节"; fa "بخش {n}", "{n} بخش", "جستجوی بخش‌ها…"; ur "کوئی حصہ نہیں ملا"; tr "Bölüm {n}".

### TR-021 [High] Core buttons with a wrong word
- Languages/keys (pack `ui`):
  - `close` "Close": es "Cerca" (= near), tr "Kapalı" (= closed/off), ru "Закрывать". Fix: es "Cerrar", tr "Kapat", ru "Закрыть".
  - `retry` "Retry": es "Rever". Fix: "Reintentar".
  - `viewPlans` "View Plans": es "Ver planos" (blueprints). Fix: "Ver planes".
  - `claim` "Claim" (pending-purchase banner, `ui_kit.dart:594`): zh "宣称", es "Afirmar", tr "İddia", fa "ادعا کنید", ar "مطالبة", hi "दावा", ur "دعویٰ", bn "দাবি" (all "assert/allegation"). Fix: zh "领取", es "Reclamar", tr "Talep et", fa "دریافت", ar "استلام", hi "प्राप्त करें", ur "حاصل کریں", bn "গ্রহণ করুন".
  - `back` "Back": ms "belakang" (the rear), sw "Nyuma" (behind). Fix: ms "Kembali", sw "Rudi".
  - `signIn`/`signInLower` hi "दाखिल करना" (to admit/file). Fix: "साइन इन करें".
  - `clearSearch` hi "स्पष्ट खोज" ("obvious search"), bn "সাফ অনুসন্ধান". Fix: hi "खोज साफ़ करें", bn "অনুসন্ধান মুছুন".
  - `lessons` zh "教训" (a lesson learned the hard way). Fix: "课程".
  - `completed` zh "完全的", hi "पुरा होना।" (misspelt, with full stop). Fix: zh "已完成", hi "पूर्ण".

### TR-022 [High] Android notification channels, ticker text and several Salah literals are English only
- Languages: all except en.
- Source: `lib/features/salah/services/local_notification_service.dart:207-229` (`'Salah Reminders'`, `'Reminders when prayer time enters'`, `'Duha & Qiyam'`, `'Reminders when Duha or Qiyam begins'`, `"Du'a for loved ones"`, `"Du'a for loved ones (full screen)"`, `"Optional reminders to make du'a for the people you love"`), `:572`, `:869` ticker `'Prayer time'`. Channel names are shown in Android system notification settings; they are created once with the English text.
- Also untranslated literals in translated screens: `salah_section.dart:378` "Prayer times are unavailable right now."; `settings_screen.dart:437` "Full-screen takeover" (du'a full-screen switch title); `manual_location_screen.dart:243,251` "Couldn't load the city database. …" / "Try again"; `video_tab.dart:744-745` tooltips "Exit fullscreen"/"Fullscreen"; `surah_reader_screen.dart:455` tooltip "Quran Font"; `dua_reminders_screen.dart:59,105,300` tooltips "Settings"/"Remove" (in table, but `tooltip:` is not looked up); `profile_screen.dart:1393` "Error report copied to clipboard."; `prayer_settings.dart:85-92` adhan attribution strings "Public domain (CC0), via Wikimedia Commons", "Bundled recording" (English wherever `AthanSound.attribution` is displayed).
- Notification titles/bodies/actions themselves are translated (`translateSalah(salahLang, …)`; verified present: "Allah Is Calling", "{p} has entered", "Pray Now", "Decline", "Answer", "Dismiss", "Your Salah Reminder", "Return for {p}.", "You have not answered yet", "{p} time is still open.", "Duha time", "Qiyam time", refresh and test reminders, "Du'a for your loved ones", "Take a moment to make du'a for {p}.").
- Fix: translate channel names at creation with `salahLang`; add the literals to the tables; pass tooltips through `sl()`.

---

## Medium

### TR-023 [Medium] Common action labels are infinitives, wrong register or rude imperatives
- Source: pack `ui` (machine translated). Examples (English → current → suggested):
  - `cancel`: id "Membatalkan" → "Batal"; de "Stornieren" → "Abbrechen"; tr "İptal etmek" → "İptal"; hi "रद्द करना" → "रद्द करें"; fa "لغو کنید" → "لغو".
  - `next`: es "Próximo" → "Siguiente"; de "Nächste" → "Weiter"; ru "Следующий" → "Далее".
  - `searchEllipsis`: id "Mencari…" → "Cari…"; tr "Aramak…" → "Ara…"; hi "खोजना…" → "खोजें…".
  - `goBack`: de "Geh zurück" (du, rest of app uses Sie), ru "Возвращаться", hi "वापस जाओ", ur "واپس جاؤ", ms "Pergi Balik", tr "Geri gitmek" → "Zurück", "Назад", "वापस जाएँ", "واپس جائیں", "Kembali", "Geri dön".
  - `skipForNow` hi "अभी के लिए छोड़ दे"; `deleteAccount` hi "खाता हटा दो"; `listen` ur "سنو", fa "گوش کن"; `watch` ur "دیکھو" → polite forms ("छोड़ें", "खाता हटाएँ", "سنیں", "گوش کنید", "دیکھیں").
  - `keepGoing`: ru "Продолжать идти!", tr "Devam etmek!", hi "जाता रहना!", id "Terus berlanjut!" → "Так держать!", "Devam et!", "जारी रखें!", "Teruskan!".
  - `gotIt`: de "Habe es", sw "Nimeipata", es "Entiendo" → "Verstanden", "Nimeelewa", "Entendido".
  - `add` id "Menambahkan", `done` tr "Tamamlamak", `edit` tr "Düzenlemek", `listen` tr "Dinlemek", `read` tr "Okumak", id "Membaca", `navProgress` tr "İlerlemek" → "Tambah", "Bitti", "Düzenle", "Dinle", "Oku", "Baca", "İlerleme".
  - `support`: id "Mendukung", ru "Поддерживать", fa "پشتیبانی کنید" (verbs), ur "حمایت", es "Apoyo", fr "Soutien" → "Dukungan", "Поддержка", "پشتیبانی", "معاونت", "Ayuda/Soporte", "Assistance".
  - `signOut`: es "Desconectar", sw "Ondoka", fa "از سیستم خارج شوید" → "Cerrar sesión", "Toka", "خروج".
- Where: every dialog and form in the Seerah/Account half of the app.

### TR-024 [Medium] "OK" rendered in shouting capitals
- `ok`: fr "D'ACCORD", es "DE ACUERDO", ru "ХОРОШО", sw "SAWA", tr "TAMAM", id "OKE". Fix: "OK" (fr/es/ru/id), "Sawa", "Tamam".

### TR-025 [Medium] Status and section labels translated as third-person verbs or wrong senses
- `studied` (Resources stats, `resources_screen.dart:587`): id "Belajar", ms "belajar", sw "Alisoma" (he studied), es "Estudió", ru "Изучал", de "Studiert", tr "okudu", bn "পড়াশুনা করেছে", fa "مطالعه کرد", ur "تعلیم حاصل کی۔". Fix: "Dipelajari", "Imesomwa", "Estudiado", "Изучено", "Gelernt", "Çalışıldı", "পড়া হয়েছে", "مطالعه‌شده", "پڑھا گیا".
- `completed`: ru "Завершенный" → "Завершено"; de "Vollendet" → "Abgeschlossen"; tr "Tamamlanmış" → "Tamamlandı".
- `locked`: hi "बंद" (closed) → "लॉक"; es "bloqueado" (lower case).
- `audio` zh "声音的" → "音频"; `legal` zh "合法的", ms "sah", ru "Юридический" → "法律信息", "Undang-undang", "Правовая информация"; `learnerProfile` fa "نمایه زبان آموز" (language learner) → "نمایهٔ یادگیرنده"; `tapToSwitchLearner` sw "kijifunzaji" → "mwanafunzi".
- `featureWatchListenReadDetail` de "Lesung" → "Lesen".

### TR-026 [Medium] Study-material names: wrong or inconsistent
- `featurePracticeReviewDetail` sw "Tochi · Maswali · Slaidi" ("Tochi" = torch/flashlight for Flashcards). Fix: "Kadi za kukumbuka".
- `briefing`: es "Instrucciones", hi "वार्ता", fa "توجیهی", id "Catatan" vs `briefingPartN` id "Pengarahan", es "Informe", fa "خلاصه": two renderings of one tab per language. Pick one (es "Resumen", hi "सारांश", fa "خلاصه", id "Ringkasan").
- `quiz`: ru "Контрольный опрос" vs "Викторина" vs "Тесты"; fa "امتحان" vs "مسابقه" vs "آزمون"; es "Prueba" vs "Cuestionario"; tr "Sınav" vs "Test"; sw "Maswali" vs "chemsha bongo". Pick one each (ru "Тест", fa "آزمون", es "Cuestionario", tr "Test").
- `flashcards`: id "Kartu flash" (literal) → "Kartu hafalan"; sw/ms left as "Flashcards" in some keys.
- `includedNotes`/`includedReadingNotes` "Reading notes & briefings" parsed as the verb "to read notes": id "Membaca catatan & briefing", de "Notizen und Briefings lesen", tr "Notları ve brifingleri okuma", ru "Чтение заметок и брифингов", fa "خواندن یادداشت ها و جلسات توجیهی", also hi/ur/bn/ms. Fix: de "Lesenotizen & Zusammenfassungen", id "Catatan bacaan & ringkasan", ru "Конспекты и краткие обзоры".

### TR-027 [Medium] Templates with wrong structure or meaning
- `continueFullCourse` "Continue the full {n}-part course": fr "Continuer le cours complet sur la partie {n}", es "Continúe el curso completo de la parte {n}", id/ms "…kursus penuh bagian {n}", sw, tr (= "course of part n"); fa "دوره کامل {n}-part را ادامه دهید" (English left in). Fix: fr "Continuer le cours complet en {n} parties", es "Continuar el curso completo de {n} partes", fa "ادامهٔ دورهٔ کامل {n} بخشی".
- `questionXofY`: zh "{y} 的问题 {x}", tr "{y}'in {x} sorusu". Fix: zh "第 {x} 题，共 {y} 题", tr "Soru {x} / {y}".
- `scoreOutOfCorrect`: zh "{score} 超出 {total} 正确" (= exceeds), de "{score} aus {total} korrekt". Fix: zh "答对 {score}/{total}", de "{score} von {total} richtig".
- `passedWithPct`: zh "您通过了 {pct}%"; tr "{pct}% ile geçtiniz" (Turkish puts % first). Fix: zh "您以 {pct}% 的成绩通过", tr "%{pct} ile geçtiniz".
- `welcomeCourseHeadline` sw "100-Sehemu ya Kozi ya Seerah" → "Kozi ya Seerah ya Sehemu 100"; `welcomeRestore` hi "पुनःस्थापन क्रय" → "खरीदारी पुनर्स्थापित करें"; `welcomeRestoreSuccess` id "Akses penuh tidak terkunci" → "Akses penuh terbuka"; `featureTrackProgressDetail` bn "…সেখান থেকে উঠুন" → "যেখানে থেমেছিলেন সেখান থেকে শুরু করুন"; `youHaveFullAccess` bn "আপনি কোর্স সম্পূর্ণ অ্যাক্সেস আছে" → "কোর্সে আপনার পূর্ণ অ্যাক্সেস আছে".
- `faqACertHow` zh contains untranslated "Complete 用户".

### TR-028 [Medium] "JazakAllahu Khayran!" transliterations
- zh "贾扎克阿拉胡凯兰！" (phonetic, meaningless) → "愿真主回赐你！"; ur "جزاک اللہ خیران!" → "جزاک اللہ خیراً!"; fa "جزک الله خیران!" (misspelt) → "جزاک‌الله خیراً!". Purchase-success dialog (`pricing_screen.dart`, `landing_screen.dart`).

### TR-029 [Medium] Fact category tags: religiously imprecise or wrong words
- Source: `assets/facts/i18n/<lang>.json` (category/type values, shown as the tag on the "Did you know?" card).
- "Worship": hi "पूजा", bn "পূজা" (Hindu ritual worship), id "Memuja" (to idolise), tr "Tapmak" (to worship an idol, infinitive), zh "崇拜", de "Verehrung" (veneration), ur "عبادت کرنا", fa "عبادت کنید" (verb forms). Fix: hi "इबादत", bn "ইবাদত", id "Ibadah", tr "İbadet", zh "功修", de "Gottesdienst (Ibada)", ur/fa "عبادت".
- "Da'wah": hi "दावा" (= claim/lawsuit) → "दावत"; ru "призыв" (lower case).
- "Character": es "Personaje" (fictional character) → "Carácter"; zh "特点" → "品格".
- "Names and Titles": sw "Majina na Majina" → "Majina na Lakabu". "Mercy": es "Merced" → "Misericordia". "Manners": tr "Töre" → "Adab". "Legacy": hi "परंपरा" → "विरासत". Lower-case tags: ms "belas kasihan", "adab", "dakwah", tr "merhamet".

### TR-030 [Medium] Fact texts: mistranslations and broken punctuation (flag only, scripture-adjacent)
- `facts#125` "…would perform ghusl together from one vessel": zh "将在一艘船上一起进行大净" (in one ship); id/ms "akan mandi", de "würden … durchführen", hi "ग़ुस्ल करेंगे" (future/conditional instead of habitual past).
- `facts#222` "stood for a passing Jewish funeral": fr "représentait un enterrement juif passager", ru "стоял на проходящих еврейских похоронах", zh "站在路过的犹太葬礼上", es "se paró en un funeral judío", id "berdiri di depan pemakaman Yahudi".
- `facts#33` "shielded Aisha … as she watched": hi "…को उसके देखते ही ढाल दिया", ur "دیکھتے ہی ان کی حفاظت کی".
- `facts#250` id "berwudhu dengan air lumpur" (mudd → mud).
- Unbalanced quotes: fr `facts#35`, `#222`, `#226` (opening « without »), sw `facts#74` (opening “ without ”); tr du'a `after_salah_tasbih_tahmid_takbir` uses German „…“ quotes.
- Fix: have the 12 `assets/facts/i18n` files reviewed by native speakers; these are paraphrases of hadith.

### TR-031 [Medium] Stored value identical to English where a translation is expected
- `guest` "Guest" (13 languages, profile header for anonymous users), `welcomeTitleLine1` "Complete Seerah" (12), `navSeerah` "Seerah" in id/ms/sw/es/de (bottom tab; id/ms normally "Sirah", es/de "Sira"), `infographics`/`flashcards`/`avatarSparkle` (sw), `mindmaps` (sw, de), `briefing`/`briefings`/`medium`/`student`/`name`/`videos` (de: "Medium" → "Mittel", "Briefing" → "Zusammenfassung"), `question` "QUESTION" and `avatarLion` "Lion" (fr: fine), `avatarTarget` "Target" (id → "Sasaran"), `standard` (fr/ms/de: fine), `eras` (ms "Era", es "Eras": fine), `legal` (id/es/de: de → "Rechtliches").
- Reference pack: `Expedition` de, `Providence`/`Migration`/`Constitution`/`Expansion` fr are cognates (fine); person/tribe/place names are intentionally unchanged.
- Counts per language: table "Stored but identical to English".

### TR-032 [Medium] Delete-account dialog: App Store note loses its paragraph break
- Languages: fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa.
- Source: `appStoreCancelNote` (L3226) starts with "\n\n" in en/ar; pack values start with the text; concatenated at `profile_screen.dart:514` → the warning is glued to the previous sentence. sw: "HAITAghairi" (emphasis fused into the verb).
- Fix: put the line breaks in code.

### TR-033 [Medium] Urdu: sentence full stop "۔" on 196 button/label strings; also ru (44), es (29)
- Examples (ur): `cancel` "منسوخ کریں۔", `save` "محفوظ کریں۔", `signIn` "سائن ان کریں۔", `retry` "دوبارہ کوشش کریں۔", `whatsIncluded` "کیا شامل ہے۔", `forgotPasswordTitle` "پاس ورڈ بھول گئے۔", `chooseYourPlan` "اپنا منصوبہ منتخب کریں۔". ru: "Карточки недоступны.", es: "Tienes acceso completo al curso.".
- List: `work/mt_artifacts.txt` (`added-final-punct`). Fix: strip the final "۔"/"." where the English label has none.

### TR-034 [Medium] Lower-case first letter on labels (ms 15, es 13)
- ms: `back` "belakang", `close` "tutup", `gotIt` "faham", `continueLabel` "teruskan", `pause` "jeda", `passed` "lulus", `legal` "sah", `planLifetime` "seumur hidup", `couldNotRestore` "tidak dapat memulihkan. …"; es: `locked` "bloqueado", `myProgress` "mi progreso", `quizzes` "cuestionarios", `somethingWentWrong` "algo salió mal", `privacyPolicyTitle` "política de privacidad"; fr `privacyPolicyTitle` "politique de confidentialité"; de `signInLower` "anmelden" inside "Sie haben bereits Zugang? anmelden".

### TR-035 [Medium] Terminology: one concept, several renderings inside a language
- "Seerah": zh "西拉" / "Seerah" / "先知传记"; hi "सीरा" / "सीराह" / "सीरह"; ur "سیرہ" / "سیرۃ" / "سیرت" / "Seerah" (Latin, `signInToSeerah`); bn "সিরাহ" / "সীরাহ" / "Seerah"; fr "Sîra" / "Sira" / "Seerah"; tr "Sira" / "Siyer" / "Seerah"; sw "Seerah" / "Sirah". Suggested: zh "先知传记", hi "सीरत", ur "سیرت", bn "সীরাত", fr "Sîra", tr "Siyer", sw "Sira".
- "plan": hi "योजना" vs "प्लान"; ur "منصوبہ/منصوبے" (project) vs "پلان"; ms "Rancangan" vs "Pelan"; fa "پلان" / "برنامه" / "طرح". Suggested: hi "प्लान", ur "پلان", ms "Pelan", fa "طرح".
- "Privacy Policy" fa "سیاست حفظ حریم خصوصی" vs "خط مشی رازداری" (suggest "سیاست حفظ حریم خصوصی").
- "Quran": sw "Kurani" (salah table) vs "Qur’ani" (Quran pages); es "Alquibla" (label) vs "La Qibla está a…" (bearing line).
- `resources` and `references` are both "Kaynaklar" in tr and both "منابع" in fa (two different hub tiles with the same name). Fix: tr references "Referanslar", fa "مراجع".

### TR-036 [Medium] Same English label translated differently in the three table families (288 label/language pairs)
- Source: `work/inconsistent.json`. The Seerah/Account half (`app_strings` + pack, machine) and the Salah/Quran half (hand tables) disagree. Examples: "Cancel" ur "منسوخ کریں۔" (app) / "منسوخ کریں" (salah) / "منسوخ" (quran), de "Stornieren" / "Abbrechen"; "Retry" es "Rever" / "Reintentar", ru "Повторить попытку" / "Повторить"; "Next" es "Próximo" / "Siguiente", de "Nächste" / "Weiter", ru "Следующий" / "Далее"; "Settings", "Save", "Edit", "Favorites" (fa "موردعلاقه‌ها" / "علاقه‌مندی‌ها", bn "প্রিয়" / "পছন্দের").
- Fix: adopt the hand-table wording in the packs.

### TR-037 [Medium] Prayer names differ between the Salah screen and the notifications
- Source: `_p` (`salah_phrases.dart`) vs `_prayerNames` (`salah_phrases_more.dart:2328-2408`).
- fr: screen "Fadjr, Dhor, Asr, Maghreb, Icha" vs notification "Fajr, Dhuhr, Asr, Maghrib, Isha"; es: "Fayr, Zuhur, Asr, Magrib, Isha" vs "Fajr, Dhuhr, Asr, Maghrib, Isha"; de: "Fadschr, Zuhr, Asr, Maghreb, Ischa" vs "Fadschr, Dhuhr, Asr, Maghrib, Isha"; sw "Ishaa" vs "Isha"; hi "अस्र" vs "असर".
- Fix: use one spelling set (reuse `_p` in `translateNotifDynamic`).

### TR-038 [Medium] Call-screen and notification wording
- `Answer` ar "إجابة" (noun "an answer") on the call button → "أجِب" / "ردّ".
- `Dismiss` ur "مسترد کریں" is identical to `Decline` "مسترد کریں"; bn "বাতিল করুন" (cancel), hi "खारिज करें" (reject). Fix: ur "بند کریں", bn "বন্ধ করুন", hi "बंद करें".
- `Allah Is Calling` fa "الله می‌خواند" (ambiguous: reads/sings) → "خداوند تو را فرا می‌خواند".
- `_enteredTpl` "{p} has entered": fr "{p} est entré", es "Ha entrado {p}" (literal) → fr "C'est l'heure de {p}", es "Ha llegado la hora de {p}".
- `Ameen` zh "阿敏" → "阿米乃".

### TR-039 [Medium] "DUHA" / "QIYAM" on the incoming-call scene are not translated
- Source: `lib/features/salah/widgets/prayer_call_scene.dart:787` `Text(prayerLabel.toUpperCase())`; `translateSalah` only maps upper-case `FAJR|DHUHR|ASR|MAGHRIB|ISHA` (`salah_phrases.dart:1428`). Labels come from `incoming_salah_screen.dart:337-339`.
- Languages: all except en (ar shows "DUHA").
- Fix: translate before upper-casing (and skip upper-casing for non-Latin scripts).

### TR-040 [Medium] Quran pages: individual wording issues
- `fontAmiri` "Traditional Uthmani mushaf calligraphy": es "Caligrafía tradicional del mushaf otomano" (Ottoman) → "…del mushaf uzmaní (Uthmani)".
- `verseMode` bn "আয়াত-by-আয়াত মোড" (English "by" left in) → "আয়াত ধরে ধরে মোড".
- `allTime` "All" (stats tab) ur "ہمیشہ" (always) → "کل".
- `play` ms "Main bacaan", sw "Cheza qiraa" (play as in game) → "Mainkan bacaan", "Sikiliza kisomo"; `bookmarks` fr "Favoris" next to `favorites` fr "Préférés" → bookmarks "Signets", favorites "Favoris".
- Surah meaning line is English-only by design (`quran_l10n.dart:43`); Latin-script languages get the API's English transliteration names.

### TR-041 [Medium] Hadith/Qur'an references stay Latin and get mixed digits
- Source: `extraPhrases` entries "Sahih Muslim", "Sahih Muslim 963a/920a/2733/1631", "Sunan Ibn Majah" are identical to English in zh, ru, hi, ur, bn, fa (ar has "صحيح مسلم 963a"). Rendered through the numeral-localizing `Text`: ar "صحيح مسلم ٩٦٣a", fa/ur "Sahih Muslim ۹۶۳a", hi "Sahih Muslim ९६३a". Fact cards print references in English for every language ("Bukhari & Muslim", "Qur'an 2:23 · 17:88", `prophet_facts_section.dart:62-68`); the du'a library prints "Sahih al-Bukhari 6324 (narrated by Hudhayfah)".
- Fix: translate collection names (ur "صحیح مسلم", fa "صحیح مسلم", ru "Сахих Муслим", zh "《穆斯林圣训实录》", hi "सहीह मुस्लिम", bn "সহীহ মুসলিম") and keep hadith numbers in one digit system.

### TR-042 [Medium] Chinese: `t()`/`tv()` turn every number into spoken numerals
- Source: `localizeNumerals`/`formatCourseNumber` for zh (`course_numbers.dart:46-52`), applied in `t()` and `tv()` (not in the `Text` wrapper).
- Current: `need80ToPass` "需要 八十% 才能通过"; `tipTestYourselfBody` "目标是八十%以上"; `refundAnswerIos` "购买后 九十 天内"; `versionLabel` with "1.4.2" → "版本一.四.二"; `passedWithPct` → "您通过了 八十五%"; English fallbacks "At least 八 characters", "(Part 十五)".
- Fix: keep ASCII digits for zh except where a counted noun reads better (第十五部分).

### TR-043 [Medium] RTL strings: arrows, path separators and embedded Latin
- Lineage chains for ur/fa come from the pack and keep "→" (`reference_detail_screen.dart:826-829`: "Kilab → Murrah → …"), while the Arabic version uses "←" (L815-817). In an RTL paragraph "→" points against the reading direction. 46 fa / 18 ur strings with arrows (`work/issues_rtl-arrow.txt`). Fix: use "←" for ur/fa.
- Settings paths with ">" in RTL text: ar `appStoreCancelNote`/`refundAnswerIos` "الإعدادات > [اسمك] > الاشتراكات", same in ur/fa. Fix: use "←" or "‹".
- Latin runs inside RTL strings: 163 ar / 182 ur / 202 fa strings (`work/issues_rtl-latin-embedded.txt`), e.g. ur `signInToSeerah` "Seerah میں سائن ان کریں۔", ur/fa "(EULA)", fa "App Store", ar "(iOS 26+)". A Latin run at the start or end of the string flips punctuation and brackets. Fix: translate where possible, otherwise wrap the Latin run in LRM/isolates.
- Placeholders at string edges (ar 51, ur 51, fa 44): e.g. ur "{n} حصے", ar "الإصدار {v}", fa "قطعات {n}"; fine for native digits, at risk when the value is Latin (titles, versions, prices; `tWithStorePrice` already prefixes LRM). Confirm on device.
- ar timeline/battle dates fall back to English: 27 values such as "570 CE", "622 CE / 1 AH", "2 AH / 624 CE" (`reference_data.dart:130-190`, no `dateAr`) render as "٥٧٠ CE". Fix: add Arabic dates ("٥٧٠ م", "٢ هـ / ٦٢٤ م").
- fa spelling with Arabic letter forms: Part 9 title "جامعه عرب جاهليت" (Arabic ي) → "جاهلیت".

### TR-044 [Medium] Layout-level RTL risks (physical left/right)
- 179 hits, list in `work/layout_rtl.txt`; main ones (file:line under `lib/`):
  - `TextAlign.right`: `features/reference/screens/reference_detail_screen.dart:648`, `features/salah/screens/full_quran_screen.dart:1103`, `juz_reader_screen.dart:324`, `surah_reader_screen.dart:849` (Arabic Qur'an text: intended).
  - `EdgeInsets.only(left|right:)`: `core/widgets/profile_avatar_button.dart:21`; `features/course/widgets/flashcards_tab.dart:115`, `read_tab.dart:154,190,588`; `features/dua_library/screens/dua_library_home_screen.dart:52`; `features/home/screens/landing_screen.dart:353`; `features/profile/screens/legal_text_screen.dart:115,125`, `profile_screen.dart:1053,1156`; `features/reference/screens/reference_detail_screen.dart:339,603`; `features/resources/screens/resources_screen.dart:532`; `features/salah/screens/settings_screen.dart:1355`; `features/salah/widgets/prayer_call_scene.dart:767`.
  - `Alignment.centerLeft/Right, top/bottomLeft/Right` (34): `core/widgets/ui_kit.dart:22,23,43,44`; `auth/screens/login_screen.dart:246`, `signup_screen.dart:153`; `dua_library/screens/dua_entry_detail_screen.dart:255` (overflow menu pinned right); `home/screens/landing_screen.dart:931`; `pricing/screens/pricing_screen.dart:871`; `salah/widgets/prayer_alert_button.dart:104`; gradients at `certificate_screen.dart:164-165`, `part_screen.dart:287-288`, `audio_tab.dart:253-254`, `profile_screen.dart:601-602`, `resources_screen.dart:665-666`, `full_quran_screen.dart:609-610,1041-1042`, `juz_reader_screen.dart:217-218`, `qibla_screen.dart:326-327`, `quran_hub_screen.dart:330-331`, `surah_reader_screen.dart:930-931`, `prayer_call_scene.dart:2784-2785` (decorative).
  - `Positioned(left|right:)`: `course/screens/part_screen.dart:761`, `course/widgets/video_tab.dart:693`, `profiles/screens/profiles_screen.dart:369,382`, `reference/screens/reference_detail_screen.dart:200`, `tour/app_tour.dart:196,213,221,228`.
  - `EdgeInsets.fromLTRB` asymmetric: `part_screen.dart:777`, `read_tab.dart:575`, `video_tab.dart:709`, `dua_entry_detail_screen.dart:250`, `welcome_screen.dart:157`, `full_quran_screen.dart:1038`; `Border(left:)` `read_tab.dart:144`; `BorderRadius.only(topLeft…)` `part_screen.dart:770-771`.
  - Directional icons (37 uses of `chevron_right/left`, `arrow_back/forward*`): Flutter mirrors these icons automatically in RTL, so they are low risk; the pair at `dua_entry_detail_screen.dart:103,131` (previous/next around the counter) should be checked on device because both the `Row` and the icons flip.
- Fix: `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `TextAlign.start/end`.

### TR-045 [Medium] `toUpperCase()` on translated text
- Source: `core/widgets/ui_kit.dart:162` (`eyebrow.toUpperCase()`), `:659`; `features/profile/screens/profile_screen.dart:1055` (group labels); `features/course/widgets/prophet_facts_section.dart:143`; `prayer_call_scene.dart:787`.
- What is wrong: Dart upper-casing is locale-blind: Turkish "i" becomes "I" instead of "İ" ("Dil" → "DIL", "Bilgi" → "BILGI"); German "ß" → "SS"; no effect on scripts without case, where the letter-spacing style built for caps remains.
- Fix: upper-case per locale or drop it for tr.

### TR-046 [Medium] Notifications keep the previous language after a language switch
- Source: `core/providers/part_provider.dart:75-83` (`setLang` only updates `salahLang`); text is baked in at schedule time (`local_notification_service.dart:621-627`, `prayer_scheduler_service.dart:559-565`; see the comment at `part_provider.dart:31-39`). No listener reschedules on language change.
- Effect: already scheduled prayer/du'a reminders fire in the old language until the next `rescheduleAll`. Confirm on device.
- Fix: call the scheduler from `setLang`.

### TR-047 [Medium] Privacy Policy and Terms are English-only inside a translated frame
- Source: `lib/features/profile/screens/legal_text_screen.dart:158-310` (59 literal headings/paragraphs/bullets), date "May 2026" hard-coded at L86. Documented as a product decision in the file header. Side effect in ar/fa/ur/hi/bn: digits inside the English text are localized (TR-004); in RTL languages the English paragraphs are right-aligned with RTL base direction.
- Fix (if the decision stands): force LTR + plain `Text` for the body.

### TR-048 [Medium] Unit/era markers fall back to Latin
- `_ah` "AH" has no entry for hi, bn, tr, fr, id, ms, sw, es, de (`salah_phrases.dart:1705`): date line "3 जमादिस सानी 1448 AH". Hijri month names fall back to English spellings for es and de ("Jumada al-Thani", "Dhu al-Hijjah"). `_ampm` missing for fr/id/sw/de is unreachable (24h path), ms uses "PG/PTG".
- Fix: hi "हि.", bn "হি.", tr "H.", es/de month names ("Yumada al-Zani" / "Dschumada th-thani").

---

## Low

### TR-049 [Low] Length risk: 888 short labels are more than 1.6× the English length
- Per language: de 133, ru 114, fr 104, es 78, sw 69, ms 68, ur 52, id 50, fa 49, bn 43, hi 42, tr 34, ar 30, zh 22 (zh weighted ×1.8 for full-width glyphs). List: `work/issues_length.txt`, worst cases `work/length_top.txt`.
- Worst on tabs/buttons: `helpAndFaq` sw "Usaidizi na Maswali Yanayoulizwa Mara kwa Mara" (4.6×), hi "सहायता एवं अक्सर पूछे जाने वाले प्रश्न"; `ok` es "DE ACUERDO" (5×); `quiz` ru "Контрольный опрос" (4.2×, tab label); `email` es "Correo electrónico"; `retry` fa "دوباره امتحان کنید"; `tryAgain` de "Versuchen Sie es erneut"; `add` id "Menambahkan"; `pause` id "Berhenti sebentar"; relation chips fa "برادرزاده/خواهرزاده (دختر)" (5.2×), ms "Anak saudara perempuan"; taxonomy `adhan` es "Llamada a la oración (Adhan)" (5.6×). Bottom-nav labels are short in all languages (longest: de "Bittgebet", fr "Invocation").
- Confirm on device (compact width < 380 hides nav labels by design).

### TR-050 [Low] Dead keys and dead pack data
- 73 `_kStrings` keys have no reference in `lib/` (list in `work/usage.txt`), e.g. `navHome`, `navLessons`, `navResources`, `navReference`, `qiblaShort`, `nextPrayer`, `choosePlan`, `oneTimePayment`, `getFullAccess`, `payOnce`, `benefitVideos`, `monthlyVsLifetime`, `faqCancelAnytimeQ/A`, `agreeTermsPrefix`, `assalamAlaykum`, `dashboardIntro`, `unlockAllParts`, `slidesPartN`, `infographicsPartN`, `mindmapPartN`, `partNotAvailable`, `studyGuide`, `referenceLibrary`, `keyPeople`, `duaSourceQuran`, `duaSourceAuthenticHadith`, `duaSourceGeneralSuggested`. 6 of them are also untranslated; `includedLifetime` (English now "Cancel anytime") still carries "Lifetime access option available" in the packs.
- `tq` key `hasanatCounted` is unused. Pack `ui` keys `signInOnlyIfAccess`, `wantToPurchaseNoAccount` have no `_kStrings` entry (unreachable).
- `assets/i18n/*.json#phrases` contains about two dozen entries keyed by raw identifiers (`wivesOfProphet`, `hadChildrenWithProphet`, `motherLabel`, `timelineOfSeerah`, `searchPeopleEllipsis`, `sourceVerificationBody`, `keyCitiesRoutes`, `qurayshClansMakkah`, `Qur` …), some with the identifier as the "translation"; nothing looks them up.
- No duplicate keys in `_kStrings`, the phrase tables, `kDuaTaxonomyLabels`, or the JSON packs. No key used in code is missing from its table (`t`/`tv`/`tWithStorePrice`/`tq`/`qc`: 0; 24 dynamic call sites resolved by hand: `labelKey`, `nameKey`, `badgeKey`, `descriptionKey`, `titleKey`, `descKey` all point to existing keys).

### TR-051 [Low] Typography
- English source double spaces: `refundInstantCancel` "{refund}  ·  Instant access  ·  One-time payment", `nPartsTapToOpen` "{n} parts  •  Tap any part…".
- fr: missing space before "!"/"?" in pack strings ("Bien joué!", "Se déconnecter?", "Continue!" (tu-form)), while hand-written fr uses it ("Achat restauré !"); mixed "E-mail"/"email"/"courrier électronique".
- de: mixes "Sie" (pack: "Versuchen Sie es erneut") and "du" (salah tables: "Hast du {p} gebetet?", "Möge Allah dein Gebet annehmen."). fr/es similar (vous/tu, usted/tú: es `signInInstead` vs "Tu recordatorio").
- ur thousands separator "1,000" / "170,000" in Urdu text; ar "جرّب "Springfield, Illinois" أو "Detroit USA"" (Latin example inside RTL sentence).
- ru `_ampm` "ДП/ПП" is not used in Russian (24h is standard).

### TR-052 [Low] English by design / developer screens
- `debug_prayer_screen.dart` (42 literals), `diagnostics_screen.dart` (38, incl. visible "Copy report", "Diagnostics copied to clipboard.", L204 description), `main.dart:259` (language-reset notice, English on purpose), `privacy_policy_screen.dart:91` (DEV warning), `guard_main.dart:52` (error fallback), `error_reporter.dart` report text.
- `MaterialApp.title` "The Muslim Man" (`main.dart:391`) and `theMuslimMan` (`core/widgets/app_logo.dart`) are the brand: Latin in 13 languages; ar is the phonetic "ذا مسلم مان", which reads oddly: keep the Latin wordmark or use "الرجل المسلم".
- Course body content (briefing, key facts, flashcards, quiz, slides, audio/video) is fetched from the server with `?lang=`; not auditable statically (see `coverage.md`, Blocked). The bundled `revised_key_facts.dart` is used for English only (`read_tab.dart:511-519`).

---

## Checks that came back clean
- Placeholders: 0 missing/extra/renamed `{name}` tokens across all tables and packs after resolution (but see TR-001: tokens present in the wrong position; and TR-002 for concatenation). No `%s`/`$var` tokens in translatable strings.
- Empty/whitespace-only values: 0. Mojibake, HTML entities/tags, `{{`, `??`, `[xx]`, literal `\n`, markdown leftovers: 0 in translations.
- Digit systems: no mixed or wrong-system digits stored (packs use ASCII, hand Arabic uses ٠-٩); mixing arises only at runtime (TR-004, TR-041, TR-042).
- Positional tables: all 465 phrase-table entries have exactly 14 translations; `quran_strings` has 59/59 in all 15 languages; `kDuaTaxonomyLabels` covers 120/120 taxonomy ids in 15 languages; composed du'a wording has 14/14 languages and all 16 relations.
- Arabic vs Persian/Urdu letter forms: no Persian/Urdu letters in Arabic values; one Persian value with Arabic ي (TR-043).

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
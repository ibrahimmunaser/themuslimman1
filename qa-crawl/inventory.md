# The Muslim Man (com.themuslimman.seerah) — source inventory for the QA crawl

Built read-only from `seerah-mobile/seerah_app/lib` (plus `android/app/src/main` for native notification and permission facts). Nothing was run. All paths are relative to `seerah-mobile/seerah_app/`. Line numbers come from the source as read on 2026-11-30 and can be off by a line or two where a block spans several lines.

## How to read this

- **Tabs** (bottom bar, `lib/features/shell/app_shell.dart:147-191`), in order: **Salah** (`/salah`), **Qur'an** (`/quran`), **Du'a** (`/dua`), **Seerah** (`/course`, and the default for every other shell route), **Account** (`/account`). Labels are hidden when the screen is narrower than 380 dp (`app_shell.dart:37,143-145`).
- **Three navigator levels.** Root navigator (`rootNavigatorKey`, covers the tab bar), the shell navigator of go_router (tab bar stays visible), and two nested navigators of our own: `salahNavigatorKey` (inside `/salah`) and `quranNavigatorKey` (inside `/quran`) — `lib/features/salah/navigation.dart:5-26`. Hardware back is forwarded to the nested navigators by `_ShellBackHandler` (`lib/core/router/app_router.dart:334-352`).
- **Free part** is Part 15 (`lib/core/constants/app_constants.dart:5`). Every other part needs `hasAccess`.
- **Baseline path "L"** used in section 2: launch the app, pass the intro funnel if it shows (SCR-004 or SCR-005), finish or skip the tour (OVL-002). You are then on the Salah tab (SCR-011).
- **Auth states** (see AUTH table in section 5): SO = signed out (no session), GU = anonymous guest, GU+P = guest with purchase, RA = real account without purchase, RA+P = real account with purchase.
- Text is English in source and is translated at render time: `t(lang, key)` for Seerah/account strings (`lib/l10n/app_strings.dart`), and the custom `Text` widget for Salah/Qur'an/Du'a strings (`lib/core/widgets/localized_text.dart:15,88-93`). 15 languages (`lib/l10n/course_langs.dart:10-26`; RTL: ar, ur, fa), 17 themes (`lib/core/theme/theme_options.dart:32-169`).

---

## 1. Routes

### 1a. Route table (`lib/core/router/app_router.dart`)

| ID | Path | Screen class | Shell or full-screen | Line | Notes |
|---|---|---|---|---|---|
| RT-001 | `/` | `_SplashScreen` (spinner) | full-screen | 155, 354 | Always redirected to `/salah` (RD-006); the spinner itself should never be visible. |
| RT-002 | `/welcome` | `WelcomeScreen` | full-screen | 156 | Never auto-shown. Reached from Profile "Welcome tour" and after account deletion. |
| RT-003 | `/intro` | `IntroScreen` | full-screen | 157 | Forced once per device (RD-001). |
| RT-004 | `/whats-new/dua` | `DuaFeatureIntroScreen` | full-screen | 158-161 | Forced once for devices that already finished `/intro` (RD-002). |
| RT-005 | `/landing` | `LandingScreen` (paywall for signed-out/guest) | full-screen | 162 | Paid users are bounced (RD-008). |
| RT-006 | (ShellRoute) | `AppShell` wrapped in `_ShellBackHandler` | shell | 165-258 | Hosts RT-007 to RT-019. |
| RT-007 | `/login` (`?email=`, `?from=`) | `LoginScreen` | shell (Seerah tab highlighted) | 174-178 | Real accounts are bounced (RD-009). |
| RT-008 | `/signup` | `SignupScreen` | shell (Seerah tab highlighted) | 179-182 | Needs a session (RD-004); real accounts bounced (RD-009). |
| RT-009 | `/account` | `AccountScreen` | shell (Account tab) | 183-186 | Shows `ProfileScreen` when a session exists. |
| RT-010 | `/course` | `SeerahHubScreen` | shell (Seerah tab) | 187-190 | |
| RT-011 | `/lessons` | `CourseScreen` | shell (Seerah tab) | 191-194 | |
| RT-012 | `/resources` | `ResourcesScreen` | shell (Seerah tab) | 195-198 | |
| RT-013 | `/reference` | `ReferenceScreen` | shell (Seerah tab) | 199-202 | |
| RT-014 | `/progress` | `ProgressScreen` | shell (Seerah tab) | 203-206 | |
| RT-015 | `/pricing` | `PricingScreen` | shell (Seerah tab) | 207-210 | |
| RT-016 | `/quran` | `QuranSection` (nested navigator, root page `QuranHubScreen`) | shell (Qur'an tab) | 211-214 | |
| RT-017 | `/salah` | `SalahSection` (nested navigator, root page `HomeScreen`) | shell (Salah tab) | 218-221 | |
| RT-018 | `/dua` | `DuaLibraryHomeScreen` | shell (Du'a tab) | 226-229 | |
| RT-019 | `/part/:partNumber` (`?tab=`) | `PartScreen` | shell (Seerah tab) | 239-256 | Non-numeric, below 1 or above the part count shows `_NotFoundScreen` (250-252). `tab` values: video, audio, read, briefing, facts, slides, infographics, mindmap, flashcards, quiz. |
| RT-020 | `/profile` | `ProfileScreen` | full-screen | 261 | No in-app link points here (see DEAD-015). Session required (RD-007). |
| RT-021 | `/profiles` | `ProfilesScreen` | full-screen | 262-265 | Session required. |
| RT-022 | `/quiz-history` | `QuizHistoryScreen` | full-screen | 266-269 | Session required. |
| RT-023 | `/certificate` | `CertificateScreen` | full-screen | 270-273 | Session required. |
| RT-024 | `/reference/:sectionId` | `ReferenceDetailScreen` | full-screen | 274-280 | Unknown id renders a "Not Found" title and "section not yet available" body. |
| RT-025 | (errorBuilder) | `_NotFoundScreen` | full-screen | 282-295, 367 | Unmatched path or an exception during redirect/build. Button "Go home" goes to `/dashboard`. |
| RT-026 | `/dashboard` | (no route) | — | 119 | Alias only: redirected to `/course`. Used as the "go home" target all over the code. |

### 1b. Redirect rules, in evaluation order (`app_router.dart:53-153`)

| ID | Condition | Result | Line |
|---|---|---|---|
| RD-001 | Intro funnel pending and location is not `/intro` | `/intro` | 71-73 |
| RD-002 | Du'a spotlight pending, funnel not pending, location is not `/whats-new/dua` | `/whats-new/dua` | 84-88 |
| RD-003 | Auth still restoring (`isLoading`) | no redirect at all (rules below are skipped) | 92 |
| RD-004 | `/signup` with no session | `/landing` | 104 |
| RD-005 | `/dashboard` | `/course` | 119 |
| RD-006 | `/` | `/salah` | 121 |
| RD-007 | No session and path is `/profile`, `/profiles`, `/quiz-history` or `/certificate` | `/login` | 129-135 |
| RD-008 | Session with access on `/landing` | `/dashboard` (then `/course`) | 143-145 |
| RD-009 | Real (non-anonymous) account on `/login` or `/signup` | `/dashboard` (then `/course`) | 149-151 |

Redirects re-run whenever auth state changes (`_RouterNotifier`, 38-43).

---

## 2. Screens

"Host" tells you which navigator the screen sits on: **root** (tab bar hidden), **shell** (tab bar visible), **salah-nav** / **quran-nav** (nested, tab bar visible).

### 2a. Launch, onboarding, shell

| ID | Screen | Source | Host / tab | How to reach | What it shows |
|---|---|---|---|---|---|
| SCR-001 | `AnimatedSplash` (opening animation overlay) | `lib/core/widgets/animated_splash.dart:28`; mounted `lib/main.dart:469-474` | overlay above everything | Every cold start. Skipped at once when a prayer call or du'a card takes over (`lib/features/salah/salah_section.dart:117`). | Logo animation over the routed content. Native splash is forced down after 3 s at the latest (`main.dart:203`). |
| SCR-002 | `_SplashScreen` | `lib/core/router/app_router.dart:354` | root | Path `/` only; redirect makes it invisible. | Centered spinner. |
| SCR-003 | `_NotFoundScreen` | `app_router.dart:367` | root or shell | Deep link to an unknown path, or `/part/0`, `/part/abc`, `/part/9999`. | Error icon, "page not found", "go home" button. |
| SCR-004 | `IntroScreen` (7 pages) | `lib/features/onboarding/screens/intro_screen.dart:41` | root | Fresh install, or first launch after updating into this build (flag `major_update_intro_v1_seen`). | Page 1 language list (15). Pages 2-6 feature cards: "Prayer Times & Adhan", "The Full Quran", "Du'a for Your Loved Ones", "The Seerah, Part by Part", "15 Languages". Page 7 "Make It Yours" theme grid (17). Header "Welcome to The Muslim Man" (new install) or "What's New in This Update" plus a NEW badge (update). Back / Next / "Get Started". System back is blocked (99-103). Swiping is disabled (131). |
| SCR-005 | `DuaFeatureIntroScreen` | `lib/features/onboarding/screens/dua_feature_intro_screen.dart:24` | root | Device that already finished the intro before this feature shipped (flag `dua_feature_intro_v1_seen` not set). | "What's New", NEW badge, "Du'a for Your Loved Ones", body copy, "Try It Now" (opens SCR-037 on root over Salah) and "Maybe Later". System back blocked. |
| SCR-006 | `AppShell` | `lib/features/shell/app_shell.dart:17` | — | Any shell route. | Five-destination `NavigationBar`, tour layer. |

### 2b. Salah tab

| ID | Screen | Source | Host | How to reach | What it shows |
|---|---|---|---|---|---|
| SCR-010 | `SalahSection` loading / error shells | `lib/features/salah/salah_section.dart:360-418` | shell | Salah tab while the controller is still starting, or after start-up failed. | Black screen with spinner, or "Prayer times are unavailable right now." |
| SCR-011 | `HomeScreen` | `lib/features/salah/screens/home_screen.dart:31` | salah-nav root | L. | App bar "Salah" with settings icon. Hijri date and Gregorian date line (563). Optional banners (BNR-001, BNR-002). Next-prayer card: "Next Prayer", name (prefixed "Tomorrow ·" when needed), time, countdown ring with "remaining", location label (605-699). "Today" card with Qibla chip and seven rows: Fajr, Duha, Dhuhr, Asr, Maghrib, Isha, Qiyam, each ending in an alert symbol (413-556; `lib/features/salah/widgets/prayer_times_list.dart:46`). Pull to refresh. Without a location: BNR-004 instead of the Today card. |
| SCR-012 | `SettingsScreen` | `lib/features/salah/screens/settings_screen.dart:48` | salah-nav | L → settings icon (`home_screen.dart:222-228`); or via DLG-004 "Open Settings" (scrolls to the notifications or full-screen row). | Sections: Location, Calculation, Match my local masjid, Reminders, (Guard apps — hidden in this build), Display (Hijri adjustment), Today (times + next reminder), Actions (Recalculate, Preview reminder screen ×5, Try each alert ×6), About (Privacy Policy), disclaimer box "Prayer times are estimates…". |
| SCR-013 | `ManualLocationScreen` (tabs "Search City" / "Coordinates") | `lib/features/salah/screens/manual_location_screen.dart:18` | salah-nav | L → Settings → "Set manually" (214); or from BNR-004 "Search your city" / "Enter coordinates manually" (opens tab 2) (`home_screen.dart:1108-1121`). | City tab: search field with helper text, NEARBY list, results with region, country, timezone, population. Coordinates tab: Latitude, Longitude, Timezone (optional), "Save location". |
| SCR-014 | `QiblaScreen` | `lib/features/salah/screens/qibla_screen.dart:41` | salah-nav | L → "Qibla" chip in the Today card (`home_screen.dart:477-514`). | Title "Qibla Finder". Location label, "Rotate until the arrow points up" or "You are facing the Qibla", compass dial with Kaaba arrow, info card (bearing and distance), calibration hint. |
| SCR-015 | `PrivacyPolicyScreen` (Salah) | `lib/features/salah/screens/privacy_policy_screen.dart:14` | salah-nav | L → Settings → About → Privacy Policy (`settings_screen.dart:764-773`). | Five text sections (location, city search, notifications, prayer completion, analytics and ads). "View online version" only when a URL was compiled in. |
| SCR-016 | `IncomingSalahScreen` ("Allah Is Calling" call screen) | `lib/features/salah/screens/incoming_salah_screen.dart:46`; scene `lib/features/salah/widgets/prayer_call_scene.dart` | root, fullscreenDialog (real call) or salah-nav (preview) | Real: a prayer enters with a full-screen alert mode (see section 7). Preview: Settings → Actions → a prayer button or a "Full screen…" try button (`settings_screen.dart:808-846`). | Prayer name (or Duha / Qiyam), "Allah is calling you to prayer.", one supporting line per prayer, Answer and Decline. Both locked for 5 s with a count. System bars hidden, portrait locked. |
| SCR-017 | `AppGuardScreen` ("Apps to guard") | `lib/features/salah/screens/app_guard_screen.dart:14` | salah-nav | Settings → Guard apps → "Choose apps to guard". **Not reachable in this build** (DEAD-007). | Search field, quick picks (All except calls & messages, Social & entertainment, Clear all), checkbox list of installed apps. |
| SCR-018 | `DiagnosticsScreen` | `lib/features/salah/screens/diagnostics_screen.dart:24` | — | Not reachable (DEAD-002). | Text report with copy button. |
| SCR-019 | `DebugPrayerScreen` | `lib/features/salah/screens/debug_prayer_screen.dart:11` | — | Not reachable (DEAD-001). | Raw device, location, scheduling and permission dump. |

### 2c. Qur'an tab

| ID | Screen | Source | Host | How to reach | What it shows |
|---|---|---|---|---|---|
| SCR-020 | `QuranHubScreen` | `lib/features/salah/screens/quran_hub_screen.dart:18` | quran-nav root | L → Qur'an tab. | App bar with font and bookmarks icons. Daily goal card with edit pencil and progress bar. 7-day tracker. Stats card (Today / Week / All: verses, hasanat, time, pages, surahs, sessions). "Full Quran" card. "Continue reading" card (if any). "Recently read" chips. "Quick access" chips (Al-Baqarah, Al-Kahf, Ya-Sin, Ar-Rahman, Al-Waqi'ah, Al-Mulk, Al-Ikhlas). "All surahs" header with Surah / Juz switch, then 114 surah rows or 30 juz rows. |
| SCR-021 | `SurahReaderScreen` (scroll mode and verse-by-verse mode) | `lib/features/salah/screens/surah_reader_screen.dart:25` | quran-nav | Hub → any surah row, quick-access chip, recent chip, continue card, juz row, or a saved verse. Opens in verse-by-verse mode when the start verse is above 1 (103). | App bar: surah name; headphones (play surah), font, clear marks (only when marks exist in scroll mode), mode toggle. Surah header, Bismillah line, verse cards: number badge (tap to count), hasanat note, Arabic, transliteration, translation, play / bookmark / favorite, expandable Tafsir. Verse mode adds Previous / Next and "n / total". |
| SCR-022 | `FullQuranScreen` | `lib/features/salah/screens/full_quran_screen.dart:36` | quran-nav | Hub → "Full Quran" card (`quran_hub_screen.dart:602-610`). | App bar: title plus "surah • verse n"; font, clear-all (only when something is selected), jump-to-surah. Continuous Arabic text with gold verse markers; surah headers with optional "clear chapter" link. |
| SCR-023 | `JuzReaderScreen` | `lib/features/salah/screens/juz_reader_screen.dart:15` | — | Not reachable (DEAD-004). | One juz as verse cards. |

### 2d. Du'a tab

| ID | Screen | Source | Host | How to reach | What it shows |
|---|---|---|---|---|---|
| SCR-030 | `DuaLibraryHomeScreen` | `lib/features/dua_library/screens/dua_library_home_screen.dart:19` | shell | L → Du'a tab. | Search card, Favorites list (if any), "For loved ones" card, "Duas & Dhikr" card. |
| SCR-031 | `DuaSearchScreen` | `lib/features/dua_library/screens/dua_search_screen.dart:12` | shell | Du'a tab → search card. | Search field in the app bar (English title and source only), results list. |
| SCR-032 | `DuaSectionsScreen` | `lib/features/dua_library/screens/dua_sections_screen.dart:71` | shell | Du'a tab → "Duas & Dhikr". | Top-level sections with "n categories". |
| SCR-033 | `DuaSectionCategoriesScreen` | `dua_sections_screen.dart:15` | shell | SCR-032 → a section. | Categories with "n topics". |
| SCR-034 | `DuaCategoryScreen` | `lib/features/dua_library/screens/dua_category_screen.dart:12` | shell | SCR-033 → a category. | Subcategory list. |
| SCR-035 | `DuaSubcategoryScreen` | `lib/features/dua_library/screens/dua_subcategory_screen.dart:15` | shell | SCR-034 → a subcategory. | SCR-036 when entries exist, otherwise an hourglass "coming soon" page. |
| SCR-036 | `DuaEntryDetailScreen` | `lib/features/dua_library/screens/dua_entry_detail_screen.dart:13` | shell | From a subcategory, a favorite, or a search result. | Pager "n of m" with arrows; card with a "…" menu, Arabic, transliteration, translation, source, repetition note, "tap to count · x/y", pending-translation note; "Mark as read" button. |
| SCR-037 | `DuaRemindersScreen` ("Du'a for loved ones") | `lib/features/salah/screens/dua_reminders_screen.dart:31` | shell (from the tab) or root (from SCR-005) | Du'a tab → "For loved ones"; or "Try It Now" on SCR-005. | Swipeable hadith card (4 entries, 557-587), "Make dua now", "Your loved ones" list with "Add someone", note "Your list stays on this phone.", "Next reminder" row with Edit. |
| SCR-038 | `_DuaSettingsScreen` | `dua_reminders_screen.dart:259` | same as SCR-037 | SCR-037 → settings icon, or "Edit" on the reminder row. | Reminders: Enable reminders, time rows, Add reminder, Open full screen. Dua experience: Dua duration, Vibration, Ameen button. |
| SCR-039 | `DuaCardScreen` (timed du'a card) | `lib/features/salah/screens/dua_card_screen.dart:45` | root, fullscreenDialog | "Make dua now"; tapping a du'a notification; automatic takeover (section 7). | "Make du'a for" + name (or "Du'a for your loved ones"), relation and mercy line, star divider, progress dots, suggested du'as (auto-scrolling) or a pulsing heart with "Make du'a in your own words.", countdown ring, "seconds remaining", Ameen / "Ameen — next" button, closing line "Ameen. May Allah accept it." |

### 2e. Seerah tab

| ID | Screen | Source | Host | How to reach | What it shows |
|---|---|---|---|---|---|
| SCR-040 | `SeerahHubScreen` | `lib/features/course/screens/seerah_hub_screen.dart:25` | shell | L → Seerah tab. | SO and GU: marketing intro only (`lib/features/course/widgets/seerah_welcome_intro.dart:20`): headline pill, tagline, three feature rows, "start free" button (opens Part 15), "full course" button (opens `/landing`), "already have access" link (login). RA: "Free sample" card, four tiles (Lessons, Resources, References, Progress), rotating fact cards. Paid: the four tiles and fact cards. Profile avatar in the app bar. |
| SCR-041 | `CourseScreen` (Lessons) | `lib/features/course/screens/course_screen.dart:20` | shell | Seerah hub → Lessons (hub tiles are visible to RA and paid users only; others can reach it by deep link). | Search field, continue-learning card, "n of N completed", collapsible era sections with part rows (lock, viewed, completed marks). |
| SCR-042 | `PartScreen` | `lib/features/course/screens/part_screen.dart:26` | shell | Lessons row; continue card; hub "start free"; Resources row; quiz history row; pricing preview card. | Header with back, avatar, "Part n" pill, era pill, title, subtitle. Six tiles: Watch, Listen, Read, Visuals, Flashcards, Quiz. Bottom bar: previous / next part, or "Get the full course" on the free sample. |
| SCR-043 | `_PaywallScreen` | `part_screen.dart:965` | shell | Open any part other than 15 without access. | Lock icon, part title, "requires full access" body, "View plans" (to `/pricing` with a session, else `/landing`), "Go back". |
| SCR-044 | `_AssetViewerScreen` | `part_screen.dart:533` | root | Any tile on SCR-042 (`_open`, 504-523). | App bar with back and title; hosts SCR-045 to SCR-050. |
| SCR-045 | `VideoTab` | `lib/features/course/widgets/video_tab.dart:18` | inside SCR-044 | Part → Watch; `?tab=video`. | 16:9 artwork with play button, then the player (play/pause, time, seek slider, fullscreen); part title; "Study materials" button (pops). |
| SCR-046 | `AudioTab` | `lib/features/course/widgets/audio_tab.dart:11` | inside SCR-044 | Part → Listen; `?tab=audio`. | Artwork tile, title, seek bar, ‑15 s / play / +15 s, speed chips 0.75×–2×. |
| SCR-047 | `ReadTab` | `lib/features/course/widgets/read_tab.dart:14` | inside SCR-044 | Part → Read; `?tab=read`, `briefing`, `facts`. | Chips "Briefing" and "Key Facts"; briefing as markdown with a "Jump to section" menu; key facts as numbered cards. |
| SCR-048 | `VisualsTab` with `SlidesTab`, `InfographicsTab`, `MindmapTab` | `lib/features/course/widgets/visuals_tab.dart:13`, `slides_tab.dart:11`, `infographics_tab.dart:13`, `mindmap_tab.dart:11` | inside SCR-044 | Part → Visuals; `?tab=slides`, `infographics`, `mindmap`. | Segmented switch Slides / Infographics / Mind map. Slides: deck selector (Presented, Detailed, Key Facts), "n / total", swipeable images, Prev / Next. Infographics: style selector (Standard, Concise, Bento grid), pinch-to-zoom image. Mind map: pinch-to-zoom image. |
| SCR-049 | `FlashcardsTab` | `lib/features/course/widgets/flashcards_tab.dart:12` | inside SCR-044 | Part → Flashcards; `?tab=flashcards`. | Level chips Easy / Medium / Hard, card count, progress bar, restart icon, flip card, Prev / flip / Next (Done on the last card). |
| SCR-050 | `QuizTab` and `_ResultsScreen` | `lib/features/course/widgets/quiz_tab.dart:11,344` | inside SCR-044 | Part → Quiz; `?tab=quiz`. | "Question x of y", score, progress bar, options, explanation after submit, Submit / Next / See results. Results: percentage ring, "well done" or "keep going", pass line (80%), "Try again". |
| SCR-051 | `ResourcesScreen` (index and per-type part list) | `lib/features/resources/screens/resources_screen.dart:126` | shell | Seerah hub → Resources. | Index: stats strip (after first view), "n resource types across N parts", nine rows: Videos, Audio, Briefings, Key Facts, Slides, Infographics, Mind maps (English only), Flashcards, Quizzes. Part list: header line, "continue watching" card (videos), 100 rows with lock or progress marks. |
| SCR-052 | `ReferenceScreen` | `lib/features/reference/screens/reference_screen.dart:13` | shell | Seerah hub → References. | Eight section rows. |
| SCR-053 | `ReferenceDetailScreen` | `lib/features/reference/screens/reference_detail_screen.dart:14` | root | SCR-052 → a row. | One of: family-household, timeline, key-people (search + category chips), battles, miracles, important-terms (search + chips), places-maps, tribes-lineage (47-54). |
| SCR-054 | `ProgressScreen` | `lib/features/progress/screens/progress_screen.dart:18` | shell | Seerah hub → Progress. | Offline banner (when sync failed), ring "viewed / unlocked", quizzes and eras mini stats, bars, course map by era, upgrade card (no access), quick links (Quiz history, Certificate), learning tips. Pull to refresh. |
| SCR-055 | `QuizHistoryScreen` | `lib/features/quiz/screens/quiz_history_screen.dart:16` | root | Progress → Quiz history. Needs a session. | Attempted / Passed / Avg score cards, one row per quizzed part with score or lock. |
| SCR-056 | `CertificateScreen` | `lib/features/certificate/screens/certificate_screen.dart:29` | root | Progress → Certificate. Needs a session. | Certificate card (locked or earned, with learner name), share button when earned, two requirement rows (study all parts; pass the quiz for 70% of parts), info box and "continue learning" when not earned. |
| SCR-057 | `PricingScreen` | `lib/features/pricing/screens/pricing_screen.dart:87` | shell | Paywall "View plans" with a session; locked rows in Resources or quiz history; Progress upgrade card; Login "view plans"; Profile billing when there is no purchase. | Headline, status / recovery / retry / verifying banners, two plan rows (Lifetime "recommended", Monthly "most popular") with store prices, one buy button, trust badges, short legal text, "what's included" card, free-preview card, four FAQ tiles, guarantee row, "Restore purchases", full legal text. |
| SCR-058 | `LandingScreen` | `lib/features/home/screens/landing_screen.dart:78` | root | Hub intro "full course" button; paywall "View plans" without a session; free-sample bottom bar. | Same purchase block as SCR-057 without the access banner and FAQ; adds a Part-preview section, "no account required" box with Restore and a "sign in" link. Back arrow only when there is something to pop (351). |
| SCR-059 | `WelcomeScreen` | `lib/features/home/screens/welcome_screen.dart:20` | root | Account → Welcome tour (`lib/features/profile/screens/profile_screen.dart:220-225`); after account deletion (556). | Top bar with "returning" sign-in link, hero, three feature rows, "start free", "full course", "already have access", "restore". |
| SCR-060 | `LegalWebScreen` | `lib/core/widgets/legal_web_screen.dart:25` | root from Landing; shell from Pricing and Signup | Privacy / Terms links in the legal text on SCR-057, SCR-058 and SCR-065. | WebView of `themuslimman.com/privacy` or `/terms` with a back arrow that walks web history first. |

### 2f. Account tab and account flows

| ID | Screen | Source | Host | How to reach | What it shows |
|---|---|---|---|---|---|
| SCR-061 | `AccountScreen` (signed-out view) | `lib/features/profile/screens/account_screen.dart:16` | shell | L → Account tab with no session. | Language row, Appearance row, App tour row, "Sign in", "Restore purchases", version label. |
| SCR-062 | `ProfileScreen` | `lib/features/profile/screens/profile_screen.dart:34` | shell (inside `/account`), root when pushed from SCR-071 | L → Account tab with a session (guest or real). | Avatar, name / email (or "Guest" / "no account yet"), plan badge; current-plan card (paid); Language, Appearance, App tour; guest upgrade card; verify-email banner; Learner profile group; Account group (Change password for real accounts, Billing & Subscription); Support group (Restore purchases, Welcome tour, Help & FAQ, Contact us); Legal group (Privacy policy, Terms of use); Sign out / Exit guest mode; Delete account; version label. |
| SCR-063 | `LoginScreen` | `lib/features/auth/screens/login_screen.dart:20` | shell | Account (SO) → Sign in; avatar button for SO and GU (`lib/core/widgets/profile_avatar_button.dart:26-36`); hub intro link; landing link; welcome links. | Back arrow, logo, title, email, password, "forgot password", error box, Sign in, Create account, "view plans — no account". |
| SCR-064 | `_ForgotPasswordScreen` | `login_screen.dart:339` | shell | Login → forgot password. | Email field and "send reset link"; after success "check your email" and "back to sign in". |
| SCR-065 | `SignupScreen` | `lib/features/auth/screens/signup_screen.dart:20` | shell | Needs a guest session: guest upgrade card, purchase success sheet "Create account", Login "Create account". | Close (X), logo, heading, name, email, password, error box with "sign in instead", Create account, "skip for now", legal links, "already have an account". |
| SCR-066 | `ChangePasswordScreen` | `lib/features/profile/screens/change_password_screen.dart:20` | shell (pushed from the Account tab) | Account → Change password (real accounts only). | Current, new, confirm fields with live hints, error box, update button with saving / success states. |
| SCR-067 | `HelpFaqScreen` | `lib/features/profile/screens/help_faq_screen.dart:16` | shell | Account → Help & FAQ. | Four categories, two expandable questions each. |
| SCR-068 | `ContactUsScreen` | `lib/features/profile/screens/contact_us_screen.dart:19` | shell | Account → Contact us. | Email card (always left-to-right), response-time card, "send us an email". |
| SCR-069 | `LegalTextScreen` | `lib/features/profile/screens/legal_text_screen.dart:20` | shell | Account → Privacy policy / Terms of use (`profile_screen.dart:251-278`). | Native text sections. |
| SCR-070 | `_InAppWebScreen` (billing portal) | `profile_screen.dart:1168` | shell | Account → Billing & Subscription with a web (Stripe) or untraceable purchase (399). | WebView of `/billing?app=1` with session cookies injected; pricing and checkout links hidden by injected CSS (1240-1253). |
| SCR-071 | `ProfilesScreen` | `lib/features/profiles/screens/profiles_screen.dart:18` | root | Account → Learner profile row or Manage profiles. | Title "Who's learning?" or "Manage profiles", account-settings icon, Edit / Done, 3-column grid of profiles plus an "Add profile" tile. |

### 2g. Screens that exist but are not shown

| ID | Screen | Source | Status |
|---|---|---|---|
| SCR-072 | `DashboardScreen` | `lib/features/dashboard/screens/dashboard_screen.dart:23` | No route builds it (DEAD-003). |
| SCR-073 | `GuardShieldScreen` (second Flutter entry point `guardMain`) | `lib/features/salah/guard_main.dart:28,122` | App Guard is switched off, and the manifest says a native activity replaced it (DEAD-009). |

---

## 3. Dialogs, sheets, pickers, menus, snackbars, banners, overlays

### 3a. Dialogs

| ID | Dialog | Trigger | Screen | Source |
|---|---|---|---|---|
| DLG-001 | "Full-screen salah reminders" — Not now / Continue (Continue opens the Android full-screen-intent settings) | Once, Android 14+, after the tour has been seen | SCR-011 | `lib/features/salah/screens/home_screen.dart:51-75`; `lib/features/salah/state/app_controller.dart:977-999` |
| DLG-002 | "Make prayer alerts pop up automatically" — Not now / Turn on (opens "Display over other apps") | Once, Android, overlay not granted | SCR-011 | `home_screen.dart:77-106`; `app_controller.dart:1118-1134` |
| DLG-003 | "Turn on Prayer Alarms" — Continue only, not dismissible, then the system AlarmKit prompt | Once, iOS 26+, AlarmKit status not determined | SCR-011 | `home_screen.dart:173-198` |
| DLG-004 | "Turn on full screen" or "Turn on notifications" — Not now / Open Settings | After tapping an alert symbol when the chosen mode needs a permission that is missing | SCR-011 | `home_screen.dart:290-331` |
| DLG-005 | "Location permission needed" — Not now / Open settings | "Use current location" when permission is denied forever | SCR-011, SCR-012 | `lib/features/salah/widgets/location_feedback.dart:32-57` |
| DLG-006 | "Did you complete {prayer}?" — Not Yet / Yes | Never called (DEAD-006) | — | `lib/features/salah/widgets/prayer_completion.dart:15-45` |
| DLG-007 | Add / Edit loved one: Name (hidden for Mother/Father), Relationship chips (17), Male/Female (only for Cousin, Friend, Someone else), Living / Passed away, Suggested / Own words, Cancel / Save | "Add someone" or tapping a person | SCR-037 | `lib/features/salah/screens/dua_reminders_screen.dart:157-177, 733-935` |
| DLG-008 | "Before a prayer": minutes dropdown, anchor dropdown, Remove / Save | Tapping a "before prayer" reminder row | SCR-038 | `dua_reminders_screen.dart:472-527` |
| DLG-009 | Edit daily goal (number field) — Cancel / Save | Pencil on the goal card | SCR-020 | `lib/features/salah/screens/quran_hub_screen.dart:139-173` |
| DLG-010 | Clear chapter marks — Cancel / Clear | Deselect icon in the app bar | SCR-021 | `lib/features/salah/screens/surah_reader_screen.dart:719-744` |
| DLG-011 | Clear chapter (full Qur'an) — Cancel / Clear | "Clear chapter" link under a surah header | SCR-022 | `lib/features/salah/screens/full_quran_screen.dart:353-373` |
| DLG-012 | Clear all selected verses: user must type "clear all selected verses from whole quran" | Deselect icon in the app bar | SCR-022 | `full_quran_screen.dart:58-59, 391-410, 760-847` |
| DLG-013 | Verse popup: surah, "verse n / total", Arabic, transliteration, translation, Previous / Next, close, confetti at surah end | Long-press a verse (1.5 s on the text) or its marker | SCR-022 | `full_quran_screen.dart:314-325, 465-470, 904-1196` |
| DLG-014 | "Purchase on this device" warning — Cancel / Create account / Sign in | Submitting Login while being a guest who already has access | SCR-063 | `lib/features/auth/screens/login_screen.dart:62-96` |
| DLG-015 | "Check your email" or "couldn't send verification" — Got it | Successful sign-up that still needs email verification | SCR-065 | `lib/features/auth/screens/signup_screen.dart:68-108` |
| DLG-016 | Website-access prompt — Not now / Sign in / Create account | Restore succeeded on SCR-059 while a guest | SCR-059 | `lib/features/home/screens/welcome_screen.dart:86-117` |
| DLG-017 | "Manage subscription" (Apple instructions) — OK | Billing & Subscription when the purchase platform is Apple | SCR-062 | `lib/features/profile/screens/profile_screen.dart:366-382` |
| DLG-018 | "Sign out?" or "Exit guest mode?" with a warning for guests — Cancel / confirm | Sign out button | SCR-062 | `profile_screen.dart:446-486` |
| DLG-019 | "Delete account?" with warning, App Store note on iOS, password field for real accounts — Cancel / Delete | Delete account link | SCR-062 | `profile_screen.dart:488-557` |
| DLG-020 | New learner profile: 10 emoji avatars, name (max 50) — Cancel / Add | "Add profile" tile | SCR-071 | `lib/features/profiles/screens/profiles_screen.dart:191-301` |
| DLG-021 | "Delete profile?" — Cancel / Delete | Delete in the edit sheet | SCR-071 | `profiles_screen.dart:585-619` |
| DLG-022 | "Unlock full access" locked-tab dialog | Never called (DEAD-005) | — | `lib/features/shell/app_shell.dart:234-291` |

### 3b. Bottom sheets

| ID | Sheet | Trigger | Screen | Source |
|---|---|---|---|---|
| SHT-001 | "Keep reminders reliable" battery tips — Got it / Open settings | Once, Android, listed manufacturers only | SCR-011 | `home_screen.dart:108-171` |
| SHT-002 | Radio list picker (draggable): Calculation Method (13), Asr Method (2), High-latitude rule (3), Snooze duration (5/10/15/20/30 min) | Tapping the matching row | SCR-012 | `lib/features/salah/screens/settings_screen.dart:853-906` |
| SHT-003 | "Adhan sound": Adhan 1, 2, 3 with a preview button each | "Adhan sound" row | SCR-012 | `lib/features/salah/utils/athan_sound_picker.dart:15-123` |
| SHT-004 | Qur'an font: Amiri Quran, Scheherazade New, Lateef, Noto Naskh Arabic with a sample | Font icon | SCR-020, SCR-021, SCR-022 | `lib/features/salah/utils/quran_fonts.dart:52-116` |
| SHT-005 | Saved verses with tabs Bookmarks / Favorites | Bookmarks icon | SCR-020 | `quran_hub_screen.dart:175-223` |
| SHT-006 | "Jump to surah" list (114) | List icon | SCR-022 | `full_quran_screen.dart:204-298` |
| SHT-007 | Add reminder: "Before a prayer" / "At a set time" | "Add reminder" | SCR-038 | `dua_reminders_screen.dart:406-424` |
| SHT-008 | Purchase success: "Jazak Allah khayran", body, then "Start learning" (real account) or Create account / Sign in / Not now (guest) | IAP status becomes success | SCR-057 | `lib/features/pricing/screens/pricing_screen.dart:203-299`; `lib/core/widgets/guest_website_access_sheet.dart:12-69` |
| SHT-009 | Same success sheet | IAP status becomes success | SCR-058 | `lib/features/home/screens/landing_screen.dart:214-311` |
| SHT-010 | Language list (15 with flags) | Language chip | SCR-061, SCR-062 | `lib/core/widgets/ui_kit.dart:719-795` |
| SHT-011 | Appearance grid (17 themes) | Appearance chip | SCR-061, SCR-062 | `ui_kit.dart:929-1044` |
| SHT-012 | Edit profile: name, Save, Delete profile (only for non-default profiles when more than one exists) | Long-press a profile, or tap it in manage mode | SCR-071 | `profiles_screen.dart:303-312, 462-620` |

### 3c. Pickers, menus, system hand-offs

| ID | Element | Trigger | Screen | Source |
|---|---|---|---|---|
| PKR-001 | Material time picker in keyboard-input mode; forced 24-hour for locales that use it; hour field auto-focused | "At a set time" or tapping a clock reminder | SCR-038 | `dua_reminders_screen.dart:388-404, 216-257` |
| PKR-002 | OS share sheet with the certificate PNG | "Share certificate" | SCR-056 | `lib/features/certificate/screens/certificate_screen.dart:56-89` |
| PKR-003 | Apple app/category picker | iOS "Choose apps to guard" (hidden unless supported) | SCR-012 | `settings_screen.dart:1323-1337` |
| PKR-004 | Mail app (`mailto:themuslimman77@gmail.com`) | "Send us an email" | SCR-068 | `lib/features/profile/screens/contact_us_screen.dart:99-116` |
| PKR-005 | Play Store subscriptions page | Billing & Subscription with a Google purchase | SCR-062 | `profile_screen.dart:402-423` |
| PKR-006 | System settings pages: app settings (notifications, location, battery), Display over other apps, full-screen intent, exact alarms, AlarmKit settings | Various rows and dialogs | SCR-011, SCR-012 | `app_controller.dart:736-742, 993-996, 1147-1148`; `lib/features/salah/services/local_notification_service.dart:480-518` |
| PKR-007 | External browser for the privacy URL | "View online version" | SCR-015 | `lib/features/salah/screens/privacy_policy_screen.dart:63-84` |
| MNU-001 | "Jump to section" popup menu of briefing headings | Shown when the briefing has more than one `##` heading | SCR-047 | `lib/features/course/widgets/read_tab.dart:398-429` |
| MNU-002 | "…" menu: "Add to favorites" / "Remove from favorites" | Du'a card | SCR-036 | `lib/features/dua_library/screens/dua_entry_detail_screen.dart:254-279` |
| MNU-003 | Two dropdowns: minutes (10, 15, 20, 30, 40, 45, 60) and anchor (Fajr, Dhuhr, Asr, Maghrib, Isha, Last third of the night; minutes disabled for last third) | Inside DLG-008 | SCR-038 | `dua_reminders_screen.dart:482-501`; `lib/features/salah/models/dua.dart:48-54, 80` |

### 3d. Snackbars

| ID | Text (English source) | Trigger | Source |
|---|---|---|---|
| SNK-001 | "We reset the app language to English after it had trouble starting up…" (6 s) | Two unfinished launches in a row with a non-English language | `lib/main.dart:250-264`; `lib/core/crash_guard.dart:42-62` |
| SNK-002 | Session-expired notice (red) | Background session check returns 401/403 | `main.dart:357-370`; `lib/core/providers/auth_provider.dart:331-345` |
| SNK-003 | "Prayer Alarms enabled." / "Prayer Alarms not enabled." | Enable on the AlarmKit banner | `home_screen.dart:968-986` |
| SNK-004 | "Location updated." | Location fix succeeded | `location_feedback.dart:12-15` |
| SNK-005 | "Location services are off. You can enter your city manually." | Location service disabled | `location_feedback.dart:16-23` |
| SNK-006 | "Location permission was not granted. You can enter your city manually instead." | Permission denied | `location_feedback.dart:24-31` |
| SNK-007 | "Could not detect your location. Please try again or enter it manually." | Location error | `location_feedback.dart:58-65` |
| SNK-008 | "Prayer alarms enabled." / "Alarm permission denied. Open Settings to enable." / "Alarm permission: {status}" | Full-screen takeover row (iOS) | `settings_screen.dart:439-459` |
| SNK-009 | AlarmKit test scheduled / could not schedule | Debug-only row | `settings_screen.dart:633-653` |
| SNK-010 | "Prayer times recalculated and reminders rescheduled." | Recalculate | `settings_screen.dart:660-670` |
| SNK-011 | "Grant both permissions below first, then turn this on." | Guard switch without permissions (hidden build) | `settings_screen.dart:1008-1023` |
| SNK-012 | Guard test window started / could not start | "Test guard now" (hidden build) | `settings_screen.dart:1082-1097` |
| SNK-013 | "Screen Time access is required to turn on App Guard." | iOS guard switch | `settings_screen.dart:1294-1309` |
| SNK-014 | "No matches found online either. Check the spelling, or enter coordinates manually." | Online city search returns nothing | `lib/features/salah/screens/manual_location_screen.dart:124-131` |
| SNK-015 | "Please enter a valid latitude (-90 to 90) and longitude (-180 to 180)." | Save location with bad numbers | `manual_location_screen.dart:146-154` |
| SNK-016 | "Unknown timezone. Use an IANA name like…" | Save location with an invalid timezone | `manual_location_screen.dart:160-168` |
| SNK-017 | "Could not open the privacy policy link." | Link launch failed | `privacy_policy_screen.dart:74-79` |
| SNK-018 | "Cleared — no apps guarded." / "Guarding n app(s)." | Guard quick picks (hidden build) | `app_guard_screen.dart:53-66` |
| SNK-019 | "Diagnostics copied to clipboard." | Unreachable screen | `diagnostics_screen.dart:170-178` |
| SNK-020 | "We will remind you again in {n} minutes, in shaa Allah." | Decline on a real call screen | `lib/features/salah/screens/incoming_salah_screen.dart:319-323` |
| SNK-021 | "May Allah accept your salah." | Unreachable (DEAD-006) | `prayer_completion.dart:38-44` |
| SNK-022 | "Daily goal reached, may Allah accept." | Counted verses reach the goal | `surah_reader_screen.dart:292-297`; `full_quran_screen.dart:450-455` |
| SNK-023 | "{asset} is not available" (red) | Deep-linked or free-part audio that never resolves (8 s wait) | `lib/features/course/screens/part_screen.dart:162-216` |
| SNK-024 | Purchase messages: store unavailable, could not load plans, could not start checkout, purchase already processing, store error text, purchase cancelled, no purchases to restore, could not restore | Buy / restore on SCR-057 | `pricing_screen.dart:123-200, 688-703` |
| SNK-025 | Same purchase messages | Buy / restore on SCR-058 | `landing_screen.dart:119-212` |
| SNK-026 | Restore success, nothing to restore, restore error, store error | Restore on SCR-059 | `welcome_screen.dart:42-84, 119-135` |
| SNK-027 | "Could not open Play Store" | PKR-005 failed | `profile_screen.dart:416-422` |
| SNK-028 | Delete-account error from the server | DLG-019 confirmed and the call failed | `profile_screen.dart:546-555` |
| SNK-029 | Resend-verification error | Verify-email banner | `profile_screen.dart:942-955` |
| SNK-030 | "Error report copied to clipboard." | Long-press the version label | `profile_screen.dart:1387-1395` |
| SNK-031 | Profile errors (red): switch, create, rename, delete | SCR-071 actions | `profiles_screen.dart:171-176, 296-300, 577-580, 613-616` |
| SNK-032 | "Could not share certificate" | Share failed | `certificate_screen.dart:76-85` |
| SNK-033 | "Could not open email app ({address})" | PKR-004 failed | `contact_us_screen.dart:109-115` |

### 3e. Inline banners, cards and overlays

| ID | Element | Shown when | Screen | Source |
|---|---|---|---|---|
| BNR-001 | Orange "Prayer Alarms are off / disabled" card with Enable / Open Settings | iOS, AlarmKit available and not authorized; never dismissible | SCR-011 | `home_screen.dart:393-396, 919-997` |
| BNR-002 | Orange "One more step for prayer alerts" card with Enable | Android, at least one row uses a full-screen mode, overlay permission missing | SCR-011 | `home_screen.dart:397-400, 1007-1068`; `app_controller.dart:1106-1110` |
| BNR-003 | Yellow chip next to "Today" that names the new alert (for example "Fajr: Call Screen + Vibration + Adhan"), 4 s | After each tap on an alert symbol | SCR-011 | `home_screen.dart:344-365, 442-476` |
| BNR-004 | Location card: "Use current location for accurate salah times?" with Use current location, Search your city, Enter coordinates manually | No location saved | SCR-011 | `home_screen.dart:403-406, 1071-1127` |
| BNR-005 | `OfflineBanner` | Last progress sync failed | SCR-054 | `ui_kit.dart:608-643`; `progress_screen.dart:55-59` |
| BNR-006 | `VerifyingPurchaseBanner` | IAP status is verifying | SCR-057, SCR-058, SCR-059 | `ui_kit.dart:493-531`; `pricing_screen.dart:405-408`; `landing_screen.dart:436-439`; `welcome_screen.dart:386-390` |
| BNR-007 | `PendingPurchaseRecoveryBanner` with Claim | A store purchase arrived that could not be linked to a session | SCR-057, SCR-058 | `ui_kit.dart:541-606`; `pricing_screen.dart:384-392`; `landing_screen.dart:413-423` |
| BNR-008 | Product retry banner ("n of 2 plans loaded" + Retry) | Store reachable but fewer than two plans loaded | SCR-057, SCR-058 | `pricing_screen.dart:395-402, 955-1023`; `landing_screen.dart:425-433, 1084` |
| BNR-009 | Green "You have full access" | `hasAccess` | SCR-057 | `pricing_screen.dart:369-379` |
| BNR-010 | Guest upgrade card ("create account — optional") | Guest | SCR-062 | `profile_screen.dart:105-110, 871-926` |
| BNR-011 | Verify-email banner with Resend, then "sent" | Real account, email not verified | SCR-062 | `profile_screen.dart:125-129, 930-1042` |
| BNR-012 | Current plan card (plan, amount, renews / cancels on, billed via store) | `hasAccess` | SCR-062 | `profile_screen.dart:73-78, 721-864` |
| BNR-013 | "Reminder timing is approximate" tile | Exact alarms unavailable | SCR-012 | `settings_screen.dart:472-487` |
| BNR-014 | Orange Umm al-Qura Ramadan note | Calculation method is Umm al-Qura | SCR-012 | `settings_screen.dart:295-308` |
| BNR-015 | "DEV WARNING: PRIVACY_POLICY_URL is not configured" | Debug builds only | SCR-015 | `privacy_policy_screen.dart:85-97` |
| BNR-016 | Inline red error boxes | Failed submit | SCR-063 (253-272), SCR-064 (482-491), SCR-065 (210-240), SCR-066 (`change_password_screen.dart:146-160`) | as listed |
| OVL-001 | Opening animation | Cold start | all | see SCR-001 |
| OVL-002 | App tour: dimmed screen with a cut-out and a card "n of 8", title, body, Skip / Back / Next (Done). Steps: Salah tab, Settings icon, Qibla chip, Prayer times, Qur'an tab, Du'a tab, Seerah tab, Account tab | First time the shell mounts (flag `app_tour_v1_seen`), or the "App tour" row | shell | `lib/features/tour/app_tour.dart:31-80, 126-206, 400-418` |
| OVL-003 | Confetti | Finishing a surah in verse mode, reaching 114:6, same in the verse popup | SCR-021, DLG-013 | `surah_reader_screen.dart:490-508, 747-755`; `full_quran_screen.dart:996-1009, 1176-1191` |

---

## 4. Settings and toggles

| ID | Screen | Control | Effect | Persisted where | Source |
|---|---|---|---|---|---|
| SET-001 | SCR-061, SCR-062, SCR-004 p.1 | App language (15) | UI text, numerals, RTL for ar/ur/fa, `?lang=` on course APIs, Qur'an translation edition, notification wording at the next reschedule | SharedPreferences `seerah_course_lang` | `lib/core/providers/part_provider.dart:24, 75-83`; `ui_kit.dart:719-795`; `intro_screen.dart:366-431` |
| SET-002 | SCR-061, SCR-062, SCR-004 p.7 | Appearance (17 themes) | Recolors the app; the whole routed tree is re-keyed | `seerah_app_theme` | `lib/core/providers/app_theme_provider.dart:7, 40-46`; `main.dart:434-437`; `ui_kit.dart:929-1044`; `intro_screen.dart:486-556` |
| SET-003 | SCR-061, SCR-062 | "App tour" row | Restarts OVL-002 | `app_tour_v1_seen` set on Skip / Done | `app_tour.dart:113-117, 400-418` |
| SET-004 | SCR-011 | Alert symbol on each of 7 rows; cycles Silent → Beep only → Adhan only → Full screen, silent → Full screen, vibrate → Full screen, adhan | How that prayer alerts; reschedules everything | `prayer_settings` JSON, key `prayerAlerts` | `lib/features/salah/widgets/prayer_alert_button.dart:10-49`; `lib/features/salah/models/prayer_alert_mode.dart:3-62`; `home_screen.dart:279-333` |
| SET-005 | SCR-011 | Pull to refresh | Recalculates and reschedules | — | `home_screen.dart:241-242` |
| SET-006 | SCR-012, BNR-004 | "Use current location" | Asks for location permission, stores coordinates, label "Near {city}", device timezone | `prayer_settings` | `settings_screen.dart:200-210`; `app_controller.dart:603-634` |
| SET-007 | SCR-013 | City search / coordinates / timezone | Sets a manual location | `prayer_settings` | `manual_location_screen.dart:135-177`; `app_controller.dart:640-673` |
| SET-008 | SCR-012 | Calculation Method (13: ISNA, Muslim World League, Umm al-Qura, Karachi, Egyptian, Diyanet, JAKIM, MUIS, Kemenag, Tunisia, Algeria, Russia, Custom Sunni Angles) | Prayer times | `prayer_settings` | `settings_screen.dart:237-251`; `lib/features/salah/models/prayer_settings.dart:14-27` |
| SET-009 | SCR-012 | Asr Method (Standard, Hanafi) | Asr time | `prayer_settings` | `settings_screen.dart:253-267` |
| SET-010 | SCR-012 | High-latitude rule (3) | Fajr / Isha at high latitudes | `prayer_settings` | `settings_screen.dart:269-283` |
| SET-011 | SCR-012 | "Match my local masjid": − / + per prayer, range −60 to +60 minutes | Offsets each prayer; reschedules on every tap | `prayer_settings.manualAdjustments` | `settings_screen.dart:316-369`; `app_controller.dart:716-720` |
| SET-012 | SCR-012 | Notifications row | Requests the OS permission; opens app settings when still denied | OS | `settings_screen.dart:377-395`; `app_controller.dart:736-742` |
| SET-013 | SCR-012 | "Display over other apps" row (Android) | Opens the system page; status re-read on resume | OS | `settings_screen.dart:396-400, 1115-1186` |
| SET-014 | SCR-012 | Adhan sound (Adhan 1 / 2 / 3) | Recording used for adhan modes | `prayer_settings.athanSound` | `settings_screen.dart:402-410`; `prayer_settings.dart:81-92` |
| SET-015 | SCR-012 | Snooze duration (5, 10, 15, 20, 30) | Delay after Decline | `prayer_settings.snoozeMinutes` | `settings_screen.dart:412-426` |
| SET-016 | SCR-012 | "Full-screen takeover" row (iOS 26+) | Requests AlarmKit or opens settings | OS | `settings_screen.dart:427-470` |
| SET-017 | SCR-012 | Hijri Date Adjustment − / + (−2 to +2) | Hijri date on the home screen only | `prayer_settings.hijriAdjustmentDays` | `settings_screen.dart:501-549` |
| SET-018 | SCR-012 | "Recalculate prayer times" | Recalculate and reschedule | — | `settings_screen.dart:657-671` |
| SET-019 | SCR-012 | "Preview reminder screen": Fajr, Dhuhr, Asr, Maghrib, Isha | Opens SCR-016 in preview | — | `settings_screen.dart:673-717, 840-847` |
| SET-020 | SCR-012 | "Try each alert": six mode buttons | Plays beep or adhan, posts a sample notification, or opens SCR-016 with that mode | — | `settings_screen.dart:719-755, 808-838` |
| SET-021 | SCR-012 | "Guard apps" switch, "Choose apps to guard", permission rows, "Test guard now" (Android) | App Guard | `app_guard_enabled_v1`, `app_guard_packages_v1` | `settings_screen.dart:912-1105`; hidden, see DEAD-007 |
| SET-022 | SCR-012 | iOS "Guard apps" switch and picker | Screen Time shielding | same flag | `settings_screen.dart:1228-1344`; hidden unless supported |
| SET-023 | SCR-012 | "Test AlarmKit in ~1 minute" | Debug only | — | `settings_screen.dart:633-656` |
| SET-024 | SCR-038 | "Enable reminders" switch | Schedules du'a reminders; disabled with a hint when reminders are off or no location | `prayer_settings.duaReminderEnabled` | `dua_reminders_screen.dart:276-291` |
| SET-025 | SCR-038 | Reminder rows: add, edit, delete. Kinds: "n min before {prayer}", "Last third of the night", clock time "· Daily" | When du'a reminders fire | `prayer_settings.duaTimes` | `dua_reminders_screen.dart:292-311, 406-527` |
| SET-026 | SCR-038 | "Open full screen" switch | Du'a card opens by itself (needs overlay permission on Android when unlocked) | `prayer_settings.duaFullScreenEnabled` | `dua_reminders_screen.dart:313-323` |
| SET-027 | SCR-038 | "Dua duration": 30 seconds / 1 minute | Seconds per person on the card | `prayer_settings.duaCardSeconds` | `dua_reminders_screen.dart:332-349` |
| SET-028 | SCR-038 | "Vibration" switch | 5 s heartbeat vibration when the card opens | `prayer_settings.duaVibrationEnabled` | `dua_reminders_screen.dart:351-361`; `dua_card_screen.dart:96, 133-163` |
| SET-029 | SCR-038 | "Ameen button" switch | Off: no button, back is blocked until the time ends | `prayer_settings.duaAmeenEnabled` | `dua_reminders_screen.dart:363-373`; `dua_card_screen.dart:273-274, 414-443` |
| SET-030 | SCR-037 | Loved ones list: add, edit, remove | Who the card and reminders rotate through | `dua_people_v1` | `dua_reminders_screen.dart:94-123`; `app_controller.dart:707-714` |
| SET-031 | SCR-036 | Favorite toggle (menu) | Shows the du'a under Favorites on SCR-030 | `dua_library_favorite_ids` | `lib/features/dua_library/providers/dua_favorites_provider.dart:6-24` |
| SET-032 | SCR-036 | "Mark as read" | Marks, then moves to the next du'a or pops on the last | `dua_library_read_ids` | `dua_entry_detail_screen.dart:51-59`; provider 35-52 |
| SET-033 | SCR-036 | "Tap to count · x/y" | Dhikr counter, stops at the target | memory only (resets when the screen closes) | `dua_entry_detail_screen.dart:35, 61-67, 348-361` |
| SET-034 | SCR-020 | Daily goal (verses per day, must be above 0) | Goal bar and goal snackbar | `quran_daily_goal` | `quran_hub_screen.dart:139-173` |
| SET-035 | SCR-020 to SCR-022 | Qur'an font | Arabic verse typeface | `prayer_settings.quranFont` | `quran_fonts.dart:52-116` |
| SET-036 | SCR-020 | Stats period Today / Week / All | Which numbers show | memory | `quran_hub_screen.dart:495-519` |
| SET-037 | SCR-020 | Browse by Surah / Juz | Which list shows | memory | `quran_hub_screen.dart:276-297` |
| SET-038 | SCR-021 | Mode toggle (scroll / verse-by-verse) | Layout; verse mode counts verses automatically | memory | `surah_reader_screen.dart:464-470` |
| SET-039 | SCR-021, SCR-022 | Verse number / marker tap | Counts the verse (hasanat, goal, last read) and shows a check; tap again removes the mark only | `quran_selected_scroll`, `quran_selected_full`, `quran_daily_records` | `surah_reader_screen.dart:255-303, 807-825`; `full_quran_screen.dart:328-348, 422-463` |
| SET-040 | SCR-021 | Bookmark and favorite icons per verse | Saved verses in SHT-005 | `quran_bookmarks`, `quran_favorites` | `surah_reader_screen.dart:395-425, 891-906` |
| SET-041 | SCR-021 | Play per verse, headphones for the surah | Streams audio, auto-continues to the next verse, stops at surah end | — | `surah_reader_screen.dart:310-393` |
| SET-042 | SCR-021 | Tafsir expander | Loads commentary for the verse | disk cache | `surah_reader_screen.dart:971-1073` |
| SET-043 | SCR-041 | Search field; era headers expand / collapse (first era open by default) | Filters parts | memory | `course_screen.dart:61-71, 145-157, 215-229` |
| SET-044 | SCR-047 | Section chips Briefing / Key Facts | Content shown; progress is credited after 10% scroll | — | `read_tab.dart:55-77, 186-226` |
| SET-045 | SCR-048 | Segments Slides / Infographics / Mind map; deck selector; infographic style selector | Which visual shows | memory | `visuals_tab.dart:59-86`; `slides_tab.dart:121-181`; `infographics_tab.dart:96-141` |
| SET-046 | SCR-049 | Level Easy / Medium / Hard; restart | Deck (falls back to another level when empty) | memory | `flashcards_tab.dart:53-55, 108-140`; `part_provider.dart:174-195` |
| SET-047 | SCR-046 | Speed chips, seek bar, ±15 s | Playback | memory | `audio_tab.dart:194-197, 292-298, 320-366, 373-408` |
| SET-048 | SCR-045 | Play/pause, seek slider, fullscreen (rotates to landscape) | Playback; progress reported in 5% steps of real play time | server | `video_tab.dart:236-255, 300-331, 661-757` |
| SET-049 | SCR-053 | Search fields and category chips (key people, terms) | Filter lists | memory | `reference_detail_screen.dart:310-340, 575-604` |
| SET-050 | SCR-057, SCR-058 | Plan rows (radio) | Which plan the buy button purchases | memory | `pricing_screen.dart:415-426`; `landing_screen.dart:447-459` |
| SET-051 | SCR-071 | Edit / Done toggle; tap to switch learner | Manage mode; active profile | server, `active_profile_id` | `profiles_screen.dart:55-64, 159-189` |
| SET-052 | SCR-050 | Answer options, Submit, Next | Quiz attempt; score sent to the server with the chosen answers | server and local cache | `quiz_tab.dart:40-89` |

---

## 5. Conditional states

### 5a. Auth states and what changes

| ID | State | How to get there | Visible differences | Source |
|---|---|---|---|---|
| AUTH-01 | SO — no session | Fresh install; after sign-out; after account deletion; after session expiry | Account tab is SCR-061. Seerah hub shows the marketing intro. Parts other than 15 show SCR-043 and "View plans" goes to `/landing`. `/profiles`, `/quiz-history`, `/certificate` redirect to `/login`. Avatar button opens login. Progress is local only (no offline banner). | `account_screen.dart:22-25`; `seerah_hub_screen.dart:34`; `part_screen.dart:1049`; `lib/core/providers/progress_provider.dart:250` |
| AUTH-02 | GU — anonymous guest, no purchase | Tap buy or any Restore button once (`ensureSession` creates the guest silently) | Account tab is SCR-062 with avatar "G", "Guest", upgrade card, no Change password, button "Exit guest mode". Seerah hub still shows the intro. Avatar button still opens login. `/signup` becomes reachable. | `auth_provider.dart:468-583`; `profile_screen.dart:106-110, 166, 315, 575, 639-648`; `profile_avatar_button.dart:29-35` |
| AUTH-03 | GU+P — guest with purchase | Buy as a guest | All parts open. Success sheet offers Create account / Sign in / Not now. Login shows DLG-014 before signing in to another account. `/landing` redirects away. | `landing_screen.dart:281-282`; `login_screen.dart:65-96`; `app_router.dart:143-145` |
| AUTH-04 | RA — real account, no purchase | Sign in or sign up without a purchase | Seerah hub shows the Free sample card and four tiles. Change password row appears. Verify-email banner when unverified. `/login` and `/signup` redirect away. Badge "Free plan". | `seerah_hub_screen.dart:42, 108-124`; `profile_screen.dart:125-129, 166-185, 697` |
| AUTH-05 | RA+P — real account with purchase (individual or family; platform apple, google or stripe) | Buy, restore, or sign in to a paid account | Current plan card, badge "Full access", buy button disabled with a green banner on `/pricing`, Billing row routes by platform, Manage profiles row for family plans. | `profile_screen.dart:73-78, 148-156, 362-400`; `pricing_screen.dart:369-379, 434-436` |
| AUTH-06 | Auth restoring | First moments of a cold start | Redirects are suspended; paid parts show a spinner instead of the paywall. | `app_router.dart:92`; `part_screen.dart:249-254` |
| AUTH-07 | Session expired in the background | Server answers 401/403 to the access check on start or resume | Logged out, local progress cleared, red snackbar SNK-002. | `auth_provider.dart:274-345` |

### 5b. Permission states

| ID | Permission | When it is asked | Denied / missing behaviour | Source |
|---|---|---|---|---|
| PERM-01 | Notifications (Android 13+ `POST_NOTIFICATIONS`, iOS alerts) | Automatically when the Salah controller starts, which is at app launch — so the system prompt can appear over the splash or intro | Settings row shows "Off — tap to allow"; tapping asks again, then opens app settings. Alert cycling shows DLG-004 for any non-silent mode. | `main.dart:296-321`; `app_controller.dart:263`; `local_notification_service.dart:480-507`; `settings_screen.dart:377-395` |
| PERM-02 | Exact alarms | Same moment as PERM-01 on Android when not already allowed (Android 12/12L opens "Alarms & reminders"; 13+ is granted by manifest) | Inexact scheduling; BNR-013 in Settings | `local_notification_service.dart:485-489, 934-974`; `android/app/src/main/AndroidManifest.xml:39-42` |
| PERM-03 | Location | Only on "Use current location". Start-up and resume never prompt. | Snackbars SNK-005 to SNK-007 or DLG-005; app works with a manual city | `app_controller.dart:304-309, 412-415, 603-634`; `location_feedback.dart` |
| PERM-04 | Display over other apps (`SYSTEM_ALERT_WINDOW`) | DLG-002 once; BNR-002; Settings row | Call screen and full-screen du'a card open by themselves only on the lock screen; otherwise a notification must be tapped. Adhan-only mode also relies on it to bring the app forward. | `app_controller.dart:1084-1134`; `android/.../IncomingCallAlarmReceiver.kt:35-56` |
| PERM-05 | Full-screen intent (Android 14+) | DLG-001 once | Full-screen notification is downgraded to a banner. State cannot be read back by the app. | `app_controller.dart:977-999`; `local_notification_service.dart:511-518` |
| PERM-06 | Battery optimisation | Advice only (SHT-001), once, on Xiaomi, Redmi, Poco, Huawei, Honor, Samsung, OnePlus, Oppo, Realme, Vivo, iQOO; "Open settings" opens the app settings page | Reminders may be late or missing on those phones | `app_controller.dart:1034-1058`; `home_screen.dart:108-171` |
| PERM-07 | Usage access (App Guard) | Guard section only | Section is hidden in this build (DEAD-007) | `settings_screen.dart:1049-1070` |
| PERM-08 | AlarmKit (iOS 26+) | DLG-003, BNR-001, Settings row | Reminders arrive as time-sensitive banners only | `app_controller.dart:746-773, 1006-1030` |
| PERM-09 | Screen Time (iOS guard) | iOS guard switch | Section hidden unless the build supports it | `settings_screen.dart:1246-1262` |
| PERM-10 | Compass sensor | none | SCR-014 shows the "no compass" view with the bearing only | `qibla_screen.dart:141-147` |

### 5c. Per-screen states

| ID | Screen | State | How to trigger | Source |
|---|---|---|---|---|
| STATE-001 | Launch | A start-up step fails and falls back to defaults | Hard to force; covered by guards | `main.dart:116-200` |
| STATE-002 | Launch | Salah controller not ready or failed to start: no controller is provided to the tree | Slow device; or force a start-up error | `main.dart:296-321, 438-449` |
| STATE-003 | SCR-006 | Tab labels hidden | Width below 380 dp | `app_shell.dart:37, 143-145` |
| STATE-004 | SCR-010 | Spinner on black | Open Salah before the controller is ready | `salah_section.dart:384-391` |
| STATE-005 | SCR-010 | "Prayer times are unavailable right now." (English, not translated — plain black scaffold) | Controller start-up throws | `salah_section.dart:368-383` |
| STATE-006 | SCR-011 | Spinner body | Controller not yet initialized | `home_screen.dart:232-233` |
| STATE-007 | SCR-011 | No location: card text "Prayer times unavailable. Please set your location." plus BNR-004 | Fresh install before any location | `home_screen.dart:403-406, 637-642` |
| STATE-008 | SCR-011 | "Tomorrow · Fajr" | After Isha | `home_screen.dart:614-621, 660-663` |
| STATE-009 | SCR-011 | Countdown shows hours+minutes, minutes only, seconds only, or "now"; unit marks differ per language | Watch across a prayer boundary; switch language | `home_screen.dart:823-876` |
| STATE-010 | SCR-011 | Duha / Qiyam row "Not available today" | Location and date where the window cannot be computed | `prayer_times_list.dart:266, 322-329` |
| STATE-011 | SCR-011 | Guidance dialogs wait for the tour | They run once per mount of the home screen and exit early if the tour flag is not set yet | `home_screen.dart:45-49, 205-210` |
| STATE-012 | SCR-012 | Location "Not set", "Timezone not detected", no coordinates row | No location | `settings_screen.dart:175-193` |
| STATE-013 | SCR-012 | Notifications On / Off wording and orange icon | Toggle the OS permission | `settings_screen.dart:379-392` |
| STATE-014 | SCR-012 | Display over other apps On (green) / Off (orange) | Toggle in system settings and return | `settings_screen.dart:1155-1175` |
| STATE-015 | SCR-012 | AlarmKit subtitle: enabled / denied / tap to allow / unavailable; extra "Open Settings for alarm permission" row when denied | iOS 26+ | `settings_screen.dart:31-42, 427-470` |
| STATE-016 | SCR-012 | Today card "Prayer times unavailable." and "None scheduled" | No location saved (both texts) | `settings_screen.dart:555-556, 582-588` |
| STATE-017 | SCR-012 | Stepper buttons disabled at −60 / +60 and −2 / +2 | Tap to the limit | `settings_screen.dart:338, 358, 513, 537` |
| STATE-018 | SCR-013 | "Loading city database…" | First open | `manual_location_screen.dart:259-270` |
| STATE-019 | SCR-013 | "Couldn't load the city database…" with Try again (20 s timeout) | Database load fails | `manual_location_screen.dart:50-61, 233-256` |
| STATE-020 | SCR-013 | Empty query: hint text, or NEARBY list when a location exists | Clear the field | `manual_location_screen.dart:272-301` |
| STATE-021 | SCR-013 | "No offline match for …" with "Search online" (spinner while searching, button gone after one try) | Type a nonsense name; go offline for the online step | `manual_location_screen.dart:308-338` |
| STATE-022 | SCR-014 | "Set your location to find the Qibla direction." with Go back | No location | `qibla_screen.dart:116-117, 247-272` |
| STATE-023 | SCR-014 | Spinner, then "Compass not available on this device…" | Emulator or a phone without a magnetometer | `qibla_screen.dart:137-147, 275-306` |
| STATE-024 | SCR-014 | Aligned text and haptic within 5° | Point at the Qibla | `qibla_screen.dart:54, 150-158, 174-181` |
| STATE-025 | SCR-016 | First 5 s: buttons locked, counter, back blocked | Open any call screen | `incoming_salah_screen.dart:97, 198-219, 329-332` |
| STATE-026 | SCR-016 | Silent, vibrate or adhan variants | Row mode or the try buttons | `incoming_salah_screen.dart:143-154` |
| STATE-027 | SCR-016 | Preview and Duha/Qiyam: Answer and Decline only close, no snooze, no snackbar | Preview from Settings | `incoming_salah_screen.dart:314-323` |
| STATE-028 | SCR-016 | Alerting stops when the app leaves the foreground | Press Home while ringing | `incoming_salah_screen.dart:268-278` |
| STATE-029 | SCR-037 | Empty people list (only "Add someone"); card then shows one general du'a | Remove everyone | `dua_reminders_screen.dart:94-122`; `dua_card_screen.dart:206-208, 301-303` |
| STATE-030 | SCR-037 | Next reminder: "Off", "None scheduled", or a date and time | Toggle SET-024; remove all times | `dua_reminders_screen.dart:138-143` |
| STATE-031 | SCR-038 | Enable switch hint: "Turn on prayer reminders in Settings first." (switch disabled), "Set your location first…", or the normal hint | No location; the first variant needs old saved settings (see DEAD-019) | `dua_reminders_screen.dart:277-291` |
| STATE-032 | SCR-039 | Ameen off (no button, back blocked), own-words mode (heart), several people (dots, "Ameen — next"), finished state (check mark, closes after 1.4 s) | SET-029, DLG-007, add several people | `dua_card_screen.dart:216-242, 273-274, 368-443` |
| STATE-033 | SCR-037 | Screen needs the Salah controller from the app root; without it the screen throws | Open "For loved ones" or "Try It Now" before the controller is ready (STATE-002) | `dua_reminders_screen.dart:40`; `main.dart:438-449` |
| STATE-034 | SCR-020 | Surah / juz list spinner | First open | `quran_hub_screen.dart:689-699` |
| STATE-035 | SCR-020 | Inline load error with Retry | First open offline (lists are cached afterwards) | `quran_hub_screen.dart:66-89, 690-692, 824-841` |
| STATE-036 | SCR-020 | Continue card and Recently-read chips absent | Fresh install | `quran_hub_screen.dart:257-266` |
| STATE-037 | SCR-020 | Goal reached line under the bar | Count verses up to the goal | `quran_hub_screen.dart:386-397` |
| STATE-038 | SHT-005 | "No bookmarks yet." / "No favorites yet." | Nothing saved | `quran_hub_screen.dart:860-864` |
| STATE-039 | SHT-004, SHT-003 | Picker does nothing | Controller not ready | `quran_fonts.dart:53-55`; `athan_sound_picker.dart:16-18` |
| STATE-040 | SCR-021 | Spinner; then wifi-off error view with Retry | Open an uncached surah offline | `surah_reader_screen.dart:475-484, 1076-1109` |
| STATE-041 | SCR-021 | Tafsir spinner, then text or "not available offline yet" | Expand Tafsir online and offline | `surah_reader_screen.dart:1030-1069`; `lib/features/salah/services/tafsir_service.dart:45-57` |
| STATE-042 | SCR-021 | Audio fails silently (icon returns to play) | Tap play offline | `surah_reader_screen.dart:322-334` |
| STATE-043 | SCR-021 | Verse mode ends: no Previous at 1:1; no Next at 114:6 with confetti; buttons disabled during a celebration | Navigate to both ends | `surah_reader_screen.dart:553-567, 613-661` |
| STATE-044 | SCR-021 | No separate Bismillah line for surah 1 and 9, or when it could not be fetched | Open surah 1, 9, any other | `surah_reader_screen.dart:142-159` |
| STATE-045 | SCR-022 | Spinner; full-screen load error with Retry; per-surah spinner; per-surah "load error" with Retry | Open offline; scroll into an uncached surah offline | `full_quran_screen.dart:565-579, 666-705, 1198-1231` |
| STATE-046 | SCR-022 | Clear-all icon and per-surah "clear chapter" link appear only when marks exist | Tap a marker | `full_quran_screen.dart:350-351, 552-557, 635-639` |
| STATE-047 | SCR-030 | Favorites header and rows absent | No favorites | `dua_library_home_screen.dart:50` |
| STATE-048 | SCR-031 | "Start typing to search" / "No matches yet — we're still building out the full collection." | Empty query; nonsense query | `dua_search_screen.dart:54-69` |
| STATE-049 | SCR-035 | "Coming soon" page | Subcategory without entries | `dua_subcategory_screen.dart:22-34, 38-66` |
| STATE-050 | SCR-036 | Pager hidden for a single du'a; counter only for du'as with a repetition count; pending-translation note | Vary the entry and language | `dua_entry_detail_screen.dart:85, 98, 348-373` |
| STATE-051 | SCR-040 | Three variants by auth state (intro only; free sample + tiles; tiles only); short screens scroll | AUTH-01/02, AUTH-04, paid | `seerah_hub_screen.dart:34-42, 84-136` |
| STATE-052 | SCR-040 | Fact cards missing until assets load; rotate every 15 s | Wait on the hub | `lib/features/course/widgets/prophet_facts_section.dart:12, 70-107, 129` |
| STATE-053 | SCR-041 | Search empty state; locked rows; completed counter hidden until progress loads | Search nonsense; no access | `course_screen.dart:108, 159-165, 171-173` |
| STATE-054 | SCR-042 | Spinner while auth restores (paid parts) | Cold start on a deep link | `part_screen.dart:249-254` |
| STATE-055 | SCR-042 | Free sample variant: no "Part n" pill; bottom bar "Get the full course" | Part 15 without access | `part_screen.dart:267, 320-330, 1271, 1288-1317` |
| STATE-056 | SCR-042 | Tiles dimmed with a lock when the API reports no video or audio URL | A part without that asset | `part_screen.dart:272-274, 609-631` |
| STATE-057 | SCR-042 | Bottom bar: no previous on Part 1, no next on the last part | Parts 1 and 100 | `part_screen.dart:1319, 1340` |
| STATE-058 | SCR-045 | Loading; load error (different wording for the free part); "not available yet"; could not initialise; playback error; each with Retry (Retry refetches a fresh signed URL) | Offline; expired URL; airplane mode mid-play | `video_tab.dart:27-48, 221-234, 362-406, 444-450` |
| STATE-059 | SCR-045 | Arabic: muted picture with a companion audio track (not Part 1) | Language Arabic | `video_tab.dart:49-52, 173-198` |
| STATE-060 | SCR-045, SCR-046 | Paused when the app is backgrounded | Press Home while playing | `video_tab.dart:133-138`; `audio_tab.dart:56-60` |
| STATE-061 | SCR-046 | Loading; error with Retry; playback error | Offline | `audio_tab.dart:107-141, 202-231` |
| STATE-062 | SCR-047 | Shimmer; error with Retry; "section not available" | Offline; a part with no key facts | `read_tab.dart:233-246, 457-505, 616-634` |
| STATE-063 | SCR-048 | Slides: loading, error, "no slides"; deck selector hidden when one deck only; broken-image tile | Offline; French or Arabic (presented deck only) | `slides_tab.dart:45-66, 74-89, 121, 226-237` |
| STATE-064 | SCR-048 | Infographics: loading, unavailable with or without Retry, image error with Retry | Offline; a part without infographics | `infographics_tab.dart:57-70, 89-92, 180-196, 209-236` |
| STATE-065 | SCR-048 | Mind map segment hidden for non-English without a file; "Not available" for English without a file; image error with Retry | Switch language | `visuals_tab.dart:35-52`; `mindmap_tab.dart:95-112` |
| STATE-066 | SCR-049 | Shimmer; error with Retry; "no flashcards" | Offline | `flashcards_tab.dart:63-92` |
| STATE-067 | SCR-050 | Loading; error with Retry; "no quiz yet"; pass (80% or more) and fail results | Offline; answer well or badly | `quiz_tab.dart:109-151, 354-398` |
| STATE-068 | SCR-051 | Locked types open `/pricing`; Videos type is listed even without access but its rows are locked except Part 15; Mind maps row only in English; "continue watching" card only after some video progress | No access; switch language | `resources_screen.dart:44-51, 120-122, 141-143, 211-219, 249-252, 294, 315-318` |
| STATE-069 | SCR-053 | Unknown id; "no results found" in the two searchable sections | Deep link `/reference/xyz`; nonsense search | `reference_detail_screen.dart:21-24, 55-57, 360, 623` |
| STATE-070 | SCR-054 | No access: ring out of 1, eras "Locked", upgrade card; "quizzes passed" bar only after one pass; mind-map tip only in English | AUTH-01 to AUTH-04 | `progress_screen.dart:86-92, 133, 297, 415-417, 466-469, 705-706` |
| STATE-071 | SCR-055 | Spinner; "failed to load progress" (no retry); "no quizzes taken yet"; locked rows open `/pricing` | Fresh account; lapsed access | `quiz_history_screen.dart:45-53, 69-85, 123, 131-133` |
| STATE-072 | SCR-056 | Locked card with info box and "continue learning", or earned card with learner name and Share; "Preparing…" while sharing | Needs all parts viewed and 70 quizzes passed to earn | `certificate_screen.dart:22-27, 119-140, 262-289, 326-379` |
| STATE-073 | SCR-057, SCR-058 | Price placeholders while store prices load; buy button spinner; button and rows disabled while busy or with access | Open with a slow store; start a purchase | `ui_kit.dart:446-482`; `pricing_screen.dart:312-316, 421, 434-455` |
| STATE-074 | SCR-057, SCR-058 | Store unavailable (sideloaded or emulator build): tapping buy shows a snackbar | Install outside the store | `lib/core/providers/iap_provider.dart:170-192, 297-305` |
| STATE-075 | SCR-057, SCR-058 | No store event for 90 s after buy: falls back to restore | Leave the store sheet idle | `iap_provider.dart:244, 496-511` |
| STATE-076 | SCR-059 | Restore spinner or verifying banner | Tap restore | `welcome_screen.dart:142-145, 385-411` |
| STATE-077 | SCR-062 | Manage profiles row only when profiles can be added or several exist; learner row subtitle "tap to switch" for several | Family plan | `profile_screen.dart:136-157` |
| STATE-078 | SCR-062 | Billing row: Apple dialog, Play Store, `/pricing` (no access), or web portal | Vary purchase platform | `profile_screen.dart:362-400` |
| STATE-079 | SCR-063 | Field validation (email needs "@", password 8+), spinner in the button, error box | Submit bad input; wrong password; offline | `login_screen.dart:228-241, 253-296` |
| STATE-080 | SCR-064 | Sent state; error line | Submit; offline | `login_screen.dart:367-401, 436-512` |
| STATE-081 | SCR-065 | Headings differ with access and family plan; error box with "sign in instead" when the email exists; X disabled while loading | Sign up with a used email | `signup_screen.dart:152-181, 210-240` |
| STATE-082 | SCR-066 | Live hints (length, match), disabled button, "saving", success then auto-close after 1.2 s, error box | Type and submit | `change_password_screen.dart:43-79, 122-204` |
| STATE-083 | SCR-071 | Spinner; error with Retry; add tile hidden when the limit is reached or in manage mode; delete hidden for the default or only profile; "still switching…" style errors on double taps | Family vs individual plan; offline | `profiles_screen.dart:76-93, 104, 491`; `lib/core/providers/profiles_provider.dart:59, 96, 128, 166` |
| STATE-084 | SCR-060, SCR-070 | Spinner over the WebView; wifi-off error overlay with Retry after an error or 20 s | Open offline | `legal_web_screen.dart:19, 39-44, 139-147`; `profile_screen.dart:1190-1200, 1332-1344`; `lib/core/widgets/webview_error_overlay.dart:15` |
| STATE-085 | SCR-003 | Not-found page | Bad deep link | `app_router.dart:250-252, 282-295` |
| STATE-086 | SCR-062 | Version label hidden until the package info loads | Open the tab | `profile_screen.dart:1366-1383` |
| STATE-087 | SCR-012 | Guard sections hidden | This build (DEAD-007, DEAD-008) | `settings_screen.dart:492-499, 1262` |
| STATE-088 | Offline in general | Works offline: prayer times, city search, Qibla, du'a library and reminders, reference, cached surahs, bundled tafsir. Needs network: course content, first load of each surah, verse audio, most tafsir, sign-in, purchases, profiles, progress sync. | Airplane mode | `lib/features/salah/services/quran_api_service.dart:118-136, 174-187`; `part_provider.dart:126-324` |

---

## 6. User flows

Each flow lists the screens and elements it touches.

**FLOW-001 First launch on a fresh install**
1. Cold start: native splash, then OVL-001. The Salah controller starts in the background and asks for notification permission (PERM-01); on Android 12/12L it may also open "Alarms & reminders" (PERM-02).
2. Redirect to `/intro` (RD-001). Page 1: pick a language — the rest of the funnel switches at once.
3. Next ×5 through the feature pages (header "Welcome to The Muslim Man"). Back steps one page; system back does nothing.
4. Page 7: pick a theme. "Get Started" sets both intro flags and goes to `/salah` (`intro_screen.dart:81-91`).
5. The shell mounts and the tour starts (FLOW-003).
6. On the home screen BNR-004 asks for a location (FLOW-004).

**FLOW-002 First launch after an update**
1. Device that never saw the intro: same as FLOW-001 with the header "What's New in This Update" and NEW badges.
2. Device that already saw the intro: redirect to `/whats-new/dua` (RD-002). "Try It Now" goes to `/salah` and pushes SCR-037 on the root navigator; "Maybe Later" goes to `/salah`. Either sets the flag.

**FLOW-003 App tour**
1. Starts by itself the first time the shell mounts, or from Account → "App tour".
2. Eight steps; each step switches tab when needed (`app_tour.dart:163-169`): Salah tab, Settings icon, Qibla chip, Prayer times list, Qur'an tab, Du'a tab, Seerah tab, Account tab.
3. Skip at any step, Back from step 2, Next, Done on step 8. Skip and Done set `app_tour_v1_seen`.
4. The overlay swallows every tap outside the card.
5. After the tour, the next mount of the Salah home runs the permission guidance: DLG-001, DLG-002, SHT-001, DLG-003 as applicable (`home_screen.dart:45-198`).

**FLOW-004 Set the location**
1. GPS: BNR-004 or Settings → "Use current location" → OS prompt → SNK-004, or SNK-005/006/007, or DLG-005.
2. City: "Search your city" or Settings → "Set manually" → type (250 ms debounce) → tap a result → back on the previous screen with times.
3. No offline match → "Search online" → results or SNK-014.
4. Coordinates tab: latitude, longitude, optional timezone → "Save location" → validation snackbars SNK-015/016 or back.
5. Check: next-prayer card, Today list, location label, Settings → Location and Today sections.

**FLOW-005 Choose how each prayer alerts**
1. Salah home → tap the symbol at the end of a row. The yellow chip names the new mode (BNR-003).
2. Six taps return to the start. Rows: Fajr, Duha, Dhuhr, Asr, Maghrib, Isha, Qiyam.
3. If the mode needs notifications or the full-screen permission and it is missing: DLG-004 → "Open Settings" lands on SCR-012 scrolled to that row.
4. Selecting any full-screen mode without overlay permission makes BNR-002 appear on Android.
5. Settings → "Try each alert" lets you see or hear each of the six without waiting.

**FLOW-006 Prayer reminder and the call screen**
1. At prayer time a notification "Allah Is Calling — {Prayer} has entered" is posted for every mode (NOTIF-001).
2. Full-screen modes: the call screen opens by itself when the app is in the foreground (TKO-001), on the lock screen through the full-screen notification, or when unlocked in another app if overlay permission is granted (direct-launch alarm). Otherwise tap the notification.
3. Call screen: 5 s lock, then Answer or Decline.
4. Answer: screen closes, the prayer is recorded as answered, the 20-minute follow-up is cancelled, the delivered notification is removed.
5. Decline: a snooze notification is scheduled after the snooze duration, SNK-020 shows. Back (after the lock) records "dismissed" with no snooze.
6. From the notification: Android "Pray Now" records the answer without opening the call screen; iOS "Answer" opens it for full-screen modes. "Decline" (Android) / "Dismiss" (iOS) snoozes in the background.
7. No response: follow-up "You have not answered yet" 20 minutes later while the window is open (not for silent rows).
8. Beep mode: notification with the beep sound, no screen. Adhan-only mode: silent notification and the adhan plays from the app (app is brought forward on Android).
9. If the app is not opened for days, a "refresh" notification fires 30 minutes after the last scheduled prayer (NOTIF-004).

**FLOW-007 Duha and Qiyam**
1. Rows appear under Fajr and Isha when times are available. The alert symbol works like FLOW-005.
2. At the start of the window: notification "Duha time" or "Qiyam time"; full-screen modes open SCR-016 titled Duha or Qiyam where Answer and Decline only close.

**FLOW-008 Qiblah**
1. Salah home → Qibla chip.
2. Without a location: STATE-022. Without a compass: STATE-023.
3. Turn the phone until the arrow points up; text changes and the phone ticks.

**FLOW-009 Du'a for loved ones — set-up**
1. Du'a tab → "For loved ones". Swipe the hadith card (4 pages).
2. "Add someone" → DLG-007 → Save. Repeat; tap a person to edit; bin icon removes immediately with no confirmation.
3. Settings icon → SCR-038 → "Enable reminders" (needs a location).
4. "Add reminder" → SHT-007 → "Before a prayer" adds the next free default; "At a set time" opens PKR-001 (default 21:00).
5. Tap a "before prayer" row → DLG-008 (minutes, anchor; Remove deletes). Tap a clock row → PKR-001. Bin icon deletes.
6. Toggle "Open full screen", choose duration, Vibration, Ameen button.
7. Back: the "Next reminder" row shows the next date and time.

**FLOW-010 Du'a card (timer)**
1. "Make dua now", a tapped du'a notification, or the automatic takeover.
2. The card shows person 1 (the notified person first), vibrates for about 5 s if enabled, and counts down 30 or 60 s while the text scrolls by itself.
3. "Ameen" (or "Ameen — next") ends the turn early; otherwise it ends at zero. The closing line shows for 1.4 s.
4. The card moves to the next person and closes after the last. With Ameen off, back is blocked until the end.

**FLOW-011 Du'a library and counter**
1. Du'a tab → "Duas & Dhikr" → section → category → subcategory → card pager.
2. Swipe or use the arrows; "…" → add to favorites; "tap to count" up to the target; "Mark as read" advances or closes on the last card.
3. Du'a tab → search → type → open a result (pager runs over the result list).
4. Favorites appear on the Du'a tab home.

**FLOW-012 Qur'an — surah reading, tafsir, audio, bookmarks, selection**
1. Qur'an tab → a surah row (scroll mode).
2. Tap a verse number: check mark, hasanat note, counts toward the goal (SNK-022 at the goal). Tap again: the mark goes, the count stays.
3. Play on a verse streams it and continues to the following verses; tap again to stop. Headphones plays from the start (or the current verse in verse mode).
4. Bookmark and heart toggle; they appear in SHT-005 on the hub.
5. "Tafsir" expands commentary.
6. Deselect icon → DLG-010 clears the chapter's marks.
7. Swipe icon switches to verse-by-verse: Next / Previous, auto-count, confetti then the next surah after the last verse, previous surah's last verse from verse 1.
8. Back to the hub: stats, tracker, Continue card and Recently-read chips update.

**FLOW-013 Qur'an — by juz**
1. Hub → switch to Juz → tap a juz row.
2. Opens SCR-021 at that juz's first verse (verse mode when the verse is above 1). It is the surah reader, not a juz-bounded reader (see DEAD-004).

**FLOW-014 Qur'an — full Qur'an**
1. Hub → "Full Quran". Resumes at the saved position.
2. Scroll; the app bar tracks surah and verse.
3. List icon → SHT-006 → jump.
4. Tap a gold marker to count / uncount. Long-press a verse or marker → DLG-013; Previous / Next cross surah borders with confetti.
5. "Clear chapter" under a header → DLG-011. Deselect icon → DLG-012 (type the English phrase).
6. Font icon → SHT-004.

**FLOW-015 Qur'an — goal and saved verses**
1. Hub → pencil → DLG-009 → Save.
2. Bookmarks icon → SHT-005 → tap an entry → reader opens at that verse.

**FLOW-016 Seerah as a visitor (free sample)**
1. Seerah tab (SO or GU) → intro → "start free" → Part 15.
2. Open Watch, Listen, Read, Visuals, Flashcards, Quiz.
3. Bottom bar "Get the full course" → `/landing` (SO, GU) or `/pricing` (RA).
4. Any other part → SCR-043 → "View plans".

**FLOW-017 Purchase as a guest (no account)**
1. `/landing` → choose Lifetime or Monthly → buy button.
2. A guest session is created silently, then the store sheet opens.
3. Outcomes: success → BNR-006 while verifying (up to three attempts) → SHT-009 with Create account / Sign in / Not now; cancel → snackbar; error → snackbar; nothing for 90 s → automatic restore.
4. "Not now" goes to the Seerah hub; all parts are open.

**FLOW-018 Purchase with an account**
1. `/pricing` → choose plan → buy → store sheet → verifying → SHT-008 → "Start learning".
2. With access already, the button is disabled and BNR-009 shows.

**FLOW-019 Restore purchases**
1. Entry points: SCR-059 link, SCR-058 button, SCR-057 button, SCR-061 button, SCR-062 Support row.
2. A guest session is created if needed, then the store is queried.
3. SCR-057 / SCR-058: success sheet, or "no purchases to restore", or an error snackbar. SCR-059: snackbar and navigation, or DLG-016 for guests.
4. SCR-061 / SCR-062: no message is wired on these screens — check what the user actually sees (RISK-05).

**FLOW-020 Claim a pending purchase**
1. A store purchase arrives while no session could be created → BNR-007 on SCR-057 / SCR-058.
2. "Claim" → guest session → verification → success sheet or error.

**FLOW-021 Sign in**
1. Open SCR-063 (Account → Sign in, avatar button, links).
2. Enter email and password → Sign in. Guest with a purchase first sees DLG-014.
3. Success: progress reloads for the account, a restore runs in the background, navigation goes to the Seerah hub.
4. Failure: red box with the server message.
5. Back arrow returns to `from`, pops, or goes to `/landing`.

**FLOW-022 Create an account (upgrade a guest)**
1. As a guest: Account → upgrade card (or success sheet → Create account).
2. Name, email, password → Create account.
3. Success: local progress is pushed, restore runs, DLG-015 if verification is needed, then the Seerah hub.
4. Email already used: error box with "sign in instead" (opens login with the email prefilled).
5. "Skip for now" and X leave without an account.

**FLOW-023 Forgot password**
1. Login → "forgot password" (email carried over when it contains "@").
2. Enter email → "send reset link" → "check your email" → "back to sign in". The reset itself happens on the website.

**FLOW-024 Change password**
1. Account (real account) → Change password.
2. Current, new (8+), confirm (must match) → Update → success state → screen closes after 1.2 s.

**FLOW-025 Sign out / exit guest mode**
1. Account → Sign out (or "Exit guest mode") → DLG-018 → confirm.
2. Local session, cookies and progress are cleared; navigation goes to `/login`.

**FLOW-026 Delete account**
1. Account → "Delete account" → DLG-019 (password for real accounts) → Delete.
2. Success: session cleared, navigation to `/welcome`. Failure: SNK-028.

**FLOW-027 Billing & Subscription**
1. Account → Billing & Subscription.
2. Apple purchase: DLG-017. Google purchase: Play Store page (or SNK-027). No access: `/pricing`. Otherwise SCR-070.

**FLOW-028 Learner profiles**
1. Account → Learner profile row → SCR-071.
2. Tap a profile to switch (progress reloads, screen pops). Tap the active one to just go back.
3. "Add profile" → DLG-020 → Add (empty name is ignored silently).
4. Edit → tap a profile (or long-press any time) → SHT-012 → rename or delete (DLG-021).
5. Account-settings icon pushes SCR-062 on the root navigator.

**FLOW-029 Lessons and study materials**
1. Seerah hub → Lessons → expand an era → tap a part (or search).
2. Part overview → each of the six tiles → asset viewer → back.
3. Bottom bar to the previous / next part.

**FLOW-030 Quiz**
1. Part → Quiz → select an option → Submit (colours and explanation) → Next … → See results.
2. Result is saved locally and sent to the server; 80% or more marks the part complete.
3. "Try again" restarts.
4. Progress → Quiz history lists the score; tapping a row reopens the quiz (`?tab=quiz`).

**FLOW-031 Progress and certificate**
1. Seerah hub → Progress; pull to refresh.
2. Quick links → Certificate → requirements; when earned → Share → OS share sheet.

**FLOW-032 Resources and reference**
1. Seerah hub → Resources → a type → a part row → the part opens with that asset already open.
2. Seerah hub → References → a section → detail; use search and chips where present.

**FLOW-033 Language and theme**
1. Account → Language chip → pick → the whole app re-renders; RTL for Arabic, Urdu, Persian.
2. Account → Appearance chip → pick a theme → colours change app-wide.

**FLOW-034 App Guard**
1. Android: the Settings section is not rendered in this build (DEAD-007). Confirm it is absent.
2. iOS: rendered only when the build reports support.

**FLOW-035 Support and legal**
1. Account → Help & FAQ → expand questions.
2. Account → Contact us → "send us an email".
3. Account → Privacy policy / Terms of use (native text).
4. Account → Welcome tour → SCR-059.
5. Long-press the version label → SNK-030.

**FLOW-036 Back button and tab switching**
1. Inside Salah or Qur'an nested stacks, system back pops one screen at a time.
2. Switching tabs rebuilds the tab from its root (nested stacks are not kept).
3. Asset viewers, call screen, du'a card, landing, welcome and the full-screen account screens cover the tab bar.

---

## 7. Notifications and full-screen takeovers

### 7a. Android channels (`lib/features/salah/services/local_notification_service.dart:202-228, 360-449`)

| ID | Channel id | Name | Importance, sound, vibration |
|---|---|---|---|
| CH-01 | `salah_reminders` | Salah Reminders | max, sound, vibration (created, but `_prayerDetails` never selects it — 549-551) |
| CH-02 | `salah_reminders_silent` | Salah Reminders | max, no sound, no vibration |
| CH-03 | `salah_reminders_vibrate` | Salah Reminders | max, no sound, vibration |
| CH-04 | `salah_reminders_beep_v2` | Salah Reminders | max, sound `seerah_beep`, no vibration |
| CH-05 | `salah_voluntary_v2` | Duha & Qiyam | high, sound, vibration |
| CH-06 | `salah_dua_v2` | Du'a for loved ones | high, sound, vibration |
| CH-07 | `salah_dua_call` | Du'a for loved ones (full screen) | max, sound, vibration |
| CH-08 | deleted on start: `salah_reminders_beep`, `salah_voluntary`, `salah_dua` | — | lines 397-399, 421-423, 447-449 |
| CH-09 | App Guard foreground-service channel (native) | Guard apps | not created in this build (service disabled) — `android/app/src/main/kotlin/com/themuslimman/seerah/guard/AppGuardForegroundService.kt:186-193` |

### 7b. Notifications

| ID | Notification | Title / body (English source) | When | Channel and presentation | Source |
|---|---|---|---|---|---|
| NOTIF-001 | Prayer entered | "Allah Is Calling" / "{Prayer} has entered". Actions: Android "Pray Now", "Decline"; iOS "Answer", "Dismiss" | Each prayer time for the coming 7 days (Android) or up to about 12 days within a 60-notification cap (iOS) | Beep mode → CH-04; vibrate modes → CH-03; everything else → CH-02. Full-screen modes add call category and full-screen intent. iOS time-sensitive. | `local_notification_service.dart:539-607, 610-695`; `lib/features/salah/utils/app_strings.dart:31-34, 98-103`; `lib/features/salah/services/prayer_scheduler_service.dart:114-137, 300-315` |
| NOTIF-002 | Follow-up | "You have not answered yet" / "{Prayer} time is still open." | 20 minutes after a prayer if the next prayer has not entered; skipped for silent rows; cancelled on Answer or Decline | same details as the row's mode | `local_notification_service.dart:698-722`; `prayer_scheduler_service.dart:171, 317-353` |
| NOTIF-003 | Snooze | "Your Salah Reminder" / "Return for {Prayer}." — or "Salah reminder" / "Your salah reminder." when the window will have closed | After Decline, at now + snooze minutes | prayer channel by mode | `local_notification_service.dart:893-932`; `lib/features/salah/services/decline_flow.dart:59-130` |
| NOTIF-004 | Refresh safety | "Open the app to refresh salah reminders" / "Your upcoming salah reminders need to be refreshed." | 30 minutes after the last scheduled prayer; pushed forward on every reschedule | plain, no actions, fixed id 2 | `local_notification_service.dart:240-241, 725-741`; `prayer_scheduler_service.dart:175, 596-611` |
| NOTIF-005 | Duha | "Duha time" / "The Duha window is open until just before Dhuhr." | Start of the Duha window | CH-05 for beep/adhan modes; prayer channels for silent or full-screen modes | `local_notification_service.dart:744-776`; `prayer_scheduler_service.dart:673-721` |
| NOTIF-006 | Qiyam | "Qiyam time" / "The last third of the night has begun — a blessed time to pray and make dua." | Start of the last third of the night | as NOTIF-005 | same |
| NOTIF-007 | Du'a reminder | "Du'a for your loved ones" / "Take a moment to make du'a for {name}." or "…for the people you love." | Each enabled time: n minutes before a prayer, start of the last third, or a clock time; people rotate by day | CH-06, or CH-07 with full-screen intent when "Open full screen" is on | `prayer_scheduler_service.dart:547-583, 732-836`; `local_notification_service.dart:779-854` |
| NOTIF-008 | Alert sample | Title = mode label ("Silent", "Beep only", "Adhan only"), body "{Prayer} has entered" | Settings → "Try each alert" for the three non-full-screen modes | posted immediately, id 1 | `local_notification_service.dart:1020-1034`; `settings_screen.dart:827-837` |
| NOTIF-009 | AlarmKit prayer alarm (iOS 26+, authorized) | System alarm UI | Replaces NOTIF-001 for primaries | native | `lib/features/salah/services/ios_hybrid_notification_scheduler.dart`; `salah_section.dart:70-80` |
| NOTIF-010 | Test notification | "Allah Is Calling" / "This is a test reminder. Your salah reminders are working." | No caller (DEAD-013) | — | `local_notification_service.dart:1037-1049` |
| NOTIF-011 | App Guard service notification | "Guarding your {prayer} prayer time" / "Apps you chose will show "Allah is calling" for the next few minutes." | Guard window (disabled build) | CH-09 | `android/.../guard/GuardStrings.kt:145-153` |

Notes: text is fixed when the notification is scheduled, in the language saved at that moment (`main.dart:286-294`). Ids are deterministic per prayer and minute (`local_notification_service.dart:285-314`). "Decline" from the notification is handled in a background isolate (`local_notification_service.dart:1126-1190`).

### 7c. Takeovers and in-app alerts

| ID | Takeover | Entry paths | Source |
|---|---|---|---|
| TKO-001 | Call screen for a prayer (SCR-016 on the root navigator) | (a) app in the foreground when the prayer enters; (b) tap on NOTIF-001 / 002 / 003; (c) Android direct-launch alarm recorded a pending call, read at start-up and on every resume; (d) AlarmKit "answer" on iOS. Skipped when the row is not a full-screen mode, when one is already open, or when no navigator appears within 8 s. | `salah_section.dart:107-189, 272-340`; `app_controller.dart:357-369, 465-486` |
| TKO-002 | Call screen for Duha / Qiyam | Tap on NOTIF-005 / 006 with a full-screen mode | `salah_section.dart:242-270, 281-284` |
| TKO-003 | Du'a card (SCR-039 on the root navigator) | Tap on NOTIF-007; Android direct-launch alarm when "Open full screen" is on | `salah_section.dart:200-240, 273-276, 321-326` |
| TKO-004 | Adhan playback without a screen | Adhan-only rows: when the prayer enters in the foreground, on notification tap, or after the direct-launch alarm brings the app forward | `salah_section.dart:286-289, 305-314`; `local_notification_service.dart:676-684` |
| TKO-005 | Android direct launch of the app over other apps | Alarm receiver at prayer or du'a time; needs "Display over other apps"; may still be refused on Android 15+ | `android/app/src/main/kotlin/com/themuslimman/seerah/IncomingCallAlarmReceiver.kt:26-56` |
| TKO-006 | App Guard block screen | Guarded app opened within 15 minutes of a prayer — disabled in this build | `android/.../guard/GuardBlockActivity.kt`; `lib/features/salah/services/app_guard_service.dart:51` |
| TKO-007 | App-wide snackbars | Session expired (SNK-002), language reset (SNK-001) | `main.dart:250-264, 357-370` |

---

## 8. Unreachable, dead, or debug-only

| ID | Item | Evidence | Can a release user reach it? |
|---|---|---|---|
| DEAD-001 | `DebugPrayerScreen` | Class is referenced only in its own file (`lib/features/salah/screens/debug_prayer_screen.dart:11`) | No |
| DEAD-002 | `DiagnosticsScreen` | Doc comment says "debug builds only via Settings" but no code pushes it (`diagnostics_screen.dart:16-24`) | No |
| DEAD-003 | `DashboardScreen` | No route; `/dashboard` redirects to `/course` (`app_router.dart:119`) | No |
| DEAD-004 | `JuzReaderScreen` | `_openJuz` is defined (`quran_hub_screen.dart:112-127`) but never called; juz rows call `_openReader` (776) | No. Juz rows open the surah reader instead. |
| DEAD-005 | `showLockedNavDialog` | Defined at `app_shell.dart:234`, no caller | No |
| DEAD-006 | Prayer-completion prompt ("Did you complete …?") and `pendingCompletionPrayer` | `prayer_completion.dart:15`, `app_controller.dart:868` — no callers | No. The Salah privacy text still describes recording completion (`privacy_policy_screen.dart:36-40`). |
| DEAD-007 | Android App Guard (Settings section, SCR-017, "Test guard now", guard notification, block screen) | Kill switch `_androidAppGuardEnabled = false` (`app_guard_service.dart:51`), `GuardFeature.ENABLED = false` (`android/.../guard/GuardFeature.kt:24`), permission and service commented out (`AndroidManifest.xml:59-66, 75-86, 181-193`) | No. Saved guard preferences are kept for later. |
| DEAD-008 | iOS App Guard section | Renders only when the native side reports support (`settings_screen.dart:1246-1262`) | Only on builds with Screen Time extensions |
| DEAD-009 | `guardMain` / `GuardShieldScreen` Dart entry point | Manifest comment: a native block screen replaced the second Flutter engine (`AndroidManifest.xml:167-169`); feature disabled anyway | No |
| DEAD-010 | "Test AlarmKit in ~1 minute" row | `kDebugMode && alarmKitAvailable` (`settings_screen.dart:633`) | No |
| DEAD-011 | "DEV WARNING" card on the Salah privacy screen | `kDebugMode` (`privacy_policy_screen.dart:85`) | No |
| DEAD-012 | Qibla demo heading stream | `CAPTURE_DEMO` compile flag (`qibla_screen.dart:19-35`) | No |
| DEAD-013 | `sendTestNotification`, `showTestNotification`, `scheduleDebugIncomingCall`, `scheduleDebugDuaIncomingCall` | No callers (`app_controller.dart:788`; `local_notification_service.dart:982, 999, 1037`) | No |
| DEAD-014 | Old part-page widgets `_SectionLabel`, `_AssetHero`, `_AssetCard`, `_ContinueCTA`, `_UpNextCard` | Declared in `part_screen.dart` (687, 721, 851, 1088, 1162), never built | No |
| DEAD-015 | Route `/profile` | Nothing navigates to it; the profile UI is shown inside `/account` and pushed directly from `profiles_screen.dart:51` | Only by deep link |
| DEAD-016 | `_SplashScreen` at `/` | Always redirected (`app_router.dart:121`) | Not visibly |
| DEAD-017 | Welcome auto-show flag (`has_seen_welcome`) | Still loaded and written (`main.dart:142, 209`; `welcome_screen.dart:39`) but the router no longer reads it | n/a |
| DEAD-018 | Unused UI-kit widgets `PageIntroCard`, `StatTile`, `TappableCard`, `GoldBadge` | Only their constructors match (`ui_kit.dart:121, 199, 249, 410`) | No |
| DEAD-019 | Legacy reminder switches with no UI: `notificationsEnabled`, `callScreenEnabled`, `pauseBeforeDismissing`, `athanEnabled`, `duhaReminderEnabled`, `qiyamReminderEnabled`, `duaWindows` | Migrated once into per-row alerts and `notificationsEnabled` forced true (`prayer_settings.dart:343-354`). The du'a hint "Turn on prayer reminders in Settings first." therefore has no matching switch. | Hint only with old saved data |
| DEAD-020 | Unused branches of `_titleFor` (change-password, gift, help, contact, privacy, terms) | Only the billing URL is ever passed (`profile_screen.dart:399, 435-444`) | No |
| DEAD-021 | Hidden gesture: long-press on the version label copies an error report | `profile_screen.dart:1387-1395` | Yes (release) |
| DEAD-022 | `salah_reminders` channel | Created but never used by any notification (`local_notification_service.dart:361-370, 549-551`) | Visible in Android notification settings only |

---

## 9. Areas most likely to hide bugs (from reading the source)

| ID | Area | Why | Where |
|---|---|---|---|
| RISK-01 | Pushing a tab (shell) route from a screen that sits above the tabs | Two comments in the code say this crashes with a duplicate page key and switched those call sites to `go`. Other call sites still push or replace: Welcome → login and Part 15, Quiz history → pricing and part, Landing → Part 15. | Comments: `landing_screen.dart:703-707`, `seerah_welcome_intro.dart:147-151`. Remaining: `welcome_screen.dart:176, 308, 367`; `quiz_history_screen.dart:132-133`; `landing_screen.dart:636` |
| RISK-02 | Screens that need the Salah controller before it exists | "For loved ones" reads the controller without a null check; the controller is only provided after start-up finishes, and never if start-up fails. Font and adhan pickers silently do nothing in the same window. | `dua_reminders_screen.dart:40`; `main.dart:296-321, 438-449`; `dua_feature_intro_screen.dart:45-48`; `quran_fonts.dart:53-55` |
| RISK-03 | Call-screen delivery chain | Four entry paths, a single "already open" flag, an 8 s navigator wait, and four permissions. Adhan-only mode depends on overlay permission but the prompt only checks full-screen modes. | `salah_section.dart:107-189, 242-314`; `home_screen.dart:290-294`; `local_notification_service.dart:676-684` |
| RISK-04 | What gets scheduled | Silent rows still post a (silent, max-importance) notification with actions; Duha and Qiyam reminders are built without checking the row's mode; notification text keeps the language of the moment it was scheduled; permission prompts fire at launch over the intro. | `prayer_scheduler_service.dart:300-315, 673-721`; `local_notification_service.dart:545-551, 764-770`; `main.dart:286-294`; `app_controller.dart:263` |
| RISK-05 | Purchase and restore state | Restore on the Account screens has no result message; `clearSuccess` cannot clear the product id because of how `copyWith` treats null; a leftover error or status can suppress the next snackbar; sign-in fires a restore in the background. | `account_screen.dart:63-69`; `profile_screen.dart:207-219`; `iap_provider.dart:79-101, 1024-1030`; `pricing_screen.dart:176-200`; `login_screen.dart:129` |
| RISK-06 | Right-to-left and untranslated text | The part page sets left-to-right for Urdu and Persian (only Arabic is treated as RTL). The du'a library uses the plain `Text` widget with English literals ("n of m", "Add to favorites", search hints). The clear-all phrase must be typed in English in every language. The Salah error shell is English only. | `part_screen.dart:276-279`; `dua_entry_detail_screen.dart:120, 273-275`; `dua_search_screen.dart:49, 57, 64`; `full_quran_screen.dart:58-59`; `salah_section.dart:377-380` |
| RISK-07 | First-session sequencing | Permission guidance runs once per mount of the home screen and gives up if the tour is not finished, so skipping the tour while on the Salah tab shows no guidance until the tab is rebuilt. Theme changes re-key the whole routed tree while a sheet or the intro's last page is open. | `home_screen.dart:45-49, 205-210`; `app_tour.dart:113-117`; `main.dart:434-437`; `intro_screen.dart:553-556` |
| RISK-08 | Progress counting | Opening a locked part still marks it viewed and moves "continue" to it; viewed counts can exceed the unlocked total for free users (clamped in the UI); certificate needs every part viewed plus 70 passes. | `part_screen.dart:50-52`; `progress_provider.dart:416-436`; `continue_learning_card.dart:27-54`; `progress_screen.dart:131-140`; `certificate_screen.dart:132-140` |
| RISK-09 | Qur'an reader edges | Juz rows open the surah reader, so a juz does not end at its boundary; first load of every surah needs the network; continuous audio and verse-mode page sync; one long-press recognizer per verse; marks versus counts (removing a mark keeps the count). | `quran_hub_screen.dart:776`; `quran_api_service.dart:174-187`; `surah_reader_screen.dart:342-373, 705-717`; `full_quran_screen.dart:314-325` |
| RISK-10 | Video and audio players | Arabic uses a second audio track kept in sync by hand; the first load skips it for Part 1 but Retry does not; signed URLs expire; fullscreen must restore portrait and system bars. | `video_tab.dart:49-52, 173-198, 380-406, 409-430`; `audio_tab.dart:153-179` |

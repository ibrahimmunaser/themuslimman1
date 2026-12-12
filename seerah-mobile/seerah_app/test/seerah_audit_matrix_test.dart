// QA audit: every Seerah screen and state rendered in every language x theme.
//
// Per combination: framework exceptions (incl. RenderFlex overflow), text
// drawn outside the screen, RTL alignment, WCAG contrast, English left in a
// non-English render, and any case-specific check. Results land in
// build/audit_results/<case>.json, PNGs in build/audit_shots/<case>/.
//
// Narrow a run:  AUDIT_CASE=seerah_hub_guest AUDIT_LANGS=en,ar AUDIT_THEMES=0,3
//                AUDIT_SHOTS=0
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show ProductDetails;
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/core/constants/app_constants.dart';
import 'package:seerah_app/core/models/part_model.dart';
import 'package:seerah_app/core/models/profile_model.dart';
import 'package:seerah_app/core/models/user_model.dart';
import 'package:seerah_app/core/providers/auth_provider.dart';
import 'package:seerah_app/core/providers/iap_provider.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/providers/profiles_provider.dart';
import 'package:seerah_app/core/providers/progress_provider.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/certificate/screens/certificate_screen.dart';
import 'package:seerah_app/features/course/screens/course_screen.dart';
import 'package:seerah_app/features/course/screens/part_screen.dart';
import 'package:seerah_app/features/course/screens/seerah_hub_screen.dart';
import 'package:seerah_app/features/home/screens/landing_screen.dart';
import 'package:seerah_app/features/home/screens/welcome_screen.dart';
import 'package:seerah_app/features/pricing/screens/pricing_screen.dart';
import 'package:seerah_app/features/profiles/screens/profiles_screen.dart';
import 'package:seerah_app/features/course/widgets/audio_tab.dart';
import 'package:seerah_app/features/course/widgets/flashcards_tab.dart';
import 'package:seerah_app/features/course/widgets/infographics_tab.dart';
import 'package:seerah_app/features/course/widgets/prophet_facts_section.dart';
import 'package:seerah_app/features/course/widgets/quiz_tab.dart';
import 'package:seerah_app/features/course/widgets/read_tab.dart';
import 'package:seerah_app/features/course/widgets/slides_tab.dart';
import 'package:seerah_app/features/course/widgets/video_tab.dart';
import 'package:seerah_app/features/course/widgets/visuals_tab.dart';
import 'package:seerah_app/features/progress/screens/progress_screen.dart';
import 'package:seerah_app/features/quiz/screens/quiz_history_screen.dart';
import 'package:seerah_app/features/reference/screens/reference_detail_screen.dart';
import 'package:seerah_app/features/reference/screens/reference_screen.dart';
import 'package:seerah_app/features/resources/screens/resources_screen.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:seerah_app/l10n/course_packs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/salah_audit_harness.dart';

final _env = Platform.environment;
List<String> _langsToRun() => _env['AUDIT_LANGS']?.split(',') ?? auditLangs;
List<int> _themesToRun() =>
    _env['AUDIT_THEMES']?.split(',').map(int.parse).toList() ??
    [for (var i = 0; i < kAppThemeOptions.length; i++) i];
bool get _shots => _env['AUDIT_SHOTS'] != '0';

// ─────────────────────────────── fakes ──────────────────────────────────

class FakeAuth extends StateNotifier<AuthState> implements AuthNotifier {
  FakeAuth(super.s);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeProgress extends ProgressNotifier {
  FakeProgress(this.initial);
  final ProgressState initial;
  final List<int> viewedCalls = [];
  @override
  Future<ProgressState> build() async => initial;
  @override
  Future<void> markPartViewed(int partNumber) async =>
      viewedCalls.add(partNumber);
  final List<(int, int)> quizCalls = [];
  @override
  Future<void> recordQuizScore(
    int partNumber,
    int score, {
    required Map<String, String> answers,
    required String lang,
  }) async => quizCalls.add((partNumber, score));
  @override
  Future<void> manualRefresh() async {}
  @override
  Future<void> trackAssetOpened(int partNumber, String assetId) async {}
  @override
  Future<void> trackVideoProgress(int partNumber, int watchPercent) async {}
}

class FakeIap extends StateNotifier<IAPState> implements IAPNotifier {
  FakeIap(super.s);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeProfiles extends ProfilesNotifier {
  FakeProfiles(this.initial);
  final ProfilesState initial;
  @override
  Future<ProfilesState> build() async => initial;
}

final _iapReady = IAPState(
  status: IAPStatus.idle,
  isAvailable: true,
  products: [
    ProductDetails(
      id: AppConstants.iapMonthlyIndividual,
      title: 'Monthly',
      description: 'Monthly',
      price: '\$4.99',
      rawPrice: 4.99,
      currencyCode: 'USD',
    ),
    ProductDetails(
      id: AppConstants.iapLifetimeIndividual,
      title: 'Lifetime',
      description: 'Lifetime',
      price: '\$49.99',
      rawPrice: 49.99,
      currencyCode: 'USD',
    ),
  ],
);
const _iapUnavailable = IAPState(status: IAPStatus.idle, isAvailable: false);
const _iapLoading = IAPState(status: IAPStatus.loading, isAvailable: true);
final _iapPartial = IAPState(
  status: IAPStatus.idle,
  isAvailable: true,
  products: [_iapReady.products.first],
);

const _profiles3 = ProfilesState(
  profiles: [
    ProfileModel(
      id: 'p1',
      displayName: 'QA One',
      isDefault: true,
      isActive: true,
      partsStudied: 12,
    ),
    ProfileModel(
      id: 'p2',
      displayName: 'QA Two',
      isDefault: false,
      isActive: false,
      partsStudied: 0,
    ),
    ProfileModel(
      id: 'p3',
      displayName: 'QA Three',
      isDefault: false,
      isActive: false,
      partsStudied: 100,
    ),
  ],
  activeProfileId: 'p1',
  profileLimit: 5,
  canAddMore: true,
);
const _profiles1 = ProfilesState(
  profiles: [
    ProfileModel(
      id: 'p1',
      displayName: 'QA One',
      isDefault: true,
      isActive: true,
      partsStudied: 3,
    ),
  ],
  activeProfileId: 'p1',
  profileLimit: 1,
  canAddMore: false,
);

List<Override> Function(String) _iapO(IAPState st) =>
    (l) => [iapProvider.overrideWith((ref) => FakeIap(st) as IAPNotifier)];
List<Override> Function(String) _profO(ProfilesState st) =>
    (l) => [profilesProvider.overrideWith(() => FakeProfiles(st))];

const _guest = AuthState(isLoading: false);
const _signedIn = AuthState(
  isLoading: false,
  isLoggedIn: true,
  user: UserModel(email: 'qa@example.com', name: 'QA User'),
);
const _paid = AuthState(
  isLoading: false,
  isLoggedIn: true,
  user: UserModel(
    email: 'qa@example.com',
    name: 'QA User',
    hasAccess: true,
    planInterval: 'lifetime',
  ),
);

const _noProgress = ProgressState();
final _midProgress = ProgressState(
  viewedParts: {for (var i = 1; i <= 12; i++) i},
  completedParts: {1, 2, 3, 4, 5},
  lastPartNumber: 12,
  quizScores: const {1: 8, 2: 9, 3: 7, 4: 10, 5: 6},
  quizLangs: const {1: 'en'},
);
final _fullProgress = ProgressState(
  viewedParts: {for (var i = 1; i <= 100; i++) i},
  completedParts: {for (var i = 1; i <= 100; i++) i},
  lastPartNumber: 100,
  quizScores: {for (var i = 1; i <= 100; i++) i: 10},
);

const _arabicSample =
    'بسم الله الرحمن الرحيم. وُلد النبي ﷺ في مكة المكرمة في عام الفيل.';

String _sample(String lang) => isRtlCourseLang(lang)
    ? _arabicSample
    : 'Sample passage ($lang). The Prophet was born in Makkah.';

PartContent _content(String lang) => PartContent(
  briefingText:
      '# ${_sample(lang)}\n\n${_sample(lang)} ${_sample(lang)}\n\n'
      '- **${_sample(lang)}**: ${_sample(lang)}\n- ${_sample(lang)}\n\n'
      '> ${_sample(lang)}\n\n## ${_sample(lang)}\n\n${_sample(lang)}',
  studyGuideText:
      '## ${_sample(lang)}\n\n1. ${_sample(lang)}\n2. ${_sample(lang)}\n\n${_sample(lang)}',
  statementOfFactsText: '- ${_sample(lang)}\n- ${_sample(lang)}',
);

List<FlashcardModel> _cards(String lang) => [
  for (var i = 1; i <= 6; i++)
    FlashcardModel(
      question: 'Card${'ABCDEF'[i - 1]} ${_sample(lang)}?',
      answer: _sample(lang),
    ),
];

List<QuizQuestion> _quiz(String lang) => [
  for (var i = 1; i <= 5; i++)
    QuizQuestion(
      id: 'q$i',
      question: '$i. ${_sample(lang)}?',
      options: [for (var o = 0; o < 4; o++) 'Opt${'ABCD'[o]} ${_sample(lang)}'],
      correctIndex: 1,
      explanation: _sample(lang),
    ),
];

// ─────────────────────────────── cases ──────────────────────────────────

class SCase {
  SCase(
    this.name,
    this.build, {
    this.size = const Size(412, 915),
    this.auth = _guest,
    this.progress = _noProgress,
    this.interact,
    this.verify,
    this.textScale = 1,
    this.overrides,
    this.prefs = const {},
  });

  final String name;
  final Widget Function(String lang) build;
  final Size size;
  final AuthState auth;
  final ProgressState progress;
  final Future<void> Function(WidgetTester tester, String lang)? interact;
  final List<String> Function(WidgetTester tester, String lang)? verify;
  final double textScale;
  final List<Override> Function(String lang)? overrides;
  final Map<String, Object> prefs;
}

const _small = Size(320, 640);
const _tall = Size(412, 2400);

final List<String> _notes = [];
final List<String> _errLog = [];

/// Hosts [child] under a real GoRouter so context.push/go resolve.
Widget _routed(Widget child) => Router.withConfig(
  config: GoRouter(
    routes: [GoRoute(path: '/', builder: (_, __) => child)],
  ),
);

Future<void> _tap(WidgetTester tester, Finder f, [String? what]) async {
  if (f.evaluate().isEmpty) {
    _notes.add('CANNOT TAP ${what ?? f.describeMatch(Plurality.many)}');
    return;
  }
  await tester.tap(f.first, warnIfMissed: false);
  await settle(tester);
}

List<String> _found(String what, Finder f) =>
    f.evaluate().isEmpty ? ['MISSING $what'] : const [];

List<Override> _contentOverrides(
  String lang, {
  PartAssets assets = const PartAssets(),
  bool noContent = false,
  bool noCards = false,
  bool noQuiz = false,
}) => [
  partAssetsProvider.overrideWith((ref, n) async => assets),
  partContentProvider.overrideWith(
    (ref, n) async => noContent ? const PartContent() : _content(lang),
  ),
  flashcardSetProvider.overrideWith(
    (ref, n) async => noCards
        ? const FlashcardSet(easy: [], medium: [], full: [])
        : FlashcardSet(
            easy: _cards(lang).take(3).toList(),
            medium: _cards(lang),
            full: _cards(lang),
          ),
  ),
  quizProvider.overrideWith(
    (ref, n) async => noQuiz ? <QuizQuestion>[] : _quiz(lang),
  ),
  slidesProvider.overrideWith(
    (ref, n) async => const SlideSet(presented: [], detailed: [], facts: []),
  ),
  infographicsProvider.overrideWith((ref, n) async => const InfographicSet()),
];

const _refSections = [
  'family-household',
  'timeline',
  'key-people',
  'tribes-lineage',
  'battles',
  'miracles',
  'important-terms',
  'places-maps',
];

List<SCase> _cases() => [
  // ───────────────────────────── hub ──────────────────────────────
  SCase('seerah_hub_guest', (l) => const SeerahHubScreen()),
  SCase(
    'seerah_hub_signed_in',
    (l) => const SeerahHubScreen(),
    auth: _signedIn,
  ),
  SCase(
    'seerah_hub_paid_progress',
    (l) => const SeerahHubScreen(),
    auth: _paid,
    progress: _midProgress,
  ),
  SCase(
    'seerah_hub_small_large_text',
    (l) => const SeerahHubScreen(),
    auth: _paid,
    progress: _midProgress,
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_prophet_facts',
    (l) => Scaffold(body: ProphetFactsSection(lang: l)),
  ),
  // ──────────────────────────── lessons ───────────────────────────
  SCase('seerah_lessons_guest', (l) => const CourseScreen(), size: _tall),
  SCase(
    'seerah_lessons_paid_progress',
    (l) => const CourseScreen(),
    auth: _paid,
    progress: _midProgress,
    size: _tall,
  ),
  SCase(
    'seerah_lessons_paid_complete',
    (l) => const CourseScreen(),
    auth: _paid,
    progress: _fullProgress,
    size: _tall,
  ),
  SCase(
    'seerah_lessons_search_none',
    (l) => const CourseScreen(),
    auth: _paid,
    interact: (tester, lang) async {
      final f = find.byType(TextField);
      if (f.evaluate().isEmpty) {
        _notes.add('MISSING search field');
        return;
      }
      await tester.enterText(f.first, 'zzzzqqqq');
      await settle(tester);
    },
  ),
  SCase(
    'seerah_lessons_search_hit',
    (l) => const CourseScreen(),
    auth: _paid,
    interact: (tester, lang) async {
      final f = find.byType(TextField);
      if (f.evaluate().isEmpty) {
        _notes.add('MISSING search field');
        return;
      }
      await tester.enterText(f.first, '15');
      await settle(tester);
    },
  ),
  // ───────────────────────────── part ─────────────────────────────
  SCase(
    'seerah_part_free_guest',
    (l) => const PartScreen(partNumber: 15),
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_part_locked_guest',
    (l) => const PartScreen(partNumber: 20),
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_part_locked_signed_in',
    (l) => const PartScreen(partNumber: 20),
    auth: _signedIn,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_part_paid_no_assets',
    (l) => const PartScreen(partNumber: 20),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_part_paid_assets',
    (l) => const PartScreen(partNumber: 20),
    auth: _paid,
    progress: _midProgress,
    overrides: (l) => _contentOverrides(
      l,
      assets: const PartAssets(
        videoUrl: 'https://example.invalid/v.mp4',
        audioUrl: 'https://example.invalid/a.mp3',
        mindmapUrl: 'https://example.invalid/m.html',
      ),
    ),
  ),
  SCase(
    'seerah_part_paid_small_large_text',
    (l) => const PartScreen(partNumber: 20),
    auth: _paid,
    size: _small,
    textScale: 1.5,
    overrides: (l) => _contentOverrides(
      l,
      assets: const PartAssets(
        videoUrl: 'https://example.invalid/v.mp4',
        audioUrl: 'https://example.invalid/a.mp3',
      ),
    ),
  ),
  SCase(
    'seerah_part_100_paid',
    (l) => const PartScreen(partNumber: 100),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  // ───────────────────────────── tabs ─────────────────────────────
  SCase(
    'seerah_tab_read_briefing',
    (l) => const Scaffold(body: ReadTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_read_studyguide',
    (l) => const Scaffold(body: ReadTab(partNumber: 20, initialSection: 1)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_read_empty',
    (l) => const Scaffold(body: ReadTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l, noContent: true),
  ),
  SCase(
    'seerah_tab_flashcards',
    (l) => const Scaffold(body: FlashcardsTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_flashcards_empty',
    (l) => const Scaffold(body: FlashcardsTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l, noCards: true),
  ),
  SCase(
    'seerah_tab_quiz',
    (l) => const Scaffold(body: QuizTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_quiz_empty',
    (l) => const Scaffold(body: QuizTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l, noQuiz: true),
  ),
  SCase(
    'seerah_tab_slides_empty',
    (l) => const Scaffold(body: SlidesTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_infographics_empty',
    (l) => const Scaffold(body: InfographicsTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_video_none',
    (l) => const Scaffold(body: VideoTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_visuals_slides',
    (l) => const Scaffold(body: VisualsTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_visuals_mindmap_none',
    (l) => const Scaffold(body: VisualsTab(partNumber: 20, initialIndex: 2)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_visuals_small_large_text',
    (l) => const Scaffold(body: VisualsTab(partNumber: 20)),
    auth: _paid,
    size: _small,
    textScale: 1.5,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_audio_unreachable',
    (l) => const Scaffold(
      body: AudioTab(audioUrl: 'http://127.0.0.1:1/none.mp3', partNumber: 20),
    ),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_audio_small_large_text',
    (l) => const Scaffold(
      body: AudioTab(audioUrl: 'http://127.0.0.1:1/none.mp3', partNumber: 20),
    ),
    auth: _paid,
    size: _small,
    textScale: 1.5,
    overrides: (l) => _contentOverrides(l),
  ),
  // ───────────────────── tab interactions / states ───────────────────
  SCase(
    'seerah_tab_quiz_option_selected',
    (l) => const Scaffold(body: QuizTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
    interact: (tester, lang) async {
      await _tap(tester, find.textContaining('OptA '), 'first option');
    },
  ),
  SCase(
    'seerah_tab_quiz_wrong_revealed',
    (l) => const Scaffold(body: QuizTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
    interact: (tester, lang) async {
      await _tap(tester, find.textContaining('OptA '), 'wrong option');
      await _tap(tester, find.text(t(lang, 'submitAnswer')), 'submit');
    },
  ),
  SCase(
    'seerah_tab_quiz_correct_revealed',
    (l) => const Scaffold(body: QuizTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
    interact: (tester, lang) async {
      await _tap(tester, find.textContaining('OptB '), 'right option');
      await _tap(tester, find.text(t(lang, 'submitAnswer')), 'submit');
    },
  ),
  for (final pass in [true, false])
    SCase(
      'seerah_tab_quiz_results_${pass ? 'pass' : 'fail'}',
      (l) => const Scaffold(body: QuizTab(partNumber: 20)),
      auth: _paid,
      overrides: (l) => _contentOverrides(l),
      interact: (tester, lang) async {
        for (var i = 0; i < 5; i++) {
          await _tap(
            tester,
            find.textContaining(pass ? 'OptB ' : 'OptA '),
            'option $i',
          );
          await _tap(tester, find.text(t(lang, 'submitAnswer')), 'submit $i');
          final next = find.text(
            i == 4 ? t(lang, 'seeResults') : t(lang, 'nextQuestion'),
          );
          await _tap(tester, next, 'next $i');
        }
      },
      verify: (tester, lang) => [
        ..._found(
          'well done / keep going',
          find.text(t(lang, pass ? 'wellDone' : 'keepGoing')),
        ),
      ],
    ),
  SCase(
    'seerah_tab_flashcards_flipped',
    (l) => const Scaffold(body: FlashcardsTab(partNumber: 20)),
    auth: _paid,
    overrides: (l) => _contentOverrides(l),
    interact: (tester, lang) async {
      await _tap(tester, find.textContaining('CardA '), 'card');
    },
  ),
  // ─────────────────── small screen + large text ───────────────────
  SCase(
    'seerah_lessons_small_large_text',
    (l) => const CourseScreen(),
    auth: _paid,
    progress: _midProgress,
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_resources_small_large_text',
    (l) => const ResourcesScreen(),
    auth: _paid,
    progress: _midProgress,
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_reference_list_small_large_text',
    (l) => const ReferenceScreen(),
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_reference_battles_small_large_text',
    (l) => const ReferenceDetailScreen(sectionId: 'battles'),
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_reference_key-people_small_large_text',
    (l) => const ReferenceDetailScreen(sectionId: 'key-people'),
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_progress_small_large_text',
    (l) => const ProgressScreen(),
    auth: _paid,
    progress: _midProgress,
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_quiz_history_small_large_text',
    (l) => const QuizHistoryScreen(),
    auth: _paid,
    progress: _midProgress,
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_certificate_small_large_text',
    (l) => const CertificateScreen(),
    auth: _paid,
    progress: _fullProgress,
    size: _small,
    textScale: 1.5,
  ),
  SCase(
    'seerah_tab_quiz_small_large_text',
    (l) => const Scaffold(body: QuizTab(partNumber: 20)),
    auth: _paid,
    size: _small,
    textScale: 1.5,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_flashcards_small_large_text',
    (l) => const Scaffold(body: FlashcardsTab(partNumber: 20)),
    auth: _paid,
    size: _small,
    textScale: 1.5,
    overrides: (l) => _contentOverrides(l),
  ),
  SCase(
    'seerah_tab_read_small_large_text',
    (l) => const Scaffold(body: ReadTab(partNumber: 20)),
    auth: _paid,
    size: _small,
    textScale: 1.5,
    overrides: (l) => _contentOverrides(l),
  ),
  // ─────────────────────────── resources ──────────────────────────
  SCase('seerah_resources_guest', (l) => const ResourcesScreen()),
  SCase(
    'seerah_resources_paid',
    (l) => const ResourcesScreen(),
    auth: _paid,
    progress: _midProgress,
  ),
  // ─────────────────────────── reference ──────────────────────────
  SCase('seerah_reference_list', (l) => const ReferenceScreen()),
  for (final id in _refSections)
    SCase(
      'seerah_reference_$id',
      (l) => ReferenceDetailScreen(sectionId: id),
      size: _tall,
    ),
  // ──────────────────────────── progress ──────────────────────────
  SCase('seerah_progress_guest', (l) => const ProgressScreen()),
  SCase(
    'seerah_progress_signed_in',
    (l) => const ProgressScreen(),
    auth: _signedIn,
    progress: _midProgress,
  ),
  SCase(
    'seerah_progress_paid_mid',
    (l) => const ProgressScreen(),
    auth: _paid,
    progress: _midProgress,
    size: _tall,
  ),
  SCase(
    'seerah_progress_paid_full',
    (l) => const ProgressScreen(),
    auth: _paid,
    progress: _fullProgress,
    size: _tall,
  ),
  // ──────────────────────────── quiz history ──────────────────────
  SCase(
    'seerah_quiz_history_empty',
    (l) => const QuizHistoryScreen(),
    auth: _paid,
  ),
  SCase(
    'seerah_quiz_history_filled',
    (l) => const QuizHistoryScreen(),
    auth: _paid,
    progress: _midProgress,
  ),
  SCase(
    'seerah_quiz_history_no_access',
    (l) => const QuizHistoryScreen(),
    auth: _signedIn,
    progress: _midProgress,
  ),
  // ───────────────────────────── certificate ──────────────────────
  SCase(
    'seerah_certificate_locked',
    (l) => const CertificateScreen(),
    auth: _paid,
    progress: _midProgress,
  ),
  SCase(
    'seerah_certificate_earned',
    (l) => const CertificateScreen(),
    auth: _paid,
    progress: _fullProgress,
    size: _tall,
  ),
  SCase(
    'seerah_certificate_no_access',
    (l) => const CertificateScreen(),
    auth: _signedIn,
  ),

  // ─────────────── pricing / landing / welcome / profiles ───────────────
  for (final e in {
    'ready': _iapReady,
    'unavailable': _iapUnavailable,
    'loading': _iapLoading,
    'partial': _iapPartial,
  }.entries) ...[
    SCase(
      'seerah_pricing_${e.key}',
      (l) => const PricingScreen(),
      size: _tall,
      overrides: _iapO(e.value),
    ),
    SCase(
      'seerah_landing_${e.key}',
      (l) => const LandingScreen(),
      size: _tall,
      overrides: _iapO(e.value),
    ),
  ],
  SCase(
    'seerah_pricing_signed_in',
    (l) => const PricingScreen(),
    size: _tall,
    auth: _signedIn,
    overrides: _iapO(_iapReady),
  ),
  SCase(
    'seerah_pricing_small_large_text',
    (l) => const PricingScreen(),
    size: const Size(320, 2400),
    textScale: 1.5,
    overrides: _iapO(_iapReady),
  ),
  SCase(
    'seerah_landing_small_large_text',
    (l) => const LandingScreen(),
    size: const Size(320, 2400),
    textScale: 1.5,
    overrides: _iapO(_iapReady),
  ),
  SCase(
    'seerah_landing_paid',
    (l) => const LandingScreen(),
    size: _tall,
    auth: _paid,
    overrides: _iapO(_iapReady),
  ),
  SCase(
    'seerah_welcome_ready',
    (l) => const WelcomeScreen(),
    size: _tall,
    overrides: _iapO(_iapReady),
  ),
  SCase(
    'seerah_welcome_small_large_text',
    (l) => const WelcomeScreen(),
    size: const Size(320, 2400),
    textScale: 1.5,
    overrides: _iapO(_iapReady),
  ),
  SCase(
    'seerah_profiles_three',
    (l) => const ProfilesScreen(),
    auth: _paid,
    progress: _midProgress,
    overrides: _profO(_profiles3),
  ),
  SCase(
    'seerah_profiles_single',
    (l) => const ProfilesScreen(),
    auth: _paid,
    overrides: _profO(_profiles1),
  ),
  SCase(
    'seerah_profiles_small_large_text',
    (l) => const ProfilesScreen(),
    size: _small,
    textScale: 1.5,
    auth: _paid,
    progress: _midProgress,
    overrides: _profO(_profiles3),
  ),
];

// ───────────────────────────── runner ───────────────────────────────────

const _latinLangs = {'fr', 'id', 'ms', 'sw', 'es', 'de', 'tr'};

/// English left on screen on purpose: transliterated glossary terms, and
/// people / tribe / place names and hadith-collection names in Latin-script
/// languages (proper nouns are written the same way there).
bool _leakOk(String caseName, String lang, String s) {
  if (caseName.contains('important-terms')) return true;
  // 'Briefing' / 'Expedition' are genuine German words.
  if (lang == 'de' && (s == 'Briefing' || s == 'Expedition')) return true;
  if (!_latinLangs.contains(lang)) return false;
  // Genealogy chain: Latin transliteration of Arabic ancestors' names.
  if (caseName.contains('tribes-lineage') && s.contains('→')) return true;
  final nameCase =
      caseName.contains('reference_') ||
      caseName.contains('hub_') ||
      caseName.contains('prophet_facts');
  if (!nameCase) return false;
  final words = s
      .replaceAll('·', ' ')
      .replaceAll('&', ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty);
  // A proper noun or a transliterated name: no ordinary English words.
  const english = {
    'the',
    'of',
    'and',
    'in',
    'to',
    'a',
    'who',
    'his',
    'her',
    'was',
    'for',
    'with',
    'from',
    'by',
    'life',
    'daily',
    'battle',
    'major',
    'treaty',
    'campaign',
    'expedition',
    'had',
    'children',
    'prophet',
    'first',
    'early',
    'family',
    'wife',
    'wives',
    'uncle',
    'companion',
    'later',
    'ten',
    'glad',
    'tidings',
    'mothers',
    'believers',
    'military',
    'commanders',
    'converts',
  };
  return words.isNotEmpty &&
      words.length <= 14 &&
      words.every((w) => !english.contains(w.toLowerCase()));
}

const _englishAllowed = <String>{
  'Quiz',
  'Eras',
  'QUESTION',
  'Medium',
  'Audio',
  'Briefings',
  'Videos',
  'QA User',
  'QA One',
  'QA Two',
  'QA Three',
  'qa@example.com',
  'Seerah',
  'Sira',
  'Siyer',
  'Quran',
  'Qur\'an',
  'Salah',
  'Dua',
  'Muhammad',
  'Makkah',
  'Madinah',
  'Hijra',
  'Abu Bakr',
  'Khadijah',
  'Aisha',
  'Ali',
  'Umar',
  'Uthman',
  'Bilal',
  'Hamza',
};

/// Labels inside controls that are switched off (WCAG exempts them).
Set<String> _disabledLabels(WidgetTester tester) {
  final out = <String>{};
  void collect(Element root) {
    root.visitChildren((e) {
      final w = e.widget;
      if (w is Text && w.data != null) out.add(w.data!);
      collect(e);
    });
  }

  for (final e in find.byType(InkWell).evaluate()) {
    if ((e.widget as InkWell).onTap == null) collect(e);
  }
  for (final e in find.bySubtype<ButtonStyleButton>().evaluate()) {
    final b = e.widget as ButtonStyleButton;
    if (b.onPressed == null) collect(e);
  }
  return out;
}

Future<void> _runCase(SCase c, WidgetTester tester) async {
  final dir = Directory('build/audit_results')..createSync(recursive: true);
  final shotDir = Directory('build/audit_shots/${c.name}')
    ..createSync(recursive: true);
  final rows = <Map<String, dynamic>>[];

  Future<(List<String>, List<String>)> render(
    String lang,
    int theme, {
    bool shot = false,
  }) async {
    applyThemeIndex(theme);
    SharedPreferences.setMockInitialValues(Map.of(c.prefs));
    await tester.runAsync(() => CoursePacks.ensure(lang));
    final controller = FakeSalahController(makkahSettings);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 400));
    await pumpAudit(
      tester,
      auditHost(
        lang,
        _routed(c.build(lang)),
        providerFor(controller),
        textScale: c.textScale,
        overrides: [
          authProvider.overrideWith((ref) => FakeAuth(c.auth) as AuthNotifier),
          progressProvider.overrideWith(() => FakeProgress(c.progress)),
          ...?c.overrides?.call(lang),
        ],
      ),
      c.size,
    );
    _notes.clear();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await settle(tester);
    if (c.interact != null) await c.interact!(tester, lang);
    await settle(tester);
    if (shot && _shots) {
      final png = await screenshotPng(tester);
      if (png != null) {
        File('${shotDir.path}/${lang}_$theme.png').writeAsBytesSync(png);
      }
    }
    final extra = [..._notes, ...?c.verify?.call(tester, lang)];
    return (visibleStrings(tester), extra);
  }

  final (english, _) = await render('en', 0);
  tester.takeException();

  for (final theme in _themesToRun()) {
    for (final lang in _langsToRun()) {
      final problems = <String>[];
      try {
        final (strings, extra) = await render(lang, theme, shot: true);
        final ex = tester.takeException();
        if (ex != null) {
          problems.add(
            _errLog.isNotEmpty
                ? 'EXC ${_errLog.toSet().join(' || ')}'
                : 'EXC ${ex.toString().split('\n').first}',
          );
        }
        _errLog.clear();
        problems.addAll(extra);
        final disabled = _disabledLabels(tester);
        problems.addAll(
          checkTree(tester, lang: lang, screen: c.size).where(
            (p) =>
                !(p.startsWith('CONTRAST') &&
                    disabled.any((d) => p.contains('"$d"'))) &&
                // Filter-chip rows scroll sideways on purpose.
                // The selected filter chip is painted by the chip itself.
                !(p.startsWith('CONTRAST') &&
                    (c.name.contains('important-terms') ||
                        c.name.contains('key-people')) &&
                    p.contains('"${t(lang, 'all')}"')) &&
                !(p.startsWith('OFFSCREEN') &&
                    (c.name.contains('important-terms') ||
                        c.name.contains('key-people'))),
          ),
        );
        if (lang != 'en') {
          for (final s in leakedEnglish(
            strings,
            english,
            lang: lang,
            allow: _englishAllowed,
          )) {
            if (_leakOk(c.name, lang, s)) continue;
            problems.add('LEAK "$s"');
          }
        }
      } catch (e) {
        problems.add('THROW ${e.toString().split('\n').first}');
      }
      rows.add({
        'case': c.name,
        'lang': lang,
        'theme': theme,
        'problems': problems,
      });
    }
  }
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
  File(
    '${dir.path}/${c.name}.json',
  ).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(rows));
  final bad = rows.where((r) => (r['problems'] as List).isNotEmpty).length;
  // ignore: avoid_print
  print('${c.name}: ${rows.length} combinations, $bad with findings');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadAuditFonts();
    final segoe = ByteData.sublistView(
      File(r'C:\Windows\Fonts\segoeui.ttf').readAsBytesSync(),
    );
    final families = [
      'Amiri Quran Gold',
      'Amiri',
      for (final f in const ['ScheherazadeNew', 'Lateef', 'Amiri'])
        for (final w in const ['regular', '500', '600', '700']) '${f}_$w',
    ];
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final family in families) {
      await (FontLoader(family)..addFont(Future.value(segoe))).load();
    }
    await initializeDateFormatting();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (_) async => null,
    );
    messenger.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (arguments, events) {}),
    );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final only = _env['AUDIT_CASE'];
  for (final c in _cases()) {
    if (only != null && !only.split(',').contains(c.name)) continue;
    testWidgets('audit ${c.name}', (tester) async {
      final done = Completer<void>();
      final previousOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        final text = '${details.exception}';
        if (text.contains('google_fonts') ||
            text.contains('GoogleFonts.config') ||
            text.contains('Failed to load font')) {
          return;
        }
        var line = text.split('\n').first;
        if (line.length > 160) line = line.substring(0, 160);
        final loc = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(text);
        if (loc != null) line = '$line @${loc.group(0)}';
        _errLog.add(line);
        previousOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = previousOnError);
      runZonedGuarded(
        () async {
          try {
            await _runCase(c, tester);
            if (!done.isCompleted) done.complete();
          } catch (e, s) {
            if (!done.isCompleted) done.completeError(e, s);
          }
        },
        (e, s) {
          final text = '$e';
          if (text.contains('Failed to load font') ||
              text.contains('google_fonts') ||
              text.contains('GoogleFonts.config')) {
            return;
          }
          if (!done.isCompleted) done.completeError(e, s);
        },
      );
      await done.future;
    });
  }
}

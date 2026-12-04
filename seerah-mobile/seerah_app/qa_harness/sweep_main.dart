// QA crawl harness. Test-only entry point: it boots the real app widgets
// (SeerahApp, the real router, the real screens) and walks every screen in
// every language and theme, recording layout errors, clipped text, small tap
// targets, measured text contrast and a screenshot for each state.
//
// Nothing under lib/ is changed and this file is never part of a release
// build. It is run on the emulator only:
//
//   flutter run -d emulator-5554 -t qa_harness/sweep_main.dart \
//     --dart-define=QA_MODE=layout --dart-define=QA_TAG=default
//
// It deliberately skips Sentry so crawl noise never reaches the issue feed.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider/path_provider.dart';
import 'package:seerah_app/core/app_splash.dart';
import 'package:seerah_app/core/network/api_client.dart';
import 'package:seerah_app/core/providers/app_theme_provider.dart';
import 'package:seerah_app/core/providers/dua_feature_intro_provider.dart';
import 'package:seerah_app/core/providers/onboarding_provider.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/providers/welcome_provider.dart';
import 'package:seerah_app/core/router/app_router.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/data/dua_taxonomy.dart';
import 'package:seerah_app/features/dua_library/models/dua_library_models.dart';
import 'package:seerah_app/features/dua_library/screens/dua_category_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_entry_detail_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_search_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_sections_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_subcategory_screen.dart';
import 'package:seerah_app/features/home/screens/landing_screen.dart';
import 'package:seerah_app/features/home/screens/welcome_screen.dart';
import 'package:seerah_app/features/onboarding/screens/dua_feature_intro_screen.dart';
import 'package:seerah_app/features/onboarding/screens/intro_screen.dart';
import 'package:seerah_app/features/profile/screens/change_password_screen.dart';
import 'package:seerah_app/features/profile/screens/contact_us_screen.dart';
import 'package:seerah_app/features/profile/screens/help_faq_screen.dart';
import 'package:seerah_app/features/profile/screens/legal_text_screen.dart';
import 'package:seerah_app/features/profile/screens/profile_screen.dart';
import 'package:seerah_app/features/profiles/screens/profiles_screen.dart';
import 'package:seerah_app/features/quiz/screens/quiz_history_screen.dart';
import 'package:seerah_app/features/certificate/screens/certificate_screen.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/models/salah_prayer.dart';
import 'package:seerah_app/features/salah/navigation.dart';
import 'package:seerah_app/features/salah/salah_section.dart';
import 'package:seerah_app/features/salah/screens/app_guard_screen.dart';
import 'package:seerah_app/features/salah/screens/debug_prayer_screen.dart';
import 'package:seerah_app/features/salah/screens/diagnostics_screen.dart';
import 'package:seerah_app/features/salah/screens/dua_card_screen.dart';
import 'package:seerah_app/features/salah/screens/dua_reminders_screen.dart';
import 'package:seerah_app/features/salah/screens/full_quran_screen.dart';
import 'package:seerah_app/features/salah/screens/incoming_salah_screen.dart';
import 'package:seerah_app/features/salah/screens/juz_reader_screen.dart';
import 'package:seerah_app/features/salah/screens/manual_location_screen.dart';
import 'package:seerah_app/features/salah/screens/privacy_policy_screen.dart';
import 'package:seerah_app/features/salah/screens/qibla_screen.dart';
import 'package:seerah_app/features/salah/screens/settings_screen.dart';
import 'package:seerah_app/features/salah/screens/surah_reader_screen.dart';
import 'package:seerah_app/features/salah/state/app_controller.dart';
import 'package:seerah_app/features/tour/app_tour.dart';
import 'package:seerah_app/main.dart' show SeerahApp;

const _mode = String.fromEnvironment('QA_MODE', defaultValue: 'layout');
const _tag = String.fromEnvironment('QA_TAG', defaultValue: 'default');
const _only = String.fromEnvironment('QA_ONLY'); // comma list of screen ids
const _langsArg = String.fromEnvironment('QA_LANGS'); // comma list
const _themesArg = String.fromEnvironment('QA_THEMES'); // comma list
const _location = String.fromEnvironment('QA_LOCATION', defaultValue: 'set');

final _errors = <String>[];

/// One thing to open. Either a router location or a widget pushed on the
/// root navigator (the way the app pushes it from inside a tab).
class _Target {
  final String id;
  final String? route;
  final Widget Function(AppController salah)? push;
  final int settleMs;

  /// Tour step to show on top of [route], when this state is a tour step.
  final int? tourStep;
  const _Target(
    this.id, {
    this.route,
    this.push,
    this.settleMs = 1400,
    this.tourStep,
  });
}

const _people = [
  DuaPerson(
    id: 'qa-mother',
    name: 'Fatimah',
    relation: DuaRelation.mother,
    isFemale: true,
    deceased: false,
  ),
  DuaPerson(
    id: 'qa-father',
    name: 'Abdurrahman',
    relation: DuaRelation.father,
    isFemale: false,
    deceased: true,
  ),
  DuaPerson(
    id: 'qa-own',
    name: 'Maryam',
    relation: DuaRelation.sister,
    isFemale: true,
    deceased: false,
    displayMode: DuaDisplayMode.ownWords,
  ),
];

List<_Target> _targets() {
  final section = kDuaTaxonomy.first;
  final category = section.categories.first;
  // First subcategory that actually has du'as, and one that has none.
  DuaSubcategory? filled;
  DuaSubcategory? empty;
  for (final s in kDuaTaxonomy) {
    for (final c in s.categories) {
      for (final sub in c.subcategories) {
        final n = duaEntriesForSubcategory(sub.id).length;
        if (n > 0) filled ??= sub;
        if (n == 0) empty ??= sub;
      }
    }
  }
  return [
    // ── Bottom-navigation tabs and shell routes ──
    const _Target('salah_home', route: '/salah', settleMs: 2200),
    const _Target('quran_hub', route: '/quran', settleMs: 2200),
    const _Target('dua_home', route: '/dua'),
    const _Target('seerah_hub', route: '/course'),
    const _Target('lessons', route: '/lessons'),
    const _Target('resources', route: '/resources', settleMs: 2500),
    const _Target('reference', route: '/reference'),
    const _Target('progress', route: '/progress'),
    const _Target('pricing', route: '/pricing', settleMs: 3000),
    const _Target('login', route: '/login'),
    const _Target('signup', route: '/signup'),
    const _Target('account', route: '/account'),
    const _Target('landing', route: '/landing', settleMs: 3000),
    const _Target('not_found', route: '/this-route-does-not-exist'),
    // Account-only routes: a guest is sent to sign-in, recorded as such.
    const _Target('profile_route', route: '/profile'),
    const _Target('profiles_route', route: '/profiles'),
    const _Target('quiz_history_route', route: '/quiz-history'),
    const _Target('certificate_route', route: '/certificate'),
    // The same screens built directly, as a signed-out visitor sees them
    // if a link opens them.
    _Target('profile_screen', push: (_) => const ProfileScreen()),
    _Target('profiles_screen', push: (_) => const ProfilesScreen()),
    _Target('quiz_history_screen', push: (_) => const QuizHistoryScreen()),
    _Target('certificate_screen', push: (_) => const CertificateScreen()),
    // ── Reference library ──
    for (final id in const [
      'family-household',
      'timeline',
      'key-people',
      'tribes-lineage',
      'battles',
      'miracles',
      'important-terms',
      'places-maps',
      'no-such-section',
    ])
      _Target('reference_$id', route: '/reference/$id'),
    // ── Seerah parts: the free part, every viewer, and a locked part ──
    const _Target('part_free', route: '/part/15', settleMs: 3500),
    for (final tab in const [
      'read',
      'briefing',
      'facts',
      'flashcards',
      'quiz',
      'slides',
      'infographics',
      'mindmap',
      'video',
      'audio',
    ])
      _Target('part_free_$tab', route: '/part/15?tab=$tab', settleMs: 5000),
    const _Target('part_locked', route: '/part/1', settleMs: 3000),
    const _Target('part_locked_100', route: '/part/100', settleMs: 3000),
    const _Target('part_out_of_range', route: '/part/101', settleMs: 3000),
    // ── The guided tour, step by step ──
    for (var i = 0; i < kTourSteps.length; i++)
      _Target('tour_step_${i + 1}', route: kTourSteps[i].route, tourStep: i),
    // ── First-run and what's-new flows ──
    _Target('welcome', push: (_) => const WelcomeScreen()),
    _Target('intro', push: (_) => const IntroScreen()),
    _Target('dua_feature_intro', push: (_) => const DuaFeatureIntroScreen()),
    _Target(
      'landing_screen',
      push: (_) => const LandingScreen(),
      settleMs: 3000,
    ),
    // ── Account area ──
    _Target('change_password', push: (_) => const ChangePasswordScreen()),
    _Target('help_faq', push: (_) => const HelpFaqScreen()),
    _Target('contact_us', push: (_) => const ContactUsScreen()),
    _Target(
      'legal_privacy',
      push: (_) => LegalTextScreen(
        titleKey: 'privacyPolicyTitle',
        headerIcon: Icons.shield_outlined,
        sections: privacySections(),
      ),
    ),
    _Target(
      'legal_terms',
      push: (_) => LegalTextScreen(
        titleKey: 'termsOfUseTitle',
        headerIcon: Icons.gavel_outlined,
        sections: termsSections(),
      ),
    ),
    // ── Salah ──
    _Target('salah_settings', push: (_) => const SettingsScreen()),
    _Target('qibla', push: (_) => const QiblaScreen(), settleMs: 2500),
    _Target('manual_location_city', push: (_) => const ManualLocationScreen()),
    _Target(
      'manual_location_coords',
      push: (_) => const ManualLocationScreen(initialTab: 1),
    ),
    _Target('app_guard', push: (_) => const AppGuardScreen(), settleMs: 2500),
    _Target('diagnostics', push: (_) => const DiagnosticsScreen()),
    _Target('debug_prayer', push: (_) => const DebugPrayerScreen()),
    _Target('salah_privacy', push: (_) => const PrivacyPolicyScreen()),
    for (final prayer in SalahPrayer.values)
      _Target(
        'incoming_${prayer.name}',
        push: (c) =>
            IncomingSalahScreen(prayer: prayer, preview: true, controller: c),
        settleMs: 2500,
      ),
    _Target(
      'incoming_duha',
      push: (c) => IncomingSalahScreen(
        prayer: SalahPrayer.fajr,
        voluntaryKey: 'duha',
        preview: true,
        controller: c,
      ),
      settleMs: 2500,
    ),
    _Target(
      'incoming_qiyam',
      push: (c) => IncomingSalahScreen(
        prayer: SalahPrayer.isha,
        voluntaryKey: 'qiyam',
        preview: true,
        controller: c,
      ),
      settleMs: 2500,
    ),
    // ── Du'a for loved ones ──
    _Target('dua_reminders', push: (_) => const DuaRemindersScreen()),
    _Target(
      'dua_card_30',
      push: (_) => const DuaCardScreen(people: _people, seconds: 30),
      settleMs: 2500,
    ),
    _Target(
      'dua_card_60_deceased',
      push: (_) =>
          const DuaCardScreen(people: _people, seconds: 60, startIndex: 1),
      settleMs: 2500,
    ),
    _Target(
      'dua_card_own_words',
      push: (_) => const DuaCardScreen(
        people: _people,
        seconds: 30,
        startIndex: 2,
        ameenEnabled: false,
      ),
      settleMs: 2500,
    ),
    _Target(
      'dua_card_no_people',
      push: (_) => const DuaCardScreen(people: [], seconds: 30),
      settleMs: 2500,
    ),
    // ── Du'a library ──
    _Target('dua_sections', push: (_) => const DuaSectionsScreen()),
    _Target(
      'dua_section_categories',
      push: (_) => DuaSectionCategoriesScreen(section: section),
    ),
    _Target('dua_category', push: (_) => DuaCategoryScreen(category: category)),
    if (filled != null)
      _Target(
        'dua_subcategory',
        push: (_) => DuaSubcategoryScreen(subcategory: filled!),
      ),
    if (empty != null)
      _Target(
        'dua_subcategory_empty',
        push: (_) => DuaSubcategoryScreen(subcategory: empty!),
      ),
    _Target(
      'dua_entry_first',
      push: (_) => DuaEntryDetailScreen(entries: kDuaEntries.take(4).toList()),
    ),
    _Target(
      'dua_entry_longest',
      push: (_) {
        final sorted = [...kDuaEntries]
          ..sort((a, b) => b.arabic.length.compareTo(a.arabic.length));
        return DuaEntryDetailScreen(entries: sorted.take(2).toList());
      },
    ),
    _Target('dua_search', push: (_) => const DuaSearchScreen()),
    // ── Qur'an ──
    _Target('full_quran', push: (_) => const FullQuranScreen(), settleMs: 5000),
    _Target(
      'surah_reader_1',
      push: (_) => const SurahReaderScreen(surahNumber: 1),
      settleMs: 5000,
    ),
    _Target(
      'surah_reader_2',
      push: (_) => const SurahReaderScreen(surahNumber: 2),
      settleMs: 5000,
    ),
    _Target(
      'surah_reader_114',
      push: (_) => const SurahReaderScreen(surahNumber: 114),
      settleMs: 5000,
    ),
    _Target(
      'juz_reader_1',
      push: (_) => const JuzReaderScreen(
        number: 1,
        startSurah: 1,
        startVerse: 1,
        nextSurah: 2,
        nextVerse: 142,
      ),
      settleMs: 5000,
    ),
  ];
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    final text = details.toString();
    _errors.add(text.length > 2200 ? text.substring(0, 2200) : text);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    _errors.add(
      'UNCAUGHT ASYNC: $error\n${stack.toString().split('\n').take(6).join('\n')}',
    );
    return true;
  };

  await initializeDateFormatting();
  await loadAppThemeFromPrefs();
  await ApiClient.instance.init();
  await loadSalahLangFromPrefs();
  // The opening animation is covered by its own measurements; skip it here.
  AppSplash.skip.value = true;

  runApp(
    ProviderScope(
      overrides: [
        welcomeSeenProvider.overrideWith((ref) => true),
        onboardingPendingProvider.overrideWith((ref) => false),
        onboardingIsNewInstallProvider.overrideWith((ref) => false),
        duaFeatureIntroPendingProvider.overrideWith((ref) => false),
      ],
      child: const SeerahApp(),
    ),
  );
  SemanticsBinding.instance.ensureSemantics();
  unawaited(_run());
}

Future<void> _pause(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

/// Waits until the screen has stopped asking for frames for a moment, or
/// [maxMs] has passed (spinners and looping animations never go quiet).
Future<void> _settle(int maxMs) async {
  final sw = Stopwatch()..start();
  var quietSince = sw.elapsedMilliseconds;
  await _pause(250);
  while (sw.elapsedMilliseconds < maxMs) {
    if (SchedulerBinding.instance.hasScheduledFrame) {
      quietSince = sw.elapsedMilliseconds;
    } else if (sw.elapsedMilliseconds - quietSince > 350) {
      break;
    }
    await _pause(50);
  }
  await SchedulerBinding.instance.endOfFrame;
}

double _lum(int r, int g, int b) {
  double c(int v) {
    final s = v / 255.0;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * c(r) + 0.7152 * c(g) + 0.0722 * c(b);
}

double _contrast(int a, int b) {
  final la = _lum((a >> 16) & 255, (a >> 8) & 255, a & 255);
  final lb = _lum((b >> 16) & 255, (b >> 8) & 255, b & 255);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

class _Shot {
  final Uint8List rgba;
  final int width;
  final int height;
  _Shot(this.rgba, this.width, this.height);
}

Future<ui.Image> _grab(double pixelRatio) {
  final view = WidgetsBinding.instance.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final layer = view.debugLayer! as OffsetLayer;
  return layer.toImage(view.paintBounds, pixelRatio: pixelRatio);
}

/// Measures the strongest contrast actually painted inside [r] (physical
/// pixels): the most common colour is taken as the background, and the
/// colour furthest from it that covers a real number of pixels as the ink.
Map<String, Object?> _measure(_Shot shot, Rect r) {
  final x0 = r.left.floor().clamp(0, shot.width - 1);
  final y0 = r.top.floor().clamp(0, shot.height - 1);
  final x1 = r.right.ceil().clamp(0, shot.width);
  final y1 = r.bottom.ceil().clamp(0, shot.height);
  if (x1 - x0 < 4 || y1 - y0 < 4) return const {};
  final counts = <int, int>{};
  final sample = <int, int>{};
  final step = ((x1 - x0) * (y1 - y0) > 120000) ? 2 : 1;
  for (var y = y0; y < y1; y += step) {
    var i = (y * shot.width + x0) * 4;
    for (var x = x0; x < x1; x += step, i += 4 * step) {
      final rr = shot.rgba[i], gg = shot.rgba[i + 1], bb = shot.rgba[i + 2];
      final key = ((rr >> 3) << 10) | ((gg >> 3) << 5) | (bb >> 3);
      counts[key] = (counts[key] ?? 0) + 1;
      sample.putIfAbsent(key, () => (rr << 16) | (gg << 8) | bb);
    }
  }
  var bgKey = 0, bgCount = -1, total = 0;
  counts.forEach((k, v) {
    total += v;
    if (v > bgCount) {
      bgCount = v;
      bgKey = k;
    }
  });
  final bg = sample[bgKey]!;
  final minCount = total > 4000 ? 6 : 3;
  var best = 1.0;
  var fg = bg;
  counts.forEach((k, v) {
    if (v < minCount) return;
    final c = _contrast(sample[k]!, bg);
    if (c > best) {
      best = c;
      fg = sample[k]!;
    }
  });
  return {
    'cr': double.parse(best.toStringAsFixed(2)),
    'bg': bg.toRadixString(16).padLeft(6, '0'),
    'fg': fg.toRadixString(16).padLeft(6, '0'),
    'bgShare': double.parse((bgCount / total).toStringAsFixed(2)),
  };
}

/// Layout boxes that are overflowing right now. Flutter prints the overflow
/// error only the first time for a given box, so this reads the live state
/// of every visible box instead of relying on the printed error.
final _overflows = <Map<String, Object?>>[];

String _whereCreated(RenderObject node) {
  try {
    final creator = node.debugCreator;
    if (creator == null) return '';
    final lines = debugTransformDebugCreator([
      DiagnosticsDebugCreator(creator),
    ]).map((d) => d.toString()).join(' ');
    return lines.replaceAll(RegExp(r'\s+'), ' ').trim();
  } catch (_) {
    return '';
  }
}

List<Map<String, Object?>> _collectTexts(_Shot? shot, double dpr) {
  _overflows.clear();
  final view = WidgetsBinding.instance.renderViews.first;
  final screen = Offset.zero & view.size;
  final out = <Map<String, Object?>>[];

  void visit(RenderObject node, Rect clip) {
    if (node is RenderParagraph) {
      final text = node.text.toPlainText();
      if (text.trim().isEmpty || !node.hasSize) return;
      final Rect rect;
      try {
        rect = MatrixUtils.transformRect(
          node.getTransformTo(null),
          Offset.zero & node.size,
        );
      } catch (_) {
        return;
      }
      if (!rect.isFinite || rect.width <= 0 || rect.height <= 0) return;
      final visible = rect.intersect(clip);
      if (visible.width <= 1 || visible.height <= 1) return;
      final share =
          (visible.width * visible.height) / (rect.width * rect.height);
      final style = node.text.style;
      var exceeded = false;
      try {
        exceeded = node.didExceedMaxLines;
      } catch (_) {}
      final entry = <String, Object?>{
        't': text.length > 300 ? '${text.substring(0, 300)}…' : text,
        'x': rect.left.round(),
        'y': rect.top.round(),
        'w': rect.width.round(),
        'h': rect.height.round(),
        'fs': style?.fontSize,
        'vis': double.parse(share.toStringAsFixed(2)),
        if (exceeded) 'cut': true,
        if (node.maxLines != null) 'ml': node.maxLines,
        if (rect.left < screen.left - 1 || rect.right > screen.right + 1)
          'offX': true,
      };
      if (shot != null && share > 0.98) {
        entry.addAll(
          _measure(
            shot,
            Rect.fromLTRB(
              visible.left * dpr,
              visible.top * dpr,
              visible.right * dpr,
              visible.bottom * dpr,
            ),
          ),
        );
      }
      out.add(entry);
      return;
    }
    if (node is RenderBox && node.hasSize) {
      final short = node.toStringShort();
      if (short.contains('OVERFLOWING')) {
        Rect? r;
        try {
          r = MatrixUtils.transformRect(
            node.getTransformTo(null),
            Offset.zero & node.size,
          );
        } catch (_) {}
        final where = _whereCreated(node);
        _overflows.add({
          'box': short,
          'dir': node is RenderFlex ? node.direction.name : null,
          if (r != null && r.isFinite) ...{
            'x': r.left.round(),
            'y': r.top.round(),
            'w': r.width.round(),
            'h': r.height.round(),
          },
          'where': where.length > 500 ? where.substring(0, 500) : where,
        });
      }
    }
    node.visitChildrenForSemantics((child) {
      var childClip = clip;
      try {
        final local = node.describeApproximatePaintClip(child);
        if (local != null) {
          final global = MatrixUtils.transformRect(
            node.getTransformTo(null),
            local,
          );
          if (global.isFinite) childClip = clip.intersect(global);
        }
      } catch (_) {}
      if (childClip.width <= 0 || childClip.height <= 0) return;
      visit(child, childClip);
    });
  }

  visit(view, screen);
  return out;
}

List<Map<String, Object?>> _collectTaps(double dpr) {
  final out = <Map<String, Object?>>[];
  final root = WidgetsBinding
      .instance
      .renderViews
      .first
      .owner
      ?.semanticsOwner
      ?.rootSemanticsNode;
  if (root == null) return out;
  void visit(SemanticsNode node, Matrix4 parent) {
    final m = node.transform == null
        ? parent
        : (parent.clone()..multiply(node.transform!));
    if (node.isInvisible || node.isMergedIntoParent) {
      // still descend: children may be visible
    }
    final data = node.getSemanticsData();
    final hidden = data.flagsCollection.isHidden;
    if (!hidden && data.hasAction(SemanticsAction.tap)) {
      final r = MatrixUtils.transformRect(m, node.rect);
      if (r.isFinite) {
        out.add({
          'l': data.label.isNotEmpty
              ? data.label
              : (data.tooltip.isNotEmpty ? data.tooltip : data.value),
          'x': (r.left / dpr).round(),
          'y': (r.top / dpr).round(),
          'w': (r.width / dpr).round(),
          'h': (r.height / dpr).round(),
        });
      }
    }
    node.visitChildren((child) {
      visit(child, m);
      return true;
    });
  }

  visit(root, Matrix4.identity());
  return out;
}

Future<void> _run() async {
  // Wait for the app, its router and the Salah controller.
  await _pause(1500);
  while (rootNavigatorKey.currentContext == null) {
    await _pause(100);
  }
  final container = ProviderScope.containerOf(rootNavigatorKey.currentContext!);
  final GoRouter router = container.read(routerProvider);
  final salah = await SalahBootstrap.ensure();
  await _pause(1500);
  // A fresh install starts the tour by itself; it is captured as its own
  // set of states below, so close it for every other screen.
  final tour = container.read(appTourProvider.notifier);
  if (container.read(appTourProvider) != null) await tour.finish();
  if (_location == 'set') {
    // New York. Uses the app's own "enter coordinates" path.
    await salah.setManualCoordinates(40.7128, -74.0060, null);
  }

  final base = await getExternalStorageDirectory();
  final dir = Directory('${base!.path}/qa/${_mode}_$_tag');
  if (dir.existsSync()) dir.deleteSync(recursive: true);
  dir.createSync(recursive: true);
  final log = File('${dir.path}/results.jsonl').openWrite();

  final view = WidgetsBinding.instance.renderViews.first;
  final dpr = view.flutterView.devicePixelRatio;
  final media = MediaQueryData.fromView(view.flutterView);

  var targets = _targets();
  if (_only.isNotEmpty) {
    final wanted = _only.split(',').toSet();
    targets = targets.where((t) => wanted.contains(t.id)).toList();
  }
  final allLangs = [for (final l in kCourseLangOptions) l.code];
  final allThemes = [for (final t in kAppThemeOptions) t.id];
  List<String> langs;
  List<String> themes;
  switch (_mode) {
    case 'themes':
      langs = ['en', 'ar'];
      themes = allThemes;
    case 'full':
      langs = allLangs;
      themes = allThemes;
    default:
      langs = allLangs;
      themes = ['blackGold'];
  }
  if (_langsArg.isNotEmpty) langs = _langsArg.split(',');
  if (_themesArg.isNotEmpty) themes = _themesArg.split(',');
  final savePngAlways = _mode != 'full';

  log.writeln(
    jsonEncode({
      'meta': true,
      'mode': _mode,
      'tag': _tag,
      'logicalWidth': media.size.width,
      'logicalHeight': media.size.height,
      'dpr': dpr,
      'textScale': media.textScaler.scale(100) / 100,
      'targets': [for (final t in targets) t.id],
      'langs': langs,
      'themes': themes,
    }),
  );

  final total = targets.length * langs.length * themes.length;
  var done = 0;
  final started = DateTime.now();

  for (final lang in langs) {
    await container.read(courseLangProvider.notifier).setLang(lang);
    for (final theme in themes) {
      await container.read(appThemeProvider.notifier).setTheme(theme);
      await _pause(200);
      for (final target in targets) {
        _errors.clear();
        final nav = rootNavigatorKey.currentState!;
        nav.popUntil((r) => r.isFirst);
        String? openError;
        try {
          if (target.route != null) {
            // Leave first so the same route with a different query is a
            // fresh screen, as it is when a person opens it.
            router.go('/account');
            await _pause(150);
            router.go(target.route!);
          } else {
            router.go('/account');
            await _pause(120);
            unawaited(
              nav.push<void>(
                PageRouteBuilder<void>(
                  pageBuilder: (_, _, _) => target.push!(salah),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                ),
              ),
            );
          }
        } catch (e) {
          openError = e.toString();
        }
        if (target.tourStep != null) {
          await _pause(400);
          tour.start();
          for (var i = 0; i < target.tourStep!; i++) {
            tour.next();
          }
        }
        await _settle(target.settleMs);

        final entry = <String, Object?>{
          'screen': target.id,
          'lang': lang,
          'theme': theme,
          'location': router.routerDelegate.currentConfiguration.uri.toString(),
          if (openError != null) 'openError': openError,
        };
        try {
          final full = await _grab(1.0);
          final bytes = await full.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final shot = _Shot(
            bytes!.buffer.asUint8List(),
            full.width,
            full.height,
          );
          full.dispose();
          final texts = _collectTexts(shot, dpr);
          final taps = _collectTaps(dpr);
          entry['texts'] = texts;
          entry['overflows'] = List<Map<String, Object?>>.from(_overflows);
          entry['taps'] = taps;
          final flagged =
              _errors.isNotEmpty ||
              _overflows.isNotEmpty ||
              texts.any(
                (t) =>
                    t['cut'] == true ||
                    t['offX'] == true ||
                    ((t['cr'] as double?) ?? 99) < 3.0,
              );
          if (savePngAlways || flagged) {
            final small = await _grab(0.5);
            final png = await small.toByteData(format: ui.ImageByteFormat.png);
            small.dispose();
            final name = '${target.id}__${lang}__$theme.png';
            File(
              '${dir.path}/$name',
            ).writeAsBytesSync(png!.buffer.asUint8List());
            entry['png'] = name;
          }
        } catch (e) {
          entry['captureError'] = e.toString();
        }
        if (target.tourStep != null) await tour.finish();
        entry['errors'] = List<String>.from(_errors);
        log.writeln(jsonEncode(entry));
        done++;
        if (done % 10 == 0 || done == total) {
          await log.flush();
          final secs = DateTime.now().difference(started).inSeconds;
          // ignore: avoid_print
          print('QA_SWEEP progress $done/$total ${secs}s');
        }
      }
    }
  }
  rootNavigatorKey.currentState!.popUntil((r) => r.isFirst);
  await log.flush();
  await log.close();
  // ignore: avoid_print
  print('QA_SWEEP_DONE ${dir.path} $done');
}

// QA audit: every Du'a / dhikr screen and state rendered in every
// language x theme.
//
// Per combination: framework exceptions (incl. RenderFlex overflow), text
// drawn outside the screen, RTL list alignment, WCAG contrast, English left
// in a non-English render, and any case-specific check. Results land in
// build/audit_results/<case>.json, PNGs in build/audit_shots/<case>/.
//
// Narrow a run:  AUDIT_CASE=dua_home  AUDIT_LANGS=en,ar  AUDIT_THEMES=0,3
//                AUDIT_SHOTS=0
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/dua_library/data/dua_citation.dart';
import 'package:seerah_app/features/dua_library/data/dua_entries.dart';
import 'package:seerah_app/features/dua_library/data/dua_myself_asides.dart';
import 'package:seerah_app/features/dua_library/data/dua_myself_topics.dart';
import 'package:seerah_app/features/dua_library/data/dua_reading.dart';
import 'package:seerah_app/features/dua_library/data/dua_taxonomy.dart';
import 'package:seerah_app/features/dua_library/models/dua_library_models.dart';
import 'package:seerah_app/features/dua_library/screens/allah_names_screen.dart';
import 'package:seerah_app/features/dua_library/data/allah_names.dart';
import 'package:seerah_app/features/dua_library/screens/dua_category_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_entry_detail_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_for_yourself_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_guided_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_library_home_screen.dart';
import 'package:seerah_app/features/dua_library/data/evening_adhkar.dart';
import 'package:seerah_app/features/dua_library/data/morning_adhkar.dart';
import 'package:seerah_app/features/dua_library/screens/dua_evening_adhkar_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_morning_adhkar_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_morning_adhkar_settings_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_myself_everything_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_myself_session_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_myself_settings_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_search_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_sections_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_subcategory_screen.dart';
import 'package:seerah_app/features/dua_library/screens/tasbeeh_screen.dart';
import 'package:seerah_app/features/onboarding/screens/dua_feature_intro_screen.dart';
import 'package:seerah_app/features/salah/models/dua.dart';
import 'package:seerah_app/features/salah/screens/dua_card_screen.dart';
import 'package:seerah_app/features/salah/screens/dua_reminders_screen.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_adhkar_player.dart';
import 'support/salah_audit_harness.dart';

final _env = Platform.environment;
List<String> _langsToRun() => _env['AUDIT_LANGS']?.split(',') ?? auditLangs;
List<int> _themesToRun() =>
    _env['AUDIT_THEMES']?.split(',').map(int.parse).toList() ??
    [for (var i = 0; i < kAppThemeOptions.length; i++) i];
bool get _shots => _env['AUDIT_SHOTS'] != '0';

class DCase {
  DCase(
    this.name,
    this.build, {
    this.size = const Size(412, 915),
    this.prefs = const {},
    this.interact,
    this.verify,
    this.textScale = 1,
    this.people = const [],
  });

  final String name;
  final Widget Function(String lang) build;
  final Size size;
  final Map<String, Object> prefs;
  final Future<void> Function(WidgetTester tester, String lang)? interact;
  final List<String> Function(WidgetTester tester, String lang)? verify;
  final double textScale;
  final List<DuaPerson> people;
}

/// A fake controller that also holds the loved-ones list.
class _DuaController extends FakeSalahController {
  _DuaController(super.settings, this.people);
  List<DuaPerson> people;

  @override
  List<DuaPerson> get duaPeople => people;

  @override
  Future<void> setDuaPeople(List<DuaPerson> next) async {
    people = next;
    notifyListeners();
  }
}

const _small = Size(320, 640);
const _tall = Size(412, 2400);

final List<String> _notes = [];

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

Finder _key(String k) => find.byKey(ValueKey(k));

/// Morning adhkar: every item's title, its Arabic, its count and a Listen
/// button must be on the page.
List<String> _verifyAdhkar(WidgetTester tester, String lang) =>
    _verifyAdhkarItems(tester, lang, kMorningAdhkar);

/// Evening adhkar: same checks, over the Evening list.
List<String> _verifyEveningAdhkar(WidgetTester tester, String lang) =>
    _verifyAdhkarItems(tester, lang, kEveningAdhkar);

List<String> _verifyAdhkarItems(
  WidgetTester tester,
  String lang,
  List<AdhkarItem> items,
) => [
  ..._found('adhkar intro', find.text(t(lang, 'adhkarIntro'))),
  for (final item in items) ...[
    ..._found('title ${item.id}', find.text(t(lang, item.titleKey))),
    for (final part in item.parts) ...[
      ..._found('arabic ${part.id}', _key('adhkar-arabic-${part.id}')),
      // Arabic is the original text, so an Arabic app has no translation.
      if (lang != 'ar') ...[
        ..._found(
          'translation ${part.id}',
          _key('adhkar-translation-${part.id}'),
        ),
        if (_textOf(tester, _key('adhkar-translation-${part.id}')) !=
            part.translations[lang])
          'WRONG TRANSLATION ${part.id}',
      ],
      ..._found('play ${part.id}', _key('adhkar-play-${part.id}')),
      for (final verse in part.quranVerses)
        ..._found(
          'verse ${part.id} ${verse.number}',
          _key('adhkar-verse-${part.id}-${verse.number}'),
        ),
      if (_textOf(tester, _key('adhkar-count-${part.id}')) !=
          tv(lang, 'duaRepeatTimes', {'n': part.count}))
        'WRONG COUNT ${part.id}',
    ],
  ],
];

String _textOf(WidgetTester tester, Finder f) {
  if (f.evaluate().isEmpty) return '';
  final w = tester.widget(f.first);
  if (w is Text) return w.data ?? w.textSpan?.toPlainText() ?? '';
  return '';
}

DuaText _duaText(DuaEntry entry, String lang) {
  final shown = entry.textFor(lang);
  return DuaText(
    arabic: entry.arabic,
    transliteration: duaReadingLine(entry, lang) ?? '',
    translation: shown.text.translation,
    source: localizeDuaSource(lang, entry.source),
  );
}

String _prefsTasbeeh({
  required String id,
  int count = 0,
  int? goal,
  int rounds = 0,
}) => jsonEncode({
  'dhikrId': id,
  'counts': {id: count},
  'goals': {if (goal != null) id: goal},
  'rounds': {id: rounds},
});

const _people = [
  DuaPerson(
    id: 'p1',
    name: 'Amina',
    relation: DuaRelation.sister,
    isFemale: true,
    deceased: false,
  ),
  DuaPerson(
    id: 'p2',
    name: 'Mother',
    relation: DuaRelation.mother,
    isFemale: true,
    deceased: true,
    displayMode: DuaDisplayMode.ownWords,
  ),
  DuaPerson(
    id: 'p3',
    name: 'Yusuf',
    relation: DuaRelation.friend,
    isFemale: false,
    deceased: false,
  ),
];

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
    messenger.setMockMethodCallHandler(const MethodChannel('vibration'), (
      call,
    ) async {
      return false;
    });
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final istighfar = duaEntryById('needs_istighfar')!;
  final repeating = kDuaEntries.firstWhere((e) => e.repetitions != null);
  final firstSection = kDuaTaxonomy.first;
  final firstCategory = firstSection.categories.first;
  final withEntries = firstCategory.subcategories.firstWhere(
    (s) => kDuaEntries.any((e) => e.subcategoryIds.contains(s.id)),
  );
  const emptySub = DuaSubcategory(id: 'qa_empty', title: 'QA empty');
  final nameWithDuas = kAllahNames.firstWhere(
    (n) => kDuaEntries.any((e) => arabicContainsName(e.arabic, n.arabic)),
  );

  Future<void> search(WidgetTester tester, String q) async {
    await tester.enterText(find.byType(TextField).first, q);
    await settle(tester);
  }

  final cases = <DCase>[
    // ───────────────────────────── library home ─────────────────────────────
    DCase(
      'dua_home',
      (lang) => const DuaLibraryHomeScreen(),
      verify: (tt, lang) => [
        ..._found('title', find.text(t(lang, 'duaTabTitle'))),
        ..._found('search card', find.text(t(lang, 'searchDuas'))),
        ..._found('for yourself', find.text(t(lang, 'forYourself'))),
        ..._found('loved ones', find.text(t(lang, 'forLovedOnes'))),
        ..._found('duas and dhikr', find.text(t(lang, 'duasAndDhikr'))),
        ..._found('names', find.text(t(lang, 'namesOfAllah'))),
        ..._found('tasbeeh', find.text(t(lang, 'tasbeehTitle'))),
        ..._found('morning adhkar', find.text(t(lang, 'morningAdhkar'))),
        ..._found('evening adhkar', find.text(t(lang, 'eveningAdhkar'))),
      ],
    ),
    DCase(
      'dua_home_favorites',
      (lang) => const DuaLibraryHomeScreen(),
      size: _tall,
      prefs: {
        'dua_library_favorite_ids': [
          istighfar.id,
          repeating.id,
          withEntries.id,
        ],
      },
      verify: (tt, lang) => [
        ..._found('favorites header', find.text(t(lang, 'favorites'))),
        ..._found('favorite row', find.text(istighfar.displayTitle(lang))),
      ],
    ),
    DCase(
      'dua_home_small_big_text',
      (lang) => const DuaLibraryHomeScreen(),
      size: const Size(320, 1800),
      textScale: 1.3,
      prefs: {
        'dua_library_favorite_ids': [istighfar.id],
      },
    ),
    // ───────────────────────────── search ─────────────────────────────
    DCase(
      'dua_search_empty',
      (lang) => const DuaSearchScreen(),
      verify: (tt, lang) => [
        ..._found(
          'hint',
          find.text(translateSalah(lang, 'Search du\u2019as\u2026')),
        ),
      ],
    ),
    DCase(
      'dua_search_results',
      (lang) => const DuaSearchScreen(),
      interact: (tt, lang) => search(tt, 'forgive'),
      verify: (tt, lang) => [
        if (find.byType(ListTile).evaluate().isEmpty)
          'NO RESULTS for "forgive"',
      ],
    ),
    DCase(
      'dua_search_localized_query',
      (lang) => const DuaSearchScreen(),
      interact: (tt, lang) async {
        final title = istighfar.displayTitle(lang);
        await search(tt, title);
      },
      verify: (tt, lang) => [
        ..._found(
          'row for localized query',
          find.text(istighfar.displayTitle(lang)),
        ),
      ],
    ),
    DCase(
      'dua_search_none',
      (lang) => const DuaSearchScreen(),
      interact: (tt, lang) => search(tt, 'zzzqqq'),
      verify: (tt, lang) => [
        if (find.byType(ListTile).evaluate().isNotEmpty) 'RESULTS for nonsense',
      ],
    ),
    // ───────────────────────────── library browser ─────────────────────────────
    DCase('dua_sections', (lang) => const DuaSectionsScreen(), size: _tall),
    DCase(
      'dua_section_categories',
      (lang) => DuaSectionCategoriesScreen(section: firstSection),
      size: _tall,
    ),
    DCase(
      'dua_category',
      (lang) => DuaCategoryScreen(category: firstCategory),
      size: _tall,
    ),
    DCase(
      'dua_subcategory_entries',
      (lang) => DuaSubcategoryScreen(subcategory: withEntries),
      size: _tall,
    ),
    DCase(
      'dua_subcategory_coming_soon',
      (lang) => const DuaSubcategoryScreen(subcategory: emptySub),
      verify: (tt, lang) => [
        ..._found('coming soon', find.text(t(lang, 'duaComingSoon'))),
      ],
    ),
    // ───────────────────────────── entry detail ─────────────────────────────
    DCase(
      'dua_entry_single',
      (lang) => DuaEntryDetailScreen(entries: [istighfar]),
      size: _tall,
      verify: (tt, lang) => [
        ..._found('mark as read', find.text(t(lang, 'markAsRead'))),
        ..._found('arabic', find.text(istighfar.arabic)),
      ],
    ),
    DCase(
      'dua_entry_repeating_tapped',
      (lang) => DuaEntryDetailScreen(entries: [repeating]),
      size: _tall,
      interact: (tt, lang) async {
        final label = find.textContaining(t(lang, 'tapToCount'));
        await _tap(tt, label);
        await _tap(tt, label);
      },
      verify: (tt, lang) => [
        ..._found(
          'count 2',
          find.textContaining('· 2/${repeating.repetitions}'),
        ),
      ],
    ),
    DCase(
      'dua_entry_several',
      (lang) => DuaEntryDetailScreen(
        entries: [istighfar, repeating, duaEntryById('needs_guidance')!],
        initialIndex: 1,
      ),
      size: _tall,
      verify: (tt, lang) => [
        ..._found('n of m', find.text(tv(lang, 'duaCardOf', {'n': 2, 'm': 3}))),
      ],
    ),
    DCase(
      'dua_entry_menu_open',
      (lang) => DuaEntryDetailScreen(entries: [istighfar]),
      size: _tall,
      interact: (tt, lang) async {
        await _tap(tt, find.byType(PopupMenuButton<String>));
      },
      verify: (tt, lang) => [
        ..._found('add to favorites', find.text(t(lang, 'addToFavorites'))),
      ],
    ),
    DCase(
      'dua_entry_favorited_menu',
      (lang) => DuaEntryDetailScreen(entries: [istighfar]),
      size: _tall,
      prefs: {
        'dua_library_favorite_ids': [istighfar.id],
      },
      interact: (tt, lang) async {
        await _tap(tt, find.byType(PopupMenuButton<String>));
      },
      verify: (tt, lang) => [
        ..._found(
          'remove from favorites',
          find.text(t(lang, 'removeFromFavorites')),
        ),
      ],
    ),
    DCase(
      'dua_entry_small_big_text',
      (lang) => DuaEntryDetailScreen(entries: [repeating]),
      size: const Size(320, 2000),
      textScale: 1.3,
    ),
    DCase(
      'dua_entry_names_in_dua',
      (lang) => DuaEntryDetailScreen(
        entries: [
          kDuaEntries.firstWhere(
            (e) => arabicContainsName(e.arabic, nameWithDuas.arabic),
          ),
        ],
      ),
      size: _tall,
    ),
    // ───────────────────────────── Names of Allah ─────────────────────────────
    DCase(
      'dua_names_list',
      (lang) => const AllahNamesScreen(),
      verify: (tt, lang) => [
        ..._found('title', find.text(t(lang, 'namesOfAllah'))),
        ..._found('search hint', find.text(t(lang, 'namesSearch'))),
      ],
    ),
    DCase(
      'dua_names_search_hit',
      (lang) => const AllahNamesScreen(),
      interact: (tt, lang) async {
        await tt.enterText(_key('names-search'), '3');
        await settle(tt);
      },
      verify: (tt, lang) => [..._found('tile 3', _key('allah-name-tile-3'))],
    ),
    DCase(
      'dua_names_search_none',
      (lang) => const AllahNamesScreen(),
      interact: (tt, lang) async {
        await tt.enterText(_key('names-search'), 'zzzqqq');
        await settle(tt);
      },
      verify: (tt, lang) => [
        // No tile, and a message saying so.
        if (_key('allah-name-tile-1').evaluate().isNotEmpty)
          'TILE shown for nonsense',
        ..._found('empty-state message', _key('names-search-empty')),
      ],
    ),
    DCase(
      'dua_names_list_small_big_text',
      (lang) => const AllahNamesScreen(),
      size: _small,
      textScale: 1.3,
    ),
    DCase(
      'dua_name_detail',
      (lang) => AllahNameScreen(name: kAllahNames.first),
      size: _tall,
    ),
    DCase(
      'dua_name_detail_with_duas',
      (lang) => AllahNameScreen(name: nameWithDuas),
      size: _tall,
    ),
    DCase(
      'dua_name_detail_small',
      (lang) => AllahNameScreen(name: nameWithDuas),
      size: const Size(320, 1400),
      textScale: 1.3,
    ),
    // ───────────────────────────── Tasbeeh ─────────────────────────────
    DCase(
      'dua_tasbeeh_new',
      (lang) => const TasbeehScreen(),
      verify: (tt, lang) => [
        ..._found('title', find.text(t(lang, 'tasbeehTitle'))),
        ..._found('undo', find.text(t(lang, 'tasbeehUndo'))),
        ..._found('reset', find.text(t(lang, 'tasbeehReset'))),
        ..._found('count 0', _key('tasbeeh-count')),
      ],
    ),
    DCase(
      'dua_tasbeeh_tapped_3',
      (lang) => const TasbeehScreen(),
      interact: (tt, lang) async {
        for (var i = 0; i < 3; i++) {
          await _tap(tt, _key('tasbeeh-tap-area'));
        }
      },
      verify: (tt, lang) {
        final shown = _textOf(tt, _key('tasbeeh-count'));
        return [
          if (shown != tasbeehNumber(lang, 3))
            'COUNT after 3 taps is "$shown", expected "${tasbeehNumber(lang, 3)}"',
        ];
      },
    ),
    DCase(
      'dua_tasbeeh_undo',
      (lang) => const TasbeehScreen(),
      interact: (tt, lang) async {
        for (var i = 0; i < 3; i++) {
          await _tap(tt, _key('tasbeeh-tap-area'));
        }
        await _tap(tt, _key('tasbeeh-undo'));
      },
      verify: (tt, lang) {
        final shown = _textOf(tt, _key('tasbeeh-count'));
        return [
          if (shown != tasbeehNumber(lang, 2))
            'COUNT after 3 taps and undo is "$shown", expected "${tasbeehNumber(lang, 2)}"',
        ];
      },
    ),
    DCase(
      'dua_tasbeeh_mid',
      (lang) => const TasbeehScreen(),
      prefs: {
        'tasbeeh_counter_v1': _prefsTasbeeh(
          id: 'tasbeeh_subhanallah',
          count: 20,
        ),
      },
      verify: (tt, lang) {
        final shown = _textOf(tt, _key('tasbeeh-count'));
        return [
          if (shown != tasbeehNumber(lang, 20))
            'RESTORED count is "$shown", expected "${tasbeehNumber(lang, 20)}"',
        ];
      },
    ),
    DCase(
      'dua_tasbeeh_complete',
      (lang) => const TasbeehScreen(),
      prefs: {
        'tasbeeh_counter_v1': _prefsTasbeeh(
          id: 'tasbeeh_subhanallah',
          count: 33,
          rounds: 2,
        ),
      },
    ),
    DCase(
      'dua_tasbeeh_huge_count',
      (lang) => const TasbeehScreen(),
      size: _small,
      prefs: {
        'tasbeeh_counter_v1': _prefsTasbeeh(
          id: 'tasbeeh_subhanallah',
          count: 987654,
          goal: 0,
          rounds: 120,
        ),
      },
    ),
    DCase(
      'dua_tasbeeh_no_limit',
      (lang) => const TasbeehScreen(),
      prefs: {
        'tasbeeh_counter_v1': _prefsTasbeeh(
          id: 'tasbeeh_alhamdulillah',
          count: 12,
          goal: 0,
        ),
      },
      verify: (tt, lang) => [
        ..._found('no limit pill', find.text(t(lang, 'tasbeehNoLimit'))),
      ],
    ),
    DCase(
      'dua_tasbeeh_dhikr_sheet',
      (lang) => const TasbeehScreen(),
      size: const Size(412, 915),
      prefs: {
        'tasbeeh_counter_v1': _prefsTasbeeh(
          id: 'tasbeeh_subhanallah',
          count: 7,
        ),
      },
      interact: (tt, lang) async {
        await _tap(tt, _key('tasbeeh-dhikr-card'));
      },
      verify: (tt, lang) => [
        ..._found('sheet title', find.text(t(lang, 'tasbeehChooseDhikr'))),
        ..._found('a dhikr row', _key('tasbeeh-pick-tasbeeh_subhanallah')),
      ],
    ),
    DCase(
      'dua_tasbeeh_pick_other_dhikr',
      (lang) => const TasbeehScreen(),
      interact: (tt, lang) async {
        await _tap(tt, _key('tasbeeh-dhikr-card'));
        await _tap(tt, _key('tasbeeh-pick-tasbeeh_alhamdulillah'));
      },
      verify: (tt, lang) => [
        ..._found(
          'picked dhikr shown',
          find.byKey(const ValueKey('tasbeeh-dhikr-card')),
        ),
      ],
    ),
    DCase(
      'dua_tasbeeh_goal_sheet',
      (lang) => const TasbeehScreen(),
      interact: (tt, lang) async {
        await _tap(tt, _key('tasbeeh-goal'));
      },
      verify: (tt, lang) => [
        ..._found('sheet title', find.text(t(lang, 'tasbeehHowMany'))),
        ..._found('custom chip', _key('tasbeeh-goal--1')),
        ..._found('no limit chip', _key('tasbeeh-goal-0')),
      ],
    ),
    DCase(
      'dua_tasbeeh_custom_dialog',
      (lang) => const TasbeehScreen(),
      interact: (tt, lang) async {
        await _tap(tt, _key('tasbeeh-goal'));
        await _tap(tt, _key('tasbeeh-goal--1'));
      },
      verify: (tt, lang) => [
        ..._found('number field', _key('tasbeeh-custom-field')),
        ..._found('set button', find.text(t(lang, 'tasbeehSet'))),
      ],
    ),
    DCase(
      'dua_tasbeeh_custom_goal_set',
      (lang) => const TasbeehScreen(),
      interact: (tt, lang) async {
        await _tap(tt, _key('tasbeeh-goal'));
        await _tap(tt, _key('tasbeeh-goal--1'));
        await tt.enterText(_key('tasbeeh-custom-field'), '50');
        await settle(tt);
        await _tap(tt, find.text(t(lang, 'tasbeehSet')));
      },
      verify: (tt, lang) => [
        ..._found('goal pill 50', find.textContaining(tasbeehNumber(lang, 50))),
      ],
    ),
    DCase(
      'dua_tasbeeh_reset_dialog',
      (lang) => const TasbeehScreen(),
      prefs: {
        'tasbeeh_counter_v1': _prefsTasbeeh(
          id: 'tasbeeh_subhanallah',
          count: 9,
        ),
      },
      interact: (tt, lang) async {
        await _tap(tt, _key('tasbeeh-reset'));
      },
      verify: (tt, lang) => [
        ..._found(
          'confirm question',
          find.text(t(lang, 'tasbeehResetQuestion')),
        ),
      ],
    ),
    DCase(
      'dua_tasbeeh_small_big_text',
      (lang) => const TasbeehScreen(),
      size: _small,
      textScale: 1.3,
      prefs: {
        'tasbeeh_counter_v1': _prefsTasbeeh(
          id: 'tasbeeh_subhanallah',
          count: 20,
        ),
      },
    ),
    // ───────────────────────────── For yourself ─────────────────────────────
    DCase(
      'dua_for_yourself',
      (lang) => const DuaForYourselfScreen(),
      size: _tall,
      verify: (tt, lang) => [
        ..._found('everything', find.text(t(lang, 'duaMyselfEverything'))),
        ..._found('own words', find.text(t(lang, 'duaMyselfOwnWords'))),
        ..._found('topics', find.text(t(lang, 'duaMyselfOrChoose'))),
        for (final topic in kDuaMyselfTopics)
          ..._found('topic ${topic.id}', find.text(t(lang, topic.titleKey))),
      ],
    ),
    DCase(
      'dua_morning_adhkar',
      (lang) => DuaMorningAdhkarScreen(player: FakeAdhkarPlayer()),
      size: const Size(412, 40000),
      verify: _verifyAdhkar,
    ),
    DCase(
      'dua_morning_adhkar_small_big_text',
      (lang) => DuaMorningAdhkarScreen(player: FakeAdhkarPlayer()),
      size: const Size(320, 60000),
      textScale: 1.3,
      verify: _verifyAdhkar,
    ),
    DCase(
      'dua_morning_adhkar_settings',
      (lang) => const DuaMorningAdhkarSettingsScreen(),
      size: _tall,
      verify: (tt, lang) => [
        ..._found('title', find.text(t(lang, 'adhkarSettings'))),
        ..._found('play arabic', find.text(t(lang, 'adhkarOptPlayArabic'))),
        if (lang != 'ar') ...[
          ..._found('show own', find.text(t(lang, 'adhkarOptShowOwn'))),
          ..._found('play own', find.text(t(lang, 'adhkarOptPlayOwn'))),
        ],
      ],
    ),
    DCase(
      'dua_morning_adhkar_settings_small_big_text',
      (lang) => const DuaMorningAdhkarSettingsScreen(),
      size: const Size(320, 1800),
      textScale: 1.3,
      verify: (tt, lang) => [
        ..._found('play arabic', find.text(t(lang, 'adhkarOptPlayArabic'))),
        if (lang != 'ar')
          ..._found('show own', find.text(t(lang, 'adhkarOptShowOwn'))),
      ],
    ),
    DCase(
      'dua_morning_adhkar_playing',
      (lang) => DuaMorningAdhkarScreen(
        player: FakeAdhkarPlayer(autoComplete: false),
        gap: Duration.zero,
      ),
      size: const Size(412, 40000),
      interact: (tt, lang) async {
        await _tap(tt, _key('adhkar-play-radhitu'));
      },
      verify: (tt, lang) => [
        ..._verifyAdhkar(tt, lang),
        ..._found(
          'playing state',
          find.text(
            '${t(lang, 'adhkarStop')} \u00b7 '
            '${tv(lang, 'adhkarProgress', {'n': 1, 'total': 3})}',
          ),
        ),
      ],
    ),
    DCase(
      'dua_evening_adhkar',
      (lang) => DuaEveningAdhkarScreen(player: FakeAdhkarPlayer()),
      size: const Size(412, 40000),
      verify: _verifyEveningAdhkar,
    ),
    DCase(
      'dua_evening_adhkar_small_big_text',
      (lang) => DuaEveningAdhkarScreen(player: FakeAdhkarPlayer()),
      size: const Size(320, 60000),
      textScale: 1.3,
      verify: _verifyEveningAdhkar,
    ),
    DCase(
      'dua_evening_adhkar_settings',
      (lang) => const DuaMorningAdhkarSettingsScreen(
        titleKey: 'eveningAdhkarSettings',
      ),
      size: _tall,
      verify: (tt, lang) => [
        ..._found('title', find.text(t(lang, 'eveningAdhkarSettings'))),
        ..._found('play arabic', find.text(t(lang, 'adhkarOptPlayArabic'))),
        if (lang != 'ar') ...[
          ..._found('show own', find.text(t(lang, 'adhkarOptShowOwn'))),
          ..._found('play own', find.text(t(lang, 'adhkarOptPlayOwn'))),
        ],
      ],
    ),
    DCase(
      'dua_evening_adhkar_settings_small_big_text',
      (lang) => const DuaMorningAdhkarSettingsScreen(
        titleKey: 'eveningAdhkarSettings',
      ),
      size: const Size(320, 1800),
      textScale: 1.3,
      verify: (tt, lang) => [
        ..._found('play arabic', find.text(t(lang, 'adhkarOptPlayArabic'))),
        if (lang != 'ar')
          ..._found('show own', find.text(t(lang, 'adhkarOptShowOwn'))),
      ],
    ),
    DCase(
      'dua_evening_adhkar_playing',
      (lang) => DuaEveningAdhkarScreen(
        player: FakeAdhkarPlayer(autoComplete: false),
        gap: Duration.zero,
      ),
      size: const Size(412, 40000),
      interact: (tt, lang) async {
        await _tap(tt, _key('adhkar-play-radhitu'));
      },
      verify: (tt, lang) => [
        ..._verifyEveningAdhkar(tt, lang),
        ..._found(
          'playing state',
          find.text(
            '${t(lang, 'adhkarStop')} \u00b7 '
            '${tv(lang, 'adhkarProgress', {'n': 1, 'total': 3})}',
          ),
        ),
      ],
    ),
    DCase(
      'dua_for_yourself_small_big_text',
      (lang) => const DuaForYourselfScreen(),
      size: const Size(320, 2600),
      textScale: 1.3,
    ),
    DCase(
      'dua_myself_settings',
      (lang) => const DuaMyselfSettingsScreen(),
      size: _tall,
      verify: (tt, lang) => [
        ..._found('length', find.text(t(lang, 'duaMyselfLength'))),
        ..._found('30 seconds', find.text(t(lang, 'duaMyselfSeconds30'))),
      ],
    ),
    DCase(
      'dua_myself_settings_saved',
      (lang) => const DuaMyselfSettingsScreen(),
      size: _tall,
      prefs: {
        'dua_myself_individual_seconds': 60,
        'dua_myself_individual_arabic': true,
        'dua_myself_guided_transliteration': false,
      },
    ),
    DCase(
      'dua_myself_settings_small_big_text',
      (lang) => const DuaMyselfSettingsScreen(),
      size: const Size(320, 2400),
      textScale: 1.3,
    ),
    DCase(
      'dua_myself_feelings',
      (lang) => const DuaMyselfSessionScreen(topicId: 'feeling'),
      verify: (tt, lang) => [
        ..._found('title', find.text(t(lang, 'duaMyselfHowFeeling'))),
        for (final f in kDuaMyselfFeelings)
          ..._found('feeling ${f.$1}', find.text(t(lang, f.$1))),
      ],
    ),
    DCase(
      'dua_myself_everything_page',
      (lang) => const DuaMyselfEverythingScreen(),
      size: _tall,
    ),
    DCase('dua_guided', (lang) {
      final items = duaMyselfEverythingItems().take(4);
      return DuaGuidedScreen(
        pages: [
          for (final item in items)
            DuaGuidedPage(
              title: t(lang, duaMyselfDisplayTitleKey(item.$1)),
              dua: _duaText(duaEntryById(item.$2)!, lang),
            ),
        ],
      );
    }),
    DCase(
      'dua_guided_small_big_text',
      (lang) {
        final items = duaMyselfEverythingItems().take(2);
        return DuaGuidedScreen(
          pages: [
            for (final item in items)
              DuaGuidedPage(
                title: t(lang, duaMyselfDisplayTitleKey(item.$1)),
                dua: _duaText(duaEntryById(item.$2)!, lang),
              ),
          ],
        );
      },
      size: _small,
      textScale: 1.3,
    ),
    DCase('dua_own_words', (lang) => const DuaOwnWordsScreen(seconds: 30)),
    // ───────────────────────────── du'a card ─────────────────────────────
    DCase(
      'dua_card_loved_ones',
      (lang) => const DuaCardScreen(
        people: _people,
        seconds: 30,
        vibrationEnabled: false,
        countsForHeart: false,
      ),
    ),
    DCase(
      'dua_card_loved_ones_no_people',
      (lang) => const DuaCardScreen(
        people: [],
        seconds: 30,
        vibrationEnabled: false,
        countsForHeart: false,
      ),
    ),
    DCase(
      'dua_card_loved_ones_own_words',
      (lang) => const DuaCardScreen(
        people: [
          DuaPerson(
            id: 'p9',
            name: 'Amina',
            relation: DuaRelation.sister,
            isFemale: true,
            deceased: false,
            displayMode: DuaDisplayMode.ownWords,
          ),
        ],
        seconds: 30,
        vibrationEnabled: false,
        countsForHeart: false,
      ),
    ),
    DCase(
      'dua_card_self',
      (lang) => DuaCardScreen(
        people: const [],
        seconds: 30,
        vibrationEnabled: false,
        countsForHeart: false,
        forYourself: _duaText(istighfar, lang),
        forYourselfTitle: t(lang, 'duaMyselfForgiveness'),
      ),
    ),
    DCase(
      'dua_card_self_small_big_text',
      (lang) => DuaCardScreen(
        people: const [],
        seconds: 30,
        vibrationEnabled: false,
        countsForHeart: false,
        forYourself: _duaText(istighfar, lang),
        forYourselfTitle: t(lang, 'duaMyselfForgiveness'),
      ),
      size: _small,
      textScale: 1.3,
    ),
    // ───────────────────────────── loved ones / reminders ─────────────────────────────
    DCase(
      'dua_reminders_empty',
      (lang) => const DuaRemindersScreen(),
      size: _tall,
    ),
    DCase(
      'dua_reminders_people',
      (lang) => const DuaRemindersScreen(),
      size: _tall,
      people: _people,
    ),
    DCase(
      'dua_reminders_add_person_dialog',
      (lang) => const DuaRemindersScreen(),
      size: _tall,
      interact: (tt, lang) async {
        await _tap(tt, find.byIcon(Icons.add_circle_outline));
      },
    ),
    DCase(
      'dua_reminders_small_big_text',
      (lang) => const DuaRemindersScreen(),
      size: const Size(320, 3000),
      textScale: 1.3,
      people: _people,
    ),
    DCase('dua_feature_intro', (lang) => const DuaFeatureIntroScreen()),
    DCase(
      'dua_feature_intro_small_big_text',
      (lang) => const DuaFeatureIntroScreen(),
      size: _small,
      textScale: 1.3,
    ),
  ];

  final only = _env['AUDIT_CASE'];
  for (final c in cases) {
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

/// English that is the same in every language on purpose.
/// Text whose real backdrop is drawn by a painter or a chip, which the tree
/// check cannot see (it reads the nearest solid colour): the word inside the
/// Ameen heart (it changes colour with the fill), the number in a name's
/// star, and the selected relation chip. Each was checked on a screenshot.
bool _paintedBehind(String lang, String caseName, String problem) {
  final m = RegExp('"(.*?)"').firstMatch(problem);
  if (m == null) return false;
  final text = m.group(1)!;
  if (text == t(lang, 'duaAmeenWord')) return true;
  if (caseName.contains('name') &&
      RegExp(
        r'^[\d\u0660-\u0669\u06F0-\u06F9\u0966-\u096F\u09E6-\u09EF]+$',
      ).hasMatch(text)) {
    return true;
  }
  return caseName == 'dua_reminders_add_person_dialog' &&
      text == translateSalah(lang, 'Mother');
}

/// Labels inside controls that are switched off.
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

Set<String>? _translitCache;

/// Text that is the same in English and in a Latin-script language on
/// purpose: a Latin transliteration of Arabic, a name of Allah, or a
/// hadith-collection citation whose reference number is the same in
/// every language.
bool _sameByDesign(String s) {
  _translitCache ??= {
    for (final e in kDuaEntries) ...[
      if (e.idTransliteration != null) e.idTransliteration!,
      for (final x in e.texts.values)
        if (x.transliteration != null) x.transliteration!.trim(),
    ],
    for (final n in kAllahNames) n.transliteration,
  };
  if (_translitCache!.contains(s.trim())) return true;
  // The Salah-side du'a cards carry their own scholarly transliteration.
  if (RegExp('[āīūʿʾḥṣḍṭẓ]').hasMatch(s)) return true;
  if (RegExp(
    r'^(Sahih|Sunan|Jami|Hisn|Al-Adab|Musnad|Muwatta|Riyad)[^\n]*\d',
  ).hasMatch(s)) {
    return true;
  }
  return false;
}

const _englishAllowed = <String>{
  'QA empty',
  // Morning adhkar: surah names and "Tahlil" are transliterated Arabic that
  // Latin-script languages write the same way. Non-Latin languages are
  // checked separately in dua_morning_adhkar_test.dart.
  'Al-Ikhlas',
  'Al-Falaq',
  'An-Nas',
  'Tahlil',
  'Ameen',
  'Amina',
  'Yusuf',
  // "dua" is also the Turkish and Swahili word for it.
  'Dua',
  // KBBI (Indonesian) spells it "wudu" as well.
  'Wudu',
  // The same word in French, and a dua's proper name.
  'Gratitude',
  // Swahili uses the Arabic words as they are.
  'Subhanallah.',
  'Alhamdulillah.',
  'Allahu Akbar.',
  'Protection',
  'Sayyid al-Istighfar',
  '1 minute',
};

Future<void> _runCase(DCase c, WidgetTester tester) async {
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
    final controller = _DuaController(makkahSettings, c.people);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 400));
    await pumpAudit(
      tester,
      auditHost(
        lang,
        c.build(lang),
        providerFor(controller),
        textScale: c.textScale,
      ),
      c.size,
    );
    _notes.clear();
    // Saved state loads asynchronously.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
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
          problems.add('EXC ${ex.toString().split('\n').first}');
        }
        problems.addAll(extra);
        final disabled = _disabledLabels(tester);
        problems.addAll(
          checkTree(tester, lang: lang, screen: c.size).where(
            // WCAG exempts disabled controls from the contrast minimum.
            (p) =>
                !(p.startsWith('CONTRAST') &&
                    (disabled.any((d) => p.contains('"$d"')) ||
                        _paintedBehind(lang, c.name, p))),
          ),
        );
        if (lang != 'en') {
          for (final s in leakedEnglish(
            strings,
            english,
            lang: lang,
            allow: _englishAllowed,
          )) {
            if (_sameByDesign(s)) continue;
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

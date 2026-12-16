// QA audit: every Quran screen and state rendered in every language x theme.
//
// Reads real AlQuran Cloud responses saved in test/fixtures/quran_cache (see
// tool/fetch_quran_fixtures.py), through the app's own QuranApiService, so
// parsing, caching and the per-language editions are the code that ships.
//
// Per combination: framework exceptions (incl. RenderFlex overflow), text
// drawn outside the screen, RTL list alignment, WCAG contrast, English left
// in a non-English render, and any case-specific check. Results land in
// build/audit_results/<case>.json, PNGs in build/audit_shots/<case>/.
//
// Narrow a run:  AUDIT_CASE=quran_hub_new  AUDIT_LANGS=en,ar  AUDIT_THEMES=0,3
//                AUDIT_SHOTS=0
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/screens/full_quran_screen.dart';
import 'package:seerah_app/features/salah/screens/juz_reader_screen.dart';
import 'package:seerah_app/features/salah/screens/quran_hub_screen.dart';
import 'package:seerah_app/features/salah/screens/surah_reader_screen.dart';
import 'package:seerah_app/features/salah/services/quran_progress_service.dart';
import 'package:seerah_app/features/salah/utils/quran_l10n.dart';
import 'package:seerah_app/l10n/quran_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/salah_audit_harness.dart';

final _env = Platform.environment;
List<String> _langsToRun() => _env['AUDIT_LANGS']?.split(',') ?? auditLangs;
List<int> _themesToRun() =>
    _env['AUDIT_THEMES']?.split(',').map(int.parse).toList() ??
    [for (var i = 0; i < kAppThemeOptions.length; i++) i];
bool get _shots => _env['AUDIT_SHOTS'] != '0';

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class QCase {
  QCase(
    this.name,
    this.build, {
    this.size = const Size(412, 915),
    this.prefs = const {},
    this.interact,
    this.verify,
    this.textScale = 1,
    this.noLists = false,
  });

  final String name;
  final Widget Function(String lang) build;
  final Size size;
  final Map<String, Object> prefs;
  final Future<void> Function(WidgetTester tester, String lang)? interact;

  /// Extra checks that return a problem string for each thing that is wrong.
  final List<String> Function(WidgetTester tester, String lang)? verify;
  final double textScale;

  /// The surah and juz lists are not on the device and the network is down.
  final bool noLists;
}

/// Whole-page height, so a lazily built list builds every row.
const _tall = Size(412, 3000);
const _small = Size(320, 640);

/// Latin text that is correct as it is in French, Spanish and the rest:
/// "Juz 5" (the word is borrowed), "Al-Baqara 12" (a transliterated surah
/// name and a number), "+300 hasanat, in shaa Allah" (kept on purpose).
final _sameInEveryLanguage = RegExp(
  r'^(Juz \d+|Surah \d+|Al-[A-Za-z\x27\-]+ \d+|\+\d+ hasanat, in shaa Allah)$',
);

late Directory _docs;
Set<String> _englishAllowed = {};
const _latinSurahChips = {
  'Al-Baqarah',
  'Al-Kahf',
  'Ya-Sin',
  'Ar-Rahman',
  "Al-Waqi'ah",
  'Al-Mulk',
  'Al-Ikhlas',
};

late Directory _current;
int _renders = 0;

/// A fresh documents folder for every render. Windows will not delete a
/// folder a late async read still holds open, so old ones are removed
/// best-effort and never reused.
void _restoreCache({bool withoutLists = false}) {
  // The last few stay: a tafsir lookup from the previous combination may
  // still be writing its cache when the next one starts.
  for (final old in _docs.listSync()) {
    final n = int.tryParse(
      old.uri.pathSegments.where((s) => s.isNotEmpty).last.substring(1),
    );
    if (n == null || n > _renders - 4) continue;
    try {
      old.deleteSync(recursive: true);
    } catch (_) {}
  }
  _current = Directory('${_docs.path}/r${_renders++}')..createSync();
  final cache = Directory('${_current.path}/quran_cache')
    ..createSync(recursive: true);
  for (final f in Directory('test/fixtures/quran_cache').listSync()) {
    if (f is! File) continue;
    final name = f.uri.pathSegments.last;
    if (withoutLists &&
        (name == 'surah_list.json' || name == 'juz_list.json')) {
      continue;
    }
    f.copySync('${cache.path}/$name');
  }
}

String _today() => _dateKey(DateTime.now());

Map<String, Object> _progressPrefs() {
  final now = DateTime.now();
  String d(int ago) => _dateKey(now.subtract(Duration(days: ago)));
  Map<String, int> day(int v, int h, int s, int n) => {
    'v': v,
    'h': h,
    's': s,
    'n': n,
    'p': 3,
    'f': 1,
  };
  return {
    'quran_daily_goal': 10,
    'quran_read_today': jsonEncode({
      'date': _today(),
      'keys': [for (var v = 1; v <= 12; v++) '2:$v'],
    }),
    'quran_daily_records': jsonEncode({
      _today(): day(12, 4200, 1260, 2),
      d(1): day(30, 9000, 3600, 3),
      d(2): day(8, 2000, 400, 1),
      d(4): day(1500, 480000, 7200, 9),
    }),
    'quran_last_read': jsonEncode({
      'surah': 2,
      'verse': 12,
      'name': 'Al-Baqarah',
    }),
    'quran_pages': ['2', '3', '4'],
    'quran_surahs_done': ['112'],
    'quran_recent': jsonEncode([
      {'surah': 2, 'verse': 12, 'name': 'Al-Baqarah'},
      {'surah': 112, 'verse': 4, 'name': 'Al-Ikhlas'},
      {'surah': 1, 'verse': 7, 'name': 'Al-Fatihah'},
    ]),
    'quran_bookmarks': jsonEncode([
      {'surah': 2, 'verse': 255, 'name': 'Al-Baqarah'},
      {'surah': 112, 'verse': 1, 'name': 'Al-Ikhlas'},
    ]),
    'quran_favorites': jsonEncode([
      {'surah': 1, 'verse': 2, 'name': 'Al-Fatihah'},
    ]),
  };
}

Finder _tooltip(String lang, String key) => find.byTooltip(tq(lang, key));

/// What an interaction could not do, reported as a finding for the combination.
final List<String> _notes = [];

Future<void> _tap(WidgetTester tester, Finder f, [String? what]) async {
  if (f.evaluate().isEmpty) {
    _notes.add('CANNOT TAP ${what ?? f.describeMatch(Plurality.many)}');
    return;
  }
  await tester.tap(f.first, warnIfMissed: false);
  await settle(tester);
  await _loaded(tester);
}

/// The fixtures are read with real file IO, which the fake-async test clock
/// does not run, so give them real time until nothing is spinning.
Future<void> _loaded(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
  }
  await settle(tester);
}

List<String> _expectFound(String what, Finder f) =>
    f.evaluate().isEmpty ? ['MISSING $what'] : const [];

/// The app bar title must show whole, not as "Al-Ikhla...", even with every
/// app bar button showing.
List<String> _appBarTitleIntact(WidgetTester tester) {
  final titles = find.descendant(
    of: find.byType(AppBar),
    matching: find.byWidgetPredicate(
      (w) =>
          w is RichText &&
          (w.text.style?.fontFamily ?? '') != 'MaterialIcons' &&
          w.text.toPlainText().trim().length > 1,
    ),
  );
  if (titles.evaluate().isEmpty) return ['MISSING app bar title'];
  final paragraph = tester.renderObject<RenderParagraph>(titles.first);
  return paragraph.didExceedMaxLines ? ['APP BAR TITLE CUT'] : const [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await loadAuditFonts();
    // The bundled Quran face is a colour (COLR) font, which the test engine
    // draws as boxes. Register Segoe UI under the same family name so the
    // Arabic gets real glyphs and realistic line breaks. It is wider and
    // plainer than Amiri, so Arabic line counts differ a little on a device.
    final segoe = ByteData.sublistView(
      File(r'C:\Windows\Fonts\segoeui.ttf').readAsBytesSync(),
    );
    // The default Quran font (Scheherazade New) and Lateef come from Google
    // Fonts over the network, which is not there in a test: they would draw
    // as boxes too. google_fonts names its families Family_regular and
    // Family_<weight>.
    final families = [
      'Amiri Quran Gold',
      for (final f in const ['ScheherazadeNew', 'Lateef'])
        for (final w in const ['regular', '500', '600', '700']) '${f}_$w',
    ];
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final family in families) {
      await (FontLoader(family)..addFont(Future.value(segoe))).load();
    }
    await initializeDateFormatting();
    _docs = Directory.systemTemp.createTempSync('quran_audit_');
    _current = _docs;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => _current.path,
        );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (arguments, events) {}),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async {
        final id = (call.arguments as Map?)?['playerId'];
        if (call.method == 'create' && id != null) {
          messenger.setMockStreamHandler(
            EventChannel('xyz.luan/audioplayers/events/$id'),
            MockStreamHandler.inline(onListen: (arguments, events) {}),
          );
        }
        return null;
      },
    );
    // English wording that is the same in every language on purpose: the
    // Latin surah names and the Latin transliteration line.
    final names =
        jsonDecode(
              File(
                'test/fixtures/quran_cache/surah_list.json',
              ).readAsStringSync(),
            )
            as List<dynamic>;
    _englishAllowed = {
      for (final s in names)
        (s as Map<String, dynamic>)['englishName'] as String,
      // Typeface names are proper names, written the same in every language.
      'Amiri Quran', 'Scheherazade New', 'Lateef', 'Noto Naskh Arabic',
      // Spelled the same in French and the Latin-script languages.
      'Hasanat', 'Pages', 'Juz', 'Tafsir', 'Surah', 'Sessions',
    };
    for (final n in const [1, 2, 112, 113, 114]) {
      final f = File('test/fixtures/quran_cache/surah_$n.json');
      if (!f.existsSync()) continue;
      final eds = (jsonDecode(f.readAsStringSync()) as Map)['data'] as List;
      for (final a in (eds[2] as Map)['ayahs'] as List) {
        _englishAllowed.add(((a as Map)['text'] as String).trim());
      }
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    QuranProgressService.instance.debugReset();
  });

  final cases = <QCase>[
    // ───────────────────────────── Quran page ─────────────────────────────
    QCase(
      'quran_hub_new',
      (lang) => const QuranHubScreen(),
      size: _tall,
      verify: (tester, lang) => [
        ..._expectFound(
          'daily goal text',
          find.text(tq(lang, 'versesProgress', {'read': 0, 'goal': 10})),
        ),
      ],
    ),
    QCase(
      'quran_hub_progress',
      (lang) => const QuranHubScreen(),
      size: _tall,
      prefs: _progressPrefs(),
      verify: (tester, lang) => [
        ..._expectFound(
          'goal reached',
          find.textContaining(tq(lang, 'goalReachedShort')),
        ),
        ..._expectFound('recently read', find.text(tq(lang, 'recentlyRead'))),
      ],
    ),
    QCase(
      'quran_hub_small_big_text',
      (lang) => const QuranHubScreen(),
      size: const Size(320, 3000),
      textScale: 1.3,
      prefs: _progressPrefs(),
    ),
    QCase(
      'quran_hub_by_juz',
      (lang) => const QuranHubScreen(),
      size: _tall,
      interact: (tester, lang) async {
        await _tap(tester, find.text(tq(lang, 'browseQuran')));
        await _tap(tester, find.text(tq(lang, 'byJuz')));
      },
      verify: (tester, lang) => [
        ..._expectFound('Juz 1 row', find.textContaining(tq(lang, 'juz'))),
      ],
    ),
    QCase(
      'quran_hub_lists_offline',
      (lang) => const QuranHubScreen(),
      size: _tall,
      noLists: true,
      interact: (tester, lang) async {
        await _tap(tester, find.text(tq(lang, 'browseQuran')));
      },
      verify: (tester, lang) => [
        ..._expectFound('load error', find.text(tq(lang, 'loadError'))),
        ..._expectFound('retry', find.text(tq(lang, 'retry'))),
      ],
    ),
    QCase(
      'quran_hub_saved_verses',
      (lang) => const QuranHubScreen(),
      prefs: _progressPrefs(),
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'bookmarks'));
      },
      verify: (tester, lang) => [
        ..._expectFound('bookmarks tab', find.text(tq(lang, 'favorites'))),
      ],
    ),
    QCase(
      'quran_hub_saved_empty',
      (lang) => const QuranHubScreen(),
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'bookmarks'));
      },
      verify: (tester, lang) => [
        ..._expectFound('empty bookmarks', find.text(tq(lang, 'noBookmarks'))),
      ],
    ),
    QCase(
      'quran_hub_edit_goal',
      (lang) => const QuranHubScreen(),
      interact: (tester, lang) async {
        await _tap(tester, find.byIcon(Icons.edit_outlined));
      },
      verify: (tester, lang) => [
        ..._expectFound('goal dialog', find.text(tq(lang, 'editGoal'))),
      ],
    ),
    QCase(
      'quran_text_settings',
      (lang) => const QuranHubScreen(),
      size: const Size(412, 915),
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'textSizeTitle'));
      },
      verify: (tester, lang) => [
        ..._expectFound(
          'text settings sheet',
          find.byKey(const ValueKey('quran-text-settings')),
        ),
        ..._expectFound(
          'Arabic slider',
          find.byKey(const ValueKey('quran-arabic-slider')),
        ),
      ],
    ),
    QCase(
      'quran_text_settings_small',
      (lang) => const QuranHubScreen(),
      size: _small,
      textScale: 1.3,
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'textSizeTitle'));
      },
    ),
    // ───────────────────────────── Surah reader ───────────────────────────
    QCase(
      'quran_reader_stacked',
      (lang) => const SurahReaderScreen(surahNumber: 112),
      size: _tall,
      verify: (tester, lang) => [
        ..._expectFound('go to ayah', find.byKey(const ValueKey('go-to-ayah'))),
        ..._expectFound('tafsir button', _tooltip(lang, 'tafsir')),
      ],
    ),
    QCase(
      'quran_reader_side_by_side',
      (lang) => const SurahReaderScreen(surahNumber: 112),
      size: _tall,
      prefs: const {'quran_verse_layout_side_by_side': true},
    ),
    QCase(
      'quran_reader_fatihah',
      (lang) => const SurahReaderScreen(surahNumber: 1),
      size: _tall,
    ),
    QCase(
      'quran_reader_surah_with_bismillah',
      (lang) => const SurahReaderScreen(surahNumber: 113),
      size: _tall,
    ),
    QCase(
      'quran_reader_verse_mode',
      (lang) => const SurahReaderScreen(surahNumber: 112, initialVerse: 2),
      verify: (tester, lang) => [
        ..._expectFound(
          'previous',
          find.byKey(const ValueKey('verse-previous')),
        ),
        ..._expectFound('next', find.byKey(const ValueKey('verse-next'))),
        ..._expectFound('done', find.byKey(const ValueKey('verse-done'))),
      ],
    ),
    QCase(
      'quran_reader_verse_mode_big_text',
      (lang) => const SurahReaderScreen(surahNumber: 112, initialVerse: 2),
      size: _small,
      textScale: 1.3,
    ),
    QCase(
      'quran_reader_tafsir_open',
      (lang) => const SurahReaderScreen(surahNumber: 1),
      size: _tall,
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'tafsir'));
      },
    ),
    QCase(
      'quran_reader_counted_verse',
      (lang) => const SurahReaderScreen(surahNumber: 112),
      size: _tall,
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'tapNumberToCount'));
      },
      verify: (tester, lang) => [
        ..._expectFound('clear chapter button', _tooltip(lang, 'clearChapter')),
        ..._appBarTitleIntact(tester),
      ],
    ),
    QCase(
      'quran_reader_counted_narrow',
      (lang) => const SurahReaderScreen(surahNumber: 112),
      size: const Size(360, 3000),
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'tapNumberToCount'));
      },
      verify: (tester, lang) => [
        ..._expectFound('clear chapter button', _tooltip(lang, 'clearChapter')),
        ..._appBarTitleIntact(tester),
      ],
    ),
    QCase(
      'quran_reader_go_to_ayah',
      (lang) => const SurahReaderScreen(surahNumber: 112),
      interact: (tester, lang) async {
        await _tap(tester, find.byKey(const ValueKey('go-to-ayah')));
      },
      verify: (tester, lang) => [
        ..._expectFound(
          'ayah field',
          find.byKey(const ValueKey('go-to-ayah-field')),
        ),
      ],
    ),
    QCase(
      'quran_reader_go_to_ayah_invalid',
      (lang) => const SurahReaderScreen(surahNumber: 112),
      interact: (tester, lang) async {
        await _tap(tester, find.byKey(const ValueKey('go-to-ayah')));
        await tester.enterText(
          find.byKey(const ValueKey('go-to-ayah-field')),
          '99',
        );
        await _tap(tester, find.byKey(const ValueKey('go-to-ayah-go')));
      },
      verify: (tester, lang) => [
        ..._expectFound(
          'range error',
          find.text(tq(lang, 'goToAyahInvalid', {'from': 1, 'to': 4})),
        ),
      ],
    ),
    QCase(
      'quran_reader_clear_chapter_dialog',
      (lang) => const SurahReaderScreen(surahNumber: 112),
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'tapNumberToCount'));
        await _tap(tester, _tooltip(lang, 'clearChapter'));
      },
      verify: (tester, lang) => [
        ..._expectFound(
          'clear dialog body',
          find.text(tq(lang, 'clearChapterBody')),
        ),
      ],
    ),
    QCase(
      'quran_reader_load_failed',
      (lang) => const SurahReaderScreen(surahNumber: 3),
      verify: (tester, lang) => [
        ..._expectFound('load error', find.text(tq(lang, 'loadError'))),
        ..._expectFound('retry', find.text(tq(lang, 'retry'))),
      ],
    ),
    QCase(
      'quran_reader_text_settings',
      (lang) => const SurahReaderScreen(surahNumber: 112),
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'textSizeTitle'));
      },
    ),
    // ───────────────────────────── Juz reader ─────────────────────────────
    QCase(
      'quran_juz_reader',
      (lang) =>
          const JuzReaderScreen(number: 30, startSurah: 112, startVerse: 1),
      size: _tall,
      verify: (tester, lang) => [
        ..._expectFound('juz title', find.textContaining(tq(lang, 'juz'))),
      ],
    ),
    QCase(
      'quran_juz_reader_load_failed',
      (lang) =>
          const JuzReaderScreen(number: 30, startSurah: 112, startVerse: 1),
      noLists: true,
      verify: (tester, lang) => [
        ..._expectFound('load error', find.text(tq(lang, 'loadError'))),
        ..._expectFound('retry', find.text(tq(lang, 'retry'))),
      ],
    ),
    // ───────────────────────────── Full Quran ─────────────────────────────
    QCase(
      'quran_full',
      (lang) => const FullQuranScreen(),
      verify: (tester, lang) => [
        ..._expectFound('go to ayah', find.byKey(const ValueKey('go-to-ayah'))),
      ],
    ),
    QCase(
      'quran_full_selected',
      (lang) => const FullQuranScreen(),
      prefs: const {
        'quran_selected_full': ['1:1', '1:2'],
        'quran_selection_migrated': true,
      },
      verify: (tester, lang) => [
        ..._expectFound('clear all icon', _tooltip(lang, 'clearAllTitle')),
        ..._expectFound('clear chapter', find.text(tq(lang, 'clearChapter'))),
      ],
    ),
    QCase(
      'quran_full_surah_list',
      (lang) => const FullQuranScreen(),
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'jumpToSurah'));
      },
    ),
    QCase(
      'quran_full_go_to_ayah',
      (lang) => const FullQuranScreen(),
      interact: (tester, lang) async {
        await _tap(tester, find.byKey(const ValueKey('go-to-ayah')));
      },
    ),
    QCase(
      'quran_full_clear_all_dialog',
      (lang) => const FullQuranScreen(),
      prefs: const {
        'quran_selected_full': ['1:1'],
        'quran_selection_migrated': true,
      },
      interact: (tester, lang) async {
        await _tap(tester, _tooltip(lang, 'clearAllTitle'));
      },
      verify: (tester, lang) => [
        ..._expectFound('phrase box', find.text(tq(lang, 'clearAllPhrase'))),
      ],
    ),
    QCase(
      'quran_full_verse_popup',
      (lang) => const FullQuranScreen(),
      interact: (tester, lang) async {
        // Hold a verse for 1.5 seconds.
        final verseText = find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().length > 40 &&
              RegExp(r'[\u0600-\u06FF]').hasMatch(w.text.toPlainText()),
        );
        if (verseText.evaluate().isEmpty) {
          _notes.add('CANNOT FIND verse text to hold');
          return;
        }
        // Words near the right edge of the first line, then a little lower,
        // then the middle, until one of them sits on a verse's words.
        final offsets = [
          for (final dy in [14.0, 34.0, 60.0])
            for (final dx in [-24.0, -80.0, -160.0]) Offset(dx, dy),
        ];
        for (final dxdy in offsets) {
          final gesture = await tester.startGesture(
            tester.getTopRight(verseText.first) + dxdy,
          );
          await tester.pump(const Duration(milliseconds: 1700));
          await gesture.up();
          await settle(tester);
          if (find.text(tq(lang, 'next')).evaluate().isNotEmpty) break;
        }
        await _loaded(tester);
      },
      verify: (tester, lang) => [
        ..._expectFound('popup next', find.text(tq(lang, 'next'))),
      ],
    ),
    QCase(
      'quran_full_big_text',
      (lang) => const FullQuranScreen(),
      size: _small,
      textScale: 1.3,
    ),
  ];

  final only = _env['AUDIT_CASE'];
  for (final c in cases) {
    if (only != null && !only.split(',').contains(c.name)) continue;
    testWidgets('audit ${c.name}', (tester) async {
      // google_fonts fetches Scheherazade New and Lateef from the network the
      // first time the font sheet draws them. There is no network here, so
      // that one failure is expected and must not fail the case.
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

Future<void> _runCase(QCase c, WidgetTester tester) async {
  {
    {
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
        QuranProgressService.instance.debugReset();
        _restoreCache(withoutLists: c.noLists);
        final controller = FakeSalahController(makkahSettings);
        // Tear the last combination fully down first, so an open dialog or
        // focused field cannot carry over.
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
        await _loaded(tester);
        if (c.interact != null) await c.interact!(tester, lang);
        await _loaded(tester);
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
            problems.addAll(
              checkTree(tester, lang: lang, screen: c.size).where(
                // The confirm button is disabled until the phrase is typed;
                // WCAG exempts disabled controls from the contrast minimum.
                (p) =>
                    !(p.startsWith('CONTRAST') &&
                        p.contains('"${tq(lang, 'clearAllAction')}"')),
              ),
            );
            if (lang != 'en') {
              for (final s in leakedEnglish(
                strings,
                english,
                lang: lang,
                // The popular-surah chips are Latin transliterations in the
                // Latin-script languages; in Arabic script they must be Arabic.
                allow: {
                  ..._englishAllowed,
                  if (!quranLangIsRtl(lang)) ..._latinSurahChips,
                },
              ).where((s) => !_sameInEveryLanguage.hasMatch(s))) {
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
  }
}

/// The week row must name the days in the app language, not in English.
List<String> _weekdayProblems(WidgetTester tester, String lang) {
  // German initials (M D M D F S S) share five letters with English's.
  if (lang == 'en' || lang == 'de') return const [];
  final seen = visibleStrings(tester);
  const english = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  final englishLetters = seen.where(english.contains).length;
  // English initials turn up in no other place on this page. In a language
  // that is not written in Latin letters a single one is already wrong; in
  // the Latin-script languages the real initials share a few letters.
  const notLatin = {'ar', 'ur', 'fa', 'hi', 'bn', 'zh', 'ru'};
  final limit = notLatin.contains(lang) ? 1 : 5;
  return englishLetters >= limit
      ? ['WEEKDAYS in English: $englishLetters initials']
      : const [];
}

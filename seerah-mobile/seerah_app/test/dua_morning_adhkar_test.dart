import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/dua_library/data/morning_adhkar.dart';
import 'package:seerah_app/features/dua_library/screens/dua_library_home_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_morning_adhkar_screen.dart';
import 'package:seerah_app/features/dua_library/services/adhkar_audio_controller.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_adhkar_player.dart';

/// What the user asked for, item by item: part id -> times to read it.
const _expectedCounts = <String, int>{
  'kursi': 1,
  'ikhlas': 3,
  'falaq': 3,
  'nas': 3,
  'bika_asbahna': 1,
  'asbahna_mulk': 1,
  'fitrah': 1,
  'sayyid_istighfar': 1,
  'pardon_wellbeing': 1,
  'abu_bakr': 1,
  'ya_hayyu': 1,
  'bismillah_protection': 3,
  'radhitu': 3,
  'afini': 3,
  'kufr_faqr': 3,
  'asbahtu_uthni': 3,
  'juwayriyah': 3,
  'tahlil': 1,
  'tahlil_ten': 10,
  'tasbih_hamd': 100,
  'tasbih_hamd_azim': 100,
  'subhanallah': 100,
  'alhamdulillah': 100,
  'allahu_akbar': 100,
  'la_ilaha_wahdahu': 100,
};

const _screenKeys = [
  'morningAdhkar',
  'morningAdhkarSubtitle',
  'adhkarIntro',
  'adhkarRepeatsOnListen',
  'adhkarListen',
  'adhkarStop',
  'adhkarProgress',
  'adhkarAudioError',
  'adhkarSurahIkhlas',
  'adhkarSurahFalaq',
  'adhkarSurahNas',
  'adhkarAnotherWording',
  'adhkarAnotherWordingTen',
  'adhkarSettings',
  'adhkarOptPlayArabic',
  'adhkarOptShowOwn',
  'adhkarOptPlayOwn',
  'adhkarNoAudioChosen',
];

/// The 14 app languages other than Arabic, each with a written and a spoken
/// translation of every dhikr.
const _translationLangs = [
  'en', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', //
  'es', 'de', 'tr', 'hi', 'ur', 'bn', 'fa',
];

/// Wording that can legitimately match English in some language.
const _mayMatchEnglish = {
  'adhkarProgress',
  'adhkarSurahIkhlas',
  'adhkarSurahFalaq',
  'adhkarSurahNas',
  // Transliterated Arabic terms that Latin-script languages keep as they are.
  'adhkarTitle_tahlil',
  'adhkarTitle_sayyid_istighfar',
};

/// Languages not written in Latin letters: even a surah name must differ
/// from the English spelling there.
const _nonLatin = {'ar', 'ur', 'fa', 'hi', 'bn', 'zh', 'ru'};

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Widget _app(String lang, Widget home) => ProviderScope(
  overrides: [
    courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
  ],
  child: MaterialApp(
    locale: Locale(lang),
    supportedLocales: [for (final o in kCourseLangOptions) Locale(o.code)],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  ),
);

AdhkarPart _part(String id) => [
  for (final item in kMorningAdhkar) ...item.parts,
].firstWhere((p) => p.id == id);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  // Opening the screen without a fake player starts the real AudioPlayer,
  // which needs its platform channels answered.
  setUpAll(() {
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
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.applyTheme(kAppThemeOptions.first);
  });

  group('morning adhkar data', () {
    test('18 items and the counts that were asked for', () {
      expect(kMorningAdhkar, hasLength(18));
      final counts = {
        for (final item in kMorningAdhkar)
          for (final p in item.parts) p.id: p.count,
      };
      expect(counts, _expectedCounts);
    });

    test('Dart data is the JSON source, word for word', () {
      final json = _json('tool/adhkar/morning_adhkar.json');
      final items = (json['items'] as List).cast<Map<String, dynamic>>();
      expect(items, hasLength(kMorningAdhkar.length));
      for (var i = 0; i < items.length; i++) {
        final src = items[i];
        final dart = kMorningAdhkar[i];
        expect(dart.id, src['id']);
        final parts = (src['parts'] as List).cast<Map<String, dynamic>>();
        expect(dart.parts, hasLength(parts.length), reason: dart.id);
        for (var j = 0; j < parts.length; j++) {
          expect(dart.parts[j].id, parts[j]['id']);
          expect(dart.parts[j].count, parts[j]['count']);
          expect(
            dart.parts[j].arabic,
            parts[j]['arabic'],
            reason: dart.parts[j].id,
          );
        }
      }
    });

    test('every non-Quran part has a bundled recording that says exactly its '
        'Arabic', () {
      final manifest = _json('tool/adhkar/audio_manifest.json');
      for (final item in kMorningAdhkar) {
        for (final p in item.parts) {
          if (p.quran) continue;
          final file = File('assets/${p.audioAsset}');
          expect(file.existsSync(), isTrue, reason: '${p.id} has no mp3');
          expect(
            file.lengthSync(),
            greaterThan(5000),
            reason: '${p.id} mp3 is empty',
          );
          final entry = manifest[p.id] as Map<String, dynamic>?;
          expect(entry, isNotNull, reason: '${p.id} not in audio manifest');
          expect(
            entry!['arabic'],
            p.arabic,
            reason: '${p.id}: the text changed after the audio was made',
          );
        }
      }
    });

    test('every Quran part streams its verses from the Quran section\'s own '
        'CDN, in order', () {
      for (final id in ['kursi', 'ikhlas', 'falaq', 'nas']) {
        final part = _part(id);
        expect(part.quran, isTrue, reason: id);
        expect(part.quranVerses, isNotEmpty, reason: id);
        var previousGlobal = 0;
        for (final verse in part.quranVerses) {
          expect(
            verse.audioUrl,
            'https://cdn.islamic.network/quran/audio/128/'
            'ar.alafasy/${verse.globalNumber}.mp3',
            reason: '$id verse ${verse.number}',
          );
          expect(
            verse.globalNumber,
            greaterThan(previousGlobal),
            reason: '$id verses must stream in order',
          );
          previousGlobal = verse.globalNumber;
        }
      }
      // An-Nas verse 6 is the last ayah of the whole Quran.
      expect(_part('nas').quranVerses.last.globalNumber, 6236);
      expect(_part('kursi').quranVerses.single.globalNumber, 262);
    });

    test('the recordings are bundled in the app', () {
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('assets/audio/adhkar/'),
      );
    });

    test('every part is translated into all 14 other app languages, '
        'word for word the JSON source', () {
      final json = _json('tool/adhkar/morning_adhkar.json');
      final src = {
        for (final item in (json['items'] as List).cast<Map<String, dynamic>>())
          for (final p in (item['parts'] as List).cast<Map<String, dynamic>>())
            p['id'] as String: (p['translations'] as Map)
                .cast<String, String>(),
      };
      for (final item in kMorningAdhkar) {
        for (final p in item.parts) {
          expect(
            p.translations.keys.toSet(),
            _translationLangs.toSet(),
            reason: p.id,
          );
          for (final lang in _translationLangs) {
            expect(
              p.translations[lang]!.trim(),
              isNotEmpty,
              reason: '${p.id} $lang',
            );
            expect(p.translations[lang], src[p.id]![lang]);
          }
        }
      }
    });

    test('every translation has a bundled recording that says exactly its '
        'text, in every language', () {
      final manifest = _json('tool/adhkar/translation_audio_manifest.json');
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final lang in _translationLangs) {
        expect(
          pubspec,
          contains('assets/audio/adhkar/$lang/'),
          reason: '$lang folder is not bundled',
        );
      }
      for (final item in kMorningAdhkar) {
        for (final p in item.parts) {
          for (final lang in _translationLangs) {
            final file = File('assets/${p.translationAudioAsset(lang)}');
            final why = '${p.id} $lang';
            expect(file.existsSync(), isTrue, reason: '$why has no mp3');
            expect(
              file.lengthSync(),
              greaterThan(3000),
              reason: '$why mp3 is empty',
            );
            final entry = manifest['$lang/${p.id}'] as Map<String, dynamic>?;
            expect(entry, isNotNull, reason: '$why not in audio manifest');
            expect(
              (entry!['text'] as String).replaceAll(RegExp(r'\s+'), ' '),
              p.translations[lang]!
                  .replaceAll('\u00ab', '')
                  .replaceAll('\u00bb', '')
                  .replaceAll(RegExp(r'\s+'), ' ')
                  .trim(),
              reason: '$why: the text changed after the audio was made',
            );
          }
        }
      }
    });

    test('every heading and label is written in all 15 languages', () {
      final keys = [
        ..._screenKeys,
        for (final item in kMorningAdhkar) item.titleKey,
      ];
      for (final option in kCourseLangOptions) {
        final lang = option.code;
        for (final key in keys) {
          final shown = t(lang, key);
          expect(shown.trim(), isNotEmpty, reason: '$lang $key');
          expect(shown, isNot(key), reason: '$lang $key is missing');
          if (lang != 'en' &&
              (!_mayMatchEnglish.contains(key) ||
                  (_nonLatin.contains(lang) && key != 'adhkarProgress'))) {
            expect(
              shown,
              isNot(t('en', key)),
              reason: '$lang $key is still English',
            );
          }
        }
        expect(
          tv(lang, 'adhkarProgress', {'n': 2, 'total': 3}),
          isNot(contains('{')),
          reason: '$lang adhkarProgress placeholders',
        );
      }
    });

    test('the Quran passages use the mushaf text and numbered verse signs', () {
      expect(_part('kursi').quran, isTrue);
      expect(_part('kursi').arabic.contains('\u0671'), isTrue);
      expect(_part('kursi').arabic.contains('\u06dd'), isFalse);
      for (final id in ['ikhlas', 'falaq', 'nas']) {
        final part = _part(id);
        expect(part.quran, isTrue, reason: id);
        expect(part.arabic.contains('\u0671'), isTrue, reason: id);
        expect(
          RegExp('\u06dd(?![٠-٩])').hasMatch(part.arabic),
          isFalse,
          reason: '$id has a verse sign with no number',
        );
      }
    });

    test('the three surahs and the alternative wordings are labelled', () {
      for (final id in [
        'ikhlas',
        'falaq',
        'nas',
        'tahlil_ten',
        'tasbih_hamd_azim',
      ]) {
        expect(_part(id).labelKey, isNotNull, reason: id);
      }
    });
  });

  group('adhkar audio controller', () {
    test('plays the clip as many times as the count says', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      await c.play(_part('radhitu'));
      expect(player.played, List.filled(3, 'audio/adhkar/radhitu.mp3'));
      expect(c.playingId, isNull);
      c.dispose();
    });

    test('with the translation on, each repeat is the Arabic, then the '
        'spoken translation', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      await c.play(_part('radhitu'), translationLang: 'id');
      expect(
        player.played,
        List.generate(
          3,
          (_) => ['audio/adhkar/radhitu.mp3', 'audio/adhkar/id/radhitu.mp3'],
        ).expand((e) => e).toList(),
      );
      c.dispose();
    });

    test('Arabic off leaves only the spoken translation', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      await c.play(_part('radhitu'), arabic: false, translationLang: 'fr');
      expect(player.played, List.filled(3, 'audio/adhkar/fr/radhitu.mp3'));
      c.dispose();
    });

    test('a Quran part is only ever recited in Arabic -- a translation '
        'language adds nothing to it', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final nas = _part('nas');
      await c.play(nas, translationLang: 'de');
      final oneRound = [for (final v in nas.quranVerses) v.audioUrl];
      expect(player.played, [...oneRound, ...oneRound, ...oneRound]);
      c.dispose();
    });

    test('a Quran part with the Arabic recitation off plays nothing, even '
        'with a translation language set', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      expect(
        await c.play(_part('kursi'), arabic: false, translationLang: 'de'),
        isFalse,
      );
      expect(player.played, isEmpty);
      c.dispose();
    });

    test('with no audio chosen nothing plays and play reports false', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      expect(await c.play(_part('radhitu'), arabic: false), isFalse);
      expect(player.played, isEmpty);
      expect(c.playingId, isNull);
      c.dispose();
    });

    test('a Quran part streams every verse in order, repeated the stated '
        'number of times', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final ikhlas = _part('ikhlas');
      await c.play(ikhlas);
      final oneRound = [for (final v in ikhlas.quranVerses) v.audioUrl];
      expect(player.played, [...oneRound, ...oneRound, ...oneRound]);
      c.dispose();
    });

    test('a 1x item plays once and a 100x item plays 100 times', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      await c.play(_part('kursi'));
      expect(player.played, hasLength(1));
      player.played.clear();
      await c.play(_part('subhanallah'));
      expect(player.played, hasLength(100));
      c.dispose();
    });

    test('reports which repeat is sounding', () async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final run = c.play(_part('afini'));
      await Future<void>.delayed(Duration.zero);
      expect([c.playingId, c.played, c.total], ['afini', 1, 3]);
      player.finishClip();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.played, 2);
      await c.stop();
      await run;
      c.dispose();
    });

    test('stop ends the loop at once and plays nothing more', () async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final run = c.play(_part('subhanallah'));
      await Future<void>.delayed(Duration.zero);
      expect(player.played, hasLength(1));
      await c.stop();
      await run;
      expect(c.playingId, isNull);
      expect(player.played, hasLength(1));
      c.dispose();
    });

    test('stop during the pause between repeats cancels the pause', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(
        player: player,
        gap: const Duration(hours: 1),
      );
      final run = c.play(_part('radhitu'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.playingId, 'radhitu');
      await c.stop();
      await run; // would hang for an hour if the pause were not cancelled
      expect(player.played, hasLength(1));
      c.dispose();
    });

    test('starting another part stops the first', () async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final first = c.play(_part('subhanallah'));
      await Future<void>.delayed(Duration.zero);
      final second = c.play(_part('kursi'));
      await Future<void>.delayed(Duration.zero);
      await first;
      expect(c.playingId, 'kursi');
      expect(player.played.last, _part('kursi').quranVerses.single.audioUrl);
      player.finishClip();
      await second;
      expect(c.playingId, isNull);
      expect(
        player.played.where((a) => a.contains('subhanallah')),
        hasLength(1),
        reason: 'the first part must not carry on after the second starts',
      );
      c.dispose();
    });

    test('toggle starts, then stops', () async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final run = c.toggle(_part('kursi'));
      await Future<void>.delayed(Duration.zero);
      expect(c.isPlaying('kursi'), isTrue);
      await c.toggle(_part('kursi'));
      await run;
      expect(c.isPlaying('kursi'), isFalse);
      c.dispose();
    });

    test('a clip that cannot play is reported once and clears', () async {
      final c = AdhkarAudioController(
        player: FakeAdhkarPlayer(failWith: StateError('no audio')),
        gap: Duration.zero,
      );
      await c.play(_part('kursi'));
      expect(c.playingId, isNull);
      expect(c.takeFailure(), isTrue);
      expect(c.takeFailure(), isFalse);
      c.dispose();
    });

    test('play reports whether it finished on its own, for chaining', () async {
      final player = FakeAdhkarPlayer();
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      expect(await c.play(_part('radhitu')), isTrue);
      c.dispose();
    });

    test('play reports false when stopped before it finishes', () async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final run = c.play(_part('subhanallah'));
      await Future<void>.delayed(Duration.zero);
      await c.stop();
      expect(await run, isFalse);
      c.dispose();
    });

    test('play reports false when replaced by another part', () async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final first = c.play(_part('subhanallah'));
      await Future<void>.delayed(Duration.zero);
      final second = c.play(_part('kursi'));
      await Future<void>.delayed(Duration.zero);
      expect(await first, isFalse);
      player.finishClip();
      expect(await second, isTrue);
      c.dispose();
    });

    test('dispose stops the audio', () async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      final c = AdhkarAudioController(player: player, gap: Duration.zero);
      final run = c.play(_part('subhanallah'));
      await Future<void>.delayed(Duration.zero);
      c.dispose();
      await run;
      await Future<void>.delayed(Duration.zero);
      expect(player.disposed, isTrue);
      expect(player.played, hasLength(1));
    });
  });

  group('morning adhkar screen', () {
    testWidgets('the Dua home has the button and it opens the list', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app('en', const DuaLibraryHomeScreen()));
      await tester.pump();
      final button = find.byKey(const ValueKey('dua-morning-adhkar'));
      expect(button, findsOneWidget);
      expect(find.text('Morning adhkar'), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(DuaMorningAdhkarScreen), findsOneWidget);
      // Leave without playing: the real audio engine is never started.
    });

    testWidgets('Listen plays the item N times, shows progress, then resets', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final player = FakeAdhkarPlayer(autoComplete: false);
      await tester.pumpWidget(
        _app('en', DuaMorningAdhkarScreen(player: player, gap: Duration.zero)),
      );
      await tester.pump();
      final play = find.byKey(const ValueKey('adhkar-play-radhitu'));
      expect(find.text('Listen'), findsWidgets);
      await tester.tap(play);
      await tester.pump();
      expect(find.text('Stop \u00b7 1 / 3'), findsOneWidget);
      player.finishClip();
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Stop \u00b7 2 / 3'), findsOneWidget);
      player.finishClip();
      await tester.pump(const Duration(milliseconds: 1));
      player.finishClip();
      await tester.pump(const Duration(milliseconds: 1));
      // radhitu is not the last part on the page, so finishing it on its
      // own moves on to the next part (afini) instead of resetting to idle.
      expect(find.text('Stop \u00b7 1 / 3'), findsOneWidget);
      expect(find.byKey(const ValueKey('adhkar-play-afini')), findsOneWidget);
      expect(player.played, hasLength(4));
    });

    testWidgets('stopping a part does not advance to the next one', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final player = FakeAdhkarPlayer(autoComplete: false);
      await tester.pumpWidget(
        _app('en', DuaMorningAdhkarScreen(player: player, gap: Duration.zero)),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('adhkar-play-radhitu')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('adhkar-play-radhitu')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.textContaining('Stop \u00b7'), findsNothing);
    });

    testWidgets('Stop button stops; leaving the page stops the audio', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final player = FakeAdhkarPlayer(autoComplete: false);
      await tester.pumpWidget(
        _app('en', DuaMorningAdhkarScreen(player: player, gap: Duration.zero)),
      );
      await tester.pump();
      final play = find.byKey(const ValueKey('adhkar-play-subhanallah'));
      await tester.tap(play);
      await tester.pump();
      expect(find.text('Stop \u00b7 1 / 100'), findsOneWidget);
      await tester.tap(play);
      await tester.pump();
      expect(find.textContaining('Stop \u00b7'), findsNothing);
      await tester.tap(play);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(player.disposed, isTrue);
    });

    testWidgets('Listen moves into the next item once this one finishes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final player = FakeAdhkarPlayer(autoComplete: false);
      await tester.pumpWidget(
        _app('en', DuaMorningAdhkarScreen(player: player, gap: Duration.zero)),
      );
      await tester.pump();
      // ya_hayyu (1x) is a 1x item followed by bismillah_protection (3x):
      // finishing the first on its own should move straight into the next,
      // without the user tapping anything.
      await tester.tap(find.byKey(const ValueKey('adhkar-play-ya_hayyu')));
      await tester.pump();
      expect(find.text('Stop \u00b7 1 / 1'), findsOneWidget);
      player.finishClip();
      await tester.pump(const Duration(milliseconds: 1));
      expect(
        find.byKey(const ValueKey('adhkar-play-bismillah_protection')),
        findsOneWidget,
      );
      expect(find.text('Stop \u00b7 1 / 3'), findsOneWidget);
      // Stop it there; it must not keep cascading once stopped.
      await tester.tap(
        find.byKey(const ValueKey('adhkar-play-bismillah_protection')),
      );
      await tester.pump();
      expect(find.textContaining('Stop \u00b7'), findsNothing);
    });

    testWidgets('a clip that cannot play shows the error message', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          'en',
          DuaMorningAdhkarScreen(
            player: FakeAdhkarPlayer(failWith: StateError('x')),
            gap: Duration.zero,
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('adhkar-play-kursi')));
      await tester.pump();
      await tester.pump();
      expect(find.text(t('en', 'adhkarAudioError')), findsOneWidget);
    });

    Future<void> openList(
      WidgetTester tester,
      String lang, {
      Map<String, Object> prefs = const {},
      FakeAdhkarPlayer? player,
    }) async {
      SharedPreferences.setMockInitialValues(prefs);
      tester.view.physicalSize = const Size(412, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          lang,
          DuaMorningAdhkarScreen(
            player: player ?? FakeAdhkarPlayer(),
            gap: Duration.zero,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
    }

    testWidgets(
      'Listen and the repeat count sit under the Arabic, above the translation',
      (tester) async {
      await openList(tester, 'id');
      final arabic = find.byKey(const ValueKey('adhkar-arabic-radhitu'));
      final play = find.byKey(const ValueKey('adhkar-play-radhitu'));
      final count = find.byKey(const ValueKey('adhkar-count-radhitu'));
      final translation = find.byKey(
        const ValueKey('adhkar-translation-radhitu'),
      );
      expect(arabic, findsOneWidget);
      expect(play, findsOneWidget);
      expect(count, findsOneWidget);
      expect(translation, findsOneWidget);
      expect(
        tester.widget<Text>(translation).data,
        _part('radhitu').translations['id'],
      );
      final arabicBottom = tester.getBottomLeft(arabic).dy;
      expect(tester.getTopLeft(play).dy, greaterThan(arabicBottom));
      expect(tester.getTopLeft(count).dy, greaterThan(arabicBottom));
      final chip = find.byKey(const ValueKey('adhkar-count-box-radhitu'));
      final playRect = tester.getRect(play);
      final chipRect = tester.getRect(chip);
      expect(playRect.top, chipRect.top);
      expect(playRect.height, chipRect.height);
      final note = find.byKey(const ValueKey('adhkar-repeat-note-radhitu'));
      expect(note, findsOneWidget);
      expect(tester.widget<Text>(note).data, t('id', 'adhkarRepeatsOnListen'));
      expect(tester.getTopLeft(note).dy, greaterThan(playRect.bottom));
      expect(tester.getTopLeft(note).dy, greaterThan(chipRect.bottom));
      expect(
        tester.getTopLeft(translation).dy,
        greaterThan(tester.getBottomLeft(note).dy),
      );
      expect(
        tester.getTopLeft(translation).dy,
        greaterThan(tester.getBottomLeft(play).dy),
      );
      expect(
        tester.getTopLeft(translation).dy,
        greaterThan(tester.getBottomLeft(count).dy),
      );
      // Ayat al-Kursi is a long translation, and it stays under the same row.
      final kursiPlay = find.byKey(const ValueKey('adhkar-play-kursi'));
      final kursiNote = find.byKey(const ValueKey('adhkar-repeat-note-kursi'));
      final kursiTranslation = find.byKey(
        const ValueKey('adhkar-translation-kursi'),
      );
      expect(kursiTranslation, findsOneWidget);
      expect(
        tester.getTopLeft(kursiTranslation).dy,
        greaterThan(tester.getBottomLeft(kursiNote).dy),
      );
      expect(
        tester.getTopLeft(kursiNote).dy,
        greaterThan(tester.getBottomLeft(kursiPlay).dy),
      );
    });

    testWidgets('a narrow screen with large text keeps the row intact', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 40000);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        _app(
          'de',
          DuaMorningAdhkarScreen(player: FakeAdhkarPlayer(), gap: Duration.zero),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(tester.takeException(), isNull);
      final play = tester.getRect(find.byKey(const ValueKey('adhkar-play-kursi')));
      final chip = tester.getRect(
        find.byKey(const ValueKey('adhkar-count-box-kursi')),
      );
      expect(play.top, chip.top);
      expect(play.height, chip.height);
      expect(play.left, greaterThan(chip.right));
      final note = tester.getRect(
        find.byKey(const ValueKey('adhkar-repeat-note-kursi')),
      );
      expect(note.top, greaterThan(play.bottom));
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('adhkar-translation-kursi'))).dy,
        greaterThan(note.bottom),
      );
    });

    testWidgets('an Arabic app has no translation under the text', (
      tester,
    ) async {
      await openList(tester, 'ar');
      expect(find.byKey(const ValueKey('adhkar-arabic-radhitu')), findsOne);
      expect(
        find.byKey(const ValueKey('adhkar-translation-radhitu')),
        findsNothing,
      );
    });

    testWidgets('the display setting can hide the translation; the Arabic '
        'always stays', (tester) async {
      await openList(tester, 'fr', prefs: {'adhkar_show_translation': false});
      expect(find.byKey(const ValueKey('adhkar-arabic-radhitu')), findsOne);
      expect(
        find.byKey(const ValueKey('adhkar-translation-radhitu')),
        findsNothing,
      );
      // The Listen button and the count stay too.
      expect(find.byKey(const ValueKey('adhkar-play-radhitu')), findsOne);
      expect(find.byKey(const ValueKey('adhkar-count-radhitu')), findsOne);
    });

    testWidgets('Listen says the translation after the Arabic when it is on', (
      tester,
    ) async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      await openList(
        tester,
        'id',
        prefs: {'adhkar_play_translation': true},
        player: player,
      );
      await tester.tap(find.byKey(const ValueKey('adhkar-play-radhitu')));
      await tester.pump();
      expect(player.played, ['audio/adhkar/radhitu.mp3']);
      player.finishClip();
      await tester.pump(const Duration(milliseconds: 1));
      expect(player.played, [
        'audio/adhkar/radhitu.mp3',
        'audio/adhkar/id/radhitu.mp3',
      ]);
    });

    testWidgets('Listen never speaks a Quran passage in translation, even '
        'with the translation audio on', (tester) async {
      final player = FakeAdhkarPlayer(autoComplete: false);
      await openList(
        tester,
        'fr',
        prefs: {'adhkar_play_translation': true},
        player: player,
      );
      await tester.tap(find.byKey(const ValueKey('adhkar-play-kursi')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      expect(
        player.played,
        everyElement(isNot(matches(RegExp(r'^audio/adhkar/[a-z]{2}/')))),
      );
    });

    testWidgets('Listen with the Arabic audio off speaks only the '
        'translation', (tester) async {
      final player = FakeAdhkarPlayer();
      await openList(
        tester,
        'de',
        prefs: {'adhkar_play_arabic': false, 'adhkar_play_translation': true},
        player: player,
      );
      await tester.tap(find.byKey(const ValueKey('adhkar-play-ya_hayyu')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      expect(player.played.first, 'audio/adhkar/de/ya_hayyu.mp3');
      expect(player.played.any((s) => s == 'audio/adhkar/ya_hayyu.mp3'), false);
    });

    testWidgets('Listen with every audio off explains where to turn it on', (
      tester,
    ) async {
      final player = FakeAdhkarPlayer();
      await openList(
        tester,
        'en',
        prefs: {'adhkar_play_arabic': false},
        player: player,
      );
      await tester.tap(find.byKey(const ValueKey('adhkar-play-radhitu')));
      await tester.pump();
      expect(find.text(t('en', 'adhkarNoAudioChosen')), findsOneWidget);
      expect(player.played, isEmpty);
    });

    testWidgets('the settings page has the three switches, in the app '
        'language, and they save', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        _app('id', DuaMorningAdhkarScreen(player: FakeAdhkarPlayer())),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('adhkar-settings')));
      await tester.pumpAndSettle();
      expect(find.text('Putar audio zikir dalam bahasa Arab'), findsOneWidget);
      expect(
        find.text('Tampilkan zikir dalam bahasa Indonesia'),
        findsOneWidget,
      );
      expect(
        find.text('Putar audio zikir dalam bahasa Indonesia'),
        findsOneWidget,
      );
      // Spoken translation starts off; turning it on is remembered.
      final own = find.byKey(const ValueKey('adhkar-setting-play-own'));
      expect(tester.widget<SwitchListTile>(own).value, isFalse);
      await tester.tap(own);
      await tester.pump();
      expect(tester.widget<SwitchListTile>(own).value, isTrue);
      final saved = await SharedPreferences.getInstance();
      expect(saved.getBool('adhkar_play_translation'), isTrue);
    });

    testWidgets('an Arabic app only has the one Arabic switch', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        _app('ar', DuaMorningAdhkarScreen(player: FakeAdhkarPlayer())),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('adhkar-settings')));
      await tester.pumpAndSettle();
      expect(find.byType(SwitchListTile), findsNWidgets(1));
    });

    testWidgets('Arabic is shown right-to-left in every app language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final lang in ['en', 'ar', 'ur']) {
        await tester.pumpWidget(
          _app(lang, DuaMorningAdhkarScreen(player: FakeAdhkarPlayer())),
        );
        await tester.pump();
        expect(
          find.byKey(const ValueKey('adhkar-arabic-kursi')),
          findsOneWidget,
          reason: lang,
        );
        final text = tester.widget<Text>(
          find.byKey(const ValueKey('adhkar-verse-kursi-1')),
        );
        expect(text.textDirection, TextDirection.rtl, reason: lang);
        expect(
          text.data,
          _part('kursi').quranVerses.single.arabic,
          reason: lang,
        );
      }
    });
  });
}

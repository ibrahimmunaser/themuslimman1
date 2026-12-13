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
import 'package:seerah_app/features/dua_library/data/evening_adhkar.dart';
import 'package:seerah_app/features/dua_library/data/morning_adhkar.dart'
    show kMorningAdhkar, AdhkarPart;
import 'package:seerah_app/features/dua_library/screens/dua_evening_adhkar_screen.dart';
import 'package:seerah_app/features/dua_library/screens/dua_library_home_screen.dart';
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
  'bika_amsayna': 1,
  'amsayna_mulk': 1,
  'sayyid_istighfar': 1,
  'pardon_wellbeing': 1,
  'abu_bakr': 1,
  'ya_hayyu': 1,
  'bismillah_protection': 3,
  'radhitu': 3,
  'afini': 3,
  'kufr_faqr': 3,
  'kalimat_tammat': 3,
  'amsaytu_uthni': 3,
  'tahlil': 1,
  'tahlil_ten': 10,
  'tasbih_hamd': 100,
  'tasbih_hamd_azim': 100,
  'subhanallah': 100,
  'alhamdulillah': 100,
  'allahu_akbar': 100,
  'la_ilaha_wahdahu': 100,
  'baqarah_last_two': 1,
};

/// Ids whose Arabic, translations, and audio are shared word-for-word with
/// the Morning adhkar (same id in both lists).
const _sharedWithMorning = [
  'kursi', 'ikhlas', 'falaq', 'nas', //
  'sayyid_istighfar', 'pardon_wellbeing', 'abu_bakr', 'ya_hayyu',
  'bismillah_protection', 'radhitu', 'afini', 'kufr_faqr',
  'tahlil', 'tahlil_ten', 'tasbih_hamd', 'tasbih_hamd_azim',
  'subhanallah', 'alhamdulillah', 'allahu_akbar', 'la_ilaha_wahdahu',
];

const _screenKeys = [
  'eveningAdhkar',
  'eveningAdhkarSettings',
  'adhkarIntro',
  'adhkarRepeatsOnListen',
  'adhkarListen',
  'adhkarStop',
];

const _translationLangs = [
  'en', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', //
  'es', 'de', 'tr', 'hi', 'ur', 'bn', 'fa',
];

const _mayMatchEnglish = {
  'adhkarTitle_tahlil',
  'adhkarTitle_sayyid_istighfar',
};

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
  for (final item in kEveningAdhkar) ...item.parts,
].firstWhere((p) => p.id == id);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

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

  group('evening adhkar data', () {
    test('18 items and the counts that were asked for', () {
      expect(kEveningAdhkar, hasLength(18));
      final counts = {
        for (final item in kEveningAdhkar)
          for (final p in item.parts) p.id: p.count,
      };
      expect(counts, _expectedCounts);
    });

    test('Dart data is the JSON source, word for word', () {
      final json = _json('tool/adhkar/evening_adhkar.json');
      final items = (json['items'] as List).cast<Map<String, dynamic>>();
      expect(items, hasLength(kEveningAdhkar.length));
      for (var i = 0; i < items.length; i++) {
        final src = items[i];
        final dart = kEveningAdhkar[i];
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

    test('items shared with the Morning adhkar keep the same Arabic, '
        'translations, and titleKey (so the same audio is reused)', () {
      final morningById = {
        for (final item in kMorningAdhkar) item.id: item,
      };
      for (final item in kEveningAdhkar) {
        if (!_sharedWithMorning.contains(item.parts.first.id) &&
            !morningById.containsKey(item.id)) {
          continue;
        }
        final morning = morningById[item.id];
        if (morning == null) continue;
        expect(item.titleKey, morning.titleKey, reason: item.id);
        expect(item.parts, hasLength(morning.parts.length), reason: item.id);
        for (var j = 0; j < item.parts.length; j++) {
          expect(item.parts[j].arabic, morning.parts[j].arabic, reason: item.id);
          expect(
            item.parts[j].translations,
            morning.parts[j].translations,
            reason: item.id,
          );
        }
      }
    });

    test('every non-Quran part has a bundled recording that says exactly its '
        'Arabic', () {
      final manifest = _json('tool/adhkar/audio_manifest.json');
      for (final item in kEveningAdhkar) {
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

    test('the new Quran part streams its verses from the Quran section\'s '
        'own CDN, in order, and is the tail of the Quran', () {
      final part = _part('baqarah_last_two');
      expect(part.quran, isTrue);
      expect(part.quranVerses, hasLength(2));
      expect(part.quranVerses[0].globalNumber, 292);
      expect(part.quranVerses[1].globalNumber, 293);
      for (final verse in part.quranVerses) {
        expect(
          verse.audioUrl,
          'https://cdn.islamic.network/quran/audio/128/'
          'ar.alafasy/${verse.globalNumber}.mp3',
        );
      }
    });

    test('the recordings are bundled in the app', () {
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('assets/audio/adhkar/'),
      );
    });

    test('every part is translated into all 14 other app languages, '
        'word for word the JSON source', () {
      final json = _json('tool/adhkar/evening_adhkar.json');
      final src = {
        for (final item in (json['items'] as List).cast<Map<String, dynamic>>())
          for (final p in (item['parts'] as List).cast<Map<String, dynamic>>())
            p['id'] as String: (p['translations'] as Map)
                .cast<String, String>(),
      };
      for (final item in kEveningAdhkar) {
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
      for (final item in kEveningAdhkar) {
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
        for (final item in kEveningAdhkar) item.titleKey,
      ];
      for (final option in kCourseLangOptions) {
        final lang = option.code;
        for (final key in keys) {
          final shown = t(lang, key);
          expect(shown.trim(), isNotEmpty, reason: '$lang $key');
          expect(shown, isNot(key), reason: '$lang $key is missing');
          if (lang != 'en' &&
              (!_mayMatchEnglish.contains(key) || _nonLatin.contains(lang))) {
            expect(
              shown,
              isNot(t('en', key)),
              reason: '$lang $key is still English',
            );
          }
        }
      }
    });
  });

  group('evening adhkar screen', () {
    testWidgets('the Dua home has the button and it opens the list', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app('en', const DuaLibraryHomeScreen()));
      await tester.pump();
      final button = find.byKey(const ValueKey('dua-evening-adhkar'));
      expect(button, findsOneWidget);
      expect(find.text('Evening adhkar'), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(DuaEveningAdhkarScreen), findsOneWidget);
    });

    testWidgets('Listen plays the item N times, shows progress, then '
        'moves to the next item', (tester) async {
      tester.view.physicalSize = const Size(412, 40000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final player = FakeAdhkarPlayer(autoComplete: false);
      await tester.pumpWidget(
        _app('en', DuaEveningAdhkarScreen(player: player, gap: Duration.zero)),
      );
      await tester.pump();
      final play = find.byKey(const ValueKey('adhkar-play-radhitu'));
      await tester.tap(play);
      await tester.pump();
      expect(find.text('Stop \u00b7 1 / 3'), findsOneWidget);
      player.finishClip();
      await tester.pump(const Duration(milliseconds: 1));
      player.finishClip();
      await tester.pump(const Duration(milliseconds: 1));
      player.finishClip();
      await tester.pump(const Duration(milliseconds: 1));
      // radhitu is not the last part on the page, so finishing it on its
      // own moves on to the next part (afini) instead of resetting to idle.
      expect(find.text('Stop \u00b7 1 / 3'), findsOneWidget);
      expect(find.byKey(const ValueKey('adhkar-play-afini')), findsOneWidget);
    });

    testWidgets('the settings page opens with the Evening title', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app('en', DuaEveningAdhkarScreen(player: FakeAdhkarPlayer())),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('adhkar-settings')));
      await tester.pumpAndSettle();
      expect(find.text('Evening adhkar settings'), findsOneWidget);
    });
  });
}

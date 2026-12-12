// Regression tests for defects found in the Dua QA audit that are cheap to
// check at widget level (the full language x theme sweep is in
// dua_audit_matrix_test.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/features/dua_library/screens/allah_names_screen.dart';
import 'package:seerah_app/features/dua_library/screens/tasbeeh_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(String lang, Widget child) => ProviderScope(
  key: UniqueKey(),
  overrides: [
    courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed(lang)),
  ],
  child: MaterialApp(home: child),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Names of Allah search', () {
    for (final lang in const ['en', 'ar', 'fr', 'bn']) {
      testWidgets('a search with no match says so ($lang)', (tester) async {
        tester.view.physicalSize = const Size(900, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_host(lang, const AllahNamesScreen()));
        await _settle(tester);
        expect(find.byKey(const ValueKey('names-search-empty')), findsNothing);

        await tester.enterText(
          find.byKey(const ValueKey('names-search')),
          'zzzqqq',
        );
        await _settle(tester);
        expect(find.byKey(const ValueKey('allah-name-tile-1')), findsNothing);
        final empty = find.byKey(const ValueKey('names-search-empty'));
        expect(empty, findsOneWidget);
        final shown = (tester.widget(empty) as Text).data!;
        if (lang != 'en') {
          expect(
            shown,
            isNot('No names match your search.'),
            reason: 'the empty message must be translated in $lang',
          );
        }

        // Clearing the search brings the list back.
        await tester.enterText(find.byKey(const ValueKey('names-search')), '');
        await _settle(tester);
        expect(find.byKey(const ValueKey('names-search-empty')), findsNothing);
        expect(find.byKey(const ValueKey('allah-name-tile-1')), findsOneWidget);
      });
    }
  });

  group('Tasbeeh custom goal dialog', () {
    testWidgets('the current goal is selected so typing replaces it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host('en', const TasbeehScreen()));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('tasbeeh-goal')));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('tasbeeh-goal--1')));
      await _settle(tester);

      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('tasbeeh-custom-field')),
      );
      final c = field.controller!;
      expect(c.text, '33');
      expect(c.selection.start, 0);
      expect(c.selection.end, 2);
    });

    test('digits of other scripts are accepted as numbers', () {
      final f = AsciiDigitsFormatter();
      const empty = TextEditingValue.empty;
      for (final (typed, want) in const [
        ('١٢', '12'), // Arabic-Indic
        ('۱۲', '12'), // Persian
        ('१२', '12'), // Devanagari
        ('১২', '12'), // Bengali
        ('1a2', '12'),
      ]) {
        final out = f.formatEditUpdate(
          empty,
          TextEditingValue(
            text: typed,
            selection: TextSelection.collapsed(offset: typed.length),
          ),
        );
        expect(out.text, want, reason: typed);
      }
    });
  });
}

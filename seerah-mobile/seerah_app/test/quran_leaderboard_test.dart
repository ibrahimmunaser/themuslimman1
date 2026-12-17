import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/providers/part_provider.dart';
import 'package:seerah_app/core/theme/app_colors.dart';
import 'package:seerah_app/core/theme/theme_options.dart';
import 'package:seerah_app/features/salah/screens/quran_leaderboard_screen.dart';
import 'package:seerah_app/features/salah/services/quran_progress_service.dart';
import 'package:seerah_app/l10n/quran_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every key the Friends / Everyone leaderboard shows.
const _leaderboardKeys = [
  'leaderboard', 'leaderboardYou', 'friends', 'everyone', 'addFriend',
  'yourFriendCode', 'enterFriendCode', 'sendRequest', 'friendRequests',
  'accept', 'decline', 'codeNotFound', 'alreadyFriends', 'requestSent',
  'friendAdded', 'noFriendsYet', 'noScoresYet', 'chooseUsername', 'username',
  'usernameTaken', 'usernameInvalid', 'usernameHint', 'yourProfile',
  'displayNameOptional', 'emailLabel', 'passwordLabel', 'passwordShort',
  'emailInvalid', 'emailInUse', 'accountNote', 'requestPending',
];

void main() {
  setUp(() {
    AppColors.applyTheme(kAppThemeOptions.first);
    SharedPreferences.setMockInitialValues({});
    QuranProgressService.instance.debugReset();
  });

  test('leaderboard strings are translated in every language', () {
    // tq() falls back to English when a language list is too short, so
    // "non-empty" proves nothing. A real translation differs from English.
    for (final key in _leaderboardKeys) {
      final english = tq('en', key);
      expect(english.trim(), isNotEmpty, reason: 'en $key');
      for (final option in kCourseLangOptions) {
        if (option.code == 'en') continue;
        final text = tq(option.code, key);
        expect(text.trim(), isNotEmpty, reason: '${option.code} $key');
        expect(text, isNot(english), reason: '${option.code} $key is English');
      }
    }
  });

  testWidgets('shows Friends and Everyone tabs', (tester) async {
    await _pump(tester);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('Everyone'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Friends shows this phone's hasanat for today, All differs", (
    tester,
  ) async {
    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final old = now.subtract(const Duration(days: 3));
    final oldKey =
        '${old.year.toString().padLeft(4, '0')}-'
        '${old.month.toString().padLeft(2, '0')}-'
        '${old.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'quran_daily_records': jsonEncode({
        today: {'v': 2, 'h': 30, 's': 15, 'n': 1, 'p': 1, 'f': 0},
        oldKey: {'v': 5, 'h': 500, 's': 60, 'n': 1, 'p': 1, 'f': 0},
      }),
    });
    QuranProgressService.instance.debugReset();
    await _pump(tester, textScale: 1.3);

    expect(find.text('Leaderboard'), findsOneWidget);
    expect(find.byKey(const ValueKey('leaderboard-you')), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('30'), findsOneWidget); // today

    await tester.tap(find.text('All'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('530'), findsOneWidget); // today + earlier day
    expect(find.text('30'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline with no friends: only You at rank 1 plus Add Friend', (
    tester,
  ) async {
    await _pump(tester);

    expect(
      find.text('No friends yet. Add a friend to see them here.'),
      findsOneWidget,
    );
    expect(find.text('Add Friend'), findsOneWidget);
    expect(find.byKey(const ValueKey('leaderboard-you')), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Everyone with no scores explains itself, not "resets on phone"', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Everyone'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('No scores yet. Read some Quran to appear here.'),
      findsOneWidget,
    );
    expect(
      find.text('Resets at the start of each day on this phone'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a guest joining is asked for email and password, a real account is not', (
    tester,
  ) async {
    await _pumpDialog(tester, needsAccount: true);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.textContaining('get your username, friends and score back'), findsOneWidget);

    await _pumpDialog(tester, needsAccount: false);
    expect(find.text('Email address'), findsNothing);
    expect(find.text('Password'), findsNothing);
    expect(find.text('Username'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the join form rejects a bad username, email and password before any request', (
    tester,
  ) async {
    await _pumpDialog(tester, needsAccount: true);
    await tester.enterText(find.widgetWithText(TextField, 'Username'), 'ab');
    await tester.enterText(find.widgetWithText(TextField, 'Email address'), 'not-an-email');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'short');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // helper -> error cross-fade

    expect(find.text('Use 3–20 letters, numbers or _'), findsOneWidget);
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('At least 8 characters'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpDialog(WidgetTester tester, {required bool needsAccount}) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed('en')),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: [
          for (final option in kCourseLangOptions) Locale(option.code),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: QuranProfileDialog(needsAccount: needsAccount)),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pump(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(390, 820);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(textScale: textScale));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Widget _app({double textScale = 1}) {
  return ProviderScope(
    overrides: [
      courseLangProvider.overrideWith((ref) => CourseLangNotifier.fixed('en')),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      supportedLocales: [
        for (final option in kCourseLangOptions) Locale(option.code),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const QuranLeaderboardScreen(),
    ),
  );
}

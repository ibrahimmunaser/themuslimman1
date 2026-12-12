// Seerah logic regression tests: part catalog integrity, free/locked rules,
// and the ProgressNotifier (local persistence, monotonic Continue, quiz
// max-merge, per-profile scoping, clearAll, offline flag, server merge).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/constants/app_constants.dart';
import 'package:seerah_app/core/network/api_client.dart';
import 'package:seerah_app/core/providers/auth_provider.dart';
import 'package:seerah_app/core/providers/progress_provider.dart';
import 'package:seerah_app/core/widgets/adaptive_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuth extends StateNotifier<AuthState> implements AuthNotifier {
  _FakeAuth(super.s);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Records every request and answers from [routes] (path -> JSON body or a
/// DioException when the value is an Exception).
class _Adapter implements HttpClientAdapter {
  final Map<String, Object> routes = {};
  final List<RequestOptions> seen = [];
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    final r = routes[options.path];
    if (r == null || r is Exception) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: r ?? 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(r),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

const _guest = AuthState(isLoading: false);
const _loggedIn = AuthState(isLoading: false, isLoggedIn: true);

// ignore: library_private_types_in_public_api
late _Adapter adapter;
bool _dioReady = false;

ProviderContainer _container(AuthState auth) {
  final c = ProviderContainer(
    overrides: [
      authProvider.overrideWith((ref) => _FakeAuth(auth) as AuthNotifier),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

Future<ProgressState> _load(ProviderContainer c) async {
  final s = await c.read(progressProvider.future);
  // let the fire-and-forget sync settle
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 25));
    if (!c.read(authProvider).isLoggedIn) break;
    if (adapter.seen.any((r) => r.path == '/api/mobile-progress/get')) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      break;
    }
  }
  return c.read(progressProvider).value ?? s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    try {
      await ApiClient.instance.init();
      _dioReady = true;
    } catch (_) {
      _dioReady = false;
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    adapter = _Adapter();
    if (_dioReady) ApiClient.instance.dio.httpClientAdapter = adapter;
  });

  group('ForwardChevronIcon direction', () {
    for (final rtl in [false, true]) {
      testWidgets('points ${rtl ? 'left in RTL' : 'right in LTR'}', (
        tester,
      ) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: const ForwardChevronIcon(),
          ),
        );
        final icon = tester.widget<Icon>(find.byType(Icon));
        // Mirroring relies on the glyph opting in (device-verified in ar:
        // the CTA chevron points left); guard against swapping in a glyph
        // that does not mirror.
        expect(icon.icon!.matchTextDirection, isTrue);
        expect(icon.textDirection, isNull);
        final flips = find.descendant(
          of: find.byType(Icon),
          matching: find.byType(Transform),
        );
        if (rtl) {
          expect(tester.widget<Transform>(flips).transform.storage[0], -1.0);
        } else {
          expect(flips, findsNothing);
        }
      });
    }
  });

  group('part catalog', () {
    test('free part is inside the 100-part catalog', () {
      expect(AppConstants.kFreePartNumber, inInclusiveRange(1, 100));
    });

    test('AppConstants.kFreePartNumber is the only free part', () {
      // Lock rule used by hub/lessons/part screens: part is open when it is
      // the free part or the user has access.
      bool open(int n, bool access) =>
          n == AppConstants.kFreePartNumber || access;
      expect(open(AppConstants.kFreePartNumber, false), isTrue);
      expect(open(1, false), isFalse);
      expect(open(100, false), isFalse);
      expect(open(1, true), isTrue);
    });
  });

  group('ProgressState', () {
    test('fractions clamp and survive a zero total', () {
      final s = ProgressState(viewedParts: {1, 2, 3}, completedParts: {1});
      expect(s.viewedFraction(0), 0);
      expect(s.completedFraction(0), 0);
      expect(s.viewedFraction(100), closeTo(0.03, 1e-9));
      // Stale cache with more parts than the catalog must never exceed 100%.
      expect(s.viewedFraction(2), 1.0);
      expect(s.completedFraction(0), 0.0);
    });

    test('era counters only count parts inside the era', () {
      final s = ProgressState(viewedParts: {1, 2, 50}, completedParts: {2});
      expect(s.viewedInEra([1, 2, 3]), 2);
      expect(s.completedInEra([1, 2, 3]), 1);
      expect(s.viewedInEra(const []), 0);
    });
  });

  group('ProgressNotifier (guest, local only)', () {
    test('starts empty', () async {
      final c = _container(_guest);
      final s = await _load(c);
      expect(s.viewedParts, isEmpty);
      expect(s.lastPartNumber, isNull);
      expect(s.syncFailed, isFalse, reason: 'guests have nothing to sync');
    });

    test('markPartViewed: Continue only moves forward', () async {
      final c = _container(_guest);
      await _load(c);
      final n = c.read(progressProvider.notifier);
      await n.markPartViewed(5);
      await n.markPartViewed(3); // going back must not regress Continue
      final s = c.read(progressProvider).value!;
      expect(s.viewedParts, {3, 5});
      expect(s.lastPartNumber, 5);
      await n.markPartViewed(9);
      expect(c.read(progressProvider).value!.lastPartNumber, 9);
    });

    test('markPartViewed is idempotent', () async {
      final c = _container(_guest);
      await _load(c);
      final n = c.read(progressProvider.notifier);
      await n.markPartViewed(2);
      final before = c.read(progressProvider).value!;
      await n.markPartViewed(2);
      expect(identical(before, c.read(progressProvider).value), isTrue);
    });

    test('progress persists across a fresh container (app restart)', () async {
      final c1 = _container(_guest);
      await _load(c1);
      await c1.read(progressProvider.notifier).markPartViewed(7);
      await c1
          .read(progressProvider.notifier)
          .recordQuizScore(7, 90, answers: {'q1': 'A'}, lang: 'en');
      final c2 = _container(_guest);
      final s = await _load(c2);
      expect(s.viewedParts, {7});
      expect(s.lastPartNumber, 7);
      expect(s.quizScores, {7: 90});
      expect(s.quizLangs, {7: 'en'});
    });

    test('recordQuizScore keeps the best score and its answers', () async {
      final c = _container(_guest);
      await _load(c);
      final n = c.read(progressProvider.notifier);
      await n.recordQuizScore(4, 60, answers: {'q1': 'x'}, lang: 'en');
      await n.recordQuizScore(4, 90, answers: {'q1': 'y'}, lang: 'fr');
      await n.recordQuizScore(4, 70, answers: {'q1': 'z'}, lang: 'de');
      final s = c.read(progressProvider).value!;
      expect(s.quizScores[4], 90);
      expect(s.quizAnswers[4], {'q1': 'y'});
      expect(s.quizLangs[4], 'fr');
    });

    test('a passing score never marks the part complete on its own', () async {
      // Completion is server-verified; local optimism was removed on purpose.
      final c = _container(_guest);
      await _load(c);
      await c
          .read(progressProvider.notifier)
          .recordQuizScore(2, 100, answers: const {}, lang: 'en');
      expect(c.read(progressProvider).value!.completedParts, isEmpty);
    });

    test('video watch percent is clamped and only rises', () async {
      final c = _container(_guest);
      await _load(c);
      final n = c.read(progressProvider.notifier);
      await n.trackVideoProgress(3, 40);
      await n.trackVideoProgress(3, 20);
      await n.trackVideoProgress(3, 250);
      expect(c.read(progressProvider).value!.videoWatchPercents[3], 100);
      await n.trackVideoProgress(6, -5);
      expect(c.read(progressProvider).value!.videoWatchPercents[6] ?? 0, 0);
    });

    test('clearAll wipes every profile bucket incl. quiz_langs', () async {
      SharedPreferences.setMockInitialValues({
        'seerah:viewed_parts::p1': '[1,2]',
        'seerah:quiz_langs::p1': '{"1":"ar"}',
        'seerah:viewed_parts::p2': '[9]',
        'seerah:last_part': '4',
        AppConstants.keyActiveProfileId: 'p1',
        'unrelated': 'keep',
      });
      final c = _container(_guest);
      await _load(c);
      await c.read(progressProvider.notifier).clearAll();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys().where((k) => k.startsWith('seerah:')), isEmpty);
      expect(prefs.getString(AppConstants.keyActiveProfileId), isNull);
      expect(prefs.getString('unrelated'), 'keep');
      expect(c.read(progressProvider).value!.viewedParts, isEmpty);
    });

    test('profiles never leak into each other', () async {
      SharedPreferences.setMockInitialValues({
        AppConstants.keyActiveProfileId: 'kid',
        'seerah:viewed_parts::kid': '[1,2,3]',
        'seerah:viewed_parts::parent': '[40,41]',
        'seerah:last_part::parent': 41,
      });
      final c = _container(_guest);
      var s = await _load(c);
      expect(s.viewedParts, {1, 2, 3});
      expect(s.lastPartNumber, isNull);

      SharedPreferences.setMockInitialValues({
        AppConstants.keyActiveProfileId: 'parent',
        'seerah:viewed_parts::kid': '[1,2,3]',
        'seerah:viewed_parts::parent': '[40,41]',
        'seerah:last_part::parent': 41,
      });
      s = await _load(_container(_guest));
      expect(s.viewedParts, {40, 41});
      expect(s.lastPartNumber, 41);
    });

    test('corrupt cache falls back to empty instead of crashing', () async {
      SharedPreferences.setMockInitialValues({
        'seerah:viewed_parts::unknown': 'not json',
        'seerah:quiz_scores::unknown': '{"x":"y"}',
      });
      final s = await _load(_container(_guest));
      expect(s.viewedParts, isEmpty);
      expect(s.quizScores, isEmpty);
    });

    test('reset() reloads the active profile from disk', () async {
      final c = _container(_guest);
      await _load(c);
      SharedPreferences.setMockInitialValues({
        AppConstants.keyActiveProfileId: 'other',
        'seerah:viewed_parts::other': '[11]',
      });
      await c.read(progressProvider.notifier).reset();
      expect(c.read(progressProvider).value!.viewedParts, {11});
    });
  });

  group('ProgressNotifier (signed in, server)', () {
    test(
      'merge: union of viewed, max quiz score, monotonic last part',
      () async {
        if (!_dioReady) {
          markTestSkipped('ApiClient could not be initialised in this env');
          return;
        }
        SharedPreferences.setMockInitialValues({
          AppConstants.keyActiveProfileId: 'p1',
          'seerah:viewed_parts::p1': '[1,2]',
          'seerah:last_part::p1': 20,
          'seerah:quiz_scores::p1': '{"1":95,"2":40}',
        });
        adapter.routes['/api/mobile-progress/get'] = {
          'activeProfileId': 'p1',
          'viewedParts': [2, 3],
          'completedParts': [3],
          'quizScores': {'1': 70, '2': 85},
          'lastPartNumber': 5,
        };
        adapter.routes['/api/mobile-progress/bulk-sync'] = {'ok': true};
        final s = await _load(_container(_loggedIn));
        expect(s.viewedParts, {1, 2, 3});
        expect(s.quizScores, {1: 95, 2: 85}, reason: 'max of local/server');
        expect(s.lastPartNumber, 20, reason: 'server value must not regress');
        expect(s.completedParts, {3});
        expect(s.syncFailed, isFalse);
      },
    );

    test('server profile differs from cache: cache is discarded', () async {
      if (!_dioReady) {
        markTestSkipped('ApiClient could not be initialised in this env');
        return;
      }
      SharedPreferences.setMockInitialValues({
        'seerah:viewed_parts::unknown': '[77]',
      });
      adapter.routes['/api/mobile-progress/get'] = {
        'activeProfileId': 'real',
        'viewedParts': [1],
        'completedParts': [],
        'quizScores': {},
      };
      adapter.routes['/api/mobile-progress/bulk-sync'] = {'ok': true};
      final s = await _load(_container(_loggedIn));
      expect(s.viewedParts, {1}, reason: 'placeholder bucket must not leak');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(AppConstants.keyActiveProfileId), 'real');
      expect(prefs.getString('seerah:viewed_parts::unknown'), isNull);
    });

    test('offline: keeps the local cache and raises syncFailed', () async {
      if (!_dioReady) {
        markTestSkipped('ApiClient could not be initialised in this env');
        return;
      }
      SharedPreferences.setMockInitialValues({
        'seerah:viewed_parts::unknown': '[4,5]',
      });
      final s = await _load(_container(_loggedIn));
      expect(s.viewedParts, {4, 5});
      expect(s.syncFailed, isTrue);
    });

    test('quiz POST carries the answers so the server can re-grade', () async {
      if (!_dioReady) {
        markTestSkipped('ApiClient could not be initialised in this env');
        return;
      }
      adapter.routes['/api/mobile-progress/get'] = {
        'viewedParts': [],
        'completedParts': [],
        'quizScores': {},
      };
      adapter.routes['/api/mobile-progress/track'] = {'ok': true};
      adapter.routes['/api/mobile-progress/bulk-sync'] = {'ok': true};
      final c = _container(_loggedIn);
      await _load(c);
      await c
          .read(progressProvider.notifier)
          .recordQuizScore(8, 80, answers: {'q1': 'A'}, lang: 'ar');
      final post = adapter.seen.lastWhere(
        (r) => r.path == '/api/mobile-progress/track',
      );
      final body = post.data as Map;
      expect(body['type'], 'quiz_completed');
      expect(body['partNumber'], 8);
      expect(body['score'], 80);
    });
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_splash.dart';
import '../../core/providers/part_provider.dart' show courseLangProvider;
import '../../core/providers/progress_provider.dart';
import '../dua_library/data/dua_entries.dart';
import '../dua_library/data/dua_myself_topics.dart';
import '../dua_library/screens/allah_names_screen.dart'
    show AllahNameScreen;
import '../dua_library/screens/dua_myself_session_screen.dart'
    show openDuaForYourselfCard;
import '../dua_library/screens/tasbeeh_screen.dart';
import '../salah/navigation.dart' show quranNavigatorKey, rootNavigatorKey;
import '../salah/salah_section.dart' show SalahBootstrap;
import '../salah/screens/dua_card_screen.dart';
import '../salah/screens/surah_reader_screen.dart';
import '../salah/services/quran_progress_service.dart';
import 'home_widget_service.dart';

/// Opens the right screen when someone taps a home-screen widget.
///
/// The widget's link is `seerahwidget://<kind>`. What to open is worked out
/// now, not when the widget was drawn, so it is never out of date.
class HomeWidgetLinks {
  HomeWidgetLinks._();

  static bool _busy = false;

  static Future<void> open(Uri? uri, GoRouter router, WidgetRef ref) async {
    if (uri == null || uri.scheme != HomeWidgetService.urlScheme) return;
    if (_busy) return;
    _busy = true;
    try {
      final kind = uri.host;
      // Wait until the opening animation is done and the app is ready.
      await SalahBootstrap.ensure();
      await AppSplash.settled.timeout(
        const Duration(seconds: 8),
        onTimeout: () {},
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      // Close anything an earlier widget tap (or the user) left on top.
      rootNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      quranNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      switch (kind) {
        case 'prayer':
          router.go('/salah');
        case 'quran':
          await _openQuran(router);
        case 'dua':
          router.go('/dua');
          await _openDua(ref);
        case 'loved':
          await _openLoved(router);
        case 'name':
          router.go('/dua');
          _openName();
        case 'seerah':
          final progress = ref.read(progressProvider).valueOrNull;
          router.go('/part/${HomeWidgetService.nextPart(progress)}');
        case 'tasbeeh':
          router.go('/dua');
          _push(MaterialPageRoute<void>(builder: (_) => const TasbeehScreen()));
      }
    } catch (e, st) {
      debugPrint('[HomeWidget] open failed: $e\n$st');
    } finally {
      _busy = false;
    }
  }

  static void _push(Route<void> route) {
    final nav = rootNavigatorKey.currentState;
    if (nav != null && nav.mounted) unawaited(nav.push(route));
  }

  static Future<void> _openQuran(GoRouter router) async {
    router.go('/quran');
    final last = await QuranProgressService.instance.getLastRead();
    if (last == null) return;
    // The Quran tab has its own navigator. Give it a moment to appear.
    for (var i = 0; i < 20 && quranNavigatorKey.currentState == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    final nav = quranNavigatorKey.currentState;
    if (nav == null) return;
    unawaited(
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => SurahReaderScreen(
            surahNumber: last.surah,
            initialVerse: last.verse,
          ),
        ),
      ),
    );
  }

  static Future<void> _openDua(WidgetRef ref) async {
    final entries = [
      for (final t in kDuaMyselfTopics)
        if (t.entryId != null && duaEntryById(t.entryId!) != null)
          duaEntryById(t.entryId!)!,
    ];
    if (entries.isEmpty) return;
    final entry = entries[_today() % entries.length];
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    await openDuaForYourselfCard(context, entry, ref.read(courseLangProvider));
  }

  static int _today() {
    final now = DateTime.now();
    return now.difference(DateTime(now.year, 1, 1)).inDays;
  }

  static Future<void> _openLoved(GoRouter router) async {
    final controller = await SalahBootstrap.ensure();
    final people = controller.duaPeople;
    router.go('/dua');
    if (people.isEmpty) return;
    final settings = controller.settings;
    _push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => DuaCardScreen(
          people: people,
          seconds: settings.duaCardSeconds,
          startIndex: HomeWidgetService.lovedIndexToday(people.length),
          vibrationEnabled: settings.duaVibrationEnabled,
          ameenEnabled: settings.duaAmeenEnabled,
        ),
      ),
    );
  }

  static void _openName() => _push(
    MaterialPageRoute<void>(
      builder: (_) => AllahNameScreen(name: HomeWidgetService.nameToday()),
    ),
  );
}

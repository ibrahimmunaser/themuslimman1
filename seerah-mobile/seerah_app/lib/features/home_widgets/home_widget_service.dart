import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/data/parts_data.dart';
import '../../core/premium/premium_access.dart';
import '../../core/providers/progress_provider.dart' show ProgressState;
import '../../core/theme/app_colors.dart';
import '../../l10n/quran_strings.dart';
import '../../l10n/salah_phrases.dart';
import '../dua_library/models/dua_library_models.dart';
import '../dua_library/data/allah_name_readings.dart';
import '../dua_library/data/allah_names.dart';
import '../dua_library/data/dua_citation.dart';
import '../dua_library/data/dua_entries.dart';
import '../dua_library/data/dua_myself_topics.dart';
import '../dua_library/data/tasbeeh_dhikr.dart';
import '../dua_library/providers/tasbeeh_provider.dart';
import '../salah/salah_section.dart' show SalahBootstrap;
import '../salah/screens/dua_card_screen.dart' show duaRelationLabel;
import '../salah/services/quran_progress_service.dart';
import '../salah/utils/formatting.dart';
import '../salah/utils/quran_l10n.dart' show surahNameFor;
import 'home_widget_strings.dart';

/// Pref key: hide loved ones' names on the home-screen widget.
const kHideLovedNamesOnWidgetKey = 'widget_hide_loved_names_v1';

/// The seven home-screen widgets.
///
/// The app works out what each one says (in the chosen language, theme and
/// progress) and saves plain strings where the phone's widget code can read
/// them: SharedPreferences on Android, the App Group on iPhone. Nothing
/// leaves the phone.
///
/// Keys: `hw_bg`, `hw_card`, `hw_accent`, `hw_text`, `hw_muted` (colors as
/// AARRGGBB hex), then per widget `hw_<kind>_label`, `_title`, `_sub`,
/// `_foot`. The prayer widget also gets `hw_prayer_json`, a list of coming
/// prayer times, so the phone can count down to the right one by itself.
/// The Seerah widget gets `hw_seerah_progress` (0 to 1).
class HomeWidgetService {
  HomeWidgetService._();

  static const appGroup = 'group.com.themuslimman.seerah';
  static const urlScheme = 'seerahwidget';

  /// widget kind -> (Android provider class, iPhone widget kind)
  static const _widgets = <String, (String, String)>{
    'prayer': ('PrayerWidgetProvider', 'SeerahPrayerWidget'),
    'quran': ('QuranWidgetProvider', 'SeerahQuranWidget'),
    'dua': ('DuaWidgetProvider', 'SeerahDuaWidget'),
    'loved': ('LovedWidgetProvider', 'SeerahLovedWidget'),
    'name': ('NameWidgetProvider', 'SeerahNameWidget'),
    'seerah': ('SeerahWidgetProvider', 'SeerahSeerahWidget'),
    'tasbeeh': ('TasbeehWidgetProvider', 'SeerahTasbeehWidget'),
  };

  static const _androidPackage = 'com.themuslimman.seerah.widgets';

  static Future<void> Function()? _runner;
  static Timer? _debounce;
  static bool _groupSet = false;

  static bool get _supported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// The app registers how to gather its current language and progress.
  static void register(Future<void> Function() runner) => _runner = runner;

  /// Refreshes the widgets soon. Many calls close together become one.
  static void requestSync({Duration delay = const Duration(seconds: 1)}) {
    if (!_supported) return;
    _debounce?.cancel();
    if (delay == Duration.zero) {
      // Leaving the app: no time to wait.
      final run = _runner;
      if (run != null) unawaited(run());
      return;
    }
    _debounce = Timer(delay, () {
      final run = _runner;
      if (run != null) unawaited(run());
    });
  }

  static String _hex(Color c) =>
      c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();

  static int _dayOfYear(DateTime d) =>
      d.difference(DateTime(d.year, 1, 1)).inDays;

  /// The line under the Arabic. A short translation is shown whole. A long
  /// one, such as the Ibrahim salawat, uses the entry's own short title so
  /// the widget does not stop in the middle of a sentence.
  static String _tasbeehMeaning(DuaEntry entry, String lang) {
    final line = entry
        .displayTitle(lang)
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    if (line.length <= 100) return line;
    final short = entry.title.trim();
    if (short.isNotEmpty) return short;
    return _clip(line, 100);
  }

  static String _clip(String text, int max) {
    final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t.length <= max) return t;
    return '${t.substring(0, max - 1).trimRight()}\u2026';
  }

  /// Works out every widget and pushes it to the phone.
  static Future<void> sync({
    required String lang,
    ProgressState? progress,
  }) async {
    if (!_supported) return;
    try {
      if (!_groupSet && Platform.isIOS) {
        await HomeWidget.setAppGroupId(appGroup);
        _groupSet = true;
      }
      final data = <String, String>{
        'hw_bg': _hex(AppColors.surface),
        'hw_card': _hex(AppColors.card),
        'hw_accent': _hex(AppColors.gold),
        'hw_text': _hex(AppColors.textPrimary),
        'hw_muted': _hex(AppColors.textSecondary),
        'hw_rtl': (lang == 'ar' || lang == 'ur' || lang == 'fa') ? '1' : '0',
      };
      await _prayer(lang, data);
      await _quran(lang, data);
      _dua(lang, data);
      await _loved(lang, data);
      _name(lang, data);
      _seerah(lang, progress, data);
      await _tasbeeh(lang, data);
      // Counting from the tasbeeh widget is Premium. Without it the widget
      // opens the app instead.
      data['hw_premium'] =
          premiumFromPrefs(await SharedPreferences.getInstance()) ? '1' : '0';

      for (final entry in data.entries) {
        await HomeWidget.saveWidgetData<String>(entry.key, entry.value);
      }
      for (final w in _widgets.values) {
        await HomeWidget.updateWidget(
          qualifiedAndroidName: '$_androidPackage.${w.$1}',
          iOSName: w.$2,
        );
      }
    } catch (e, st) {
      debugPrint('[HomeWidget] sync failed: $e\n$st');
    }
  }

  // ----------------------------------------------------------------- prayer

  static Future<void> _prayer(String lang, Map<String, String> out) async {
    out['hw_prayer_label'] = hw(lang, 'nextPrayer');
    out['hw_prayer_empty'] = hw(lang, 'setLocation');
    out['hw_prayer_stale'] = hw(lang, 'openApp');
    out['hw_prayer_json'] = '[]';
    try {
      final controller = await SalahBootstrap.ensure();
      final settings = controller.settings;
      if (!settings.hasLocation || settings.timezone == null) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      final list = <Map<String, Object>>[];
      for (final day in controller.prayerTimeService.calculateRange(
        settings,
        days: 4,
      )) {
        for (final e in day.orderedEntries) {
          final t = e.value.millisecondsSinceEpoch;
          if (t < now - 60 * 60 * 1000) continue;
          list.add({
            'n': translateSalah(lang, e.key.displayName),
            't': t,
            'l': formatTime(e.value),
          });
        }
      }
      out['hw_prayer_json'] = jsonEncode(list);
    } catch (e) {
      debugPrint('[HomeWidget] prayer data failed: $e');
    }
  }

  // ------------------------------------------------------------------ quran

  static Future<void> _quran(String lang, Map<String, String> out) async {
    final last = await QuranProgressService.instance.getLastRead();
    if (last == null) {
      out['hw_quran_label'] = tq(lang, 'continueReading');
      out['hw_quran_title'] = hw(lang, 'startReading');
      out['hw_quran_sub'] = surahNameFor(1, lang, 'Al-Fatihah');
      out['hw_quran_foot'] = '';
      return;
    }
    out['hw_quran_label'] = tq(lang, 'continueReading');
    out['hw_quran_title'] = surahNameFor(last.surah, lang, last.surahName);
    out['hw_quran_sub'] = '${hw(lang, 'verse')} ${last.verse}';
    out['hw_quran_foot'] = '';
  }

  // -------------------------------------------------------------------- dua

  static void _dua(String lang, Map<String, String> out) {
    final entries = [
      for (final t in kDuaMyselfTopics)
        if (t.entryId != null && duaEntryById(t.entryId!) != null)
          duaEntryById(t.entryId!)!,
    ];
    out['hw_dua_label'] = hw(lang, 'duaToday');
    if (entries.isEmpty) {
      out['hw_dua_title'] = '';
      out['hw_dua_sub'] = '';
      out['hw_dua_foot'] = '';
      return;
    }
    final entry = entries[_dayOfYear(DateTime.now()) % entries.length];
    final shown = entry.textFor(lang);
    out['hw_dua_title'] = _clip(entry.arabic, 70);
    out['hw_dua_sub'] = _clip(shown.text.translation, 110);
    out['hw_dua_foot'] = localizeDuaSource(lang, entry.source);
  }

  // ------------------------------------------------------------------ loved

  static Future<void> _loved(String lang, Map<String, String> out) async {
    out['hw_loved_label'] = hw(lang, 'makeDuaFor');
    try {
      final controller = await SalahBootstrap.ensure();
      final people = controller.duaPeople;
      if (people.isEmpty) {
        out['hw_loved_title'] = hw(lang, 'addSomeone');
        out['hw_loved_sub'] = '';
        out['hw_loved_foot'] = '';
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      final hide = prefs.getBool(kHideLovedNamesOnWidgetKey) ?? false;
      final person = people[_dayOfYear(DateTime.now()) % people.length];
      final relation = duaRelationLabel(lang, person);
      // A mother or father is called by that relation, in the chosen language.
      final callsByRelation =
          person.relation.isParent || person.name.trim().isEmpty;
      out['hw_loved_title'] = hide
          ? hw(lang, 'someoneYouLove')
          : _clip(callsByRelation ? relation : person.displayName, 40);
      out['hw_loved_sub'] = (hide || callsByRelation) ? '' : relation;
      out['hw_loved_foot'] = hw(lang, 'tapToPray');
    } catch (e) {
      debugPrint('[HomeWidget] loved data failed: $e');
      out['hw_loved_title'] = hw(lang, 'addSomeone');
      out['hw_loved_sub'] = '';
      out['hw_loved_foot'] = '';
    }
  }

  /// The person the loved-one widget shows today, or null.
  static int lovedIndexToday(int count) =>
      count == 0 ? 0 : _dayOfYear(DateTime.now()) % count;

  // ------------------------------------------------------------------- name

  static AllahName nameToday() =>
      kAllahNames[_dayOfYear(DateTime.now()) % kAllahNames.length];

  static void _name(String lang, Map<String, String> out) {
    final name = nameToday();
    out['hw_name_label'] = hw(lang, 'nameOfAllah');
    out['hw_name_title'] = name.arabic;
    out['hw_name_sub'] = allahNameReading(lang, name);
    out['hw_name_foot'] = _clip(allahNameMeaning(lang, name), 90);
  }

  // ----------------------------------------------------------------- seerah

  /// The part to read next: the one last opened, or the one after it when
  /// that one is done.
  static int nextPart(ProgressState? progress) {
    final last = progress?.lastPartNumber;
    if (last == null) return 1;
    final next = (progress?.completedParts.contains(last) ?? false)
        ? last + 1
        : last;
    return next.clamp(1, PARTS.length);
  }

  static void _seerah(
    String lang,
    ProgressState? progress,
    Map<String, String> out,
  ) {
    final n = nextPart(progress);
    final part = PARTS[n - 1];
    final done = progress?.totalCompleted ?? 0;
    out['hw_seerah_label'] = hw(lang, 'dailySeerah');
    out['hw_seerah_title'] = _clip(part.localizedTitle(lang), 80);
    out['hw_seerah_sub'] = '${hw(lang, 'part')} $n / ${PARTS.length}';
    out['hw_seerah_foot'] = '$done / ${PARTS.length} ${hw(lang, 'completed')}';
    out['hw_seerah_progress'] = (done / PARTS.length).toStringAsFixed(3);
  }

  // ---------------------------------------------------------------- tasbeeh

  static Future<void> _tasbeeh(String lang, Map<String, String> out) async {
    var state = TasbeehState(dhikrId: kTasbeehDhikr.first.id);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('tasbeeh_counter_v1');
      if (raw != null) {
        state = TasbeehState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {
      // Unreadable saved data shows the first dhikr at zero.
    }
    // A tap on the widget itself may be newer than what the app saved. The
    // higher revision wins, so a refresh never undoes a count made there.
    try {
      final widgetRaw = await HomeWidget.getWidgetData<String>(
        'hw_tasbeeh_state',
      );
      if (widgetRaw != null && widgetRaw.isNotEmpty) {
        final fromWidget = TasbeehState.fromJson(
          jsonDecode(widgetRaw) as Map<String, dynamic>,
        );
        if (fromWidget.rev > state.rev) state = fromWidget;
      }
    } catch (_) {
      // No widget copy yet: the app's own count is used.
    }
    final repaired = repairTasbeeh(state);
    if (repaired.dhikrId != state.dhikrId ||
        repaired.counts.length != state.counts.length ||
        repaired.counts.entries.any(
          (entry) => state.counts[entry.key] != entry.value,
        )) {
      final now = DateTime.now().millisecondsSinceEpoch;
      state = repaired.copyWith(
        rev: now > state.rev ? now : state.rev + 1,
        loaded: true,
      );
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('tasbeeh_counter_v1', jsonEncode(state.toJson()));
      } catch (_) {
        // The widget still shows the repaired count for this refresh.
      }
    } else {
      state = repaired;
    }
    final dhikr = tasbeehDhikrById(state.dhikrId);
    final goal = state.goal;
    out['hw_tasbeeh_label'] = hw(lang, 'tasbeeh');
    out['hw_tasbeeh_title'] = dhikr.arabic.trim();
    out['hw_tasbeeh_sub'] = goal > 0
        ? '${state.count} / $goal'
        : '${state.count}';
    out['hw_tasbeeh_foot'] = _tasbeehMeaning(dhikr, lang);
    // The phone's widget code counts from this copy, so a tap on the
    // widget itself can move the number without opening the app.
    out['hw_tasbeeh_state'] = jsonEncode({
      'rev': state.rev,
      'dhikrId': state.dhikrId,
      'order': [for (final entry in kTasbeehDhikr) entry.id],
      'counts': state.counts,
      'goals': {
        for (final entry in kTasbeehDhikr) entry.id: state.goalFor(entry.id),
      },
      'rounds': state.rounds,
      'arabic': {
        for (final entry in kTasbeehDhikr) entry.id: entry.arabic.trim(),
      },
      'foot': {
        for (final entry in kTasbeehDhikr)
          entry.id: _tasbeehMeaning(entry, lang),
      },
    });
  }
}

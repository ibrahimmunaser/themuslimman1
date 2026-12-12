import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as raw;
import 'package:seerah_app/core/widgets/localized_text.dart';
import '../../iman_heart/iman_heart_widgets.dart';
import '../utils/quran_l10n.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_alert_mode.dart';
import '../models/salah_prayer.dart';
import '../services/location_service.dart';
import '../state/app_controller.dart';
import '../utils/app_strings.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../tour/app_tour.dart';
import '../../../l10n/course_numbers.dart';
import '../../../l10n/salah_phrases.dart';
import '../../../l10n/app_strings.dart';
import '../utils/formatting.dart';
import 'hijri_calendar_screen.dart';
import '../widgets/location_feedback.dart';
import '../widgets/place_text.dart';
import '../widgets/prayer_times_list.dart';
import 'manual_location_screen.dart';
import 'mosques_screen.dart';
import 'qibla_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _guidanceFlowStarted = false;

  /// One-time onboarding guidance shown after initialization: first the
  /// Android full-screen intent explanation (only on Android versions that
  /// actually require the special permission), then (on aggressive OEMs)
  /// the battery reliability tips.
  Future<void> _runOnboardingGuidance(AppController controller) async {
    // The spotlight tour owns the first session. Permission dialogs wait
    // until that tour has been finished or skipped.
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(AppConstants.keyAppTourSeen) ?? false)) return;

    final needsFsiGuidance = await controller.needsFullScreenGuidance();
    if (needsFsiGuidance && mounted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text(AppStrings.fullScreenGuidanceTitle),
          content: const Text(AppStrings.fullScreenGuidanceBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (proceed == true) {
        await controller.acceptFullScreenGuidance();
      } else {
        await controller.dismissFullScreenGuidance();
      }
    }

    final needsOverlayGuidance = await controller.needsOverlayGuidance();
    if (needsOverlayGuidance && mounted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Make prayer alerts pop up automatically'),
          content: const Text(
            'Right now, "Allah is calling" only shows as a notification '
            'you have to tap when a prayer enters — unless your phone is '
            'locked. Turning on "Display over other apps" makes it pop '
            'up by itself every time, no tap needed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Turn on'),
            ),
          ],
        ),
      );
      if (proceed == true) {
        await controller.acceptOverlayGuidance();
      } else {
        await controller.dismissOverlayGuidance();
      }
    }

    final manufacturer = await controller.pendingBatteryGuidance();
    if (manufacturer != null && mounted) {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.battery_alert_outlined, color: AppColors.gold),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.batteryGuidanceTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(AppStrings.batteryGuidanceBody),
                const SizedBox(height: 8),
                Text(
                  '$manufacturer devices may silence scheduled reminders to '
                  'save battery. Look for "Battery" or "Background activity" '
                  'in this app\'s system settings and remove restrictions.',
                  style: TextStyle(fontSize: 13, color: _readableMuted()),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Got it'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          LocationService().openAppSettings();
                        },
                        child: const Text('Open settings'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await controller.markBatteryGuidanceShown();
    }

    final needsAlarmKitGuidance = await controller.needsAlarmKitGuidance();
    if (needsAlarmKitGuidance && mounted) {
      // Apple Guideline 5.1.1(iv): a custom pre-permission message must
      // always lead into the real system permission request — no button
      // wording that implies the permission is already granted (like "Turn
      // On"), and no way to dismiss the message without being taken to the
      // actual prompt. So this is a single non-dismissible "Continue" button
      // rather than a Turn On / Not Now choice; declining now still works
      // fine via the system dialog's own "Don't Allow", and the persistent
      // _AlarmKitBanner below offers another chance later regardless.
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text(AppStrings.alarmKitGuidanceTitle),
          content: const Text(AppStrings.alarmKitGuidanceBody),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      await controller.acceptAlarmKitGuidance();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();

    if (controller.initialized && !_guidanceFlowStarted) {
      _guidanceFlowStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _runOnboardingGuidance(controller);
      });
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          AppStrings.homeTitle,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          const ImanHeartButton(),
          KeyedSubtree(
            key: AppTourTargets.settings,
            child: IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: sl(context, 'Settings'),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ),
        ],
      ),
      body: !controller.initialized
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                // Phones: both cards span the screen. Tablets and foldables
                // keep a centered column so the cards don't stretch edge
                // to edge. Height never scales the width.
                final wide = constraints.maxWidth > 640;
                final columnWidth = wide ? 560.0 : constraints.maxWidth;
                // Landscape and split-screen are shorter than the stacked
                // card. Let that page scroll instead of painting an overflow
                // stripe across the countdown.
                final short = constraints.maxHeight < 420;
                return RefreshIndicator(
                  onRefresh: controller.recalculateAndReschedule,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          height: short ? null : constraints.maxHeight,
                          width: columnWidth,
                          child: _HomeBody(
                            height: constraints.maxHeight,
                            width: columnWidth,
                            compact: short,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// 1 on a phone tall enough for the full layout, 0 on the shortest
/// phones. Spacing eases between those; card width does not change.
double _roomFor(double height) => ((height - 440) / 160).clamp(0.0, 1.0);

double _lerp(double room, double tight, double roomy) =>
    tight + (roomy - tight) * room;

/// Cycles one prayer's alert. A full-screen choice with the takeover
/// permission off, or any sound with notifications off, explains that and
/// opens Settings on the permission. The row keeps the choice either way.
Future<void> _cycleAlert(
  BuildContext context,
  AppController controller,
  String key,
) async {
  final next = controller.settings.withCycledAlert(key);
  final mode = next.alertFor(key);
  // Show this before saving. Saving reschedules every reminder and that
  // wait was what held the message back.
  _showAlertMeaning(key, mode);
  await controller.updateSettings(next);
  if (!context.mounted) return;
  final needsScreen = mode.usesFullScreen && !_takeoverReady(controller);
  final needsNotify =
      mode != PrayerAlertMode.silent && !controller.notificationsPermitted;
  if (!needsScreen && !needsNotify) return;
  final open = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        needsScreen ? 'Turn on full screen' : 'Turn on notifications',
      ),
      content: Text(
        needsScreen
            ? 'This prayer is set to a full-screen reminder. Turn on '
                  'full-screen takeover in Settings, or it will only show '
                  'as a notification.'
            : 'This prayer is set to make a sound. Turn on notifications '
                  'in Settings, or it will stay quiet.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Not now'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Open Settings'),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  if (open == true) {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          anchor: needsScreen
              ? SettingsAnchor.fullScreen
              : SettingsAnchor.notifications,
        ),
      ),
    );
    return;
  }
  _showAlertMeaning(key, mode);
}

bool _takeoverReady(AppController controller) {
  if (kIsWeb) return true;
  if (defaultTargetPlatform == TargetPlatform.android) {
    return !controller.shouldShowCallScreenOverlayBanner &&
        !controller.shouldShowFullScreenIntentBanner;
  }
  if (controller.alarmKitAvailable) return controller.alarmKitAuthorized;
  return true;
}

ValueNotifier<String?> alertMeaningMessage = ValueNotifier<String?>(null);
Timer? _alertMeaningTimer;

void _showAlertMeaning(String key, PrayerAlertMode mode) {
  final name = switch (key) {
    'duha' => 'Duha',
    'qiyam' => 'Qiyam',
    _ => SalahPrayer.fromName(key)?.displayName ?? key,
  };
  final meaning = mode.summary
      .split(' + ')
      .map((part) => translateSalah(salahLang, part))
      .join(' + ');
  final text = '${translateSalah(salahLang, name)}: $meaning';
  alertMeaningMessage.value = text;
  _alertMeaningTimer?.cancel();
  _alertMeaningTimer = Timer(const Duration(seconds: 4), () {
    if (alertMeaningMessage.value == text) {
      alertMeaningMessage.value = null;
    }
  });
}

/// Date, next-prayer card, and today's list, each stretched to [width].
class _HomeBody extends StatelessWidget {
  final double height;
  final double width;
  final bool compact;

  const _HomeBody({
    required this.height,
    required this.width,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final room = _roomFor(height);
    final gap = _lerp(room, 8, 16);
    final gutter = width < 360 ? 8.0 : 12.0;
    final safe = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter + safe.left,
        _lerp(room, 6, 12),
        gutter + safe.right,
        _lerp(room, 6, 12),
      ),
      child: Column(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HijriDateLine(controller: controller),
          SizedBox(height: _lerp(room, 4, 10)),
          if (controller.shouldShowAlarmKitBanner) ...[
            _AlarmKitBanner(controller: controller),
            SizedBox(height: gap),
          ],
          if (controller.shouldShowCallScreenOverlayBanner) ...[
            _CallScreenOverlayBanner(controller: controller),
            SizedBox(height: gap),
          ],
          if (controller.shouldShowFullScreenIntentBanner) ...[
            _FullScreenIntentBanner(controller: controller),
            SizedBox(height: gap),
          ],
          KeyedSubtree(
            key: AppTourTargets.nextPrayer,
            child: _NextPrayerCard(
              controller: controller,
              room: room,
              compact: compact,
            ),
          ),
          SizedBox(height: gap),
          if (controller.today != null)
            compact
                ? _TodayCard(controller: controller, room: room, compact: true)
                : Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: _TodayCard(controller: controller, room: room),
                    ),
                  )
          else
            _LocationNeededCard(controller: controller),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final AppController controller;
  final double room;
  final bool compact;

  const _TodayCard({
    required this.controller,
    required this.room,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = !compact && constraints.maxHeight.isFinite;
        final rowCount = controller.voluntaryTimes == null ? 5 : 7;
        // Chrome above the rows: card padding, the Today header, and the gap.
        // The header row is as tall as its IconButton (48), and the card and
        // gap padding both ease with [room]. A fixed 72 was 6px short on a
        // tall phone and painted the overflow stripe across the Qiyam row.
        final chrome = _lerp(room, 8, 14) + 48 + _lerp(room, 4, 8) + 8;
        final listSpace = bounded
            ? (constraints.maxHeight - chrome).clamp(0.0, 10000.0)
            : rowCount * 52.0;
        final perRow = rowCount == 0 ? 52.0 : listSpace / rowCount;
        // Cap a tall screen so the rows stay a normal height and the card
        // ends under the last prayer instead of leaving an empty box.
        final slot = bounded ? (perRow > 52 ? 52.0 : perRow) : null;
        return Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.gold, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, _lerp(room, 8, 14), 12, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: ValueListenableBuilder<String?>(
                        valueListenable: alertMeaningMessage,
                        builder: (context, message, _) {
                          if (message == null) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF6D8),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: raw.Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF1A1206),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: t(salahLang, 'mosquesNearby'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MosquesScreen(),
                        ),
                      ),
                      icon: Icon(Icons.mosque, color: AppColors.gold),
                    ),
                    KeyedSubtree(
                      key: AppTourTargets.qibla,
                      child: Material(
                        color: AppColors.gold,
                        elevation: 2,
                        shadowColor: const Color(0x66000000),
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const QiblaScreen(),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(20),
                          splashColor: AppColors.onGold.withValues(alpha: 0.24),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.explore,
                                  size: 18,
                                  color: AppColors.onGold,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Qibla',
                                  style: TextStyle(
                                    color: AppColors.onGold,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: _lerp(room, 4, 8)),
                KeyedSubtree(
                  key: AppTourTargets.prayers,
                  child: PrayerTimesList(
                    day: controller.today!,
                    highlighted: _highlightOnSchedule(
                      controller.nextPrayer,
                      controller.today!.date,
                    ),
                    voluntaryTimes: controller.voluntaryTimes,
                    now: controller.nowInUserZone(),
                    settings: controller.settings,
                    onCycleAlert: (key) =>
                        _cycleAlert(context, controller, key),
                    slotHeight: slot,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Hijri (Islamic) date alongside the Gregorian date, computed in the
/// user's prayer timezone so the day flips at the right local midnight.
/// The user's Hijri adjustment (±2 days, for local moon sighting) applies
/// only to this display — never to salah calculations.
class _HijriDateLine extends StatelessWidget {
  final AppController controller;

  const _HijriDateLine({required this.controller});

  @override
  Widget build(BuildContext context) {
    final now = controller.nowInUserZone();
    final hijri = HijriCalendar.fromDate(
      now.add(Duration(days: controller.settings.hijriAdjustmentDays)),
    );
    final month = t(salahLang, 'hijriMonth${hijri.hMonth}');
    return InkWell(
      key: const ValueKey('hijri-date-line'),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const HijriCalendarScreen())),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${hijri.hDay} $month ${hijri.hYear} AH'
          '  •  ${formatDate(now)}',
          maxLines: 1,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.gold,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

/// The upcoming prayer, when it falls on the day [scheduleDay] shows.
SalahPrayer? _highlightOnSchedule(
  MapEntry<SalahPrayer, DateTime>? next,
  DateTime scheduleDay,
) {
  if (next == null) return null;
  final time = next.value;
  final sameDay =
      time.year == scheduleDay.year &&
      time.month == scheduleDay.month &&
      time.day == scheduleDay.day;
  return sameDay ? next.key : null;
}

class _NextPrayerCard extends StatelessWidget {
  final AppController controller;
  final double room;
  final bool compact;

  const _NextPrayerCard({
    required this.controller,
    this.room = 1,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final next = controller.nextPrayer;

    final today = controller.today?.date;
    final isTomorrow =
        next != null &&
        today != null &&
        (next.value.year != today.year ||
            next.value.month != today.month ||
            next.value.day != today.day);
    final nameStyle = TextStyle(
      color: AppColors.textPrimary,
      fontSize: compact ? 22 : _lerp(room, 24, 32),
      fontWeight: FontWeight.w700,
      height: 1.1,
    );
    final padV = compact ? 8.0 : _lerp(room, 8, 14);
    final location = controller.settings.locationLabel;

    return Container(
      padding: EdgeInsets.fromLTRB(20, padV, 20, padV),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold, width: 1),
      ),
      child: next == null
          ? Text(
              'Prayer times unavailable.\nPlease set your location.',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
              textAlign: TextAlign.center,
            )
          : compact
          ? Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Next Prayer',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 12,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (isTomorrow) ...[
                            Text('Tomorrow', style: nameStyle),
                            Text(' · ', style: nameStyle),
                          ],
                          Text(next.key.displayName, style: nameStyle),
                        ],
                      ),
                      Text(
                        formatTime(next.value),
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (location != null) ...[
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: PlaceText(
                            location,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _CountdownRing(
                  controller: controller,
                  target: next.value,
                  diameter: 52,
                ),
              ],
            )
          : Column(
              children: [
                Text(
                  'Next Prayer',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 13,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                // "Tomorrow · Fajr" when the upcoming time is not on
                // today's list, so 6:16 AM is not read as today's Fajr.
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (isTomorrow) ...[
                      Text('Tomorrow', style: nameStyle),
                      Text(' · ', style: nameStyle),
                    ],
                    Text(next.key.displayName, style: nameStyle),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  formatTime(next.value),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: _lerp(room, 17, 20),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: _lerp(room, 4, 8)),
                _CountdownRing(
                  controller: controller,
                  target: next.value,
                  diameter: _lerp(room, 40, 58),
                ),
                if (controller.settings.locationLabel != null) ...[
                  SizedBox(height: _lerp(room, 4, 8)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: PlaceText(
                      controller.settings.locationLabel!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

/// Compact ring under the prayer name. Full at the previous prayer, empty
/// as the next one arrives. Ticks once a second and catches up on resume;
/// the arc is a fixed sweep, never a spinning indicator.
class _CountdownRing extends StatefulWidget {
  final AppController controller;
  final DateTime target;
  final double diameter;

  const _CountdownRing({
    required this.controller,
    required this.target,
    this.diameter = 58,
  });

  @override
  State<_CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<_CountdownRing>
    with WidgetsBindingObserver {
  Timer? _ticker;
  DateTime? _windowStart;
  DateTime? _windowStartFor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant _CountdownRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _windowStart = null;
      _windowStartFor = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
    if (!widget.target.isAfter(widget.controller.nowInUserZone())) {
      widget.controller.refreshNextPrayer();
    }
  }

  /// Start of this window: the prayer before [target]. Cached for the
  /// life of that target so the ring does not recompute times every second.
  DateTime? get _previous {
    if (_windowStartFor == widget.target && _windowStart != null) {
      return _windowStart;
    }
    final found = widget.controller.prayerTimeService.previousPrayer(
      widget.controller.settings,
      before: widget.target,
    );
    _windowStart = found?.value;
    _windowStartFor = widget.target;
    return _windowStart;
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.controller.nowInUserZone();
    final remaining = widget.target.difference(now);
    final previous = _previous;
    final fraction = previous == null
        ? (remaining.isNegative ? 0.0 : 1.0)
        : countdownRingFraction(
            now: now,
            previous: previous,
            next: widget.target,
          );
    return Column(
      children: [
        SizedBox(
          width: widget.diameter,
          height: widget.diameter,
          child: CustomPaint(
            painter: _RingPainter(
              fraction: fraction,
              color: AppColors.gold,
              track: AppColors.gold.withValues(alpha: 0.22),
            ),
            // Shrinks to fit the ring: two lines of large or tall (Chinese)
            // text overflowed the 58px circle by 2px at 160% text size.
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _RingTimeLabel(remaining),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'remaining',
          style: TextStyle(
            color: _readableMuted(),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Hours over minutes, each on its own centered line: "7h" then "37m".
/// Under an hour there is only the minutes (or seconds) line.
///
/// Latin languages keep the short "h" / "m" / "s" so the circle stays
/// narrow. Arabic and the other non-Latin languages use their own marks
/// and digits, so the circle reads "١٧د" instead of "17m".
/// Secondary text that stays readable in every theme. The grey the screen
/// used (and the theme's muted text colour) measured 3.1 to 4.2 : 1 against
/// the card in most themes, below the 4.5 : 1 that small text needs.
Color _readableMuted() =>
    Color.lerp(AppColors.textMuted, AppColors.textPrimary, 0.5)!;

class _RingTimeLabel extends StatelessWidget {
  final Duration remaining;

  const _RingTimeLabel(this.remaining);

  static const _marks = <String, Map<String, String>>{
    'ar': {'h': 'س', 'm': 'د', 's': 'ث'},
    'fr': {'h': 'h', 'm': 'min', 's': 's'},
    'es': {'h': 'h', 'm': 'min', 's': 's'},
    'de': {'h': 'Std', 'm': 'Min', 's': 's'},
    'tr': {'h': 'sa', 'm': 'dk', 's': 'sn'},
    'ur': {'h': 'گھ', 'm': 'م', 's': 'س'},
    'id': {'h': 'j', 'm': 'mnt', 's': 'dtk'},
    'ms': {'h': 'j', 'm': 'min', 's': 's'},
    'hi': {'h': 'घं', 'm': 'मि', 's': 'से'},
    'bn': {'h': 'ঘ', 'm': 'মি', 's': 'সে'},
    'fa': {'h': 'س', 'm': 'د', 's': 'ث'},
    'ru': {'h': 'ч', 'm': 'мин', 's': 'с'},
    'zh': {'h': '时', 'm': '分', 's': '秒'},
    'sw': {'h': 'saa', 'm': 'dak', 's': 'sek'},
  };

  String _line(String lang, int n, String unit) {
    final mark = _marks[lang]?[unit] ?? unit;
    return localizeNumerals(lang, '$n$mark');
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: AppColors.textPrimary,
      fontSize: 12,
      height: 1.05,
      fontWeight: FontWeight.w700,
    );
    if (remaining.isNegative) {
      return Text('now', textAlign: TextAlign.center, style: style);
    }
    final lang = quranLang(context);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    final lines = hours > 0
        ? [_line(lang, hours, 'h'), _line(lang, minutes, 'm')]
        : minutes > 0
        ? [_line(lang, minutes, 'm')]
        : [_line(lang, remaining.inSeconds, 's')];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in lines)
          raw.Text(line, textAlign: TextAlign.center, style: style),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color track;

  const _RingPainter({
    required this.fraction,
    required this.color,
    required this.track,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.5;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    final sweep = fraction.clamp(0.0, 1.0) * math.pi * 2;
    if (sweep <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track;
}

/// Persistent (non-dismissible) nudge shown on Home while iOS AlarmKit
/// ("Prayer Alarms") is available on this device but not yet authorized.
/// Deliberately more prominent than a one-time dialog: this is the closest
/// this app can get to a lock-screen call-style alert on iOS, and it is
/// easy to miss or postpone forever if it only appears once at first launch.
class _AlarmKitBanner extends StatelessWidget {
  final AppController controller;

  const _AlarmKitBanner({required this.controller});

  @override
  Widget build(BuildContext context) {
    final denied = controller.alarmKitAuthStatus == 'denied';
    return Card(
      color: Colors.orange.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.orange.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.alarm_off_outlined, color: Colors.orange.shade800),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    denied
                        ? AppStrings.alarmKitBannerTitleDenied
                        : AppStrings.alarmKitBannerTitleOff,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Colors.orange.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    denied
                        ? AppStrings.alarmKitBannerBodyDenied
                        : AppStrings.alarmKitBannerBodyOff,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        // White on orange.shade800 measured 3.1 : 1; this is 5.4 : 1.
                        backgroundColor: const Color(0xFFB84500),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        if (denied) {
                          await controller.openAlarmKitSettings();
                          return;
                        }
                        final status = await controller
                            .requestAlarmKitPermission();
                        if (!context.mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              status == 'authorized'
                                  ? 'Prayer Alarms enabled.'
                                  : 'Prayer Alarms not enabled.',
                            ),
                          ),
                        );
                      },
                      child: Text(denied ? 'Open Settings' : 'Enable'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Persistent (non-dismissible) nudge shown on Home (Android) when
/// "Display over other apps" isn't granted. Without it, Android only
/// auto-presents the full-screen "Allah is calling" call UI while the
/// device is locked — otherwise it silently downgrades to a heads-up
/// notification the user has to tap, which looks exactly like a bug.
/// Surfacing it here, not just in Settings, is deliberate: it's otherwise
/// invisible until the moment a prayer enters and it doesn't work.
class _CallScreenOverlayBanner extends StatelessWidget {
  final AppController controller;

  const _CallScreenOverlayBanner({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.orange.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.phone_in_talk_outlined, color: Colors.orange.shade800),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'One more step for prayer alerts',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Colors.orange.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Without "Display over other apps", the call screen only '
                    'pops up by itself while your phone is locked — otherwise '
                    'it\'s just a notification you have to tap. Grant it so '
                    '"Allah is calling" always shows automatically.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        // White on orange.shade800 measured 3.1 : 1; this is 5.4 : 1.
                        backgroundColor: const Color(0xFFB84500),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        await controller.requestCallScreenOverlayPermission();
                        await controller.refreshReliableCallScreenPermission();
                      },
                      child: const Text('Enable'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Android 14+ "Full screen notifications" is a different switch from
/// "Display over other apps". While it is off, a reminder can only appear
/// as a banner at the top of the screen.
class _FullScreenIntentBanner extends StatelessWidget {
  final AppController controller;

  const _FullScreenIntentBanner({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.orange.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.fullscreen, color: Colors.orange.shade800),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Full-screen reminders are off',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Colors.orange.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Android is only allowing a banner at the top of the '
                    'screen. Turn on full-screen notifications so the call '
                    'screen can open by itself.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        // White on orange.shade800 measured 3.1 : 1; this is 5.4 : 1.
                        backgroundColor: const Color(0xFFB84500),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: controller.requestFullScreenIntentPermission,
                      child: const Text('Turn on'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationNeededCard extends StatelessWidget {
  final AppController controller;

  const _LocationNeededCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.location_on_outlined, size: 40, color: AppColors.gold),
            const SizedBox(height: 12),
            const Text(
              AppStrings.useLocationPrompt,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Prayer times are calculated from your coordinates, so the '
              'closer the location, the more accurate the times.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: _readableMuted()),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                final status = await controller.useCurrentLocation();
                if (!context.mounted) return;
                showLocationStatusFeedback(context, status);
              },
              icon: const Icon(Icons.my_location),
              label: const Text('Use current location'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ManualLocationScreen()),
              ),
              icon: const Icon(Icons.search, size: 18),
              label: const Text(AppStrings.searchYourCity),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ManualLocationScreen(initialTab: 1),
                ),
              ),
              child: const Text(AppStrings.enterCoordinatesManually),
            ),
          ],
        ),
      ),
    );
  }
}

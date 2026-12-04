import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as material;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:provider/provider.dart';

import '../navigation.dart';
import '../services/athan_player.dart';
import '../services/beep_player.dart';
import '../models/prayer_alert_mode.dart';
import '../models/prayer_day_times.dart';
import '../models/prayer_settings.dart';
import '../models/salah_prayer.dart';
import '../models/scheduled_reminder.dart';
import '../state/app_controller.dart';
import '../utils/app_strings.dart';
import '../utils/quran_fonts.dart';
import '../utils/quran_l10n.dart';
import '../utils/athan_sound_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/formatting.dart';
import '../utils/system_ui.dart';
import '../widgets/location_feedback.dart';
import '../widgets/place_text.dart';
import 'app_guard_screen.dart';
import 'incoming_salah_screen.dart';
import 'manual_location_screen.dart';
import 'privacy_policy_screen.dart';

String _alarmKitSubtitle(String alarmKitAuthStatus) {
  switch (alarmKitAuthStatus) {
    case 'authorized':
      return 'Prominent prayer alarms are enabled';
    case 'denied':
      return 'Permission denied — tap Open Settings below';
    case 'notDetermined':
      return 'Tap to allow prominent prayer alarms (iOS 26+)';
    default:
      return 'AlarmKit unavailable on this device';
  }
}

/// Where to scroll when Settings is opened from a prayer-row permission
/// prompt.
enum SettingsAnchor { notifications, fullScreen }

class SettingsScreen extends StatefulWidget {
  final SettingsAnchor? anchor;

  const SettingsScreen({super.key, this.anchor});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with RouteAware {
  final ScrollController _scrollController = ScrollController();
  final _athanPreview = AthanPlayer();
  final _notificationsKey = GlobalKey();
  final _fullScreenKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final anchor = widget.anchor;
    if (anchor == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = anchor == SettingsAnchor.notifications
          ? _notificationsKey
          : _fullScreenKey;
      final target = key.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 300),
        alignment: 0.2,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      salahRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    salahRouteObserver.unsubscribe(this);
    _scrollController.dispose();
    unawaited(_athanPreview.dispose());
    super.dispose();
  }

  @override
  void didPopNext() {
    // Returning from Preview reminder (or any pushed route): force chrome
    // back so ListView insets stay stable while scrolling.
    restoreAppSystemUi();
  }

  @override
  Widget build(BuildContext context) {
    // Scoped selects instead of context.watch<AppController>(): this screen
    // used to rebuild its entire ~900-line ListView on every single
    // notifyListeners() call anywhere in the app (location refresh, AlarmKit
    // polling, prayer-watch ticks, guard toggles elsewhere, etc.), even when
    // none of those changes touched anything this screen renders. If one of
    // those unrelated rebuilds landed while the user's finger was mid-drag,
    // the whole children list got reconstructed and could visibly reflow —
    // this was the root cause of "scroll up slowly, it glitches back down".
    // Selecting only the specific fields actually read below means this
    // screen now only rebuilds when one of them truly changes.
    final controller = context.read<AppController>();
    final settings = context.select<AppController, PrayerSettings>(
      (c) => c.settings,
    );
    final notificationsPermitted = context.select<AppController, bool>(
      (c) => c.notificationsPermitted,
    );
    final alarmKitAvailable = context.select<AppController, bool>(
      (c) => c.alarmKitAvailable,
    );
    final alarmKitAuthorized = context.select<AppController, bool>(
      (c) => c.alarmKitAuthorized,
    );
    final alarmKitAuthStatus = context.select<AppController, String>(
      (c) => c.alarmKitAuthStatus,
    );
    final exactAlarmsAvailable = context.select<AppController, bool>(
      (c) => c.exactAlarmsAvailable,
    );
    final guardSupported = context.select<AppController, bool>(
      (c) => c.guardSupported,
    );
    final today = context.select<AppController, PrayerDayTimes?>(
      (c) => c.today,
    );
    final nextReminder = context.select<AppController, ScheduledReminder?>(
      (c) => c.nextReminder,
    );

    return Theme(
      data: Theme.of(context).copyWith(
        cardTheme: Theme.of(context).cardTheme.copyWith(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.gold, width: 1),
          ),
        ),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        // SingleChildScrollView + Column, not a lazy ListView. The sliver
        // list was recomputing maxScrollExtent by hundreds of pixels while a
        // finger was dragging (children entering and leaving the cache), and
        // that correction is what snapped the page back down mid-scroll.
        body: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          // Extra room under the last card so a tall translated block can
          // sit fully above the tab bar instead of ending underneath it.
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionHeader('Location'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: settings.locationLabel != null
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: PlaceText(settings.locationLabel!),
                            )
                          : const Text('Not set'),
                      subtitle: Text(settings.locationSource.displayName),
                    ),
                    if (settings.hasLocation)
                      ListTile(
                        leading: const Icon(Icons.explore_outlined),
                        title: Text(
                          '${settings.latitude!.toStringAsFixed(4)}, ${settings.longitude!.toStringAsFixed(4)}',
                        ),
                        subtitle: const Text('Latitude, longitude'),
                      ),
                    ListTile(
                      leading: const Icon(Icons.public),
                      title: Text(settings.timezone ?? 'Timezone not detected'),
                      subtitle: const Text('Timezone'),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final useCurrent = TextButton.icon(
                            onPressed: () async {
                              final status = await controller
                                  .useCurrentLocation();
                              if (!context.mounted) return;
                              showLocationStatusFeedback(context, status);
                            },
                            icon: const Icon(Icons.my_location, size: 18),
                            label: const Text(
                              'Use current location',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                          final setManually = TextButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ManualLocationScreen(),
                              ),
                            ),
                            icon: const Icon(
                              Icons.edit_location_alt_outlined,
                              size: 18,
                            ),
                            label: const Text(
                              'Set manually',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                          // Two buttons side by side wrap "Use current
                          // location" on a phone. Stack them instead.
                          if (constraints.maxWidth < 520) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [useCurrent, setManually],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: useCurrent),
                              Expanded(child: setManually),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionHeader('Calculation'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Calculation Method'),
                      subtitle: Text(settings.calculationMethod.displayName),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickEnum<CalculationMethodOption>(
                        context: context,
                        title: 'Calculation Method',
                        values: CalculationMethodOption.values,
                        selected: settings.calculationMethod,
                        labelOf: (v) => v.displayName,
                        onSelected: (v) => controller.updateSettings(
                          settings.copyWith(
                            calculationMethod: v,
                            calculationMethodChosenManually: true,
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Asr Method'),
                      subtitle: Text(settings.asrMethod.displayName),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickEnum<AsrMethod>(
                        context: context,
                        title: 'Asr Method',
                        values: AsrMethod.values,
                        selected: settings.asrMethod,
                        labelOf: (v) => v.displayName,
                        onSelected: (v) => controller.updateSettings(
                          settings.copyWith(asrMethod: v),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('High-latitude rule'),
                      subtitle: Text(settings.highLatitudeRule.displayName),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickEnum<HighLatitudeRuleOption>(
                        context: context,
                        title: 'High-latitude rule',
                        values: HighLatitudeRuleOption.values,
                        selected: settings.highLatitudeRule,
                        labelOf: (v) => v.displayName,
                        onSelected: (v) => controller.updateSettings(
                          settings.copyWith(highLatitudeRule: v),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Prayer times may vary by local masjid. '
                            'Use manual adjustments if needed.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          if (settings.calculationMethod ==
                              CalculationMethodOption.ummAlQura) ...[
                            const SizedBox(height: 6),
                            const Text(
                              'Umm al-Qura note: during Ramadan, Isha is '
                              'traditionally observed 90 min after Maghrib — '
                              'add +30 min to Isha via "Match my local masjid" '
                              'if your masjid follows this.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionHeader('Match my local masjid'),
              Card(
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        'Masjids often adjust adhan times by a few minutes. '
                        'Compare with your masjid\'s timetable and offset each '
                        'prayer here (in minutes).',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ),
                    ...SalahPrayer.values.map((prayer) {
                      final value = settings.adjustmentFor(prayer);
                      return ListTile(
                        title: Text(prayer.displayName),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: value <= -60
                                  ? null
                                  : () => controller.setManualAdjustment(
                                      prayer,
                                      value - 1,
                                    ),
                            ),
                            SizedBox(
                              width: 44,
                              child: Text(
                                value > 0 ? '+$value' : '$value',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: value >= 60
                                  ? null
                                  : () => controller.setManualAdjustment(
                                      prayer,
                                      value + 1,
                                    ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionHeader('Reminders'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      key: _notificationsKey,
                      leading: Icon(
                        notificationsPermitted
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                        color: notificationsPermitted ? null : Colors.orange,
                      ),
                      title: const Text('Notifications'),
                      subtitle: Text(
                        notificationsPermitted
                            ? 'On — reminders can reach you. Each prayer\'s '
                                  'symbol chooses what kind.'
                            : 'Off — tap to allow notifications. Until then, '
                                  'a prayer only stays quiet.',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: controller.requestNotificationPermission,
                    ),
                    if (!kIsWeb && Platform.isAndroid)
                      KeyedSubtree(
                        key: _fullScreenKey,
                        child: const _ReliableCallScreenTile(),
                      ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Adhan sound'),
                      subtitle: Text(
                        '${settings.athanSound.displayName} — used when a '
                        'prayer is set to adhan',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showAthanSoundPicker(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Snooze duration'),
                      subtitle: Text('${settings.snoozeMinutes} minutes'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickEnum<int>(
                        context: context,
                        title: 'Snooze duration',
                        values: const [5, 10, 15, 20, 30],
                        selected: settings.snoozeMinutes,
                        labelOf: (v) => '$v minutes',
                        onSelected: (v) => controller.updateSettings(
                          settings.copyWith(snoozeMinutes: v),
                        ),
                      ),
                    ),
                    if (alarmKitAvailable) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          alarmKitAuthorized
                              ? Icons.alarm_on_outlined
                              : Icons.alarm_off_outlined,
                          color: alarmKitAuthorized ? null : Colors.orange,
                        ),
                        key: _fullScreenKey,
                        title: const Text('Full-screen takeover'),
                        subtitle: Text(_alarmKitSubtitle(alarmKitAuthStatus)),
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          if (controller.alarmKitAuthStatus == 'denied') {
                            await controller.openAlarmKitSettings();
                            return;
                          }
                          if (controller.alarmKitAuthorized) return;
                          final status = await controller
                              .requestAlarmKitPermission();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                status == 'authorized'
                                    ? 'Prayer alarms enabled.'
                                    : status == 'denied'
                                    ? 'Alarm permission denied. Open Settings to enable.'
                                    : 'Alarm permission: $status',
                              ),
                            ),
                          );
                        },
                      ),
                      if (alarmKitAuthStatus == 'denied') ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.settings_outlined),
                          title: const Text(
                            'Open Settings for alarm permission',
                          ),
                          onTap: controller.openAlarmKitSettings,
                        ),
                      ],
                    ],
                    if (!exactAlarmsAvailable) ...[
                      const Divider(height: 1),
                      const ListTile(
                        leading: Icon(
                          Icons.schedule_outlined,
                          color: Colors.orange,
                        ),
                        title: Text('Reminder timing is approximate'),
                        subtitle: Text(
                          'Exact alarms are unavailable on this device, so '
                          'reminders may arrive a few minutes late. Allow '
                          '"Alarms & reminders" in system settings for '
                          'on-the-minute timing.',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (guardSupported) ...[
                const _AppGuardSection(),
                const SizedBox(height: 16),
              ],
              if (!kIsWeb && Platform.isIOS) ...[
                const _IosAppGuardSection(),
                const SizedBox(height: 16),
              ],
              _SectionHeader('Display'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Hijri Date Adjustment',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Adjust the displayed Hijri date to match your local '
                        'moon-sighting authority.',
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: settings.hijriAdjustmentDays <= -2
                                  ? null
                                  : () => controller.updateSettings(
                                      settings.copyWith(
                                        hijriAdjustmentDays:
                                            settings.hijriAdjustmentDays - 1,
                                      ),
                                    ),
                            ),
                            SizedBox(
                              width: 44,
                              child: Text(
                                settings.hijriAdjustmentDays > 0
                                    ? '+${settings.hijriAdjustmentDays}'
                                    : '${settings.hijriAdjustmentDays}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: settings.hijriAdjustmentDays >= 2
                                  ? null
                                  : () => controller.updateSettings(
                                      settings.copyWith(
                                        hijriAdjustmentDays:
                                            settings.hijriAdjustmentDays + 1,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: SwitchListTile(
                  key: const ValueKey('period-mode-switch'),
                  title: const Text('Period mode'),
                  subtitle: const Text(
                    'Prayer reminders pause. Qur\'an, du\'a, and Seerah stay open.',
                  ),
                  value: settings.periodMode,
                  onChanged: (on) => controller.updateSettings(
                    settings.copyWith(periodMode: on),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _SectionHeader('Today'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: today == null
                      ? const Text('Prayer times unavailable.')
                      : Column(
                          children: [
                            ...today.orderedEntries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(e.key.displayName),
                                    Text(formatTime(e.value)),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Next reminder',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                nextReminder == null
                                    ? const Text(
                                        'None scheduled',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      )
                                    : Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment:
                                              AlignmentDirectional.centerEnd,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                nextReminder.prayer.displayName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const Text(
                                                ' · ',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                formatTime(
                                                  nextReminder.scheduledAt
                                                      .toLocal(),
                                                ),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                              ],
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              _SectionHeader('Actions'),
              Card(
                child: Column(
                  children: [
                    if (kDebugMode && alarmKitAvailable) ...[
                      ListTile(
                        leading: const Icon(Icons.alarm_add_outlined),
                        title: const Text('Test AlarmKit in ~1 minute'),
                        subtitle: const Text(
                          'Debug only — schedules a prominent prayer alarm',
                        ),
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final ok = await controller
                              .scheduleAlarmKitDebugInOneMinute();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'AlarmKit test scheduled (~1 min). Lock the phone or switch apps to verify.'
                                    : 'Could not schedule AlarmKit test. Check alarm permission.',
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                    ],
                    ListTile(
                      leading: const Icon(Icons.refresh),
                      title: const Text('Recalculate prayer times'),
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await controller.recalculateAndReschedule();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Prayer times recalculated and reminders rescheduled.',
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Preview reminder screen',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'See each prayer\'s full-screen call.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final prayer in SalahPrayer.values)
                                FilledButton.tonal(
                                  onPressed: () => _previewReminder(prayer),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.forPrayer(
                                      prayer,
                                    ).accent.withValues(alpha: 0.28),
                                    foregroundColor: AppTheme.forPrayer(
                                      prayer,
                                    ).deep,
                                  ),
                                  child: Text(prayer.displayName),
                                ),
                              FilledButton.tonal(
                                onPressed: () => _previewVoluntary('duha'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: PrayerPalette.duha.accent.withValues(alpha: 0.28),
                                  foregroundColor: PrayerPalette.duha.deep,
                                ),
                                child: const Text('Duha'),
                              ),
                              FilledButton.tonal(
                                onPressed: () => _previewVoluntary('qiyam'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: PrayerPalette.qiyam.accent.withValues(alpha: 0.28),
                                  foregroundColor: PrayerPalette.qiyam.deep,
                                ),
                                child: const Text('Qiyam'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Try each alert',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Hear or see what that symbol does, right now.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final mode in PrayerAlertMode.cycle)
                                FilledButton.tonal(
                                  onPressed: () => _tryAlert(mode),
                                  child: Text(mode.label),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionHeader('About'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy Policy'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.goldLight.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.textPrimary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.disclaimer,
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _tryAlert(PrayerAlertMode mode) async {
    final controller = context.read<AppController>();
    final prayer = controller.nextPrayer?.key ?? SalahPrayer.dhuhr;
    if (mode.usesFullScreen) {
      await _athanPreview.stop();
      if (!mounted) return;
      await Navigator.of(context).push<IncomingSalahResult>(
        MaterialPageRoute(
          builder: (_) => IncomingSalahScreen(
            prayer: prayer,
            preview: true,
            forcedMode: mode,
            controller: controller,
          ),
          fullscreenDialog: true,
        ),
      );
      return;
    }
    if (mode == PrayerAlertMode.athan) {
      await _athanPreview.play(sound: controller.settings.athanSound);
    } else {
      await _athanPreview.stop();
      if (mode == PrayerAlertMode.beep) await BeepPlayer.instance.play();
    }
    await controller.notificationService.showAlertSample(
      audible: mode.audibleNotification,
      title: mode.label,
      body: AppStrings.prayerEnteredBody(prayer.displayName),
    );
  }

  Future<void> _previewReminder(SalahPrayer prayer) async {
    await Navigator.of(context).push<IncomingSalahResult>(
      MaterialPageRoute(
        builder: (_) => IncomingSalahScreen(prayer: prayer, preview: true),
        fullscreenDialog: true,
      ),
    );
  }

  Future<void> _previewVoluntary(String key) async {
    await Navigator.of(context).push<IncomingSalahResult>(
      MaterialPageRoute(
        builder: (_) => IncomingSalahScreen(
          prayer: key == 'duha' ? SalahPrayer.fajr : SalahPrayer.isha,
          voluntaryKey: key,
          preview: true,
        ),
        fullscreenDialog: true,
      ),
    );
  }

  /// Option picker in a draggable, scrollable bottom sheet so long lists

  /// (e.g. the thirteen calculation methods) are fully reachable on small
  /// screens.
  Future<void> _pickEnum<T>({
    required BuildContext context,
    required String title,
    required List<T> values,
    required T selected,
    required String Function(T) labelOf,
    required void Function(T) onSelected,
  }) async {
    final choice = await showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          builder: (context, scrollController) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: RadioGroup<T>(
                  groupValue: selected,
                  onChanged: (value) => Navigator.of(sheetContext).pop(value),
                  child: ListView(
                    controller: scrollController,
                    children: values
                        .map(
                          (v) => RadioListTile<T>(
                            title: Text(labelOf(v)),
                            value: v,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice != null) onSelected(choice);
  }
}

/// "Guard apps during prayer time" — when on, any app the user chose shows
/// the "Allah is calling" screen (Answer/Decline) every time they open it,
/// for the 15 minutes after a prayer enters. Android only.
class _AppGuardSection extends StatefulWidget {
  const _AppGuardSection();

  @override
  State<_AppGuardSection> createState() => _AppGuardSectionState();
}

class _AppGuardSectionState extends State<_AppGuardSection>
    with WidgetsBindingObserver {
  bool? _hasUsageAccess;
  bool? _hasOverlayPermission;

  bool? get _hasPermissions =>
      (_hasUsageAccess == null || _hasOverlayPermission == null)
      ? null
      : _hasUsageAccess! && _hasOverlayPermission!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check only when the app actually comes back to the foreground
    // (e.g. returning from one of the two system settings pages below),
    // since Android doesn't tell us when the user granted/denied a
    // permission there. Deliberately NOT done in didChangeDependencies:
    // that also fires on every unrelated AppController.notifyListeners()
    // (prayer-time timers, etc.), which was re-running this async check —
    // and the setState it triggers — mid-scroll, causing visible jank.
    if (state == AppLifecycleState.resumed) {
      _refreshPermissions();
    }
  }

  Future<void> _refreshPermissions() async {
    final controller = context.read<AppController>();
    final usage = await controller.guardHasUsageAccess();
    final overlay = await controller.guardHasOverlayPermission();
    if (!mounted) return;
    // Skip setState when nothing changed — a no-op refresh during an
    // active scroll was still rebuilding this section (and shifting the
    // surrounding ListView) and contributed to the Settings scroll jank.
    if (_hasUsageAccess == usage && _hasOverlayPermission == overlay) return;
    setState(() {
      _hasUsageAccess = usage;
      _hasOverlayPermission = overlay;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Scoped selects (see _SettingsScreenState.build for why): this section
    // used to rebuild on any AppController change at all, which made its
    // conditional permission/"Test guard now" blocks reflow mid-scroll.
    final controller = context.read<AppController>();
    final enabled = context.select<AppController, bool>((c) => c.guardEnabled);
    final guardedCount = context.select<AppController, int>(
      (c) => c.guardedPackages.length,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader('Guard apps during prayer time'),
        Card(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  'For the 15 minutes after each prayer enters, apps you '
                  'choose stay blocked with a countdown until the window '
                  'ends. Use quick picks (all except calls & messages, or '
                  'social & entertainment) so you do not have to tick every '
                  'app.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ),
              SwitchListTile(
                title: const Text('Guard apps'),
                subtitle: Text(
                  guardedCount == 0
                      ? 'No apps chosen yet'
                      : '$guardedCount app${guardedCount == 1 ? '' : 's'} guarded',
                ),
                value: enabled,
                onChanged: (v) async {
                  final messenger = ScaffoldMessenger.of(context);
                  if (v && _hasPermissions != true) {
                    await _refreshPermissions();
                  }
                  if (v && _hasPermissions != true) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Grant both permissions below first, then turn '
                          'this on.',
                        ),
                      ),
                    );
                    return;
                  }
                  await controller.setGuardEnabled(v);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.apps_outlined),
                title: const Text('Choose apps to guard'),
                subtitle: const Text(
                  'Quick picks: all except calls & messages, or social',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AppGuardScreen()),
                ),
              ),
              if (_hasPermissions != true) ...[
                const Divider(height: 1),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(
                    'Two permissions needed — grant each one below, then '
                    'come back:',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ),
                _PermissionTile(
                  granted: _hasUsageAccess,
                  title: 'Usage access',
                  subtitle: 'Lets App Guard see which app you just opened',
                  onTap: () async {
                    await context
                        .read<AppController>()
                        .requestGuardUsageAccess();
                    await _refreshPermissions();
                  },
                ),
                _PermissionTile(
                  granted: _hasOverlayPermission,
                  title: 'Display over other apps',
                  subtitle: 'Lets App Guard show the guard screen on top',
                  onTap: () async {
                    await context
                        .read<AppController>()
                        .requestGuardOverlayPermission();
                    await _refreshPermissions();
                  },
                ),
              ],
              if (_hasPermissions == true && enabled && guardedCount > 0) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bolt_outlined),
                  title: const Text('Test guard now'),
                  subtitle: const Text(
                    'Starts a 15-minute guard window in 5 seconds, without '
                    'waiting for a real prayer time — handy for recording '
                    'a demo.',
                  ),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final ok = await controller.triggerGuardWindowForTesting();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'Guard window starts in 5 seconds — open a '
                                    'guarded app now.'
                              : 'Could not start the test window. Check '
                                    'permissions and that guard is on with '
                                    'apps chosen.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Always-visible status row for "Display over other apps" — shows whether
/// it's granted and lets the user open system settings to turn it on (or
/// revisit/turn it off) at any time, not just while it's missing. Without
/// it, the primary call screen only reliably takes over while the device is
/// locked (Android's own behavior for the ordinary full-screen notification;
/// see IncomingCallAlarmReceiver). Independent of App Guard, which uses the
/// same permission but is a separate, optional feature.
class _ReliableCallScreenTile extends StatefulWidget {
  const _ReliableCallScreenTile();

  @override
  State<_ReliableCallScreenTile> createState() =>
      _ReliableCallScreenTileState();
}

class _ReliableCallScreenTileState extends State<_ReliableCallScreenTile>
    with WidgetsBindingObserver {
  bool? _granted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final granted = await context
        .read<AppController>()
        .hasReliableCallScreenPermission();
    if (!mounted || _granted == granted) return;
    setState(() => _granted = granted);
  }

  @override
  Widget build(BuildContext context) {
    final granted = _granted == true;
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          leading: Icon(
            granted
                ? Icons.phone_in_talk_outlined
                : Icons.phone_disabled_outlined,
            color: granted ? Colors.green : Colors.orange,
          ),
          title: const Text('Display over other apps'),
          subtitle: Text(
            granted
                ? 'On — "Allah is calling" takes over automatically when a '
                      'prayer enters. Tap to review in system settings.'
                : 'Off — the call screen only covers the screen when your '
                      'phone is locked; otherwise it\'s just a notification '
                      'you have to tap. Turn this on for a reliable takeover '
                      'every time.',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final controller = context.read<AppController>();
            await controller.requestCallScreenOverlayPermission();
            await controller.refreshReliableCallScreenPermission();
            await _refresh();
          },
        ),
      ],
    );
  }
}

/// One of the two App Guard permission rows — tapping it opens *only* that
/// permission's own system settings page. Kept as two separate buttons
/// (rather than firing both settings Intents back-to-back) because Android
/// treats the app as no longer foreground the instant the first settings
/// page opens, which silently blocks a second `startActivity` fired right
/// after it on some OEM builds (observed on Samsung/One UI).
class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.granted,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool? granted;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isGranted = granted == true;
    return ListTile(
      leading: Icon(
        isGranted ? Icons.check_circle : Icons.warning_amber_outlined,
        color: isGranted ? Colors.green : Colors.orange,
      ),
      title: Text(title),
      subtitle: Text(isGranted ? 'Granted' : subtitle),
      trailing: isGranted ? null : const Icon(Icons.chevron_right),
      onTap: isGranted ? null : onTap,
    );
  }
}

/// iOS equivalent of [_AppGuardSection]. Renders nothing until confirmed
/// supported (the Screen Time extensions ship disabled by default — see
/// IOS_SCREEN_TIME_SETUP.md) — not just "not on iOS", but "not yet enabled
/// in this build".
class _IosAppGuardSection extends StatefulWidget {
  const _IosAppGuardSection();

  @override
  State<_IosAppGuardSection> createState() => _IosAppGuardSectionState();
}

class _IosAppGuardSectionState extends State<_IosAppGuardSection> {
  bool? _supported;
  String _authStatus = 'notDetermined';
  int? _appsCount;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final controller = context.read<AppController>();
    final supported = await controller.iosGuardSupported();
    final status = supported
        ? await controller.iosGuardAuthorizationStatus()
        : 'unavailable';
    if (mounted) {
      setState(() {
        _supported = supported;
        _authStatus = status;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_supported != true) return const SizedBox.shrink();

    final controller = context.read<AppController>();
    final enabled = context.select<AppController, bool>((c) => c.guardEnabled);
    final authorized = _authStatus == 'approved';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader('Guard apps during prayer time'),
        Card(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  'For the 15 minutes after each prayer enters, the apps '
                  'you choose will show "Allah Is Calling" with Answer and '
                  'Decline every time you open them.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ),
              SwitchListTile(
                title: const Text('Guard apps'),
                subtitle: Text(
                  !authorized
                      ? 'Screen Time access needed'
                      : _appsCount == null
                      ? 'Tap "Choose apps to guard" to pick apps'
                      : '$_appsCount app${_appsCount == 1 ? '' : 's'}/categories guarded',
                ),
                value: enabled,
                onChanged: (v) async {
                  final messenger = ScaffoldMessenger.of(context);
                  if (v && !authorized) {
                    final status = await controller
                        .requestIosGuardAuthorization();
                    if (mounted) setState(() => _authStatus = status);
                    if (status != 'approved') {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Screen Time access is required to turn on App Guard.',
                          ),
                        ),
                      );
                      return;
                    }
                  }
                  await controller.setIosGuardEnabled(v);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.apps_outlined),
                title: const Text('Choose apps to guard'),
                subtitle: const Text(
                  "Apple's own picker — this app never learns which apps "
                  'you chose, only how many.',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  if (!authorized) {
                    final status = await controller
                        .requestIosGuardAuthorization();
                    if (mounted) setState(() => _authStatus = status);
                    if (status != 'approved') return;
                  }
                  final result = await controller.presentIosGuardPicker();
                  if (result != null && mounted) {
                    setState(
                      () => _appsCount =
                          result.appsCount + result.categoriesCount,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;

  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.gold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

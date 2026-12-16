import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/premium/premium_gate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/salah_phrases.dart';
import '../../salah/models/dua.dart';
import '../../salah/models/prayer_settings.dart';
import '../../salah/state/app_controller.dart';
import '../../salah/utils/formatting.dart';

/// Which du'a these reminder times open.
enum MyselfReminderTarget {
  /// Opens the guided du'a.
  guided,

  /// Opens one du'a from the list under it.
  individual,
}

/// Daily reminder times. Same choices as the loved-ones reminders:
/// before a prayer, or at a set time.
class MyselfReminderCard extends StatelessWidget {
  final MyselfReminderTarget target;

  /// Shown as the first row, above [afterLeading].
  final Widget? leading;

  /// Shown right after [leading], above the reminder controls.
  final Widget? afterLeading;

  const MyselfReminderCard({
    super.key,
    this.target = MyselfReminderTarget.guided,
    this.leading,
    this.afterLeading,
  });

  bool _enabled(PrayerSettings settings) => switch (target) {
    MyselfReminderTarget.guided => settings.myselfReminderEnabled,
    MyselfReminderTarget.individual => settings.individualDuaReminderEnabled,
  };

  bool _fullScreen(PrayerSettings settings) => switch (target) {
    MyselfReminderTarget.guided => settings.myselfFullScreenEnabled,
    MyselfReminderTarget.individual => settings.individualDuaFullScreenEnabled,
  };

  List<DuaTime> _times(PrayerSettings settings) => switch (target) {
    MyselfReminderTarget.guided => settings.myselfTimes,
    MyselfReminderTarget.individual => settings.individualDuaTimes,
  };

  PrayerSettings _with(
    PrayerSettings settings, {
    bool? enabled,
    bool? fullScreen,
    List<DuaTime>? times,
  }) => switch (target) {
    MyselfReminderTarget.guided => settings.copyWith(
      myselfReminderEnabled: enabled,
      myselfFullScreenEnabled: fullScreen,
      myselfTimes: times,
    ),
    MyselfReminderTarget.individual => settings.copyWith(
      individualDuaReminderEnabled: enabled,
      individualDuaFullScreenEnabled: fullScreen,
      individualDuaTimes: times,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final settings = controller.settings;
    final notificationsOn = settings.notificationsEnabled;
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          if (leading != null) leading!,
          if (afterLeading != null) ...[
            if (leading != null) const Divider(height: 1),
            afterLeading!,
          ],
          if (leading != null || afterLeading != null) const Divider(height: 1),
          SwitchListTile(
            title: const Text('Enable reminders'),
            subtitle: !notificationsOn
                ? Text(
                    'Turn on prayer reminders in Settings first.',
                    style: TextStyle(fontSize: 12, color: AppColors.textReadable),
                  )
                : !settings.hasLocation
                ? Text(
                    'Set your location first — the reminders follow the prayer times.',
                    style: TextStyle(fontSize: 12, color: AppColors.textReadable),
                  )
                : null,
            value:
                notificationsOn &&
                controller.notificationsPermitted &&
                _enabled(settings),
            onChanged: notificationsOn
                ? (v) async {
                    if (v &&
                        !await ensurePremium(
                          context,
                          PremiumFeature.duaMyselfReminders,
                        )) {
                      return;
                    }
                    if (v && !controller.notificationsPermitted) {
                      await controller.requestNotificationPermission();
                      if (!controller.notificationsPermitted) return;
                    }
                    await controller.updateSettings(
                      _with(settings, enabled: v),
                    );
                  }
                : null,
          ),
          if (notificationsOn &&
              controller.notificationsPermitted &&
              _enabled(settings)) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Reminder style'),
                  const SizedBox(height: 10),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      selectedForegroundColor: AppColors.background,
                      selectedBackgroundColor: AppColors.gold,
                      side: BorderSide(color: AppColors.border),
                    ),
                    segments: const [
                      ButtonSegment(value: false, label: Text('Notification')),
                      ButtonSegment(value: true, label: Text('Full screen')),
                    ],
                    selected: {_fullScreen(settings)},
                    onSelectionChanged: (selection) async {
                      final fullScreen = selection.first;
                      if (fullScreen && !kIsWeb && Platform.isAndroid) {
                        if (!controller.fullScreenIntentPermitted) {
                          await controller.requestFullScreenIntentPermission();
                        } else if (!controller.callScreenOverlayPermitted) {
                          await controller.acceptOverlayGuidance();
                        }
                      }
                      await controller.updateSettings(
                        _with(settings, fullScreen: fullScreen),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.add_circle_outline, color: AppColors.gold),
            title: const Text('Add reminder'),
            onTap: () async {
              if (!await ensurePremium(
                context,
                PremiumFeature.duaMyselfReminders,
              )) {
                return;
              }
              if (!context.mounted) return;
              await _add(context, controller);
            },
          ),
          for (var i = 0; i < _times(settings).length; i++) ...[
            const Divider(height: 1),
            ListTile(
              dense: true,
              title: Text(_label(_times(settings)[i])),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: translateSalah(salahLang, 'Remove'),
                onPressed: () => _remove(controller, i),
              ),
              onTap: () => _edit(context, controller, i),
            ),
          ],
        ],
      ),
    );
  }

  String _label(DuaTime time) {
    if (time.isClock) {
      final clock = DateTime(
        2020,
        1,
        1,
        time.minuteOfDay ~/ 60,
        time.minuteOfDay % 60,
      );
      return '${formatTime(clock)} · Daily';
    }
    if (time.anchor == DuaAnchor.lastThird) return time.anchor.label;
    return '${time.leadMinutes} min before ${time.anchor.label}';
  }

  Future<TimeOfDay?> _pickClock(BuildContext context, TimeOfDay initial) {
    final localeFormat = MaterialLocalizations.of(
      context,
    ).timeOfDayFormat(alwaysUse24HourFormat: false);
    final localeUses24 = hourFormat(of: localeFormat) != HourFormat.h;
    final use24 = localeUses24 || MediaQuery.alwaysUse24HourFormatOf(context);
    return showTimePicker(
      context: context,
      initialTime: initial,
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24),
        child: _OpenHourKeypad(child: child!),
      ),
    );
  }

  Future<void> _save(AppController controller, List<DuaTime> times) {
    return controller.updateSettings(
      _with(controller.settings, times: uniqueDuaTimes(times)),
    );
  }

  Future<void> _add(BuildContext context, AppController controller) async {
    final kind = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Before a prayer'),
              onTap: () => Navigator.pop(sheet, 'before'),
            ),
            ListTile(
              title: const Text('At a set time'),
              onTap: () => Navigator.pop(sheet, 'clock'),
            ),
          ],
        ),
      ),
    );
    if (kind == null || !context.mounted) return;
    final times = [..._times(controller.settings)];
    if (kind == 'clock') {
      final picked = await _pickClock(
        context,
        const TimeOfDay(hour: 21, minute: 0),
      );
      if (picked == null) return;
      times.add(DuaTime.clock(picked.hour * 60 + picked.minute));
    } else {
      times.add(nextFreeBeforeTime(times) ?? const DuaTime.before());
    }
    await _save(controller, times);
  }

  Future<void> _remove(AppController controller, int index) async {
    final times = [..._times(controller.settings)]..removeAt(index);
    await _save(controller, times);
  }

  Future<void> _edit(
    BuildContext context,
    AppController controller,
    int index,
  ) async {
    final current = _times(controller.settings)[index];
    if (current.isClock) {
      final picked = await _pickClock(
        context,
        TimeOfDay(
          hour: current.minuteOfDay ~/ 60,
          minute: current.minuteOfDay % 60,
        ),
      );
      if (picked == null) return;
      final times = [..._times(controller.settings)];
      times[index] = DuaTime.clock(picked.hour * 60 + picked.minute);
      await _save(controller, times);
      return;
    }
    var minutes = current.leadMinutes;
    var anchor = current.anchor;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Before a prayer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<int>(
                isExpanded: true,
                value: minutes,
                items: [
                  for (final n in kDuaLeadMinutes)
                    DropdownMenuItem(value: n, child: Text('$n min')),
                ],
                onChanged: anchor == DuaAnchor.lastThird
                    ? null
                    : (v) => setLocal(() => minutes = v ?? minutes),
              ),
              DropdownButton<DuaAnchor>(
                isExpanded: true,
                value: anchor,
                items: [
                  for (final a in DuaAnchor.values)
                    DropdownMenuItem(value: a, child: Text(a.label)),
                ],
                onChanged: (v) => setLocal(() => anchor = v ?? anchor),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Remove'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved == null) return;
    final times = [..._times(controller.settings)];
    if (saved) {
      times[index] = DuaTime.before(minutes: minutes, anchor: anchor);
    } else {
      times.removeAt(index);
    }
    await _save(controller, times);
  }
}

class _OpenHourKeypad extends StatefulWidget {
  const _OpenHourKeypad({required this.child});
  final Widget child;

  @override
  State<_OpenHourKeypad> createState() => _OpenHourKeypadState();
}

class _OpenHourKeypadState extends State<_OpenHourKeypad> {
  var _retried = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusHour());
  }

  void _focusHour() {
    if (!mounted) return;
    var found = false;
    void visit(Element element) {
      if (found) return;
      if (element.widget is EditableText) {
        found = true;
        (element.widget as EditableText).focusNode.requestFocus();
        return;
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    if (!found && !_retried) {
      _retried = true;
      Future<void>.delayed(const Duration(milliseconds: 250), _focusHour);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

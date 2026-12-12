import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../salah/salah_section.dart' show SalahBootstrap;
import '../../salah/screens/manual_location_screen.dart';
import '../../salah/state/app_controller.dart';
import '../../salah/widgets/location_feedback.dart';

/// Last page before the tour question: everything the app needs from the
/// phone, asked for up front and with a reason, so nothing pops up over the
/// tour. Needs a city (from the phone's location or searched for) because
/// prayer times cannot be worked out without one.
///
/// Notifications, "Display over other apps" and the rest cannot be forced:
/// a "no" in system settings is the user's right. Each row only has to be
/// tried once; the city is the one thing that must be set to go on.
class SetupPermissionsPage extends StatefulWidget {
  const SetupPermissionsPage({
    super.key,
    required this.onContinue,
    this.applyDuaDefaults = false,
  });

  final VoidCallback onContinue;

  /// A new install: turn the du'a reminders on for whatever was allowed
  /// here. Left off for a device updating into this build, so a choice it
  /// already made is never changed.
  final bool applyDuaDefaults;

  @override
  State<SetupPermissionsPage> createState() => _SetupPermissionsPageState();
}

class _SetupPermissionsPageState extends State<SetupPermissionsPage>
    with WidgetsBindingObserver {
  AppController? _controller;
  bool _loadFailed = false;
  bool _busy = false;

  bool _needsFullScreen = false;
  bool _needsAlarmKit = false;

  bool _askedReminders = false;
  bool _askedCallScreen = false;
  bool _askedFullScreen = false;
  bool _askedAlarmKit = false;

  bool get _android => !kIsWeb && Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    try {
      final controller = await SalahBootstrap.ensure();
      final fullScreen = await controller.needsFullScreenGuidance();
      final alarmKit = await controller.needsAlarmKitGuidance();
      await controller.refreshSetupPermissions();
      if (!mounted) return;
      controller.addListener(_changed);
      setState(() {
        _controller = controller;
        _needsFullScreen = fullScreen;
        _needsAlarmKit = alarmKit;
      });
    } catch (e) {
      debugPrint('Setup page could not load: $e');
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from system settings: read what the user chose there.
    if (state == AppLifecycleState.resumed) {
      _controller?.refreshSetupPermissions();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.removeListener(_changed);
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _askReminders(AppController c) => _run(() async {
    // After a "no" the system will not ask again, so go to its page.
    if (_askedReminders && !c.notificationsPermitted) {
      await c.requestNotificationPermission();
    } else {
      await c.requestReminderPermissionsForSetup();
    }
    // Marked only once answered, so the button does not change under the
    // system dialog.
    _askedReminders = true;
  });

  Future<void> _askCallScreen(AppController c) => _run(() async {
    _askedCallScreen = true;
    await c.acceptOverlayGuidance();
  });

  Future<void> _askFullScreen(AppController c) => _run(() async {
    _askedFullScreen = true;
    await c.acceptFullScreenGuidance();
  });

  Future<void> _askAlarmKit(AppController c) => _run(() async {
    _askedAlarmKit = true;
    await c.acceptAlarmKitGuidance();
    await c.refreshSetupPermissions();
  });

  Future<void> _useLocation(AppController c) => _run(() async {
    final status = await c.useCurrentLocation();
    if (!mounted) return;
    showLocationStatusFeedback(context, status);
  });

  Future<void> _searchCity(AppController c) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<AppController>.value(
          value: c,
          child: const ManualLocationScreen(),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _continue(AppController c) async {
    // The one-time dialogs that used to open on Home after the tour covered
    // these same permissions, so they must not ask a second time.
    await c.dismissOverlayGuidance();
    await c.dismissFullScreenGuidance();
    if (widget.applyDuaDefaults) await c.applyDuaDefaultsFromPermissions();
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (_loadFailed) {
      // Prayer times cannot start at all; do not trap the user here.
      return _Shell(
        child: Column(
          children: [
            const Spacer(),
            Text(
              'Prayer times are unavailable right now.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            const Spacer(),
            _ContinueButton(enabled: true, onPressed: widget.onContinue),
          ],
        ),
      );
    }
    if (c == null) {
      return _Shell(
        child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
      );
    }

    final hasLocation = c.settings.hasLocation;
    final remindersDone = c.notificationsPermitted && c.exactAlarmsAvailable;
    final callScreenDone = c.callScreenOverlayPermitted;

    final rows = <_Row>[
      _Row(
        icon: Icons.location_on_outlined,
        title: 'Your city',
        body: hasLocation
            ? (c.settings.locationLabel ?? 'Location set')
            : 'Prayer times are worked out from where you are. Use your '
                  'phone\'s location, or search for your city.',
        done: hasLocation,
        actions: [
          _Action(
            label: hasLocation ? 'Update location' : 'Use my location',
            filled: !hasLocation,
            onPressed: () => _useLocation(c),
          ),
          _Action(
            label: 'Search city',
            filled: false,
            onPressed: () => _searchCity(c),
          ),
        ],
      ),
      _Row(
        icon: Icons.notifications_active_outlined,
        title: 'Prayer reminders',
        body: _android
            ? 'Notifications, and exact timing so a reminder arrives on the '
                  'minute.'
            : 'So a reminder can reach you when a prayer begins.',
        done: remindersDone || (!_android && c.notificationsPermitted),
        actions: [
          _Action(
            label: _askedReminders && !c.notificationsPermitted
                ? 'Open settings'
                : 'Allow',
            filled: true,
            onPressed: () => _askReminders(c),
          ),
        ],
      ),
      if (_android)
        _Row(
          icon: Icons.phone_in_talk_outlined,
          title: 'Full-screen prayer calls',
          body:
              'Lets "Allah is calling" open by itself when a prayer '
              'begins, without a tap. Turn on "Display over other apps".',
          done: callScreenDone,
          actions: [
            _Action(
              label: 'Turn on',
              filled: true,
              onPressed: () => _askCallScreen(c),
            ),
          ],
        ),
      if (_android && _needsFullScreen)
        _Row(
          icon: Icons.fullscreen,
          title: 'Show over the lock screen',
          body:
              'Android 14 and newer ask for full-screen notifications '
              'separately. Allow them for this app.',
          done: _askedFullScreen,
          actions: [
            _Action(
              label: 'Open settings',
              filled: true,
              onPressed: () => _askFullScreen(c),
            ),
          ],
        ),
      if (_needsAlarmKit)
        _Row(
          icon: Icons.alarm,
          title: 'Prayer alarms',
          body: 'Alarms that can wake you for prayer.',
          done: _askedAlarmKit,
          actions: [
            _Action(
              label: 'Allow',
              filled: true,
              onPressed: () => _askAlarmKit(c),
            ),
          ],
        ),
    ];

    // Each row has to have been tried once; the city has to be set.
    final tried = <bool>[
      remindersDone || _askedReminders,
      if (_android) callScreenDone || _askedCallScreen,
      if (_android && _needsFullScreen) _askedFullScreen,
      if (_needsAlarmKit) _askedAlarmKit,
    ];
    final ready = hasLocation && tried.every((t) => t);
    final hint = !hasLocation
        ? 'Add your city to continue.'
        : (ready ? null : 'Tap each item above once to continue.');

    return _Shell(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Set up your prayers',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Do this now, so nothing interrupts the tour.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                for (final row in rows) ...[
                  _RowCard(row: row, busy: _busy),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                hint,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          _ContinueButton(enabled: ready, onPressed: () => _continue(c)),
        ],
      ),
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: child,
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.onGold,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: enabled ? onPressed : null,
        child: const Text(
          'Continue',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
    );
  }
}

class _Row {
  const _Row({
    required this.icon,
    required this.title,
    required this.body,
    required this.done,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool done;
  final List<_Action> actions;
}

class _Action {
  const _Action({
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final bool filled;
  final VoidCallback onPressed;
}

class _RowCard extends StatelessWidget {
  const _RowCard({required this.row, required this.busy});

  final _Row row;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: row.done
              ? AppColors.gold.withValues(alpha: 0.7)
              : AppColors.textMuted.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(row.icon, color: AppColors.gold, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  row.title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (row.done)
                Icon(Icons.check_circle, color: AppColors.gold, size: 22),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            row.body,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final a in row.actions)
                a.filled
                    ? FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.onGold,
                        ),
                        onPressed: busy ? null : a.onPressed,
                        child: Text(a.label),
                      )
                    : OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.gold,
                          side: BorderSide(color: AppColors.gold),
                        ),
                        onPressed: busy ? null : a.onPressed,
                        child: Text(a.label),
                      ),
            ],
          ),
        ],
      ),
    );
  }
}

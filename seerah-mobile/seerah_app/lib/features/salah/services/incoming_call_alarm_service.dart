import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/salah_prayer.dart';

/// A direct-launch call recorded by the native alarm (see
/// [IncomingCallAlarmService.consumePending]) and waiting to be presented:
/// either a prayer entering, or a du'a reminder with the full-screen
/// takeover on ([personId] null = the general "loved ones" du'a).
class PendingIncomingCall {
  final SalahPrayer? prayer;
  final String? personId;
  final bool isDua;
  final bool isMyself;
  final bool isIndividual;

  /// Which individual du'a to open. Set only when [isIndividual] is true.
  final String? topicId;

  const PendingIncomingCall.prayer(SalahPrayer this.prayer)
    : personId = null,
      isDua = false,
      isMyself = false,
      isIndividual = false,
      topicId = null;

  const PendingIncomingCall.dua(this.personId)
    : prayer = null,
      isDua = true,
      isMyself = false,
      isIndividual = false,
      topicId = null;

  const PendingIncomingCall.myself()
    : prayer = null,
      personId = null,
      isDua = false,
      isMyself = true,
      isIndividual = false,
      topicId = null;

  const PendingIncomingCall.individual(this.topicId)
    : prayer = null,
      personId = null,
      isDua = false,
      isMyself = false,
      isIndividual = true;
}

/// Android-only bridge to a direct-launch native alarm (see
/// `IncomingCallAlarmReceiver.kt`) that force-foregrounds the app the
/// instant a prayer enters, or a du'a reminder with the full-screen
/// takeover on comes due, when "Display over other apps" is granted.
///
/// Why this exists: the ordinary notification's `fullScreenIntent` only
/// auto-presents as a full screen while the device is locked/off — while
/// unlocked and in another app, Android downgrades it to a heads-up banner
/// the user must tap, so the "incoming call" (or the du'a card) never
/// visibly takes over. This alarm closes that gap, the same way App Guard's
/// block screen already bypasses it. A no-op shell on every other platform.
class IncomingCallAlarmService {
  static const MethodChannel _channel = MethodChannel(
    'com.themuslimman.seerah/incoming_call',
  );

  static const _kindPrayer = 'prayer';
  static const _kindDua = 'dua';
  static const _kindMyself = 'myself';
  static const _kindIndividual = 'individual';

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  /// Schedules the direct-launch alarm for a prayer entering at
  /// [triggerAt], keyed by the same deterministic [id] as the prayer's
  /// primary notification so cancelling one id cancels both.
  Future<void> schedule({
    required int id,
    required SalahPrayer prayer,
    required DateTime triggerAt,
  }) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('schedule', {
        'id': id,
        'kind': _kindPrayer,
        'prayer': prayer.name,
        'triggerAtMillis': triggerAt.toUtc().millisecondsSinceEpoch,
      });
    } catch (e) {
      debugPrint('IncomingCallAlarm schedule failed: $e');
    }
  }

  /// Schedules the direct-launch alarm for a du'a reminder due at
  /// [triggerAt] (the full-screen takeover), keyed by the same
  /// deterministic [id] as the reminder's own notification so cancelling
  /// one id cancels both. [personId] is null for the general "loved ones"
  /// du'a.
  Future<void> scheduleDua({
    required int id,
    String? personId,
    required DateTime triggerAt,
  }) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('schedule', {
        'id': id,
        'kind': _kindDua,
        if (personId != null) 'personId': personId,
        'triggerAtMillis': triggerAt.toUtc().millisecondsSinceEpoch,
      });
    } catch (e) {
      debugPrint('IncomingCallAlarm scheduleDua failed: $e');
    }
  }

  /// Same direct-launch alarm, for a du'a-for-yourself reminder.
  Future<void> scheduleMyself({
    required int id,
    required DateTime triggerAt,
  }) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('schedule', {
        'id': id,
        'kind': _kindMyself,
        'triggerAtMillis': triggerAt.toUtc().millisecondsSinceEpoch,
      });
    } catch (e) {
      debugPrint('IncomingCallAlarm scheduleMyself failed: $e');
    }
  }

  /// Same direct-launch alarm, for one individual du'a.
  Future<void> scheduleIndividual({
    required int id,
    required String topicId,
    required DateTime triggerAt,
  }) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('schedule', {
        'id': id,
        'kind': _kindIndividual,
        'personId': topicId,
        'triggerAtMillis': triggerAt.toUtc().millisecondsSinceEpoch,
      });
    } catch (e) {
      debugPrint('IncomingCallAlarm scheduleIndividual failed: $e');
    }
  }

  Future<void> cancel(int id) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('cancel', {'id': id});
    } catch (e) {
      debugPrint('IncomingCallAlarm cancel failed: $e');
    }
  }

  Future<void> cancelAll() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('cancelAll');
    } catch (e) {
      debugPrint('IncomingCallAlarm cancelAll failed: $e');
    }
  }

  /// The native alarm calls this the moment a call is recorded, including
  /// when the app is already open (a resume never happens then).
  void listenForPendingCall(void Function() onPending) {
    if (!isSupported) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onPendingCall') onPending();
    });
  }

  /// Whether Android will actually launch a notification's full-screen
  /// intent. On Android 14 and newer this is a separate switch from
  /// notifications and from "Display over other apps". While it is off,
  /// the reminder stays a banner at the top of the screen.
  Future<bool> canUseFullScreenIntent() async {
    if (!isSupported) return true;
    try {
      return await _channel.invokeMethod<bool>('canUseFullScreenIntent') ??
          false;
    } catch (e) {
      debugPrint('IncomingCallAlarm canUseFullScreenIntent failed: $e');
      return false;
    }
  }

  /// Whether "Display over other apps" is granted — without it, this alarm
  /// can only record the pending call, never force-launch the app.
  Future<bool> hasOverlayPermission() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('hasOverlayPermission') ?? false;
    } catch (e) {
      debugPrint('IncomingCallAlarm hasOverlayPermission failed: $e');
      return false;
    }
  }

  /// Opens this app's system notification settings.
  Future<void> openNotificationSettings() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('openNotificationSettings');
    } catch (e) {
      debugPrint('IncomingCallAlarm openNotificationSettings failed: $e');
    }
  }

  /// Opens Android's "Display over other apps" system settings screen for
  /// this app, so the user can grant the permission [hasOverlayPermission]
  /// checks for.
  Future<void> requestOverlayPermission() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (e) {
      debugPrint('IncomingCallAlarm requestOverlayPermission failed: $e');
    }
  }

  /// Consumes (reads and clears) a pending direct-launch call recorded by
  /// the native alarm, if any. Call at cold start and on every app resume —
  /// whichever observes it first wins; the native side clears it so it is
  /// only ever presented once.
  Future<PendingIncomingCall?> consumePending() async {
    if (!isSupported) return null;
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(
        'consumePending',
      );
      if (raw == null) return null;
      if (raw['kind'] == _kindDua) {
        return PendingIncomingCall.dua(raw['personId'] as String?);
      }
      if (raw['kind'] == _kindMyself) {
        return const PendingIncomingCall.myself();
      }
      if (raw['kind'] == _kindIndividual) {
        return PendingIncomingCall.individual(raw['personId'] as String?);
      }
      final prayerName = raw['prayer'] as String?;
      final prayer = prayerName == null
          ? null
          : SalahPrayer.fromName(prayerName);
      return prayer == null ? null : PendingIncomingCall.prayer(prayer);
    } catch (e) {
      debugPrint('IncomingCallAlarm consumePending failed: $e');
      return null;
    }
  }
}

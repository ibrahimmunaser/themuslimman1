import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/salah_prayer.dart';

/// A guard window asking the main app to show the prayer call.
class PendingGuardCall {
  final SalahPrayer prayer;
  final String blockedPackage;

  const PendingGuardCall({required this.prayer, required this.blockedPackage});
}

/// An installed app the user could choose to guard. Phone/default SMS are
/// already excluded by the native side (see AppGuardPlugin, Android).
class GuardableApp {
  final String package;
  final String label;

  /// Coarse Android category: `social`, `video`, `game`, `audio`, `image`,
  /// `news`, or `other`. Used by quick-select presets.
  final String category;

  const GuardableApp({
    required this.package,
    required this.label,
    this.category = 'other',
  });

  factory GuardableApp.fromMap(Map<dynamic, dynamic> map) => GuardableApp(
    package: map['package'] as String,
    label: map['label'] as String,
    category: (map['category'] as String?) ?? 'other',
  );
}

/// Android-only bridge to App Guard: covers an app the user chose with the
/// "Allah is calling" screen for 15 minutes after a prayer enters, every
/// time they open it, until they Answer (goes home) or Decline (allowed for
/// the rest of this window).
///
/// A no-op shell on every other platform so callers never need `Platform.isAndroid`
/// guards of their own.
class AppGuardService {
  static const MethodChannel _channel = MethodChannel(
    'com.themuslimman.seerah/app_guard',
  );

  /// Mirrors [GuardFeature.ENABLED]. Play's special-use foreground-service
  /// declaration is approved, so the Salah settings section is shown on
  /// Android. Keep this false only if that service is removed again.
  static const bool _androidAppGuardEnabled = true;

  bool get isSupported =>
      !kIsWeb && Platform.isAndroid && _androidAppGuardEnabled;

  /// The guard service calls this when a chosen app is opened. The call
  /// screen is shown by the main engine, not a second one.
  void listenForGuardCall(void Function() onCall) {
    if (!isSupported) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onGuardCall') onCall();
    });
  }

  Future<PendingGuardCall?> consumeGuardScreen() async {
    if (!isSupported) return null;
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>('consumeGuardScreen');
      if (raw == null) return null;
      final prayer = SalahPrayer.fromName(raw['prayer'] as String? ?? '');
      if (prayer == null) return null;
      return PendingGuardCall(
        prayer: prayer,
        blockedPackage: raw['blockedPackage'] as String? ?? '',
      );
    } catch (e) {
      debugPrint('AppGuard consumeGuardScreen failed: $e');
      return null;
    }
  }

  /// Decline on the guard call: this app is allowed for the rest of the
  /// window, and the person is returned to it.
  Future<void> returnToGuardedApp(String package) async {
    if (!isSupported || package.isEmpty) return;
    try {
      await _channel.invokeMethod('returnToGuardedApp', {'package': package});
    } catch (e) {
      debugPrint('AppGuard returnToGuardedApp failed: $e');
    }
  }

  Future<bool> hasUsageAccess() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('hasUsageAccess') ?? false;
    } catch (e) {
      debugPrint('AppGuard hasUsageAccess failed: $e');
      return false;
    }
  }

  Future<void> requestUsageAccess() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('requestUsageAccess');
    } catch (e) {
      debugPrint('AppGuard requestUsageAccess failed: $e');
    }
  }

  Future<bool> hasOverlayPermission() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('hasOverlayPermission') ?? false;
    } catch (e) {
      debugPrint('AppGuard hasOverlayPermission failed: $e');
      return false;
    }
  }

  Future<void> requestOverlayPermission() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (e) {
      debugPrint('AppGuard requestOverlayPermission failed: $e');
    }
  }

  /// Both special permissions the guard feature needs to actually work.
  Future<bool> hasAllPermissions() async {
    if (!isSupported) return false;
    final usage = await hasUsageAccess();
    final overlay = await hasOverlayPermission();
    return usage && overlay;
  }

  Future<List<GuardableApp>> getInstalledApps() async {
    if (!isSupported) return const [];
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>(
        'getInstalledApps',
      );
      return (raw ?? const [])
          .map((e) => GuardableApp.fromMap(e as Map<dynamic, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('AppGuard getInstalledApps failed: $e');
      return const [];
    }
  }

  static final Map<String, Uint8List?> _iconCache = {};

  /// Launcher icon for [package], or null when this platform has no guard
  /// or the package has no icon. Cached so scrolling the picker does not
  /// ask Android again.
  Future<Uint8List?> appIcon(String package) async {
    if (!isSupported) return null;
    if (_iconCache.containsKey(package)) return _iconCache[package];
    try {
      final raw = await _channel.invokeMethod<Uint8List>('getAppIcon', {
        'package': package,
      });
      _iconCache[package] = raw;
      return raw;
    } catch (e) {
      debugPrint('AppGuard getAppIcon failed: $e');
      _iconCache[package] = null;
      return null;
    }
  }

  Future<void> setGuardEnabled(bool enabled) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('setGuardEnabled', {'enabled': enabled});
    } catch (e) {
      debugPrint('AppGuard setGuardEnabled failed: $e');
    }
  }

  Future<void> setGuardedPackages(List<String> packages) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('setGuardedPackages', {'packages': packages});
    } catch (e) {
      debugPrint('AppGuard setGuardedPackages failed: $e');
    }
  }

  /// Remembers several days of the five daily prayer times so the block
  /// screen can name the prayer in progress. Duha and Qiyam are not included.
  Future<void> setDailyPrayerTimes(List<MapEntry<SalahPrayer, DateTime>> times) async {
    if (!isSupported || times.isEmpty) return;
    try {
      await _channel.invokeMethod('setDailyPrayerTimes', {
        'times': [
          for (final entry in times)
            {
              'prayer': entry.key.name,
              'at': entry.value.millisecondsSinceEpoch,
            },
        ],
      });
    } catch (e) {
      debugPrint('AppGuard setDailyPrayerTimes failed: $e');
    }
  }

  /// Schedules the 15-minute guard window to start at [triggerAt] (the
  /// prayer's entry time), keyed by the same deterministic [id] as the
  /// prayer's primary notification, so cancelling one id cancels both.
  Future<void> scheduleGuardWindow({
    required int id,
    required String prayer,
    required DateTime triggerAt,
  }) async {
    if (!isSupported) return;
    // Only the five daily prayers arm a window. Duha and Qiyam never do.
    if (SalahPrayer.fromName(prayer) == null) return;
    try {
      await _channel.invokeMethod('scheduleGuardWindow', {
        'id': id,
        'prayer': prayer,
        'triggerAtMillis': triggerAt.toUtc().millisecondsSinceEpoch,
      });
    } catch (e) {
      debugPrint('AppGuard scheduleGuardWindow failed: $e');
    }
  }

  Future<void> cancelGuardWindow(int id) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('cancelGuardWindow', {'id': id});
    } catch (e) {
      debugPrint('AppGuard cancelGuardWindow failed: $e');
    }
  }

  Future<void> cancelAllGuardWindows() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod('cancelAllGuardWindows');
    } catch (e) {
      debugPrint('AppGuard cancelAllGuardWindows failed: $e');
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The three choices on the Morning adhkar settings page. The Arabic text
/// itself is always shown -- it is the original, not a setting.
class AdhkarPrefs {
  /// Play the Arabic recitation.
  final bool playArabic;

  /// Show the dhikr in the app language, under the Arabic.
  final bool showTranslation;

  /// Speak the dhikr in the app language.
  final bool playTranslation;

  const AdhkarPrefs({
    this.playArabic = true,
    this.showTranslation = true,
    this.playTranslation = false,
  });

  AdhkarPrefs copyWith({
    bool? playArabic,
    bool? showTranslation,
    bool? playTranslation,
  }) => AdhkarPrefs(
    playArabic: playArabic ?? this.playArabic,
    showTranslation: showTranslation ?? this.showTranslation,
    playTranslation: playTranslation ?? this.playTranslation,
  );
}

const adhkarPlayArabicKey = 'adhkar_play_arabic';
const adhkarShowTranslationKey = 'adhkar_show_translation';
const adhkarPlayTranslationKey = 'adhkar_play_translation';

class AdhkarPrefsNotifier extends Notifier<AdhkarPrefs> {
  bool _disposed = false;

  @override
  AdhkarPrefs build() {
    ref.onDispose(() => _disposed = true);
    _load();
    return const AdhkarPrefs();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final saved = AdhkarPrefs(
        playArabic: p.getBool(adhkarPlayArabicKey) ?? true,
        showTranslation: p.getBool(adhkarShowTranslationKey) ?? true,
        playTranslation: p.getBool(adhkarPlayTranslationKey) ?? false,
      );
      if (!_disposed) state = saved;
    } catch (_) {
      // No stored settings available (for example in a test): keep defaults.
    }
  }

  Future<void> _save(String key, bool value) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(key, value);
    } catch (_) {}
  }

  void setPlayArabic(bool v) {
    state = state.copyWith(playArabic: v);
    _save(adhkarPlayArabicKey, v);
  }

  void setShowTranslation(bool v) {
    state = state.copyWith(showTranslation: v);
    _save(adhkarShowTranslationKey, v);
  }

  void setPlayTranslation(bool v) {
    state = state.copyWith(playTranslation: v);
    _save(adhkarPlayTranslationKey, v);
  }
}

final adhkarPrefsProvider = NotifierProvider<AdhkarPrefsNotifier, AdhkarPrefs>(
  AdhkarPrefsNotifier.new,
);

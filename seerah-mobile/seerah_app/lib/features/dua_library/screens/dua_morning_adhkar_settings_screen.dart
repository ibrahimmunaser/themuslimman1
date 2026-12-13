import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../data/adhkar_prefs.dart';

/// What the Morning adhkar page shows and plays: the Arabic and the app
/// language, each with its own display toggle and its own audio toggle.
///
/// Arabic is the original text, so when the app itself is in Arabic there are
/// no separate translation toggles.
class DuaMorningAdhkarSettingsScreen extends ConsumerWidget {
  const DuaMorningAdhkarSettingsScreen({super.key, this.titleKey = 'adhkarSettings'});

  /// The adhkarPrefsProvider settings are shared by the Morning and Evening
  /// Adhkar screens, so this screen is reused for both; only the app-bar
  /// title key differs.
  final String titleKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    final prefs = ref.watch(adhkarPrefsProvider);
    final notifier = ref.read(adhkarPrefsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(t(lang, titleKey))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _toggle(
            key: 'adhkar-setting-play-arabic',
            title: t(lang, 'adhkarOptPlayArabic'),
            value: prefs.playArabic,
            onChanged: notifier.setPlayArabic,
          ),
          if (lang != 'ar') ...[
            _toggle(
              key: 'adhkar-setting-show-own',
              title: t(lang, 'adhkarOptShowOwn'),
              value: prefs.showTranslation,
              onChanged: notifier.setShowTranslation,
            ),
            _toggle(
              key: 'adhkar-setting-play-own',
              title: t(lang, 'adhkarOptPlayOwn'),
              value: prefs.playTranslation,
              onChanged: notifier.setPlayTranslation,
            ),
          ],
        ],
      ),
    );
  }

  Widget _toggle({
    required String key,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
        ),
        child: SwitchListTile(
          key: ValueKey(key),
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.gold,
          activeTrackColor: AppColors.gold.withValues(alpha: 0.45),
          title: Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

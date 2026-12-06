import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../data/dua_myself_store.dart';

/// Saved choices for a single du'a: names first, and whether to show Arabic.
class DuaMyselfSettingsScreen extends ConsumerStatefulWidget {
  const DuaMyselfSettingsScreen({super.key});

  @override
  ConsumerState<DuaMyselfSettingsScreen> createState() =>
      _DuaMyselfSettingsScreenState();
}

class _DuaMyselfSettingsScreenState
    extends ConsumerState<DuaMyselfSettingsScreen> {
  bool _arabic = false;
  bool _hideAmeen = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final arabic = await DuaMyselfStore.showIndividualArabic();
    final hideAmeen = await DuaMyselfStore.hideAmeen();
    if (!mounted) return;
    setState(() {
      _arabic = arabic;
      _hideAmeen = hideAmeen;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t(lang, 'duaMyselfSettings'))),
      body: _ready
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (lang != 'ar') ...[
                  _SettingSwitch(
                    value: _arabic,
                    title: t(lang, 'duaMyselfIndividualArabic'),
                    subtitle: t(lang, 'duaMyselfIndividualArabicHint'),
                    onChanged: (value) {
                      setState(() => _arabic = value);
                      DuaMyselfStore.setShowIndividualArabic(value);
                    },
                  ),
                ],
                const SizedBox(height: 12),
                _SettingSwitch(
                  value: _hideAmeen,
                  title: t(lang, 'duaMyselfHideAmeen'),
                  subtitle: t(lang, 'duaMyselfHideAmeenHint'),
                  onChanged: (value) {
                    setState(() => _hideAmeen = value);
                    DuaMyselfStore.setHideAmeen(value);
                  },
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.onChanged,
  });

  final bool value;
  final String title;
  final String subtitle;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.border),
      ),
      child: SwitchListTile(
        value: value,
        activeThumbColor: AppColors.gold,
        activeTrackColor: AppColors.gold.withValues(alpha: 0.45),
        title: Text(
          title,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: AppColors.textSecondary, height: 1.35),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

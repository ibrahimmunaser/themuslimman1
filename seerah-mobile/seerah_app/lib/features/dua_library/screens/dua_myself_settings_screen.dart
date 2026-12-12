import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../salah/state/app_controller.dart';
import '../data/dua_myself_store.dart';
import '../widgets/myself_reminder_card.dart';

/// Saved choices for a single du'a: names first, and whether to show Arabic.
class DuaMyselfSettingsScreen extends ConsumerStatefulWidget {
  const DuaMyselfSettingsScreen({super.key});

  @override
  ConsumerState<DuaMyselfSettingsScreen> createState() =>
      _DuaMyselfSettingsScreenState();
}

class _DuaMyselfSettingsScreenState
    extends ConsumerState<DuaMyselfSettingsScreen> {
  bool _guidedArabic = false;
  bool _arabic = false;
  bool _guidedTranslit = true;
  bool _translit = true;
  int _seconds = 30;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final guidedArabic = await DuaMyselfStore.includeArabic();
    final arabic = await DuaMyselfStore.showIndividualArabic();
    final guidedTranslit = await DuaMyselfStore.showGuidedTransliteration();
    final translit = await DuaMyselfStore.showIndividualTransliteration();
    final saved = await DuaMyselfStore.individualSeconds();
    if (!mounted) return;
    // Until a choice is made, show the app-wide du'a duration.
    final seconds =
        saved ??
        (provider.Provider.of<AppController>(
                  context,
                  listen: false,
                ).settings.duaCardSeconds ==
                60
            ? 60
            : 30);
    setState(() {
      _guidedArabic = guidedArabic;
      _arabic = arabic;
      _guidedTranslit = guidedTranslit;
      _translit = translit;
      _seconds = seconds;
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
                Text(
                  t(lang, 'duaMyselfEverything'),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                MyselfReminderCard(
                  target: MyselfReminderTarget.guided,
                  leading: lang == 'ar'
                      ? null
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ArabicSwitch(
                              value: _guidedArabic,
                              title: t(lang, 'duaMyselfIndividualArabic'),
                              subtitle: t(lang, 'duaMyselfGuidedArabicHint'),
                              onChanged: (value) {
                                setState(() => _guidedArabic = value);
                                DuaMyselfStore.setIncludeArabic(value);
                              },
                            ),
                            _ArabicSwitch(
                              key: const ValueKey('dua-guided-transliteration'),
                              value: _guidedTranslit,
                              title: t(lang, 'duaMyselfShowTransliteration'),
                              subtitle: t(lang, 'duaMyselfGuidedArabicHint'),
                              onChanged: (value) {
                                setState(() => _guidedTranslit = value);
                                DuaMyselfStore.setShowGuidedTransliteration(
                                  value,
                                );
                              },
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 22),
                Text(
                  t(lang, 'duaMyselfIndividualHeading'),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                MyselfReminderCard(
                  target: MyselfReminderTarget.individual,
                  leading: lang == 'ar'
                      ? null
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ArabicSwitch(
                              value: _arabic,
                              title: t(lang, 'duaMyselfIndividualArabic'),
                              subtitle: t(
                                lang,
                                'duaMyselfIndividualArabicHint',
                              ),
                              onChanged: (value) {
                                setState(() => _arabic = value);
                                DuaMyselfStore.setShowIndividualArabic(value);
                              },
                            ),
                            _ArabicSwitch(
                              key: const ValueKey(
                                'dua-individual-transliteration',
                              ),
                              value: _translit,
                              title: t(lang, 'duaMyselfShowTransliteration'),
                              subtitle: t(
                                lang,
                                'duaMyselfIndividualArabicHint',
                              ),
                              onChanged: (value) {
                                setState(() => _translit = value);
                                DuaMyselfStore.setShowIndividualTransliteration(
                                  value,
                                );
                              },
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                _SettingChoice(
                  title: t(lang, 'duaMyselfLength'),
                  subtitle: t(lang, 'duaMyselfLengthHint'),
                  value: _seconds,
                  choices: [
                    (30, t(lang, 'duaMyselfSeconds30')),
                    (60, t(lang, 'duaMyselfMinute1')),
                  ],
                  onChanged: (value) {
                    setState(() => _seconds = value);
                    DuaMyselfStore.setIndividualSeconds(value);
                  },
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ArabicSwitch extends StatelessWidget {
  const _ArabicSwitch({
    super.key,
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
    return SwitchListTile(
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
    );
  }
}

/// A two-way choice, in the same card as the switches.
class _SettingChoice extends StatelessWidget {
  const _SettingChoice({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.choices,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final int value;
  final List<(int, String)> choices;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: AppColors.textSecondary, height: 1.35),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  selectedForegroundColor: AppColors.background,
                  selectedBackgroundColor: AppColors.gold,
                  side: BorderSide(color: AppColors.border),
                ),
                segments: [
                  for (final choice in choices)
                    ButtonSegment(
                      value: choice.$1,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(choice.$2),
                      ),
                    ),
                ],
                selected: {value},
                onSelectionChanged: (selection) => onChanged(selection.first),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

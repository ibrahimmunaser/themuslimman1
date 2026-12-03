import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/salah_phrases.dart';
import '../models/dua_library_models.dart';
import 'allah_names_screen.dart';
import '../providers/dua_favorites_provider.dart';

/// Latin reading line under the Arabic. The selected language's own
/// spelling wins. Until a language has one, the English transliteration
/// is the reading aid.
String? _readingLine(DuaEntry entry, String lang, DuaLanguageText shown) {
  if (lang == 'id') {
    final indonesian = entry.idTransliteration?.trim();
    if (indonesian != null && indonesian.isNotEmpty) return indonesian;
  }
  final own = shown.transliteration?.trim();
  if (own != null && own.isNotEmpty) return own;
  if (lang == 'ar') return null;
  final english = entry.texts['en']?.transliteration?.trim();
  if (english == null || english.isEmpty) return null;
  return english;
}

/// Citation lines keep the collection name and number. Only the English
/// "narrated by" lead-in is written in the app language.
String _localizedSource(String lang, String source) {
  const narrated = <String, String>{
    'ar': 'رواه',
    'fr': 'rapporté par',
    'es': 'narrado por',
    'de': 'überliefert von',
    'tr': 'rivayet eden',
    'ur': 'راوی',
    'id': 'diriwayatkan oleh',
    'ms': 'diriwayatkan oleh',
    'hi': 'वर्णन',
    'bn': 'বর্ণনা',
    'fa': 'روایت',
    'ru': 'передал',
    'zh': '传述',
    'sw': 'alipokea',
  };
  final word = narrated[lang];
  if (word == null) return source;
  return source.replaceAll('narrated by', word);
}

/// One du'a at a time, as a card: Arabic, transliteration, translation, and
/// the source. [entries] are the group you can move through, such as every
/// du'a under "Upon breaking fast".
class DuaEntryDetailScreen extends ConsumerStatefulWidget {
  final List<DuaEntry> entries;
  final int initialIndex;

  /// The group name in the app bar. Falls back to the current du'a's title.
  final String? screenTitle;

  const DuaEntryDetailScreen({
    super.key,
    required this.entries,
    this.initialIndex = 0,
    this.screenTitle,
  });

  @override
  ConsumerState<DuaEntryDetailScreen> createState() =>
      _DuaEntryDetailScreenState();
}

class _DuaEntryDetailScreenState extends ConsumerState<DuaEntryDetailScreen> {
  late final PageController _pages;
  late int _index;
  final Map<String, int> _counts = {};

  @override
  void initState() {
    super.initState();
    final last = widget.entries.length - 1;
    _index = widget.initialIndex.clamp(0, last < 0 ? 0 : last);
    _pages = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _markRead(String id) async {
    await ref.read(duaReadProvider.notifier).mark(id);
    if (!mounted) return;
    if (_index < widget.entries.length - 1) {
      _go(_index + 1);
      return;
    }
    Navigator.of(context).pop();
  }

  void _tapCount(DuaEntry entry) {
    final goal = entry.repetitions;
    if (goal == null) return;
    final current = _counts[entry.id] ?? 0;
    if (current >= goal) return;
    setState(() => _counts[entry.id] = current + 1);
  }

  void _go(int next) {
    if (next < 0 || next >= widget.entries.length) return;
    _pages.animateToPage(
      next,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final readIds = ref.watch(duaReadProvider);
    final entries = widget.entries;
    final entry = entries[_index];
    final title = widget.screenTitle ?? entry.displayTitle(lang);
    final several = entries.length > 1;
    final canBack = _index > 0;
    final canForward = _index < entries.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          if (several) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              _PageArrow(
                icon: Icons.chevron_left_rounded,
                enabled: canBack,
                onPressed: () => _go(_index - 1),
              ),
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      tv(lang, 'duaCardOf', {
                        'n': _index + 1,
                        'm': entries.length,
                      }),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              _PageArrow(
                icon: Icons.chevron_right_rounded,
                enabled: canForward,
                onPressed: () => _go(_index + 1),
              ),
            ],
          ),
          ],
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: entries.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final item = entries[i];
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: Column(
                    children: [
                      _DuaCard(
                        entry: item,
                        lang: lang,
                        count: _counts[item.id] ?? 0,
                        onCount: () => _tapCount(item),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: 180,
                            maxWidth: MediaQuery.sizeOf(context).width - 48,
                          ),
                          child: _ActionButton(
                        icon: Icons.check_rounded,
                        label: t(lang, 'markAsRead'),
                        filled: true,
                        marked: readIds.contains(item.id),
                        onPressed: () => _markRead(item.id),
                      ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PageArrow extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;

  const _PageArrow({
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon, size: 28),
      color: AppColors.textPrimary,
      disabledColor: AppColors.textMuted.withValues(alpha: 0.35),
    );
  }
}

class _DuaCard extends ConsumerWidget {
  final DuaEntry entry;
  final String lang;
  final int count;
  final VoidCallback onCount;

  const _DuaCard({
    required this.entry,
    required this.lang,
    required this.count,
    required this.onCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = entry.textFor(lang);
    final transliteration = _readingLine(entry, lang, result.text);
    final isFavorite = ref.watch(
      duaFavoritesProvider.select((s) => s.contains(entry.id)),
    );
    final cardColor = Color.lerp(AppColors.background, AppColors.textPrimary, 0.06)!;

    final note = Color.lerp(AppColors.textMuted, AppColors.textPrimary, 0.45)!;
    final countLabel = entry.repetitionLabel != null
        ? translateSalah(lang, entry.repetitionLabel!)
        : (entry.repetitions == null
              ? null
              : tv(lang, 'duaRepeatTimes', {'n': entry.repetitions}));

    return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.16),
                blurRadius: 36,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Material(
            color: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
              side: BorderSide(color: AppColors.gold, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 12, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_horiz_rounded,
                        color: AppColors.textSecondary,
                      ),
                      onSelected: (value) {
                        if (value == 'favorite') {
                          ref
                              .read(duaFavoritesProvider.notifier)
                              .toggle(entry.id);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'favorite',
                          child: Text(
                            t(
                              lang,
                              isFavorite
                                  ? 'removeFromFavorites'
                                  : 'addToFavorites',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                        children: [
                          Text(
                            entry.arabic,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontSize: 26,
                              height: 1.9,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (transliteration != null) ...[
                            const SizedBox(height: 18),
                            Text(
                              transliteration,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                fontStyle: FontStyle.italic,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Text(
                            result.text.translation,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _localizedSource(lang, entry.source),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: note,
                            ),
                          ),
                          NamesInDua(arabic: entry.arabic),
                          if (entry.repetitionSource != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              entry.repetitionSource!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: note,
                              ),
                            ),
                          ],
                          if (countLabel != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              countLabel,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: note,
                              ),
                            ),
                          ],
                          if (entry.repetitions != null) ...[
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: onCount,
                              child: Text(
                                '${t(lang, 'tapToCount')} · $count/${entry.repetitions}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                          if (result.isPending) ...[
                            const SizedBox(height: 10),
                            Text(
                              t(lang, 'duaTranslationPending'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                ],
              ),
            ),
          ),
        ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;
  final bool marked;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.filled,
    this.marked = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final background = marked
        ? AppColors.gold
        : filled
        ? AppColors.surface
        : Colors.transparent;
    final foreground = marked ? AppColors.onGold : AppColors.textPrimary;
    final border = AppColors.gold;
    return Material(
      color: background,
      shape: StadiumBorder(side: BorderSide(color: border, width: 1.4)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: foreground, size: 22),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/dua_taxonomy_strings.dart';
import '../data/dua_entries.dart';
import '../models/dua_library_models.dart';
import 'dua_entry_detail_screen.dart';

/// Lists every [DuaEntry] seeded for one [DuaSubcategory]. Shows an honest
/// "coming soon" state — not an empty list — when nothing's seeded yet,
/// since the full taxonomy is browsable before all content is written.
class DuaSubcategoryScreen extends ConsumerWidget {
  final DuaSubcategory subcategory;
  const DuaSubcategoryScreen({super.key, required this.subcategory});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    final entries = duaEntriesForSubcategory(subcategory.id);
    if (entries.isNotEmpty) {
      return DuaEntryDetailScreen(
        entries: entries,
        screenTitle: duaTaxonomyLabel(lang, subcategory.id, subcategory.title),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(duaTaxonomyLabel(lang, subcategory.id, subcategory.title)),
      ),
      body: const _ComingSoon(),
    );
  }
}

class _ComingSoon extends ConsumerWidget {
  const _ComingSoon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.hourglass_top_rounded,
              size: 36,
              color: AppColors.textReadable,
            ),
            const SizedBox(height: 12),
            Text(
              t(lang, 'duaComingSoon'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textReadable, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/dua_taxonomy_strings.dart';
import '../data/dua_taxonomy.dart';
import '../models/dua_library_models.dart';
import 'dua_category_screen.dart';

/// Top level of "Duas & Dhikr": lists a [DuaSection]'s categories (e.g.
/// "Daily Life" \u2192 Sleep & Waking / Bathroom / Wudu / \u2026). Reached
/// from [DuaSectionsScreen] below — one tap per section.
class DuaSectionCategoriesScreen extends ConsumerWidget {
  final DuaSection section;
  const DuaSectionCategoriesScreen({super.key, required this.section});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(duaTaxonomyLabel(lang, section.id, section.title)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: section.categories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final category = section.categories[i];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              title: Text(
                duaTaxonomyLabel(lang, category.id, category.title),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                tv(lang, 'nTopics', {'n': category.subcategories.length}),
                style: TextStyle(fontSize: 12.5, color: AppColors.textReadable),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.gold,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DuaCategoryScreen(category: category),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The 5 top-level sections of the "Duas & Dhikr" browser: Daily Life,
/// Prayer & Remembrance, Personal Needs, Special Occasions. "For Loved
/// Ones" is intentionally not one of these — it's the separate, existing
/// saved-people/reminders feature, surfaced as its own card one level up
/// (see dua_library_home_screen.dart).
class DuaSectionsScreen extends ConsumerWidget {
  const DuaSectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t(lang, 'duasAndDhikr'))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: kDuaTaxonomy.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final section = kDuaTaxonomy[i];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              title: Text(
                duaTaxonomyLabel(lang, section.id, section.title),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                tv(lang, 'nCategories', {'n': section.categories.length}),
                style: TextStyle(fontSize: 12.5, color: AppColors.textReadable),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.gold,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DuaSectionCategoriesScreen(section: section),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

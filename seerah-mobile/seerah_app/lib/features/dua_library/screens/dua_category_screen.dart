import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/dua_taxonomy_strings.dart';
import '../models/dua_library_models.dart';
import 'dua_subcategory_screen.dart';

/// Lists a [DuaCategory]'s subcategories (e.g. "Food & Drink" \u2192
/// "Before eating" / "After eating" / \u2026).
class DuaCategoryScreen extends ConsumerWidget {
  final DuaCategory category;
  const DuaCategoryScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(duaTaxonomyLabel(lang, category.id, category.title)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: category.subcategories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final sub = category.subcategories[i];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              title: Text(
                duaTaxonomyLabel(lang, sub.id, sub.title),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.gold,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DuaSubcategoryScreen(subcategory: sub),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

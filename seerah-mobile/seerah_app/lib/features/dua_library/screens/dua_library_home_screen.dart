import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../iman_heart/iman_heart_widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../salah/screens/dua_reminders_screen.dart';
import 'dua_evening_adhkar_screen.dart';
import 'dua_for_yourself_screen.dart';
import 'dua_morning_adhkar_screen.dart';
import '../data/dua_entries.dart';
import '../models/dua_library_models.dart';
import '../providers/dua_favorites_provider.dart';
import 'dua_entry_detail_screen.dart';
import 'dua_search_screen.dart';
import '../../tour/app_tour.dart';
import 'dua_sections_screen.dart';
import 'allah_names_screen.dart';
import 'tasbeeh_screen.dart';

/// Entry point for the whole Dua feature: Favorites + Search pinned at
/// the top (per the user's spec), then the two things that live under the
/// "Dua" umbrella \u2014 the existing "For Loved Ones" reminders feature,
/// and the new "Duas & Dhikr" browser.
class DuaLibraryHomeScreen extends ConsumerWidget {
  const DuaLibraryHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    final favoriteIds = ref.watch(duaFavoritesProvider);
    final favoriteEntries = favoriteIds
        .map(duaEntryById)
        .whereType<DuaEntry>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(t(lang, 'duaTabTitle')),
        actions: const [ImanHeartButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          KeyedSubtree(
            key: AppTourTargets.duaSearch,
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.border),
              ),
              child: ListTile(
                leading: Icon(Icons.search_rounded, color: AppColors.gold),
                title: Text(t(lang, 'searchDuas')),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DuaSearchScreen()),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _AdhkarShortcut(
                  key: const ValueKey('dua-morning-adhkar'),
                  title: t(lang, 'morningAdhkar'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DuaMorningAdhkarScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _AdhkarShortcut(
                  key: const ValueKey('dua-evening-adhkar'),
                  title: t(lang, 'eveningAdhkar'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DuaEveningAdhkarScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (favoriteEntries.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6, top: 4),
              child: Text(
                t(lang, 'favorites'),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textReadable,
                  fontSize: 13,
                ),
              ),
            ),
            ...favoriteEntries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.star_rounded, color: AppColors.gold),
                    title: Text(
                      e.displayTitle(lang),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DuaEntryDetailScreen(
                          entries: favoriteEntries,
                          initialIndex: favoriteEntries.indexOf(e),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          _LibraryCard(
            icon: Icons.person_rounded,
            title: t(lang, 'forYourself'),
            subtitle: t(lang, 'forYourselfSubtitle'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DuaForYourselfScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _LibraryCard(
            tourKey: AppTourTargets.duaLoved,
            icon: Icons.favorite_rounded,
            title: t(lang, 'forLovedOnes'),
            subtitle: t(lang, 'forLovedOnesSubtitle'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DuaRemindersScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _LibraryCard(
            tourKey: AppTourTargets.duaLibrary,
            icon: Icons.menu_book_rounded,
            title: t(lang, 'duasAndDhikr'),
            subtitle: t(lang, 'duasAndDhikrSubtitle'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DuaSectionsScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _LibraryCard(
            icon: Icons.auto_awesome_rounded,
            title: t(lang, 'namesOfAllah'),
            subtitle: t(lang, 'namesOfAllahSubtitle'),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AllahNamesScreen())),
          ),
          const SizedBox(height: 10),
          _LibraryCard(
            icon: Icons.blur_circular_rounded,
            title: t(lang, 'tasbeehTitle'),
            subtitle: t(lang, 'tasbeehSubtitle'),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const TasbeehScreen())),
          ),
        ],
      ),
    );
  }
}

/// A short gold outline, title only, so a daily adhkar is one tap.
class _AdhkarShortcut extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _AdhkarShortcut({super.key, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.55)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _LibraryCard extends StatelessWidget {
  final Key? tourKey;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LibraryCard({
    this.tourKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: tourKey,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: AppColors.gold),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: AppColors.gold),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../data/dua_entries.dart';
import '../data/dua_myself_topics.dart';
import 'dua_morning_adhkar_screen.dart';
import 'dua_myself_session_screen.dart';
import 'dua_myself_settings_screen.dart';

/// Du'a for Myself: one topic at a time.
class DuaForYourselfScreen extends ConsumerWidget {
  const DuaForYourselfScreen({super.key});

  /// A topic opens on the heart page. Feelings still need a choice first,
  /// and that choice opens the heart page too.
  void _openTopic(BuildContext context, DuaMyselfTopic topic, String lang) {
    final entry = duaEntryById(topic.entryId ?? '');
    if (entry != null) {
      openDuaForYourselfCard(context, entry, lang, titleKey: topic.titleKey);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DuaMyselfSessionScreen(topicId: topic.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(t(lang, 'forYourself')),
        actions: [
          IconButton(
            tooltip: t(lang, 'duaMyselfSettings'),
            icon: Icon(Icons.settings_outlined, color: AppColors.gold),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const DuaMyselfSettingsScreen(),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _TopicCard(
            key: const ValueKey('dua-myself-everything'),
            title: t(lang, 'duaMyselfEverything'),
            subtitle: t(lang, 'duaMyselfEverythingBody'),
            badge: t(lang, 'duaMyselfEverythingBadge'),
            featured: true,
            onTap: () => openDuaForYourselfEverything(context, lang),
          ),
          const SizedBox(height: 10),
          _TopicCard(
            key: const ValueKey('dua-myself-own-words'),
            title: t(lang, 'duaMyselfOwnWords'),
            subtitle: t(lang, 'duaMyselfOwnWordsBody'),
            onTap: () => openDuaForYourselfOwnWords(context),
          ),
          const SizedBox(height: 10),
          _TopicCard(
            key: const ValueKey('dua-morning-adhkar'),
            title: t(lang, 'morningAdhkar'),
            subtitle: t(lang, 'morningAdhkarSubtitle'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DuaMorningAdhkarScreen()),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Text(
              t(lang, 'duaMyselfOrChoose'),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          for (final topic in kDuaMyselfTopics) ...[
            _TopicCard(
              key: ValueKey('dua-myself-topic-${topic.id}'),
              title: t(lang, topic.titleKey),
              compact: true,
              onTap: () => _openTopic(context, topic, lang),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? badge;
  final bool featured;
  final bool compact;
  final VoidCallback onTap;

  const _TopicCard({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.featured = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: featured ? AppColors.gold.withValues(alpha: 0.16) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: AppColors.gold.withValues(alpha: featured ? 1 : 0.45),
          width: featured ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: compact ? 10 : 14,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badge != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badge!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                            color: AppColors.onGold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: featured ? 18 : (compact ? 15 : 16),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.gold),
            ],
          ),
        ),
      ),
    );
  }
}

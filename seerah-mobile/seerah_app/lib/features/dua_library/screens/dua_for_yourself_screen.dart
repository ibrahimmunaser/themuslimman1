import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../data/dua_entries.dart';
import '../data/dua_myself_topics.dart';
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
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              t(lang, 'duaMyselfOrChoose'),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _TopicList(
            topics: kDuaMyselfTopics,
            lang: lang,
            onOpen: (topic) => _openTopic(context, topic, lang),
          ),
        ],
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool featured;
  final VoidCallback onTap;

  const _TopicCard({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.featured = false,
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: featured ? 18 : 16,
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

/// One bordered list. Each topic stays one tap, with a divider instead of
/// its own card.
class _TopicList extends StatelessWidget {
  final List<DuaMyselfTopic> topics;
  final String lang;
  final ValueChanged<DuaMyselfTopic> onOpen;

  const _TopicList({
    required this.topics,
    required this.lang,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < topics.length; i++) ...[
            if (i > 0) Divider(height: 1, color: AppColors.border),
            InkWell(
              key: ValueKey('dua-myself-topic-${topics[i].id}'),
              onTap: () => onOpen(topics[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t(lang, topics[i].titleKey),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.gold),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

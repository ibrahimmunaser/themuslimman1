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
  void _openTopic(
    BuildContext context,
    DuaMyselfTopic topic,
    String lang,
  ) {
    final entry = duaEntryById(topic.entryId ?? '');
    if (entry != null) {
      openDuaForYourselfCard(context, entry, lang);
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
          for (final topic in kDuaMyselfTopics) ...[
            _TopicCard(
              key: ValueKey('dua-myself-topic-${topic.id}'),
              title: t(lang, topic.titleKey),
              onTap: () => _openTopic(context, topic, lang),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _TopicCard({
    super.key,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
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

import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../services/quran_progress_service.dart';
import '../utils/quran_l10n.dart';

/// This phone's reading rank. The heart is today's hasanat, or all-time
/// hasanat. There is no list of other people: scores are not shared.
class QuranLeaderboardScreen extends ConsumerStatefulWidget {
  const QuranLeaderboardScreen({super.key});

  @override
  ConsumerState<QuranLeaderboardScreen> createState() =>
      _QuranLeaderboardScreenState();
}

class _QuranLeaderboardScreenState
    extends ConsumerState<QuranLeaderboardScreen> {
  QuranStats _today = const QuranStats();
  QuranStats _all = const QuranStats();
  bool _allTime = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = QuranProgressService.instance;
    final today = await progress.statsFor(QuranStatsPeriod.today);
    final all = await progress.statsFor(QuranStatsPeriod.allTime);
    if (!mounted) return;
    setState(() {
      _today = today;
      _all = all;
      _ready = true;
    });
  }

  String _name() {
    final user = ref.watch(authProvider).user;
    final name = user?.name?.trim() ?? '';
    if (name.isNotEmpty && user?.isAnonymous != true) return name;
    return qc(context, 'leaderboardYou');
  }

  @override
  Widget build(BuildContext context) {
    final stats = _allTime ? _all : _today;
    final name = _name();
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(qc(context, 'personalRecords')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (!_allTime) ...[
            Text(
              qc(context, 'leaderboardDaily'),
              style: TextStyle(color: AppColors.textReadable, height: 1.35),
            ),
            const SizedBox(height: 14),
          ],
          SegmentedButton<bool>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              selectedBackgroundColor: AppColors.gold,
              selectedForegroundColor: AppColors.onGold,
            ),
            segments: [
              ButtonSegment(value: false, label: Text(qc(context, 'today'))),
              ButtonSegment(value: true, label: Text(qc(context, 'allTime'))),
            ],
            selected: {_allTime},
            onSelectionChanged: (selection) =>
                setState(() => _allTime = selection.first),
          ),
          const SizedBox(height: 16),
          _RankCard(name: name, stats: _ready ? stats : const QuranStats()),
        ],
      ),
    );
  }
}

class _RankCard extends StatelessWidget {
  final String name;
  final QuranStats stats;

  const _RankCard({required this.name, required this.stats});

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? '?'
        : String.fromCharCodes(trimmed.runes.take(1)).toUpperCase();
    return Card(
      key: const ValueKey('leaderboard-you'),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.gold),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.surface,
              child: Text(
                '1',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.gold,
              child: Text(
                initial,
                style: TextStyle(
                  color: AppColors.onGold,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${stats.versesRead} ${qc(context, 'verses')}'
                    ' · ${_formatDuration(stats.secondsReading)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textReadable,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                const Icon(Icons.favorite, color: Color(0xFFE25555), size: 22),
                Text(
                  _formatCount(stats.hasanat),
                  key: const ValueKey('leaderboard-score'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _formatCount(int n) {
  if (n >= 1000000) {
    final text = (n / 1000000).toStringAsFixed(1);
    return text.endsWith('.0') ? '${n ~/ 1000000}M' : '${text}M';
  }
  if (n >= 1000) {
    final text = (n / 1000).toStringAsFixed(1);
    return text.endsWith('.0') ? '${n ~/ 1000}K' : '${text}K';
  }
  return '$n';
}

String _formatDuration(int seconds) {
  if (seconds >= 3600) return '${(seconds / 3600).toStringAsFixed(1)}h';
  if (seconds >= 60) return '${(seconds / 60).ceil()}m';
  return '${seconds}s';
}

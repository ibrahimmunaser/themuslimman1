import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../quran_challenges.dart';
import '../services/quran_progress_service.dart';
import '../utils/quran_l10n.dart';
import 'surah_reader_screen.dart';

/// The four reading levels. A row is complete only when the saved reading
/// already meets it.
class QuranChallengesScreen extends StatefulWidget {
  const QuranChallengesScreen({super.key});

  @override
  State<QuranChallengesScreen> createState() => _QuranChallengesScreenState();
}

class _QuranChallengesScreenState extends State<QuranChallengesScreen> {
  ChallengeFacts _facts = const ChallengeFacts();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = QuranProgressService.instance;
    final facts = ChallengeFacts.fromDays(
      readVerses: await progress.versesEverRead(),
      finishedSurahs: await progress.finishedSurahs(),
      versesRead: (await progress.statsFor(
        QuranStatsPeriod.allTime,
      )).versesRead,
      pagesRead: (await progress.statsFor(QuranStatsPeriod.allTime)).pages,
      days: await progress.readingDays(),
    );
    if (!mounted) return;
    setState(() {
      _facts = facts;
      _ready = true;
    });
  }

  Future<void> _openLevel(ChallengeLevel level) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuranChallengeLevelScreen(level: level, facts: _facts),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final lang = quranLang(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(qc(context, 'quranChallenges')),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: kChallengeLevels.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final level = kChallengeLevels[index];
          final done = _ready ? level.doneCount(_facts) : 0;
          final finished = _ready && done == level.challenges.length;
          return Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey('level-${level.id}'),
              borderRadius: BorderRadius.circular(18),
              onTap: () => _openLevel(level),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: level.gradient),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      _LetterBadge(letter: level.letter),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              level.name(lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF1A1A1A),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              qc(context, 'challengesUnlock'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF1A1A1A),
                                fontSize: 13,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_ready)
                        Text(
                          finished
                              ? qc(context, 'challengeDone')
                              : '$done/${level.challenges.length}',
                          style: const TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class QuranChallengeLevelScreen extends StatefulWidget {
  final ChallengeLevel level;
  final ChallengeFacts facts;

  const QuranChallengeLevelScreen({
    super.key,
    required this.level,
    required this.facts,
  });

  @override
  State<QuranChallengeLevelScreen> createState() =>
      _QuranChallengeLevelScreenState();
}

class _QuranChallengeLevelScreenState extends State<QuranChallengeLevelScreen> {
  late ChallengeFacts _facts = widget.facts;

  Future<void> _open(QuranChallenge challenge) async {
    await openSurahReader(
      context,
      SurahReaderScreen(
        surahNumber: challenge.openSurah,
        initialVerse: challenge.openVerse,
      ),
    );
    final progress = QuranProgressService.instance;
    final facts = ChallengeFacts.fromDays(
      readVerses: await progress.versesEverRead(),
      finishedSurahs: await progress.finishedSurahs(),
      versesRead: (await progress.statsFor(
        QuranStatsPeriod.allTime,
      )).versesRead,
      pagesRead: (await progress.statsFor(QuranStatsPeriod.allTime)).pages,
      days: await progress.readingDays(),
    );
    if (!mounted) return;
    setState(() => _facts = facts);
  }

  @override
  Widget build(BuildContext context) {
    final lang = quranLang(context);
    final level = widget.level;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LetterBadge(letter: level.letter, colors: level.gradient),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                level.name(lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(
            qc(context, 'challengesUnlock'),
            style: TextStyle(color: AppColors.textReadable, height: 1.35),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < level.challenges.length; i++) ...[
            _ChallengeRow(
              number: i + 1,
              challenge: level.challenges[i],
              done: level.challenges[i].isMet(_facts),
              lang: lang,
              onTap: () => _open(level.challenges[i]),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _ChallengeRow extends StatelessWidget {
  final int number;
  final QuranChallenge challenge;
  final bool done;
  final String lang;
  final VoidCallback onTap;

  const _ChallengeRow({
    required this.number,
    required this.challenge,
    required this.done,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: ValueKey('challenge-${challenge.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.surface,
                child: Text(
                  '$number',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  challenge.name(lang),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: done ? AppColors.gold : AppColors.border,
                    ),
                  ),
                  child: Text(
                    qc(context, done ? 'challengeDone' : 'challengeOpen'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: done ? AppColors.gold : AppColors.textReadable,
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

class _LetterBadge extends StatelessWidget {
  final String letter;
  final List<Color>? colors;

  const _LetterBadge({required this.letter, this.colors});

  @override
  Widget build(BuildContext context) {
    final fill = colors ?? const [Color(0xFFFFE0B2), Color(0xFFFFCC80)];
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: fill),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        letter,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          color: Color(0xFF1A1A1A),
          fontSize: 26,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../services/part_content_service.dart';
import '../theme/tv_colors.dart';
import 'tv_async_content.dart';
import 'tv_focus_card.dart';

/// Real quiz — ported from seerah_app's quiz_tab.dart. Each answer option
/// becomes a focusable [TvFocusCard]; selecting one shows correct/incorrect
/// feedback inline (same correctIndex the phone app's native inline
/// feedback uses — see app/api/quiz/[partId]/route.ts) before moving on.
class TvQuizViewer extends StatelessWidget {
  final int partNumber;
  const TvQuizViewer({super.key, required this.partNumber});

  @override
  Widget build(BuildContext context) {
    return TvAsyncContent<List<QuizQuestion>>(
      partNumber: partNumber,
      fetch: () => PartContentService.fetchQuiz(partNumber),
      isEmpty: (q) => q.isEmpty,
      emptyIcon: Icons.quiz_outlined,
      emptyTitle: 'No quiz for this part',
      emptySubtitle: 'A quiz hasn\'t been published for this part yet.',
      builder: (context, questions) => _QuizBody(questions: questions),
    );
  }
}

class _QuizBody extends StatefulWidget {
  final List<QuizQuestion> questions;
  const _QuizBody({required this.questions});

  @override
  State<_QuizBody> createState() => _QuizBodyState();
}

class _QuizBodyState extends State<_QuizBody> {
  int _index = 0;
  int? _selected;
  int _correctCount = 0;

  void _choose(int optionIndex) {
    if (_selected != null) return; // already answered this question
    setState(() {
      _selected = optionIndex;
      if (optionIndex == widget.questions[_index].correctIndex) _correctCount++;
    });
  }

  void _next() {
    if (_index < widget.questions.length - 1) {
      setState(() {
        _index++;
        _selected = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_index >= widget.questions.length) {
      // Shouldn't happen (we don't advance past the last question), but
      // guard anyway rather than index out of range.
      return const SizedBox.shrink();
    }
    final q = widget.questions[_index];
    final answered = _selected != null;
    final isLast = _index == widget.questions.length - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question ${_index + 1} / ${widget.questions.length}   ·   Score $_correctCount / ${widget.questions.length}',
          style: TextStyle(color: TvColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Text(
          q.question,
          style: TextStyle(
            color: TvColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.separated(
            itemCount: q.options.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final isCorrect = i == q.correctIndex;
              final isChosen = i == _selected;
              Color border = TvColors.border;
              Color bg = TvColors.card;
              IconData? trailingIcon;
              if (answered) {
                if (isCorrect) {
                  border = Colors.greenAccent;
                  bg = Colors.greenAccent.withValues(alpha: 0.08);
                  trailingIcon = Icons.check_circle;
                } else if (isChosen) {
                  border = Colors.redAccent;
                  bg = Colors.redAccent.withValues(alpha: 0.08);
                  trailingIcon = Icons.cancel;
                }
              }
              return TvFocusCard(
                autofocus: i == 0,
                onSelect: () => _choose(i),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    border: Border.all(
                      color: border,
                      width: answered && (isCorrect || isChosen) ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: TextStyle(
                            color: TvColors.textPrimary,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (trailingIcon != null)
                        Icon(
                          trailingIcon,
                          color: isCorrect
                              ? Colors.greenAccent
                              : Colors.redAccent,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (answered) ...[
          const SizedBox(height: 16),
          if (q.explanation?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                q.explanation!,
                style: TextStyle(
                  color: TvColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          if (!isLast)
            TvFocusCard(
              autofocus: true,
              onSelect: _next,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: TvColors.gold.withValues(alpha: 0.15),
                  border: Border.all(color: TvColors.gold),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Next question',
                      style: TextStyle(
                        color: TvColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.chevron_right,
                      color: TvColors.textPrimary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            )
          else
            Text(
              'Quiz complete — $_correctCount / ${widget.questions.length} correct',
              style: TextStyle(
                color: TvColors.gold,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ],
    );
  }
}

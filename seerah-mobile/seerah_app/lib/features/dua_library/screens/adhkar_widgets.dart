import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/course_langs.dart' show isRtlCourseLang;
import '../../../l10n/course_numbers.dart';
import '../../salah/utils/quran_fonts.dart';
import '../data/adhkar_prefs.dart';
import '../data/morning_adhkar.dart';
import '../services/adhkar_audio_controller.dart';

/// One numbered item (title + its part(s)), shared by the Morning and
/// Evening Adhkar screens.
class AdhkarItemCard extends StatelessWidget {
  final int number;
  final AdhkarItem item;
  final String lang;
  final AdhkarAudioController audio;
  final Map<String, GlobalKey> partKeys;
  final ValueChanged<AdhkarPart> onPlay;

  const AdhkarItemCard({
    super.key,
    required this.number,
    required this.item,
    required this.lang,
    required this.audio,
    required this.partKeys,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      formatCourseNumber(lang, number),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onGold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        t(lang, item.titleKey),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              for (final part in item.parts) ...[
                const SizedBox(height: 16),
                if (part.labelKey != null) ...[
                  Text(
                    t(lang, part.labelKey!),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textReadable,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                AdhkarPartView(
                  key: partKeys[part.id],
                  part: part,
                  lang: lang,
                  audio: audio,
                  onPlay: onPlay,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One part's Arabic (or Quran passage), then the repeat count and
/// Listen/Stop control on one line, then the translation.
class AdhkarPartView extends ConsumerWidget {
  static const _controlHeight = 40.0;
  final AdhkarPart part;
  final String lang;
  final AdhkarAudioController audio;
  final ValueChanged<AdhkarPart> onPlay;

  const AdhkarPartView({
    super.key,
    required this.part,
    required this.lang,
    required this.audio,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = audio.isPlaying(part.id);
    final prefs = ref.watch(adhkarPrefsProvider);
    // The translation is in the app language; Arabic needs none.
    final translation = lang == 'ar' ? null : part.translations[lang];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        part.quran ? AdhkarQuranPassageView(part: part) : _plainArabic(),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _repeatMark(),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _listenButton(playing),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          t(lang, 'adhkarRepeatsOnListen'),
          key: ValueKey('adhkar-repeat-note-${part.id}'),
          style: TextStyle(
            fontSize: 13,
            height: 1.3,
            color: AppColors.textReadable,
          ),
        ),
        if (prefs.showTranslation && translation != null) ...[
          const SizedBox(height: 12),
          Text(
            translation,
            key: ValueKey('adhkar-translation-${part.id}'),
            textDirection: isRtlCourseLang(lang)
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: TextStyle(
              fontSize: 15,
              height: 1.55,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }

  /// Outlined, and not a button: the count is information, Listen plays it.
  Widget _repeatMark() {
    return Container(
      key: ValueKey('adhkar-count-box-${part.id}'),
      height: _controlHeight,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
      ),
      child: Text(
        tv(lang, 'duaRepeatTimes', {'n': part.count}),
        key: ValueKey('adhkar-count-${part.id}'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _listenButton(bool playing) {
    return FilledButton.icon(
      key: ValueKey('adhkar-play-${part.id}'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.onGold,
        minimumSize: const Size(0, _controlHeight),
        fixedSize: const Size.fromHeight(_controlHeight),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        visualDensity: VisualDensity.compact,
      ),
      onPressed: () => playing ? audio.stop() : onPlay(part),
      icon: Icon(
        playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
        size: 20,
      ),
      label: Text(
        playing
            ? '${t(lang, 'adhkarStop')} \u00b7 '
                  '${tv(lang, 'adhkarProgress', {'n': audio.played, 'total': audio.total})}'
            : t(lang, 'adhkarListen'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  /// The same light, softly outlined panel the Quran passages sit in.
  Widget _plainArabic() => Container(
    padding: const EdgeInsets.fromLTRB(14, 22, 14, 20),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
    ),
    child: Text(
      part.arabic,
      key: ValueKey('adhkar-arabic-${part.id}'),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontSize: 24,
        height: 1.9,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
    ),
  );
}

/// A Quran part drawn like the Quran section: a gold-bordered card, the
/// bismillah centered above it, and one numbered badge per verse, in the
/// reader's own font and text size.
class AdhkarQuranPassageView extends StatelessWidget {
  final AdhkarPart part;

  const AdhkarQuranPassageView({super.key, required this.part});

  @override
  Widget build(BuildContext context) {
    final quranFont = watchQuranFont(context);
    final metrics = watchQuranReadingMetrics(context);
    final verseStyle = quranTextStyle(
      quranFont,
      TextStyle(
        fontSize: metrics.arabic(24),
        height: 1.8,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
    );
    final single = part.quranVerses.length == 1;
    Widget verseText(int i, TextAlign align) => Text(
      part.quranVerses[i].arabic,
      key: ValueKey('adhkar-verse-${part.id}-${part.quranVerses[i].number}'),
      textAlign: align,
      textDirection: TextDirection.rtl,
      style: verseStyle,
    );
    return Column(
      key: ValueKey('adhkar-arabic-${part.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (part.quranBismillah != null) ...[
          Text(
            part.quranBismillah!,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: quranTextStyle(
              quranFont,
              TextStyle(
                fontSize: metrics.arabic(22),
                height: 1.8,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        // The panel is the page's own light background, so the recitation
        // is the focal point of the card; its outline is softened.
        Container(
          padding: const EdgeInsets.fromLTRB(14, 22, 14, 20),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < part.quranVerses.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                // A lone verse needs no number (the item's own number and
                // the repeat chip already say where it is and how often);
                // several verses keep their numbers, as in the Quran reader.
                if (single)
                  verseText(i, TextAlign.center)
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    textDirection: TextDirection.rtl,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.gold),
                        ),
                        child: Text(
                          '${part.quranVerses[i].number}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: verseText(i, TextAlign.right)),
                    ],
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

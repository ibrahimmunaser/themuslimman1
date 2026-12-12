import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/course_langs.dart' show isRtlCourseLang;
import '../../../l10n/course_numbers.dart';
import '../../salah/utils/quran_fonts.dart';
import '../data/adhkar_prefs.dart';
import '../data/morning_adhkar.dart';
import '../services/adhkar_audio_controller.dart';
import 'dua_morning_adhkar_settings_screen.dart';

/// Morning adhkar: the 18 du'as and dhikr, each with its Arabic text, how many
/// times it is read, and the Arabic recording, which plays that many times.
///
/// The recordings are Arabic only in every app language; the headings and
/// labels follow the app language.
class DuaMorningAdhkarScreen extends ConsumerStatefulWidget {
  /// Replaces the real audio engine in tests.
  final AdhkarClipPlayer? player;

  /// Pause between repeats. Tests pass [Duration.zero].
  final Duration gap;

  const DuaMorningAdhkarScreen({
    super.key,
    this.player,
    this.gap = const Duration(milliseconds: 700),
  });

  @override
  ConsumerState<DuaMorningAdhkarScreen> createState() =>
      _DuaMorningAdhkarScreenState();
}

class _DuaMorningAdhkarScreenState
    extends ConsumerState<DuaMorningAdhkarScreen> {
  late final AdhkarAudioController _audio = AdhkarAudioController(
    player: widget.player,
    gap: widget.gap,
  );

  /// Every part across every item, in the order they appear on the page --
  /// what "Listen" advances through once each part finishes on its own.
  late final List<AdhkarPart> _flatParts = [
    for (final item in kMorningAdhkar) ...item.parts,
  ];

  /// One scroll-anchor per part, so finishing a part can bring the next one
  /// into view automatically.
  late final Map<String, GlobalKey> _partKeys = {
    for (final part in _flatParts) part.id: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _audio.addListener(_onAudio);
    // Amiri keeps its vowel marks in their own color. Match them to the
    // color the Quran passages draw their letters in (the same as the
    // Quran section), or they stay white and vanish on a light theme.
    ensureAmiriVowelColor(AppColors.textPrimary).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _onAudio() {
    if (!mounted || !_audio.takeFailure()) return;
    final lang = ref.read(courseLangProvider);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(t(lang, 'adhkarAudioError'))));
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudio);
    _audio.dispose();
    super.dispose();
  }

  /// Plays [start], then -- as long as each part finishes on its own rather
  /// than being stopped or replaced -- moves on to the next part on the
  /// page, scrolling it into view, until the last one finishes.
  Future<void> _playFrom(AdhkarPart start) async {
    final prefs = ref.read(adhkarPrefsProvider);
    final lang = ref.read(courseLangProvider);
    // The spoken translation is in the app language; Arabic has none.
    final translationLang = prefs.playTranslation && lang != 'ar' ? lang : null;
    if (!prefs.playArabic && translationLang == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t(lang, 'adhkarNoAudioChosen'))));
      return;
    }
    var current = start;
    _scrollToPart(current);
    while (mounted) {
      final finishedOnItsOwn = await _audio.play(
        current,
        arabic: prefs.playArabic,
        translationLang: translationLang,
      );
      if (!mounted || !finishedOnItsOwn) return;
      final i = _flatParts.indexOf(current);
      if (i < 0 || i == _flatParts.length - 1) return;
      current = _flatParts[i + 1];
      _scrollToPart(current);
    }
  }

  void _scrollToPart(AdhkarPart part) {
    final renderContext = _partKeys[part.id]?.currentContext;
    if (renderContext == null) return;
    Scrollable.ensureVisible(
      renderContext,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: 0.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(t(lang, 'morningAdhkar')),
        actions: [
          IconButton(
            key: const ValueKey('adhkar-settings'),
            tooltip: t(lang, 'adhkarSettings'),
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const DuaMorningAdhkarSettingsScreen(),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _audio,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
              child: Text(
                t(lang, 'adhkarIntro'),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.textReadable,
                ),
              ),
            ),
            for (var i = 0; i < kMorningAdhkar.length; i++)
              _ItemCard(
                key: ValueKey('adhkar-item-${kMorningAdhkar[i].id}'),
                number: i + 1,
                item: kMorningAdhkar[i],
                lang: lang,
                audio: _audio,
                partKeys: _partKeys,
                onPlay: _playFrom,
              ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final int number;
  final AdhkarItem item;
  final String lang;
  final AdhkarAudioController audio;
  final Map<String, GlobalKey> partKeys;
  final ValueChanged<AdhkarPart> onPlay;

  const _ItemCard({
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
                _PartView(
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

class _PartView extends ConsumerWidget {
  final AdhkarPart part;
  final String lang;
  final AdhkarAudioController audio;
  final ValueChanged<AdhkarPart> onPlay;

  const _PartView({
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
        part.quran ? _QuranPassage(part: part) : _plainArabic(),
        const SizedBox(height: 10),
        if (prefs.showTranslation && translation != null) ...[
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
          const SizedBox(height: 12),
        ],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          spacing: 12,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.6),
                ),
              ),
              child: Text(
                tv(lang, 'duaRepeatTimes', {'n': part.count}),
                key: ValueKey('adhkar-count-${part.id}'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            FilledButton.icon(
              key: ValueKey('adhkar-play-${part.id}'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.onGold,
              ),
              onPressed: () => playing ? audio.stop() : onPlay(part),
              icon: Icon(
                playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
              ),
              label: Text(
                playing
                    ? '${t(lang, 'adhkarStop')} \u00b7 '
                          '${tv(lang, 'adhkarProgress', {'n': audio.played, 'total': audio.total})}'
                    : t(lang, 'adhkarListen'),
              ),
            ),
          ],
        ),
      ],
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
class _QuranPassage extends StatelessWidget {
  final AdhkarPart part;

  const _QuranPassage({required this.part});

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

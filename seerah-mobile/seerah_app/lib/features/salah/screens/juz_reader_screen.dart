import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../models/prayer_settings.dart';
import '../models/quran_models.dart';
import '../services/quran_api_service.dart';
import '../services/quran_progress_service.dart';
import '../utils/quran_fonts.dart';
import '../utils/quran_l10n.dart';

/// One juz, from its first verse through the verse before the next juz.
///
/// Juz 1 is Al-Fatiha and Al-Baqarah 1–141, not Al-Fatiha alone.
class JuzReaderScreen extends StatefulWidget {
  final int number;
  final int startSurah;
  final int startVerse;

  /// Start of the following juz. Null on Juz 30, which runs to the end.
  final int? nextSurah;
  final int? nextVerse;

  const JuzReaderScreen({
    super.key,
    required this.number,
    required this.startSurah,
    required this.startVerse,
    this.nextSurah,
    this.nextVerse,
  });

  @override
  State<JuzReaderScreen> createState() => _JuzReaderScreenState();
}

class _JuzSection {
  final SurahContent content;
  final List<QuranVerse> verses;

  const _JuzSection(this.content, this.verses);
}

class _JuzReaderScreenState extends State<JuzReaderScreen> {
  late Future<List<_JuzSection>> _future;
  String? _loadedLang;
  final Set<String> _counted = {};
  String? _bismillah;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Translations come with the verses, so a language change while the
    // juz is open loads it again in the new language.
    final lang = quranLang(context);
    if (_loadedLang == lang) return;
    _loadedLang = lang;
    _future = _load(lang);
  }

  void _retry() {
    setState(() => _future = _load(quranLang(context)));
  }

  Future<List<_JuzSection>> _load(String lang) async {
    final metas = await QuranApiService.instance.fetchSurahList();
    final counted = await QuranProgressService.instance.versesCountedToday();
    _counted
      ..clear()
      ..addAll(counted);
    try {
      _bismillah = await QuranApiService.instance.fetchBismillah();
    } catch (_) {
      _bismillah = null;
    }

    final end = _inclusiveEnd(metas);
    final contents = await Future.wait([
      for (var surah = widget.startSurah; surah <= end.$1; surah++)
        QuranApiService.instance.fetchSurah(surah, lang: lang),
    ]);

    return [
      for (final content in contents)
        _JuzSection(content, _versesInJuz(content, end)),
    ].where((section) => section.verses.isNotEmpty).toList();
  }

  (int, int) _inclusiveEnd(List<SurahMeta> metas) {
    final nextSurah = widget.nextSurah;
    final nextVerse = widget.nextVerse;
    if (nextSurah == null || nextVerse == null) {
      final last = metas.last;
      return (last.number, last.verseCount);
    }
    if (nextVerse > 1) return (nextSurah, nextVerse - 1);
    final previous = metas[nextSurah - 2];
    return (previous.number, previous.verseCount);
  }

  List<QuranVerse> _versesInJuz(SurahContent content, (int, int) end) {
    final number = content.meta.number;
    final first = number == widget.startSurah ? widget.startVerse : 1;
    final last = number == end.$1 ? end.$2 : content.meta.verseCount;
    return [
      for (final verse in content.verses)
        if (verse.numberInSurah >= first && verse.numberInSurah <= last) verse,
    ];
  }

  String _arabic(SurahContent content, QuranVerse verse) {
    final bismillah = _bismillah;
    final number = content.meta.number;
    if (verse.numberInSurah == 1 &&
        number != 1 &&
        number != 9 &&
        bismillah != null &&
        verse.arabic.startsWith(bismillah)) {
      final stripped = verse.arabic.substring(bismillah.length).trimLeft();
      if (stripped.isNotEmpty) return stripped;
    }
    return verse.arabic;
  }

  Future<void> _count(SurahContent content, QuranVerse verse) async {
    final key = '${content.meta.number}:${verse.numberInSurah}';
    if (_counted.contains(key)) return;
    setState(() => _counted.add(key));
    final counted = await QuranProgressService.instance.recordVerseRead(
      surah: content.meta.number,
      verse: verse.numberInSurah,
      arabicText: verse.arabic,
      page: verse.page,
    );
    if (!mounted) return;
    if (!counted) return;
    final position = QuranPosition(
      surah: content.meta.number,
      verse: verse.numberInSurah,
      surahName: surahTitle(content.meta, quranLang(context)),
    );
    await QuranProgressService.instance.setLastRead(position);
  }

  @override
  Widget build(BuildContext context) {
    final font = watchQuranFont(context);
    final metrics = watchQuranReadingMetrics(context);
    return Scaffold(
      appBar: AppBar(title: Text('${qc(context, 'juz')} ${widget.number}')),
      body: FutureBuilder<List<_JuzSection>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _LoadError(onRetry: _retry);
          }
          final rows = <Widget>[];
          for (final section in snapshot.data!) {
            rows.add(_SurahBanner(meta: section.content.meta));
            final showBismillah =
                section.content.meta.number != 1 &&
                section.content.meta.number != 9 &&
                section.verses.first.numberInSurah == 1 &&
                _bismillah != null;
            if (showBismillah) {
              rows.add(
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _bismillah!,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: quranTextStyle(
                      font,
                      TextStyle(
                        fontSize: 22,
                        height: 1.8,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }
            for (final verse in section.verses) {
              rows.add(
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _VerseCard(
                    verse: verse,
                    arabic: _arabic(section.content, verse),
                    font: font,
                    metrics: metrics,
                    counted: _counted.contains(
                      '${section.content.meta.number}:${verse.numberInSurah}',
                    ),
                    onCount: () => _count(section.content, verse),
                  ),
                ),
              );
            }
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: rows.length,
            itemBuilder: (context, index) => rows[index],
          );
        },
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_outlined, size: 44, color: AppColors.gold),
            const SizedBox(height: 16),
            Text(
              qc(context, 'loadError'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: Text(qc(context, 'retry'))),
          ],
        ),
      ),
    );
  }
}

class _SurahBanner extends StatelessWidget {
  final SurahMeta meta;

  const _SurahBanner({required this.meta});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          gradient: AppColors.bannerGradient,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              meta.arabicName,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              surahTitle(meta, quranLang(context)),
              style: TextStyle(
                color: AppColors.textPrimary.withValues(alpha: 0.85),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  final QuranVerse verse;
  final String arabic;
  final QuranFontOption font;
  final QuranReadingMetrics metrics;
  final bool counted;
  final VoidCallback onCount;

  const _VerseCard({
    required this.verse,
    required this.arabic,
    required this.font,
    required this.metrics,
    required this.counted,
    required this.onCount,
  });

  @override
  Widget build(BuildContext context) {
    final hasanat = QuranProgressService.hasanatForText(verse.arabic);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.gold, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: counted ? null : onCount,
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: counted ? AppColors.gold : AppColors.surface,
                      border: Border.all(color: AppColors.gold, width: 1),
                    ),
                    child: counted
                        ? Icon(Icons.check, size: 16, color: AppColors.onGold)
                        : Text(
                            '${verse.numberInSurah}',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    counted
                        ? qc(context, 'hasanatNote', {'n': hasanat})
                        : qc(context, 'tapNumberToCount'),
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 11,
                      color: counted
                          ? AppColors.gold
                          : AppColors.textReadable,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: quranTextStyle(
                font,
                TextStyle(
                  fontSize: 24,
                  height: 1.9,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (verse.transliteration.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                verse.transliteration,
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                  color: AppColors.textReadable,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              verse.translation,
              textDirection: quranTranslationDirection(quranLang(context)),
              textAlign: TextAlign.start,
              style: TextStyle(fontSize: metrics.translation(15), height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

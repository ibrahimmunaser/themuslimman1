import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../models/quran_models.dart';
import '../services/quran_api_service.dart';
import '../utils/quran_l10n.dart';
import 'full_quran_screen.dart';
import 'juz_reader_screen.dart';
import 'quran_practice_screen.dart';
import 'surah_reader_screen.dart';

/// Surah and Juz lists, with continuous reading and separate reading
/// at the top so neither is buried under the chapters.
class QuranBrowseScreen extends StatefulWidget {
  const QuranBrowseScreen({super.key});

  @override
  State<QuranBrowseScreen> createState() => _QuranBrowseScreenState();
}

class _QuranBrowseScreenState extends State<QuranBrowseScreen> {
  List<SurahMeta>? _surahs;
  List<JuzMeta>? _juzs;
  bool _listsFailed = false;
  bool _browseByJuz = false;

  @override
  void initState() {
    super.initState();
    _loadLists();
  }

  Future<void> _loadLists() async {
    _listsFailed = false;
    try {
      final surahs = await QuranApiService.instance.fetchSurahList();
      if (mounted) setState(() => _surahs = surahs);
    } catch (_) {
      if (mounted) setState(() => _listsFailed = true);
    }
    try {
      final juzs = await QuranApiService.instance.fetchJuzList();
      if (mounted) setState(() => _juzs = juzs);
    } catch (_) {
      if (mounted) setState(() => _listsFailed = true);
    }
  }

  void _retryLists() {
    setState(() {
      _listsFailed = false;
      _surahs = null;
      _juzs = null;
    });
    _loadLists();
  }

  Future<void> _openReader(int surah, {int verse = 1}) async {
    await openSurahReader(
      context,
      SurahReaderScreen(surahNumber: surah, initialVerse: verse),
    );
  }

  Future<void> _openJuz(List<JuzMeta> juzs, int index) async {
    final juz = juzs[index];
    final next = index + 1 < juzs.length ? juzs[index + 1] : null;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => JuzReaderScreen(
          number: juz.number,
          startSurah: juz.startSurah,
          startVerse: juz.startVerse,
          nextSurah: next?.startSurah,
          nextVerse: next?.startVerse,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(qc(context, 'browseQuran'))),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _fullQuranCard(),
                const SizedBox(height: 10),
                _practiceCard(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        qc(context, 'allSurahs'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        selectedBackgroundColor: AppColors.gold,
                        selectedForegroundColor: AppColors.onGold,
                      ),
                      segments: [
                        ButtonSegment(
                          value: false,
                          label: _fit(qc(context, 'bySurah')),
                        ),
                        ButtonSegment(
                          value: true,
                          label: _fit(qc(context, 'byJuz')),
                        ),
                      ],
                      selected: {_browseByJuz},
                      onSelectionChanged: (selection) =>
                          setState(() => _browseByJuz = selection.first),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: _browseByJuz ? _juzSliver() : _surahSliver(),
          ),
        ],
      ),
    );
  }

  Widget _fit(String text) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, softWrap: false),
    );
  }

  Widget _fullQuranCard() {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const FullQuranScreen()));
        },
        leading: CircleAvatar(
          backgroundColor: AppColors.surface,
          child: Icon(Icons.auto_stories, color: AppColors.textPrimary),
        ),
        title: Text(
          qc(context, 'fullTitle'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Text(qc(context, 'fullSubtitle')),
        trailing: Icon(Icons.chevron_right, color: AppColors.gold),
      ),
    );
  }

  Widget _practiceCard() {
    return Card(
      key: const ValueKey('quran-practice'),
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const QuranPracticeScreen()),
          );
        },
        leading: CircleAvatar(
          backgroundColor: AppColors.surface,
          child: Icon(Icons.menu_book_outlined, color: AppColors.textPrimary),
        ),
        title: Text(
          qc(context, 'separateQuran'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Text(qc(context, 'separateQuranBody')),
        trailing: Icon(Icons.chevron_right, color: AppColors.gold),
      ),
    );
  }

  Widget _listPlaceholder() {
    if (_listsFailed && _surahs == null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                qc(context, 'loadError'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _retryLists,
                child: Text(qc(context, 'retry')),
              ),
            ],
          ),
        ),
      );
    }
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _surahSliver() {
    final surahs = _surahs;
    if (surahs == null) return _listPlaceholder();
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final surah = surahs[index];
        final lang = quranLang(context);
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.gold, width: 1),
          ),
          child: ListTile(
            onTap: () => _openReader(surah.number),
            leading: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold, width: 1),
              ),
              child: Text(
                '${surah.number}',
                style: TextStyle(
                  color: AppColors.readableOn(
                    Color.alphaBlend(
                      AppColors.gold.withValues(alpha: 0.1),
                      AppColors.card,
                    ),
                    AppColors.gold,
                  ),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            title: Text(
              surahTitle(surah, lang),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            subtitle: Text(
              [
                surahMeaning(surah, lang),
                qc(context, 'versesCount', {'n': surah.verseCount}),
              ].where((s) => s.isNotEmpty).join(' • '),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Text(
              lang == 'ar' ? '' : surah.arabicName,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: AppColors.textReadable,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }, childCount: surahs.length),
    );
  }

  Widget _juzSliver() {
    final juzList = _juzs;
    if (juzList == null) return _listPlaceholder();
    final surahs = _surahs;
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final juz = juzList[index];
        final lang = quranLang(context);
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.gold, width: 1),
          ),
          child: ListTile(
            onTap: () => _openJuz(juzList, index),
            leading: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold, width: 1),
              ),
              child: Text(
                '${juz.number}',
                style: TextStyle(
                  color: AppColors.readableOn(
                    Color.alphaBlend(
                      AppColors.gold.withValues(alpha: 0.15),
                      AppColors.card,
                    ),
                    AppColors.gold,
                  ),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            title: Text(
              '${qc(context, 'juz')} ${juz.number}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            subtitle: Text(
              surahs == null
                  ? qc(context, 'startsAt', {
                      's': '${juz.startSurah}',
                      'v': juz.startVerse,
                    })
                  : qc(context, 'startsAt', {
                      's': surahTitle(surahs[juz.startSurah - 1], lang),
                      'v': juz.startVerse,
                    }),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Icon(Icons.chevron_right, color: AppColors.gold),
          ),
        );
      }, childCount: juzList.length),
    );
  }
}

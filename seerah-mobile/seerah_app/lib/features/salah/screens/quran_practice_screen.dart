import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/course_numbers.dart';
import '../../../l10n/surah_names.dart';
import '../models/quran_models.dart';
import '../services/quran_progress_service.dart';
import '../utils/juz_progress.dart';
import '../utils/quran_l10n.dart';
import 'surah_reader_screen.dart';

/// A reading session that does not move the daily Quran: no hasanat, no
/// goal, no streak, and no change to the saved place.
class QuranPracticeScreen extends StatefulWidget {
  const QuranPracticeScreen({super.key});

  @override
  State<QuranPracticeScreen> createState() => _QuranPracticeScreenState();
}

class _QuranPracticeScreenState extends State<QuranPracticeScreen> {
  final _progress = QuranProgressService.instance;
  final _verse = TextEditingController(text: '1');

  int _surah = 2;
  int _favorites = 0;
  int _bookmarks = 0;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  @override
  void dispose() {
    _verse.dispose();
    super.dispose();
  }

  Future<void> _loadCounts() async {
    final favorites = await _progress.getFavorites();
    final bookmarks = await _progress.getBookmarks();
    if (!mounted) return;
    setState(() {
      _favorites = favorites.length;
      _bookmarks = bookmarks.length;
    });
  }

  int get _verseCount => kSurahVerseCounts[_surah - 1];

  Future<void> _pickSurah() async {
    final lang = quranLang(context);
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView.builder(
        itemCount: kSurahVerseCounts.length,
        itemBuilder: (context, index) {
          final number = index + 1;
          final name = surahNameFor(
            number,
            lang,
            surahNames['id']![number - 1],
          );
          final meaning = lang == 'en' && SurahMeta.all.length >= number
              ? SurahMeta.all[number - 1].englishTranslation
              : '';
          final count = qc(context, 'versesCount', {
            'n': kSurahVerseCounts[index],
          });
          return ListTile(
            title: Text(name),
            subtitle: Text(meaning.isEmpty ? count : '$meaning · $count'),
            onTap: () => Navigator.of(context).pop(number),
          );
        },
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _surah = picked;
      final current = int.tryParse(_verse.text) ?? 1;
      if (current > kSurahVerseCounts[picked - 1]) _verse.text = '1';
    });
  }

  Future<void> _start() async {
    final verse = int.tryParse(_verse.text.trim());
    if (verse == null || verse < 1 || verse > _verseCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            qc(context, 'goToAyahInvalid', {'from': 1, 'to': _verseCount}),
          ),
        ),
      );
      return;
    }
    await openSurahReader(
      context,
      SurahReaderScreen(
        surahNumber: _surah,
        initialVerse: verse,
        practice: true,
      ),
    );
    await _loadCounts();
  }

  Future<void> _openSaved(bool favorites) async {
    final items = favorites
        ? await _progress.getFavorites()
        : await _progress.getBookmarks();
    if (!mounted) return;
    final chosen = await showModalBottomSheet<QuranPosition>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              qc(context, favorites ? 'noFavorites' : 'noBookmarks'),
            ),
          );
        }
        return ListView(
          children: [
            for (final item in items)
              ListTile(
                title: Text(
                  '${surahNameFor(item.surah, quranLang(context), item.surahName)} ${item.verse}',
                ),
                onTap: () => Navigator.of(context).pop(item),
              ),
          ],
        );
      },
    );
    if (chosen == null || !mounted) {
      await _loadCounts();
      return;
    }
    await openSurahReader(
      context,
      SurahReaderScreen(
        surahNumber: chosen.surah,
        initialVerse: chosen.verse,
        practice: true,
      ),
    );
    await _loadCounts();
  }

  @override
  Widget build(BuildContext context) {
    final lang = quranLang(context);
    final name = surahNameFor(_surah, lang, surahNames['id']![_surah - 1]);
    final meaning = lang == 'en' && SurahMeta.all.length >= _surah
        ? SurahMeta.all[_surah - 1].englishTranslation
        : '';
    final count = qc(context, 'versesCount', {'n': _verseCount});
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(qc(context, 'separateQuran')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Text(
            qc(context, 'separateQuranBody'),
            style: TextStyle(color: AppColors.textReadable, height: 1.35),
          ),
          const SizedBox(height: 14),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              key: const ValueKey('practice-surah'),
              onTap: _pickSurah,
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(meaning.isEmpty ? count : '$meaning · $count'),
              trailing: Icon(Icons.chevron_right, color: AppColors.gold),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('practice-verse'),
            controller: _verse,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: qc(context, 'startFromVerse'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const ValueKey('practice-start'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.onGold,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _start,
            child: Text(
              qc(context, 'startReadingQuran'),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _countCard(
                icon: Icons.favorite,
                label: qc(context, 'favorites'),
                count: _favorites,
                onTap: () => _openSaved(true),
              ),
              const SizedBox(width: 10),
              _countCard(
                icon: Icons.bookmark,
                label: qc(context, 'bookmarks'),
                count: _bookmarks,
                onTap: () => _openSaved(false),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _countCard({
    required IconData icon,
    required String label,
    required int count,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            child: Column(
              children: [
                Icon(icon, color: AppColors.gold),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  localizeNumerals(quranLang(context), '$count'),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

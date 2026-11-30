import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/salah/services/quran_progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('deselecting verses keeps hasanat and stays on one page', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = QuranProgressService.instance;
    const text = 'بسم';
    final hasanat = QuranProgressService.hasanatForText(text);

    expect(
      await progress.recordVerseRead(
        surah: 1,
        verse: 1,
        arabicText: text,
        page: 1,
      ),
      isTrue,
    );
    await progress.selectVerse(
      surface: QuranSelectionSurface.full,
      surah: 1,
      verse: 1,
    );
    await progress.selectVerse(
      surface: QuranSelectionSurface.scroll,
      surah: 1,
      verse: 1,
    );
    await progress.recordVerseRead(
      surah: 2,
      verse: 1,
      arabicText: text,
      page: 2,
    );
    await progress.selectVerse(
      surface: QuranSelectionSurface.full,
      surah: 2,
      verse: 1,
    );

    expect(
      await progress.deselectVerse(
        surface: QuranSelectionSurface.full,
        surah: 1,
        verse: 1,
      ),
      isTrue,
    );
    expect(await progress.selectedVerses(QuranSelectionSurface.full), {'2:1'});
    expect(
      await progress.selectedVerses(QuranSelectionSurface.scroll),
      {'1:1'},
    );
    final afterDeselect = await progress.statsFor(QuranStatsPeriod.today);
    expect(afterDeselect.versesRead, 2);
    expect(afterDeselect.hasanat, hasanat * 2);

    expect(
      await progress.clearSelection(
        surface: QuranSelectionSurface.full,
        surah: 2,
      ),
      1,
    );
    expect(await progress.selectedVerses(QuranSelectionSurface.full), isEmpty);
    expect(
      await progress.selectedVerses(QuranSelectionSurface.scroll),
      {'1:1'},
    );

    expect(
      await progress.clearSelection(
        surface: QuranSelectionSurface.scroll,
        surah: 1,
      ),
      1,
    );
    expect(
      await progress.selectedVerses(QuranSelectionSurface.scroll),
      isEmpty,
    );

    final kept = await progress.statsFor(QuranStatsPeriod.today);
    expect(kept.versesRead, 2);
    expect(kept.hasanat, hasanat * 2);
    expect(
      (await progress.statsFor(QuranStatsPeriod.allTime)).hasanat,
      hasanat * 2,
    );
    expect(await progress.versesCountedToday(), {'1:1', '2:1'});
  });
}

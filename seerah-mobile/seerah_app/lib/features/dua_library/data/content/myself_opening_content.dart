import '../../models/dua_library_models.dart';

/// The short opening for Du'a for Myself.
///
/// Arabic is the supplication in Sunan Abi Dawud 1495, as printed on
/// sunnah.com. The English is the Darussalam translation of that hadith.
/// Al-Albani graded the report sahih; that grade is a scholar's judgment
/// and is not printed as the app's own verdict.
///
/// "Sustainer" for Al-Qayyum is the Darussalam wording. The names list in
/// this app glosses Al-Qayyum as "The Self-Sustaining." That difference
/// is left for review.
///
/// Other languages are intentionally absent. [DuaEntry.textFor] falls
/// back to English and marks them pending. Do not fill them in by machine
/// translation and mark them verified.
final kMyselfOpeningEntries = <DuaEntry>[
  DuaEntry(
    id: 'myself_short_opening',
    title: 'Asking Allah by His names',
    arabic:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ بِأَنَّ لَكَ الْحَمْدَ لاَ إِلَهَ إِلاَّ أَنْتَ الْمَنَّانُ بَدِيعُ السَّمَوَاتِ وَالأَرْضِ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ يَا حَىُّ يَا قَيُّومُ',
    source: 'Sunan Abi Dawud 1495',
    sourceType: DuaSourceType.authenticHadith,
    texts: {
      'ar': DuaLanguageText(
        translation:
            'اللَّهُمَّ إِنِّي أَسْأَلُكَ بِأَنَّ لَكَ الْحَمْدَ لاَ إِلَهَ إِلاَّ أَنْتَ الْمَنَّانُ بَدِيعُ السَّمَوَاتِ وَالأَرْضِ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ يَا حَىُّ يَا قَيُّومُ',
      ),
      'en': DuaLanguageText(
        translation:
            'O Allah! I ask you because You are the One worthy of praise, there is no deity besides You, the Ever-Generous, the Originator of the heavens and the earth. O One of Honor and Generosity! O Ever-Living! O Sustainer!',
        transliteration:
            'Allahumma inni as\'aluka bi-anna lakal-hamd, la ilaha illa antal-mannan, badi\'us-samawati wal-ard, ya dhal-jalali wal-ikram, ya hayyu ya qayyum.',
      ),
    },
    verifiedLanguages: {'ar', 'en'},
    subcategoryIds: ['praising_allah'],
  ),
];

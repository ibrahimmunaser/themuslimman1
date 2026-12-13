/// "Morning & Evening" — one of the 4 priority areas for the first content
/// pass (Daily Life subset, Morning & Evening, After Salah, For Loved
/// Ones).
///
/// [allahummaBikaAsbahna] is this category's quality bar — the same
/// treatment as the "After Salah" flagship entry: every one of the 15 app
/// languages was fetched from a cited, vetted source rather than
/// machine-translated —
///   - ar, en, es, fa, id, tr, ur, zh, hi, ru, sw, de, bn: HadeethEnc.com's
///     official API (hadith id 5490, https://hadeethenc.com/en/browse/hadith/5490),
///     the IslamHouse-network encyclopedia of translated, scholar-reviewed
///     hadith. That hadith records both the morning and evening wordings
///     together; this entry carries only the morning wording.
///   - fr: fr.assabile.com's "Invocations du matin" page, citing Jami'
///     at-Tirmidhi 3391.
///   - ms: isubqo.com's "Doa Pagi" page, also citing Jami' at-Tirmidhi 3391.
///
/// The other 6 entries below have verified Arabic + English +
/// transliteration + source (cross-checked against HadeethEnc / sunnah.com),
/// but the other 13 languages are NOT yet in [DuaEntry.verifiedLanguages] —
/// they intentionally fall back to English with a "translation pending"
/// badge rather than guessing. Running the same HadeethEnc-API pipeline for
/// these is the direct next step, same as for "After Salah".
library;

import '../../models/dua_library_models.dart';

/// Morning wording. Hadith: Abu Dawud, At-Tirmidhi (3391), An-Nasa'i
/// al-Kubra, Ibn Majah (narrated by Abu Hurayrah) — graded Hasan.
final allahummaBikaAsbahna = DuaEntry(
  id: 'morning_evening_allahumma_bika_asbahna',
  idTransliteration:
      'Allāhumma bika aṣbaḥnā, wa bika amsainā, wa bika naḥyā, wa bika namūtu, wa ilaikan-nusyūr.',
  title: 'O Allah, by You we reach the morning',
  arabic:
      'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ '
      'نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
  source:
      'Abu Dawud / Jami\u2019 at-Tirmidhi 3391 / An-Nasa\u2019i al-Kubra / '
      'Ibn Majah (narrated by Abu Hurayrah)',
  sourceType: DuaSourceType.authenticHadith,
  repetitions: 1,
  subcategoryIds: ['morning_adhkar'],
  verifiedLanguages: {
    'ar',
    'en',
    'es',
    'fa',
    'id',
    'tr',
    'ur',
    'zh',
    'hi',
    'ru',
    'sw',
    'de',
    'bn',
    'fr',
    'ms',
  },
  texts: {
    'ar': const DuaLanguageText(
      translation:
          'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، '
          'وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
    ),
    'en': const DuaLanguageText(
      translation:
          'O Allah, by You we have reached the morning, and by You we '
          'have reached the evening; by You we live, and by You we die, '
          'and to You is the Resurrection.',
      transliteration:
          'Allahumma bika asbahna, wa bika amsayna, wa bika nahya, wa '
          'bika namutu, wa ilayka an-nushur.',
    ),
    'es': const DuaLanguageText(
      translation:
          '\u00a1Oh Al-lah, por Ti hemos amanecido y por Ti hemos '
          'anochecido; por Ti vivimos y por Ti morimos; y a Ti seremos '
          'congregados!',
      transliteration:
          'Al-lahumma bika asbahna wa bika amsaina; wa bika nahi\u00e1 wa '
          'bika nam\u00fat, wa ilaika an-nush\u00far.',
    ),
    'fa': const DuaLanguageText(
      translation:
          '\u0628\u0627\u0631\u0627\u0644\u0647\u0627\u060c \u0628\u0627 '
          '[\u06cc\u0627\u0631\u06cc \u0648 \u062d\u0648\u0644 \u0648 '
          '\u0642\u0648\u0647 \u0648 \u0646\u0639\u0645\u062a \u062a\u0648] '
          '\u0634\u0628 \u0631\u0627 \u0628\u0647 \u0635\u0628\u062d '
          '\u0631\u0633\u0627\u0646\u062f\u06cc\u0645 \u0648 \u0628\u0627 '
          '\u062a\u0648 \u0635\u0628\u062d \u0631\u0627 \u0628\u0647 '
          '\u0634\u0628 \u0631\u0633\u0627\u0646\u062f\u06cc\u0645 \u0648 '
          '\u0628\u0627 [\u0646\u0627\u0645] \u062a\u0648 \u0632\u0646\u062f\u06af\u06cc '
          '\u0645\u06cc\u200c\u06a9\u0646\u06cc\u0645 \u0648 \u0628\u0627 '
          '[\u0646\u0627\u0645] \u062a\u0648 \u0645\u06cc\u200c\u0645\u06cc\u0631\u06cc\u0645 '
          '\u0648 \u0631\u0633\u062a\u0627\u062e\u06cc\u0632 [\u0645\u0627] '
          '\u0628\u0647 \u0633\u0648\u06cc \u062a\u0648\u0633\u062a.',
    ),
    'id': const DuaLanguageText(
      translation:
          'Ya Allah! Dengan pertolongan dan rahmat-Mu kami memasuki pagi '
          'hari, dengan pertolongan dan rahmat-Mu kami memasuki sore '
          'hari, dengan pertolongan dan rahmat-Mu kami hidup, dengan '
          'pertolongan dan rahmat-Mu kami mati, dan hanya kepada-Mu '
          'kebangkitan semua makhluk.',
      transliteration:
          'All\u0101humma bika a\u1e63ba\u1e25n\u0101, wa bika amsain\u0101, wa bika '
          'na\u1e25y\u0101, wa bika nam\u016btu, wa ilaikan-nusy\u016br.',
    ),
    'tr': const DuaLanguageText(
      translation:
          'Allah\u0131m! Senin l\u00fctfunla sabaha ula\u015ft\u0131k, senin '
          'l\u00fctfunla ak\u015fama erdik. Sen isteyince diriliriz, sen '
          'isteyince \u00f6l\u00fcr\u00fcz. Yeniden diriltip huzurunda '
          'toplayacak olan da Sensin.',
      transliteration:
          'Allahumme bike asbahn\u00e2 ve bike emseyn\u00e2 ve bike nahy\u00e2 ve '
          'bike nem\u00fbt ve ileyke\u2019n\u2013nu\u015f\u00fbr.',
    ),
    'ur': const DuaLanguageText(
      translation:
          '\u0627\u06d2 \u0627\u0644\u0644\u06c1! \u062a\u06cc\u0631\u06cc '
          '\u062d\u0641\u0627\u0638\u062a \u0645\u06cc\u06ba \u06c1\u0645 '
          '\u0646\u06d2 \u0635\u0628\u062d \u06a9\u06cc \u0627\u0648\u0631 '
          '\u062a\u06cc\u0631\u06cc \u062d\u0641\u0627\u0638\u062a \u0645\u06cc\u06ba '
          '\u06c1\u06cc \u0634\u0627\u0645 \u06a9\u06cc \u0627\u0648\u0631 '
          '\u062a\u06cc\u0631\u06d2 \u06c1\u06cc \u0646\u0627\u0645 \u067e\u0631 '
          '\u06c1\u0645 \u0632\u0646\u062f\u06c1 \u06c1\u0648\u062a\u06d2 \u0627\u0648\u0631 '
          '\u062a\u06cc\u0631\u06d2 \u06c1\u06cc \u0646\u0627\u0645 \u067e\u0631 '
          '\u06c1\u0645 \u0645\u0631\u062a\u06d2 \u06c1\u06cc\u06ba \u0627\u0648\u0631 '
          '\u062a\u06cc\u0631\u06cc \u06c1\u06cc \u0637\u0631\u0641 '
          '\u0627\u0679\u06be \u06a9\u0631 \u062c\u0627\u0646\u0627 \u06c1\u06d2\u06d4',
    ),
    'zh': const DuaLanguageText(
      translation:
          '\u5b89\u62c9\u554a\uff01\u51ed\u501f\u4f60\uff0c\u6211\u4eec\u8fce\u6765\u6e05'
          '\u6668\uff1b\u51ed\u501f\u4f60\uff0c\u6211\u4eec\u8fdb\u5165\u591c\u665a\uff1b'
          '\u51ed\u501f\u4f60\uff0c\u6211\u4eec\u751f\u5b58\uff1b\u51ed\u501f\u4f60\uff0c'
          '\u6211\u4eec\u6b7b\u4ea1\uff1b\u590d\u6d3b\u5f52\u4e8e\u4f60\u3002',
    ),
    'hi': const DuaLanguageText(
      translation:
          '\u0910 \u0905\u0932\u094d\u0932\u093e\u0939! \u0939\u092e\u0928\u0947 '
          '\u0924\u0947\u0930\u0947 (\u0905\u0928\u0941\u0917\u094d\u0930\u0939 '
          '\u0915\u0947) \u0938\u093e\u0925 \u0938\u0941\u092c\u0939 \u0915\u0940 '
          '\u0914\u0930 \u0924\u0947\u0930\u0947 \u0939\u0940 (\u0905\u0928\u0941\u0917\u094d\u0930\u0939 '
          '\u0915\u0947) \u0938\u093e\u0925 \u0936\u093e\u092e \u0915\u0940 \u0914\u0930 '
          '\u0939\u092e \u0924\u0947\u0930\u0947 \u0939\u0940 (\u0928\u093e\u092e) '
          '\u0938\u0947 \u091c\u0940\u0924\u0947 \u0939\u0948\u0902 \u0914\u0930 '
          '\u0924\u0947\u0930\u0947 \u0939\u0940 (\u0928\u093e\u092e) \u0938\u0947 '
          '\u092e\u0930\u0924\u0947 \u0939\u0948\u0902, \u0914\u0930 \u0939\u0947\u0902 '
          '\u0924\u0947\u0930\u0940 \u0939\u0940 \u0913\u0930 \u0909\u0920\u0915\u0930 '
          '\u091c\u093e\u0928\u093e \u0939\u0948\u0964',
    ),
    'ru': const DuaLanguageText(
      translation:
          '\u041e \u0410\u043b\u043b\u0430\u0445, \u0431\u043b\u0430\u0433\u043e\u0434\u0430\u0440\u044f '
          '\u0442\u0435\u0431\u0435 \u043c\u044b \u0434\u043e\u0436\u0438\u043b\u0438 \u0434\u043e '
          '\u0443\u0442\u0440\u0430, \u0438 \u0431\u043b\u0430\u0433\u043e\u0434\u0430\u0440\u044f '
          '\u0442\u0435\u0431\u0435 \u043c\u044b \u0434\u043e\u0436\u0438\u043b\u0438 \u0434\u043e '
          '\u0432\u0435\u0447\u0435\u0440\u0430, \u0431\u043b\u0430\u0433\u043e\u0434\u0430\u0440\u044f '
          '\u0442\u0435\u0431\u0435 \u043c\u044b \u0436\u0438\u0432\u0451\u043c, \u0438 '
          '\u0442\u044b \u043b\u0438\u0448\u0430\u0435\u0448\u044c \u043d\u0430\u0441 '
          '\u0436\u0438\u0437\u043d\u0438, \u0438 \u043a \u0442\u0435\u0431\u0435 \u2014 '
          '\u0432\u043e\u0441\u043a\u0440\u0435\u0448\u0435\u043d\u0438\u0435.',
    ),
    'sw': const DuaLanguageText(
      translation:
          'Ewe Mwenyezi Mungu, kwako tumeamka, na kwako tunashinda, na '
          'kwako tunakuwa hai, na kwako tutakufa, na kwako tutafufuliwa.',
    ),
    'de': const DuaLanguageText(
      translation:
          'O Allah, durch Dich traten wir in den Morgen, durch Dich '
          'traten wir in den Abend, durch Dich leben wir, durch Dich '
          'sterben wir und zu Dir ist die Auferstehung.',
    ),
    'bn': const DuaLanguageText(
      translation:
          '\u09b9\u09c7 \u0986\u09b2\u09cd\u09b2\u09be\u09b9! \u0986\u09aa\u09a8\u09be\u09b0 '
          '\u0985\u09a8\u09c1\u0997\u09cd\u09b0\u09b9\u09c7 \u0986\u09ae\u09b0\u09be '
          '\u09ad\u09cb\u09b0\u09c7 \u0989\u09aa\u09a8\u09c0\u09a4 \u0987, '
          '\u09b8\u09a8\u09cd\u09a7\u09cd\u09af\u09be\u09df \u0989\u09aa\u09a8\u09c0\u09a4 '
          '\u0987 \u0986\u09b0 \u09ac\u09be\u0981\u099a\u09bf \u0993 '
          '\u09ae\u09b0\u09bf\u0964 \u0986\u09b0 \u0986\u09aa\u09a8\u09be\u09b0 '
          '\u09a6\u09bf\u0995\u09c7\u0987 \u0986\u09ae\u09be\u09a6\u09c7\u09b0 '
          '\u09aa\u09cd\u09b0\u09a4\u09cd\u09af\u09be\u09ac\u09b0\u09cd\u09a4\u09a8\u09cd\u0964',
    ),
    'fr': const DuaLanguageText(
      translation:
          '\u00d4 Allah ! C\u2019est par Toi que nous nous retrouvons au matin '
          'et c\u2019est par Toi que nous nous retrouvons au soir. C\u2019est '
          'par Toi que nous vivons et c\u2019est par Toi que nous mourons et '
          'c\u2019est vers Toi que se fera la R\u00e9surrection.',
      transliteration:
          'All\u0101humma bika a\u1e63ba\u1e25n\u0101 wa bika amsayn\u0101, wa bika '
          'na\u1e25y\u0101 wa bika nam\u016bt, wa ilayka n-nush\u016br.',
    ),
    'ms': const DuaLanguageText(
      translation:
          'Ya Allah, dengan-Mu kami berada di waktu pagi, dan dengan-Mu '
          'kami berada di waktu petang, dengan-Mu kami hidup dan '
          'dengan-Mu kami mati dan kepada-Mu tempat kembali.',
      transliteration:
          'Allahumma bika asbahna wa bika amsayna, wa bika nahya wa bika '
          'namutu, wa ilaykan-nushur.',
    ),
  },
);

/// Evening wording of the same hadith (HadeethEnc 5490).
final allahummaBikaAmsayna = DuaEntry(
  id: 'morning_evening_allahumma_bika_amsayna',
  idTransliteration:
      'Bika amsaynā, wa bika aṣbaḥnā, wa bika naḥyā, wa bika namūtu, wa ilaykal-maṣīr.',
  title: 'By You we reach the evening',
  arabic:
      'بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، '
      'وَإِلَيْكَ الْمَصِيرُ',
  source:
      'Abu Dawud / Jami\u2019 at-Tirmidhi 3391 / An-Nasa\u2019i al-Kubra / '
      'Ibn Majah (narrated by Abu Hurayrah)',
  sourceType: DuaSourceType.authenticHadith,
  repetitions: 1,
  subcategoryIds: ['evening_adhkar'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(
      translation:
          'بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ '
          'نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
    ),
    'en': const DuaLanguageText(
      translation:
          'By You we have reached the evening, and by You we have '
          'reached the morning; by You we live, and by You we die, and '
          'to You is the final destination.',
      transliteration:
          'Bika amsayna, wa bika asbahna, wa bika nahya, wa bika namutu, '
          'wa ilayka-l-masir.',
    ),
    // HadeethEnc 5490: the evening wording, with the al-masir ending
    // this entry's Arabic uses.
    'id': const DuaLanguageText(
      translation:
          'Dengan pertolongan dan rahmat-Mu kami memasuki sore hari, '
          'dengan pertolongan dan rahmat-Mu kami memasuki pagi hari, '
          'dengan pertolongan dan rahmat-Mu kami hidup, dengan '
          'pertolongan dan rahmat-Mu kami mati, dan hanya kepada-Mu '
          'semua makhluk kembali.',
    ),
  },
);

/// Morning wording of Sahih Muslim 2723 (HadeethEnc 3008), narrated by
/// Abdullah ibn Mas'ud.
final asbahnaWaAsbahaMulkuLillah = DuaEntry(
  id: 'morning_evening_asbahna_mulku_lillah',
  idTransliteration:
      'Aṣbaḥnā wa aṣbaḥal-mulku lillāh, wal-ḥamdu lillāh, lā ilāha illallāhu waḥdahu lā syarīka lah, lahul-mulku wa lahul-ḥamdu wa huwa \'alā kulli syay\'in qadīr. Rabbi as\'aluka khayra hādzal-yawmi wa khayra mā ba\'dahu, wa a\'ūdzu bika min syarri hādzal-yawmi wa syarri mā ba\'dahu. Rabbi a\'ūdzu bika minal-kasali wa sū\'il-kibar. Rabbi a\'ūdzu bika min \'adzābin fin-nāri wa \'adzābin fil-qabr.',
  title: 'We have reached the morning, and dominion belongs to Allah',
  arabic:
      'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا '
      'إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ '
      'الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ '
      'هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ وَأَعُوذُ بِكَ مِنْ شَرِّ هَذَا '
      'الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ '
      'وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ '
      'وَعَذَابٍ فِي الْقَبْرِ',
  source: 'Sahih Muslim 2723 (narrated by Abdullah ibn Mas\u2019ud)',
  sourceType: DuaSourceType.authenticHadith,
  repetitions: 1,
  subcategoryIds: ['morning_adhkar'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(
      translation:
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ...',
    ),
    'en': const DuaLanguageText(
      translation:
          'We have reached the morning and with it all dominion belongs '
          'to Allah, and all praise is for Allah. There is no god but '
          'Allah, alone, without partner. His is the dominion and His '
          'is the praise, and He has power over all things. My Lord, I '
          'ask You for the good of this day and the good of what comes '
          'after it, and I seek refuge in You from the evil of this day '
          'and the evil of what comes after it. My Lord, I seek refuge '
          'in You from laziness and the evil of old age. My Lord, I '
          'seek refuge in You from the torment of the Fire and the '
          'torment of the grave.',
      transliteration:
          'Asbahna wa asbaha al-mulku lillah, wal-hamdu lillah, la ilaha '
          'illallahu wahdahu la sharika lah, lahu-l-mulku wa lahu-l-hamdu '
          'wa huwa \u2019ala kulli shay\u2019in qadir. Rabbi as\u2019aluka khayra '
          'hadha-l-yawmi wa khayra ma ba\u2019dahu, wa a\u2019udhu bika min '
          'sharri hadha-l-yawmi wa sharri ma ba\u2019dahu. Rabbi a\u2019udhu '
          'bika min al-kasali wa su\u2019i-l-kibar. Rabbi a\u2019udhu bika min '
          '\u2019adhabin fi-n-nari wa \u2019adhabin fi-l-qabr.',
    ),
    // Hisnul Muslim no. 77 (Mahrus Ali, IslamHouse).
    'id': const DuaLanguageText(
      translation:
          'Kami telah memasuki waktu pagi, kerajaan milik Allah, segala '
          'puji bagi Allah. Tidak ada Tuhan yang berhak disembah selain '
          'Allah Yang Maha Esa, tiada sekutu bagi-Nya. Bagi-Nya kerajaan '
          'dan bagi-Nya pujian. Dia-lah yang Maha Kuasa atas segala '
          'sesuatu. Ya Tuhanku, aku mohon kepada-Mu kebaikan hari ini '
          'dan kebaikan sesudahnya. Aku berlindung kepada-Mu dari '
          'kejahatan hari ini dan kejahatan sesudahnya. Wahai Tuhanku, '
          'aku berlindung kepada-Mu dari kemalasan dan kejelekan di hari '
          'tua. Wahai Tuhanku, aku berlindung kepada-Mu dari siksaan di '
          'neraka dan siksaan di kubur.',
    ),
  },
);

/// Evening wording of the same hadith.
final amsaynaWaAmsaMulkuLillah = DuaEntry(
  id: 'morning_evening_amsayna_mulku_lillah',
  idTransliteration:
      'Amsaynā wa amsal-mulku lillāh, wal-ḥamdu lillāh, lā ilāha illallāhu waḥdahu lā syarīka lah, lahul-mulku wa lahul-ḥamdu wa huwa \'alā kulli syay\'in qadīr. Rabbi as\'aluka khayra hādzihil-laylati wa khayra mā ba\'dahā, wa a\'ūdzu bika min syarri hādzihil-laylati wa syarri mā ba\'dahā. Rabbi a\'ūdzu bika minal-kasali wa sū\'il-kibar. Rabbi a\'ūdzu bika min \'adzābin fin-nāri wa \'adzābin fil-qabr.',
  title: 'We have reached the evening, and dominion belongs to Allah',
  arabic:
      'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا '
      'إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ '
      'الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ '
      'هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا وَأَعُوذُ بِكَ مِنْ شَرِّ '
      'هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ '
      'الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي '
      'النَّارِ وَعَذَابٍ فِي الْقَبْرِ',
  source: 'Sahih Muslim 2723 (narrated by Abdullah ibn Mas\u2019ud)',
  sourceType: DuaSourceType.authenticHadith,
  repetitions: 1,
  subcategoryIds: ['evening_adhkar'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(
      translation:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ...',
    ),
    'en': const DuaLanguageText(
      translation:
          'We have reached the evening and with it all dominion belongs '
          'to Allah, and all praise is for Allah. There is no god but '
          'Allah, alone, without partner. His is the dominion and His '
          'is the praise, and He has power over all things. My Lord, I '
          'ask You for the good of this night and the good of what '
          'comes after it, and I seek refuge in You from the evil of '
          'this night and the evil of what comes after it. My Lord, I '
          'seek refuge in You from laziness and the evil of old age. My '
          'Lord, I seek refuge in You from the torment of the Fire and '
          'the torment of the grave.',
      transliteration:
          'Amsayna wa amsa al-mulku lillah, wal-hamdu lillah, la ilaha '
          'illallahu wahdahu la sharika lah, lahu-l-mulku wa lahu-l-hamdu '
          'wa huwa \u2019ala kulli shay\u2019in qadir. Rabbi as\u2019aluka khayra '
          'hadhihi-l-laylati wa khayra ma ba\u2019daha, wa a\u2019udhu bika min '
          'sharri hadhihi-l-laylati wa sharri ma ba\u2019daha. Rabbi a\u2019udhu '
          'bika min al-kasali wa su\u2019i-l-kibar. Rabbi a\u2019udhu bika min '
          '\u2019adhabin fi-n-nari wa \u2019adhabin fi-l-qabr.',
    ),
    // HadeethEnc 3008, the evening wording of Muslim 2723.
    'id': const DuaLanguageText(
      translation:
          'Kami memasuki waktu sore hari dan segala kekuasaan hanya '
          'milik Allah, segala puji hanya milik Allah. Tidak ada Ilah '
          'yang berhak disembah selain Allah Yang Maha Esa tidak ada '
          'sekutu bagi-Nya. Bagi-Nya-lah segala kekuasaan dan bagi-Nya-lah '
          'segala puji dan Dia-lah Yang Maha Kuasa atas segala sesuatu. '
          'Ya Rabbku, aku memohon kepada-Mu kebaikan yang ada di malam '
          'ini dan kebaikan yang terdapat setelahnya. Aku berlindung '
          'kepada-Mu dari kejelekan yang ada di malam ini dan kejelekan '
          'yang terdapat setelahnya. Wahai Rabbku, aku berlindung '
          'kepadamu dari kemalasan dan kejelekan umur tua. Wahai Rabbku, '
          'aku berlindung kepada-Mu dari siksa neraka dan azab kubur.',
    ),
  },
);

/// Sayyid al-Istighfar — recited once by day and once by night.
final sayyidAlIstighfarMorningEvening = DuaEntry(
  id: 'morning_evening_sayyid_al_istighfar',
  idTransliteration:
      'Allāhumma anta Rabbī lā ilāha illā ant, khalaqtanī wa ana \'abduk, wa ana \'alā \'ahdika wa wa\'dika māstaṭa\'t, a\'ūdzu bika min syarri mā ṣana\'t, abū\'u laka bini\'matika \'alayya, wa abū\'u laka bidzanbī faghfir lī, fa innahu lā yaghfirudz-dzunūba illā ant.',
  title: 'The master supplication for seeking forgiveness',
  arabic:
      'اللَّهُمَّ أَنْتَ رَبِّي لاَ إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا '
      'عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ '
      'بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، '
      'وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لاَ يَغْفِرُ '
      'الذُّنُوبَ إِلَّا أَنْتَ',
  source: 'Sahih al-Bukhari 6306 (narrated by Shaddad ibn Aws)',
  sourceType: DuaSourceType.authenticHadith,
  repetitions: 1,
  subcategoryIds: ['morning_adhkar', 'evening_adhkar'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(
      translation: 'اللَّهُمَّ أَنْتَ رَبِّي لاَ إِلَهَ إِلَّا أَنْتَ...',
    ),
    'en': const DuaLanguageText(
      translation:
          'O Allah, You are my Lord. You created me, and I am Your '
          'slave. I will remain faithful to Your covenant and promise '
          'as much as possible. I seek refuge with You from the evil of '
          'what I have done. I acknowledge Your favor upon me, and I '
          'admit my sin. So forgive me, for none can forgive sins but '
          'You.',
      transliteration:
          'Allahumma anta Rabbi la ilaha illa anta, khalaqtani wa ana '
          '\u2019abduka, wa ana \u2019ala \u2019ahdika wa wa\u2019dika mastata\u2019tu, '
          'a\u2019udhu bika min sharri ma sana\u2019tu, abu\u2019u laka '
          'bini\u2019matika \u2019alayya, wa abu\u2019u laka bidhanbi, faghfir li, '
          'fa innahu la yaghfiru-dh-dhunuba illa anta.',
    ),
    // Hisnul Muslim no. 79 (Mahrus Ali, IslamHouse).
    'id': const DuaLanguageText(
      translation:
          'Ya Allah, Engkau adalah Tuhanku, tiada Tuhan yang berhak '
          'disembah kecuali Engkau, Engkaulah yang menciptakan aku. Aku '
          'adalah hamba-Mu. Aku akan setia pada perjanjianku dengan-Mu '
          'semampuku. Aku berlindung kepada-Mu dari kejelekan yang aku '
          'perbuat. Aku mengakui nikmat-Mu kepadaku dan aku mengakui '
          'dosaku, oleh karena itu, ampunilah dosaku. Sesungguhnya tiada '
          'yang dapat mengampuni dosa kecuali Engkau.',
    ),
  },
);

/// Al-Ikhlas, al-Falaq, and an-Nas, three times each, morning and
/// evening.
final threeQulsMorningEvening = DuaEntry(
  id: 'morning_evening_three_quls',
  idTransliteration:
      'Qul Huwallāhu Aḥad. Allāhuṣ-Ṣamad. Lam yalid wa lam yūlad. Wa lam yakun lahu kufuwan aḥad.\n\nQul a\'ūdzu bi-Rabbil-falaq. Min syarri mā khalaq. Wa min syarri ghāsiqin idzā waqab. Wa min syarrin-naffātsāti fil-\'uqad. Wa min syarri ḥāsidin idzā ḥasad.\n\nQul a\'ūdzu bi-Rabbin-nās. Malikin-nās. Ilāhin-nās. Min syarril-waswāsil-khannās. Alladzī yuwaswisu fī ṣudūrin-nās. Minal-jinnati wan-nās.',
  title: 'Al-Ikhlas, al-Falaq, and an-Nas, three times',
  arabic:
      'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ '
      'يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ\n\n'
      'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ '
      'غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ '
      'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ\n\n'
      'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ '
      'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ '
      'النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ',
  source:
      'Sunan Abi Dawud / Jami\u2019 at-Tirmidhi / Sunan an-Nasa\u2019i '
      '(narrated by Abdullah ibn Khubayb)',
  sourceType: DuaSourceType.quran,
  repetitions: 3,
  subcategoryIds: ['morning_adhkar', 'evening_adhkar'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(
      translation: 'سورة الإخلاص، الفلق، الناس — ثلاث مرات',
    ),
    'en': const DuaLanguageText(
      translation:
          'Recite Surat al-Ikhlas ("Say, He is Allah, the One") together '
          'with al-Mu\u2019awwidhatan (Surat al-Falaq and Surat an-Nas), '
          'three times each, in the morning and in the evening — they '
          'will suffice you against everything.',
      transliteration:
          'Qul Huwa Allahu Ahad. Allahu-s-Samad. Lam yalid wa lam yulad. '
          'Wa lam yakun lahu kufuwan ahad.\n\n'
          'Qul a\u2019udhu bi-Rabbi-l-falaq. Min sharri ma khalaq. Wa min '
          'sharri ghasiqin idha waqab. Wa min sharri-n-naffathati '
          'fi-l-\u2019uqad. Wa min sharri hasidin idha hasad.\n\n'
          'Qul a\u2019udhu bi-Rabbi-n-nas. Maliki-n-nas. Ilahi-n-nas. Min '
          'sharri-l-waswasi-l-khannas. Alladhi yuwaswisu fi suduri-n-nas. '
          'Mina-l-jinnati wa-n-nas.',
    ),
    // Hisnul Muslim no. 76 (Mahrus Ali, IslamHouse).
    'id': const DuaLanguageText(
      translation:
          'Siapa yang membacanya (surah Al Ikhlas, surah Al Falaq dan '
          'surah An Nas), tiga kali setiap pagi dan petang maka '
          'dicukupkan baginya dari segala sesuatu.',
    ),
  },
);

/// The protective Bismillah formula, three times in the morning, three
/// times in the evening.
final bismillahProtectionMorningEvening = DuaEntry(
  id: 'morning_evening_bismillah_protection',
  idTransliteration:
      'Bismillāhil-ladzī lā yaḍurru ma\'a ismihi syay\'un fil-arḍi wa lā fis-samā\'i wa huwas-Samī\'ul-\'Alīm.',
  title: 'In the name of Allah, nothing can cause harm',
  arabic:
      'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ، فِي '
      'الْأَرْضِ، وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ',
  source:
      'Sunan Abi Dawud / Jami\u2019 at-Tirmidhi / Sunan an-Nasa\u2019i '
      'al-Kubra / Ibn Majah (narrated by Uthman ibn Affan)',
  sourceType: DuaSourceType.authenticHadith,
  repetitions: 3,
  subcategoryIds: ['morning_adhkar', 'evening_adhkar'],
  verifiedLanguages: {
    'ar',
    'en',
    'es',
    'fa',
    'id',
    'tr',
    'ur',
    'zh',
    'hi',
    'ru',
    'sw',
    'de',
    'bn',
    'fr',
    'ms',
  },
  texts: {
    'ar': const DuaLanguageText(
      translation:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ، فِي '
          'الْأَرْضِ، وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ',
    ),
    'en': const DuaLanguageText(
      translation:
          'In the name of Allah, with Whose name nothing in the earth '
          'or the heaven can cause harm, and He is the All-Hearing, the '
          'All-Knowing.',
      transliteration:
          'Bismillahi-lladhi la yadurru ma\u2019a ismihi shay\u2019un fi-l-ardi '
          'wa la fi-s-sama\u2019i wa huwa-s-Sami\u2019u-l-\u2019Alim.',
    ),
    // HadeethEnc 6093.
    'es': const DuaLanguageText(
      translation:
          'En el nombre de Al-l\u00e1h, por el que nadie en el Cielo ni en '
          'la Tierra puede infringir da\u00f1o alguno. \u00c9l es el que todo '
          'lo oye y \u00c9l es el que todo lo sabe.',
      transliteration:
          'Bismi Al-l\u00e1h al-ladi la yadurru ma\u2019a ismihi chai\u2019 fi '
          'al-ardi wa la fi asam\u00e1 wa Huwa As-Sami\u2019 Al-\u2019Alim.',
    ),
    // HadeethEnc 6093.
    'fa': const DuaLanguageText(
      translation:
          '\u0628\u0647 \u0646\u0627\u0645 \u0627\u0644\u0644\u0647 \u06a9\u0647 '
          '\u0647\u0645\u0631\u0627\u0647 \u0628\u0627 \u0646\u0627\u0645 \u0627\u0648 '
          '\u0686\u06cc\u0632\u06cc \u062f\u0631 \u0622\u0633\u0645\u0627\u0646 \u0648 '
          '\u0632\u0645\u06cc\u0646 \u0632\u06cc\u0627\u0646 '
          '\u0646\u0645\u06cc\u200c\u0631\u0633\u0627\u0646\u062f \u0648 \u0627\u0648\u0633\u062a '
          '\u0634\u0646\u0648\u0627\u06cc \u062f\u0627\u0646\u0627.',
    ),
    // HadeethEnc 6093.
    'id': const DuaLanguageText(
      translation:
          'Dengan nama Allah yang tidak akan berbahaya sesuatu pun di '
          'bumi dan di langit bersama nama-Nya, dan Dia Maha Mendengar '
          'lagi Maha Mengetahui.',
    ),
    // HadeethEnc 6093.
    'tr': const DuaLanguageText(
      translation:
          'Yerde de g\u00f6kte de O\u2019nun ismiyle birlikte hi\u00e7bir \u015feyin '
          'zarar veremeyece\u011fi Allah\u2019\u0131n ad\u0131yla. O, her \u015feyi '
          'i\u015fiten ve bilendir.',
      transliteration:
          'Bismill\u00e2hillezi l\u00e2 yedurru ma\u2019asmihi \u015fey\u2019\u00fcn '
          'fil\u2019-Ardi ve\u2019l\u00e2 fi\u2019s-Sem\u00e2i ve Huve\u2019s-Sem\u00ee\u2019u\u2019l-Al\u00eem.',
    ),
    // HadeethEnc 6093.
    'ur': const DuaLanguageText(
      translation:
          '\u0627\u0633 \u0627\u0644\u0644\u06c1 \u06a9\u06d2 \u0646\u0627\u0645 '
          '\u06a9\u06d2 \u0633\u0627\u062a\u06be \u062c\u0633 \u06a9\u06d2 \u0646\u0627\u0645 '
          '\u06a9\u06d2 \u0633\u0627\u062a\u06be \u0632\u0645\u06cc\u0646 '
          '\u0648\u0622\u0633\u0645\u0627\u0646 \u0645\u06cc\u06ba \u06a9\u0648\u0626\u06cc '
          '\u0686\u06cc\u0632 \u0646\u0642\u0635\u0627\u0646 \u0646\u06c1\u06cc\u06ba '
          '\u067e\u06c1\u0646\u0686\u0627\u062a\u06cc \u0627\u0648\u0631 \u0648\u06c1 '
          '\u062e\u0648\u0628 \u0633\u0646\u0646\u06d2 \u0648\u0627\u0644\u0627 \u0633\u0628 '
          '\u06a9\u0686\u06be \u062c\u0627\u0646\u0646\u06d2 \u0648\u0627\u0644\u0627 '
          '\u06c1\u06d2\u06d4',
    ),
    // HadeethEnc 6093.
    'zh': const DuaLanguageText(
      translation:
          '\u5949\u5b89\u62c9\u4e4b\u540d\uff0c\u4e0e\u4ed6\u7684\u5c0a\u540d\u540c'
          '\u5728\uff0c\u5730\u4e0a\u548c\u5929\u4e0a\u4efb\u4f55\u4e8b\u7269\u90fd\u4e0d'
          '\u80fd\u52a0\u5bb3\uff1b\u4ed6\u662f\u5168\u542c\u7684\u3001\u5168\u77e5'
          '\u7684\u3002',
    ),
    // HadeethEnc 6093.
    'hi': const DuaLanguageText(
      translation:
          '\u0909\u0938 \u0905\u0932\u094d\u0932\u093e\u0939 \u0915\u0947 \u0928\u093e\u092e '
          '\u0915\u0947 \u0938\u093e\u0925, \u091c\u093f\u0938\u0915\u0947 \u0928\u093e\u092e '
          '\u0915\u0947 \u0938\u093e\u0925 \u095c\u092e\u0940\u0928 \u0935 \u0906\u0938\u092e\u093e\u0928 '
          '\u092e\u0947\u0902 \u0915\u094b\u0908 \u091a\u0940\u095b \u0928\u0941\u0915\u094d\u0938\u093e\u0928 '
          '\u0928\u0939\u0940\u0902 \u092a\u0939\u0941\u0902\u091a\u093e\u0924\u0940 \u0914\u0930 \u0935\u0939 '
          '\u0938\u092c \u0915\u0941\u091b \u0938\u0941\u0928\u0928\u0947 \u0935\u093e\u0932\u093e \u0938\u092c '
          '\u0915\u0941\u091b \u091c\u093e\u0928\u0928\u0947 \u0935\u093e\u0932\u093e \u0939\u0948\u0964',
    ),
    // HadeethEnc 6093.
    'ru': const DuaLanguageText(
      translation:
          '\u0421 \u0438\u043c\u0435\u043d\u0435\u043c \u0410\u043b\u043b\u0430\u0445\u0430, '
          '\u0441 \u0438\u043c\u0435\u043d\u0435\u043c \u041a\u043e\u0442\u043e\u0440\u043e\u0433\u043e '
          '\u043d\u0438\u0447\u0442\u043e \u043d\u0435 \u043f\u0440\u0438\u0447\u0438\u043d\u0438\u0442 '
          '\u0432\u0440\u0435\u0434\u0430 \u043d\u0438 \u043d\u0430 \u0437\u0435\u043c\u043b\u0435, \u043d\u0438 '
          '\u043d\u0430 \u043d\u0435\u0431\u0435, \u0438 \u041e\u043d \u2014 '
          '\u0421\u043b\u044b\u0448\u0430\u0449\u0438\u0439, \u0417\u043d\u0430\u044e\u0449\u0438\u0439.',
    ),
    // HadeethEnc 6093.
    'sw': const DuaLanguageText(
      translation:
          'Kwa jina la Mwenyezi Mungu ambaye hakuna kinachoweza kudhuru '
          'pamoja na jina lake kitu chochote ardhini wala mbinguni, naye '
          'ni msikivu na mjuzi.',
    ),
    // HadeethEnc 6093.
    'de': const DuaLanguageText(
      translation:
          'Mit dem Namen Allahs, Desjenigen, mit Dessen Namen weder '
          'etwas im Himmel, noch auf der Erde einen Schaden zuf\u00fcgen '
          'kann, und Er ist der Allh\u00f6rende, der Allwissende.',
    ),
    // HadeethEnc 6093.
    'bn': const DuaLanguageText(
      translation:
          '\u0986\u0932\u09cd\u09b2\u09be\u09b9\u09b0 \u09a8\u09be\u09ae\u09c7 '
          '\u09af\u09be\u0981\u09b0 \u09a8\u09be\u09ae\u09c7\u09b0 \u09ac\u09b0\u0995\u09a4\u09c7 '
          '\u0986\u09b8\u09ae\u09be\u09a8 \u0993 \u09af\u09ae\u09c0\u09a8\u09c7\u09b0 \u0995\u09cb\u09a8\u09cb '
          '\u09ac\u09b8\u09cd\u09a4\u09c1\u0987 \u0995\u09cd\u09b7\u09a4\u09bf \u0995\u09b0\u09a4\u09c7 '
          '\u09aa\u09be\u09b0\u09c7 \u09a8\u09be, \u09a4\u09bf\u09a8\u09bf '
          '\u09b8\u09b0\u09cd\u09ac\u09b6\u09cd\u09b0\u09cb\u09a4\u09be \u0993 '
          '\u09ae\u09b9\u09be\u099c\u09cd\u09a8\u09be\u09a8\u09c0\u0964',
    ),
    // Tarteel Quran Institute (tarteelequraninstitute.com), citing Abu
    // Dawud 5088 / At-Tirmidhi 3388.
    'fr': const DuaLanguageText(
      translation:
          'Au nom d\u2019Allah, avec le nom duquel rien ne peut nuire sur '
          'la terre ni dans le ciel, et Il est Celui qui entend tout, '
          'Celui qui sait tout.',
      transliteration:
          'Bismillahil-ladhi la yadurru ma\u2019asmihi shay\u2019un fil-ardi '
          'wa la fis-sama\u2019i, wa Huwas-Sami\u2019ul-\u2019Alim.',
    ),
    // isubqo.com "Doa Perlindungan Waktu Pagi", citing Sunan Abi Dawud /
    // Jami at-Tirmidhi.
    'ms': const DuaLanguageText(
      translation:
          'Dengan nama Allah yang tidak memberi mudarat bersama '
          'nama-Nya oleh sesuatu pun di bumi dan di langit, dan Dia '
          'Maha Mendengar lagi Maha Mengetahui.',
      transliteration:
          'Bismillahil-ladhi la yadurru ma\u2019as-mihi shay\u2019un fil-ardi '
          'wa la fis-sama\u2019i wa Huwas-Sami\u2019ul-\u2019Alim.',
    ),
  },
);

final kMorningEveningEntries = <DuaEntry>[
  allahummaBikaAsbahna,
  allahummaBikaAmsayna,
  asbahnaWaAsbahaMulkuLillah,
  amsaynaWaAmsaMulkuLillah,
  sayyidAlIstighfarMorningEvening,
  threeQulsMorningEvening,
  bismillahProtectionMorningEvening,
];

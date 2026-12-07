/// "After Salah" — one of the 4 priority areas for the first content pass
/// (Daily Life subset, Morning & Evening, After Salah, For Loved Ones).
///
/// [tasbihTahmidTakbir] is the quality bar for the whole feature: every one
/// of the 15 app languages was fetched from a cited, vetted source rather
/// than machine-translated —
///   - ar, en, es, fa, id, ru, tr, ur, zh, hi, sw, de, bn: HadeethEnc.com's
///     official API (hadith id 10948, https://hadeethenc.com/en/browse/hadith/10948),
///     the IslamHouse-network encyclopedia of translated, scholar-reviewed
///     hadith.
///   - fr: Oumma.com's du'a-after-prayer page, citing "Citadelle du
///     musulman" (the French edition of Hisn al-Muslim) and Muslim 597.
///   - ms: waktusolat.com.my / noorglobal.co, both citing Sahih Muslim 597.
///
/// The other 5 entries below have verified Arabic + English +
/// transliteration + source (cross-checked against sunnah.com /
/// IslamQA / Hisn al-Muslim summaries), but the other 13 languages are
/// NOT yet in [DuaEntry.verifiedLanguages] — they intentionally fall back
/// to English with a "translation pending" badge rather than guessing, per
/// the same HadeethEnc-API pipeline that produced the flagship entry
/// above. Running that pipeline for these 5 is the direct next step.
library;

import '../../models/dua_library_models.dart';

final tasbihTahmidTakbir = DuaEntry(
  id: 'after_salah_tasbih_tahmid_takbir',
  idTransliteration:
      'Subḥānallāh (33x). Alḥamdulillāh (33x). Allāhu Akbar (33x). Lā ilāha illallāhu waḥdahu lā syarīka lah, lahul-mulku wa lahul-ḥamdu wa huwa \'alā kulli syay\'in qadīr.',
  title: 'Tasbih, tahmid, and takbir after salah',
  arabic:
      'مَنْ سَبَّحَ اللَّهَ فِي دُبُرِ كُلِّ صَلَاةٍ ثَلَاثًا وَثَلَاثِينَ، '
      'وَحَمِدَ اللَّهَ ثَلَاثًا وَثَلَاثِينَ، وَكَبَّرَ اللَّهَ ثَلَاثًا '
      'وَثَلَاثِينَ، فَتْلِكَ تِسْعَةٌ وَتِسْعُونَ، وَقَالَ تَمَامَ الْمِائَةِ: '
      'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ '
      'وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، غُفِرَتْ خَطَايَاهُ '
      'وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ',
  source: 'Sahih Muslim 597',
  sourceType: DuaSourceType.authenticHadith,
  repetitions: 33,
  subcategoryIds: ['tasbih_tahmid_takbir'],
  verifiedLanguages: {
    'ar',
    'en',
    'es',
    'fa',
    'id',
    'ru',
    'tr',
    'ur',
    'zh',
    'hi',
    'sw',
    'de',
    'bn',
    'fr',
    'ms',
  },
  texts: {
    'ar': const DuaLanguageText(
      translation:
          'مَنْ سَبَّحَ اللَّهَ فِي دُبُرِ كُلِّ صَلَاةٍ ثَلَاثًا وَثَلَاثِينَ...',
    ),
    'en': const DuaLanguageText(
      translation:
          'If anyone extols Allah after every prayer thirty-three times, '
          'and praises Allah thirty-three times, and declares His '
          'Greatness thirty-three times, ninety-nine times in all, and '
          'says to complete a hundred: "There is no god but Allah, having '
          'no partner with Him, to Him belongs sovereignty and to Him is '
          'praise due, and He is Potent over everything," his sins will '
          'be forgiven even if these are as abundant as the foam of the '
          'sea.',
      transliteration:
          'Man sabbaha Allaha fi dubur kulli salatin thalathan wa '
          'thalathin, wa hamida Allaha thalathan wa thalathin, wa kabbara '
          'Allaha thalathan wa thalathin, fatilka tis\u2019un wa tis\u2019un, wa '
          'qala tamam al-mi\u2019a: La ilaha illa Allah, wahdahu la sharika '
          'lah, lahu-l-mulku wa lahu-l-hamdu, wa huwa \u2019ala kulli shay\u2019in '
          'qadir.',
    ),
    'es': const DuaLanguageText(
      translation:
          'Quien diga "subhanal-lah" (glorificado sea Al-lah) despu\u00e9s de '
          'cada oraci\u00f3n treinta y tres veces, "alhamdulil-lah" (alabado '
          'sea Al-lah) treinta y tres veces y "Al-lahu Akbar" (Al-lah es '
          'el m\u00e1s Grande) treinta y tres veces, siendo esto noventa y '
          'nueve, y complete hasta cien diciendo "la ilaha il-la-l-lahu '
          'wahdahu la sharika lahu, lahu-l mulku wa lahu-l hamdu wa hua '
          '\u2019ala kul-li sha\u2019in qadir" obtendr\u00e1 el perd\u00f3n de sus faltas, '
          'aunque sean como la espuma del mar.',
    ),
    'fa': const DuaLanguageText(
      translation:
          '\u0647\u0631\u06a9\u0633 \u062f\u0631 \u067e\u06cc \u0647\u0631 '
          '\u0646\u0645\u0627\u0632 \u0633\u06cc \u0648 \u0633\u0647 \u0628\u0627\u0631 '
          '\u062a\u0633\u0628\u06cc\u062d \u0648 \u0633\u06cc \u0648 \u0633\u0647 '
          '\u0628\u0627\u0631 \u062a\u062d\u0645\u06cc\u062f \u0648 \u0633\u06cc \u0648 '
          '\u0633\u0647 \u0628\u0627\u0631 \u062a\u06a9\u0628\u06cc\u0631 '
          '\u062e\u062f\u0627\u0648\u0646\u062f \u0631\u0627 \u0628\u06af\u0648\u06cc\u062f \u060c '
          '\u062c\u0645\u0639\u0627 \u0646\u0648\u062f \u0648 \u0633\u062a '
          '\u0631\u0627 \u0628\u0647 \u0633\u062e\u0646 \u062a\u06a9\u0645\u06cc\u0644 '
          '\u06a9\u0646\u062f: \u0644\u0627 \u0627\u0644\u0647 \u0627\u0644\u0627 '
          '\u0627\u0644\u0644\u0647 \u0648\u062d\u062f\u0647 \u0644\u0627 '
          '\u0634\u0631\u06cc\u06a9 \u0644\u0647\u060c \u0644\u0647 '
          '\u0627\u0644\u0645\u0644\u06a9 \u0648\u0644\u0647 \u0627\u0644\u062d\u0645\u062f '
          '\u0648\u0647\u0648 \u0639\u0644\u06cc \u06a9\u0644 \u0634\u06cc\u0621 '
          '\u0642\u062f\u06cc\u0631, \u06af\u0646\u0627\u0647\u0627\u0646\u0634 '
          '\u0628\u062e\u0634\u06cc\u062f\u0647 \u0645\u06cc\u200c\u0634\u0648\u062f.',
    ),
    'id': const DuaLanguageText(
      translation:
          'Siapa yang bertasbih sebanyak 33 kali, bertahmid sebanyak 33 '
          'kali, dan bertakbir sebanyak 33 kali setelah selesai salat, '
          'semuanya berjumlah 99 kali, lalu menggenapkannya 100 dengan '
          'membaca: \'L\u0101 il\u0101ha illall\u0101h wa\u1e25dahu l\u0101 syar\u012bka lahu, '
          'lahul-mulku wa lahul-\u1e25amdu wa huwa \'al\u0101 kulli syai`in qad\u012br\', '
          'maka akan diampuni dosa-dosanya walaupun sebanyak buih di '
          'lautan.',
    ),
    'ru': const DuaLanguageText(
      translation:
          '\u0422\u043e\u043c\u0443, \u043a\u0442\u043e \u0441\u043a\u0430\u0436\u0435\u0442 \u043f\u043e\u0441\u043b\u0435 '
          '\u043a\u0430\u0436\u0434\u043e\u0439 \u043c\u043e\u043b\u0438\u0442\u0432\u044b \u043f\u043e '
          '\u0442\u0440\u0438\u0434\u0446\u0430\u0442\u044c \u0442\u0440\u0438 \u0440\u0430\u0437\u0430 '
          '\u00ab\u041f\u0440\u0435\u0447\u0438\u0441\u0442 \u0410\u043b\u043b\u0430\u0445\u00bb, '
          '\u00ab\u0425\u0432\u0430\u043b\u0430 \u0410\u043b\u043b\u0430\u0445\u0443\u00bb, '
          '\u00ab\u0410\u043b\u043b\u0430\u0445 \u0412\u0435\u043b\u0438\u043a\u00bb, \u043d\u0430 '
          '\u0441\u043e\u0442\u044b\u0439 \u0440\u0430\u0437 \u0433\u043e\u0432\u043e\u0440\u044f: '
          '\u00ab\u041d\u0435\u0442 \u0431\u043e\u0433\u0430, \u043a\u0440\u043e\u043c\u0435 '
          '\u043e\u0434\u043d\u043e\u0433\u043e \u043b\u0438\u0448\u044c \u0410\u043b\u043b\u0430\u0445\u0430... '
          '\u00bb \u043f\u0440\u043e\u0441\u0442\u044f\u0442\u0441\u044f \u0435\u0433\u043e '
          '\u0433\u0440\u0435\u0445\u0438, \u0434\u0430\u0436\u0435 \u0435\u0441\u043b\u0438 '
          '\u0431\u0443\u0434\u0443\u0442 \u043e\u043d\u0438 \u043f\u043e\u0434\u043e\u0431\u043d\u044b '
          '\u043f\u0435\u043d\u0435 \u043c\u043e\u0440\u0441\u043a\u043e\u0439.',
    ),
    'tr': const DuaLanguageText(
      translation:
          'Kim, her namaz\u0131n ard\u0131ndan otuz \u00fc\u00e7 defa Allah\u2019\u0131 tesbih '
          'eder, otuz \u00fc\u00e7 defa Allah\u2019a hamt eder, otuz \u00fc\u00e7 defa '
          'Allah\u2019\u0131 tekbir ederse, bu toplamda doksan dokuz olur. Y\u00fcze '
          'tamamlamak i\u00e7in de, \u201eL\u00e2 il\u00e2he illallahu vahdeh\u00fb l\u00e2 \u015fer\u00eeke '
          'leh, lehu\u2019l-mulku ve lehu\u2019l-hamdu ve huve al\u00e2 kulli \u015fey\u2019in '
          'kad\u00eer\u201c derse, g\u00fcnahlar\u0131 denizlerin k\u00f6p\u00fc\u011f\u00fc kadar \u00e7ok '
          'olsa bile ba\u011f\u0131\u015flan\u0131r.',
    ),
    'ur': const DuaLanguageText(
      translation:
          '\u062c\u0648 \u0634\u062e\u0635 \u06c1\u0631 \u0646\u0645\u0627\u0632 '
          '\u06a9\u06d2 \u0628\u0639\u062f \u062a\u06cc\u0646\u062a\u06cc\u0633 '
          '\u0645\u0631\u062a\u0628\u06c1 \u0633\u0628\u062d\u0627\u0646 \u0627\u0644\u0644\u06c1\u060c '
          '\u062a\u06cc\u0646\u062a\u06cc\u0633 \u0645\u0631\u062a\u0628\u06c1 '
          '\u0627\u0644\u062d\u0645\u062f\u0644\u0644\u06c1 \u0627\u0648\u0631 '
          '\u062a\u06cc\u0646\u062a\u06cc\u0633 \u0645\u0631\u062a\u0628\u06c1 \u0627\u0644\u0644\u06c1 '
          '\u0627\u06a9\u0628\u0631 \u06a9\u06c1\u06d2\u060c \u062a\u0648 \u06cc\u06c1 \u06a9\u0644 '
          '\u0646\u0646\u0627\u0646\u0648\u06d2 \u0645\u0631\u062a\u0628\u06c1 \u06c1\u0648\u0627 '
          '\u0627\u0648\u0631 \u0633\u0648 \u06a9\u06cc \u0639\u062f\u062f \u067e\u0648\u0631\u0627 '
          '\u06a9\u0631\u062a\u06d2 \u06c1\u0648\u0626\u06d2 \u2018\u2018\u0644\u0627 \u0625\u0644\u0647 '
          '\u0625\u0644\u0627 \u0627\u0644\u0644\u0647 \u0648\u062d\u0652\u062f\u064e\u0647 \u0644\u0627 '
          '\u0634\u0631\u064a\u0643 \u0644\u0647 \u0644\u0647 \u0627\u0644\u0645\u064f\u0644\u0643 '
          '\u0648\u0644\u0647 \u0627\u0644\u062d\u064e\u0645\u062f \u0648\u0647\u0648 \u0639\u0644\u0649 '
          '\u0643\u0644\u0651\u0650 \u0634\u064a\u0621 \u0642\u064e\u062f\u0650\u064a\u0631\u2019\u2019 '
          '\u06a9\u06c1\u06d2\u060c \u062a\u0648 \u0627\u0633 \u06a9\u06d2 \u06af\u0646\u0627\u06c1 '
          '\u0628\u062e\u0634 \u062f\u06cc\u06d2 \u062c\u0627\u0626\u06cc\u06ba \u06af\u06d2\u060c '
          '\u0627\u06af\u0631\u0686\u06c1 \u0648\u06c1 \u0633\u0645\u0646\u062f\u0631 \u06a9\u06cc '
          '\u062c\u06be\u0627\u06af \u06a9\u06cc \u0637\u0631\u062d \u06c1\u0648\u06ba.',
    ),
    'zh': const DuaLanguageText(
      translation:
          '\u201c\u8c01\u5728\u793c\u62dc\u4e4b\u540e\u5ff5\u592a\u601d\u6bd4\u54c8\uff08\u8d5e\u4e3b'
          '\u8d85\u7edd\u4e07\u7269\uff09\u4e09\u5341\u4e09\u904d\uff1b\u5ff5\u8d5e\u9882'
          '\u5b89\u62c9\uff08\u4e00\u5207\u8d5e\u9882\uff0c\u5168\u5f52\u5b89\u62c9\uff09'
          '\u4e09\u5341\u4e09\u904d\uff1b\u5ff5\u5927\u8d5e\u8bcd\uff08\u5b89\u62c9\u81f3'
          '\u5927\uff09\u4e09\u5341\u4e09\u904d\uff0c\u5171\u4e5d\u5341\u4e5d\u904d\uff0c'
          '\u4ed6\u8bf4\uff1a\u8865\u8db3\u4e00\u767e\u904d\u5ff5\uff1a\u9664\u5b89\u62c9'
          '\u5916\uff0c\u7edd\u65e0\u5e94\u53d7\u5d07\u62dc\u8005...\u201d\uff08\u8c01\u8fd9'
          '\u6837\u5ff5\u4e86\uff09\u8c01\u7684\u7f6a\u6076\u90fd\u5c06\u88ab\u5bbd\u6055\uff0c'
          '\u5373\u4f7f\u7f6a\u6076\u50cf\u5927\u6d77\u7684\u6ce1\u6cab\u4e00\u6837\u591a\u3002',
    ),
    'hi': const DuaLanguageText(
      translation:
          '\u091c\u093f\u0938\u0928\u0947 \u092a\u094d\u0930\u0924\u094d\u092f\u0947\u0915 '
          '\u0928\u092e\u093e\u091c\u093c \u0915\u0947 \u092a\u0936\u094d\u091a\u093e\u0924 '
          '\u0924\u0948\u0902\u0924\u0940\u0938 \u092c\u093e\u0930 \u0938\u0941\u092c\u094d\u0939\u093e\u0928 '
          '\u0905\u0932\u094d\u0932\u093e\u0939, \u0924\u0948\u0902\u0924\u0940\u0938 \u092c\u093e\u0930 '
          '\u0905\u0932-\u0939\u092e\u094d\u0926\u0941 \u0932\u093f\u0932\u094d\u0932\u093e\u0939 '
          '\u0914\u0930 \u0924\u0948\u0902\u0924\u0940\u0938 \u092c\u093e\u0930 \u0905\u0932\u094d\u0932\u093e'
          '\u0939\u0941 \u0905\u0915\u092c\u0930 \u0915\u0939\u093e, \u0914\u0930 \u0938\u094c '
          '\u092a\u0942\u0930\u093e \u0915\u0930\u0928\u0947 \u0915\u0947 \u0932\u093f\u090f '
          '\u0932\u093e-\u0907\u0932\u093e\u0939\u093e-\u0907\u0932\u094d\u0932\u093e\u0939... '
          '\u0915\u0939\u093e, \u0909\u0938\u0915\u0947 \u0938\u092e\u0938\u094d\u0924 \u092a\u093e\u092a '
          '\u092e\u093e\u092b\u093c \u0915\u0930 \u0926\u093f\u0913 \u091c\u093e\u0924\u0947 \u0939\u0948\u0902, '
          '\u092f\u0926\u094d\u092f\u092a\u093f \u0935\u0947 \u0938\u092e\u0941\u0926\u094d\u0930 \u0915\u0947 '
          '\u091d\u093e\u0917 \u0915\u0947 \u092c\u0930\u093e\u092c\u0930 \u0939\u0940 \u0915\u094d\u092f\u094b\u0902 '
          '\u0928 \u0939\u094b\u0902\u0964',
    ),
    'sw': const DuaLanguageText(
      translation:
          'Atakaye msabihi Mwenyezi Mungu mwisho wa kila swala mara '
          'thelathini na tatu (33), na akamhimidi Mwenyezi Mungu mara '
          'thelathini na tatu (33), na akamtukuza Mwenyezi Mungu mara '
          'thelathini na tatu, hizo ni tisini na tisa (99). Na akasema ili '
          'kukamilisha mia moja (100): Laa ilaaha illa llaahu wahdahu laa '
          'shariika lahu, lahul Mulku walahul hamdu, wahuwaa\'laa kulli '
          'shai in qadiir, basi yatasamehewa madhambi yake, hata kama '
          'yalikuwa na wingi mfano wa povu la Bahari.',
    ),
    'de': const DuaLanguageText(
      translation:
          'Wer nach jedem Gebet Allah 33-mal preist, Allah 33-mal lobt und '
          'den Takbir 33-mal ausspricht, so sind das 99, und dann die 100 '
          'vollst\u00e4ndig macht, indem er sagt: \u201aLa ilaha illa Allah, '
          'wahdahu la Scharika lah, lahul-Mulk wa lahul-Hamd wa huwa '
          '\'ala kulli schay\'in qadir\u2018, dem werden seine S\u00fcnden '
          'vergeben, auch wenn sie wie der Schaum des Meeres sein sollten.',
    ),
    'bn': const DuaLanguageText(
      translation:
          '\u2018\u2018\u09af\u09c7 \u09ac\u09cd\u09af\u0995\u09cd\u09a4\u09bf '
          '\u09aa\u09cd\u09b0\u09a4\u09cd\u09af\u09c7\u0995 \u09ab\u09b0\u09af '
          '\u09b8\u09be\u09b2\u09be\u09a4 \u09ac\u09be\u09a6 \u09e9\u09e9 '
          '\u09ac\u09be\u09b0 \u09b8\u09c1\u09ac\u09b9\u09be\u09a8\u09be\u09b2\u09cd\u09b2\u09be\u09b9, '
          '\u09e9\u09e9 \u09ac\u09be\u09b0 \u0986\u09b2\u09b9\u09be\u09ae\u09a6\u09c1 '
          '\u09b2\u09bf\u09b2\u09cd\u09b2\u09be\u09b9 \u0993 \u09e9\u09e9 \u09ac\u09be\u09b0 '
          '\u0986\u09b2\u09cd\u09b2\u09be\u09b9\u09c1 \u0986\u0995\u09ac\u09be\u09b0 '
          '\u098f\u09ac\u0982 \u09aa\u09c2\u09b0\u09be \u0995\u09b0\u09a4\u09c7 ... '
          '\u09aa\u09dc\u09ac\u09c7, \u09a4\u09be\u09b0 \u0997\u09c1\u09a8\u09be\u09b9 '
          '\u09ae\u09be\u09ab \u0995\u09b0\u09c7 \u09a6\u09c7\u0993\u09df\u09be \u09b9\u09ac\u09c7\u3002',
    ),
    'fr': const DuaLanguageText(
      translation:
          'Gloire \u00e0 Dieu, louange \u00e0 Dieu, Dieu est le plus grand '
          '(trente-trois fois chacune). Puis, pour compl\u00e9ter cent : il '
          'n\'y a de divinit\u00e9 que Dieu, Seul, sans associ\u00e9 ; \u00e0 Lui la '
          'royaut\u00e9, \u00e0 Lui la louange, et Il est capable de toute chose.',
      transliteration:
          'Subh\u00e2na l-l\u00e2hi, wa-l-hamdu li-l-l\u00e2hi, wa l-l\u00e2hu akbar (33 '
          'fois chacune). L\u00e2 il\u00e2ha ill\u00e2 l-l\u00e2hu, wahdahu l\u00e2 charika '
          'lahu, lahu-l-mulku wa lahu-l-hamdu wa huwa \'al\u00e2 kulli chay\'in '
          'qad\u00eer.',
    ),
    'ms': const DuaLanguageText(
      translation:
          'Sesiapa bertasbih kepada Allah selepas setiap solat sebanyak 33 '
          'kali, bertahmid 33 kali dan bertakbir 33 kali, maka itu ialah '
          '99. Lalu dia menyempurnakan seratus dengan membaca: Laa ilaaha '
          'illallahu wahdahu laa syariika lah, lahul mulku wa lahul hamdu '
          'wa huwa \'ala kulli syai-in qadiir, diampunkan segala '
          'kesalahannya walaupun seperti buih di laut.',
      transliteration:
          'Laa ilaaha illallahu wahdahu laa syariika lah, lahul mulku wa '
          'lahul hamdu wa huwa \'ala kulli syai-in qadiir.',
    ),
  },
);

/// Verified Arabic/English/transliteration/source; other 13 languages
/// pending the same HadeethEnc pipeline used above.
final istighfarAfterSalam = DuaEntry(
  id: 'after_salah_istighfar',
  idTransliteration:
      'Astaghfirullāh (3x). Allāhumma antas-salāmu, wa minkas-salāmu, tabārakta yā dzal-jalāli wal-ikrām.',
  title: 'Seeking forgiveness right after the salam',
  arabic:
      'أَسْتَغْفِرُ اللَّهَ (ثَلَاثًا) اللَّهُمَّ أَنْتَ السَّلَامُ، وَمِنْكَ '
      'السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
  source: 'Sahih Muslim 591 (narrated by Thawban)',
  sourceType: DuaSourceType.authenticHadith,
  repetitions: 3,
  subcategoryIds: ['seeking_forgiveness_after_salah'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(translation: 'أَسْتَغْفِرُ اللَّهَ...'),
    'en': const DuaLanguageText(
      translation:
          'I seek Allah\u2019s forgiveness (three times). O Allah, You are '
          'Peace and from You comes peace. Blessed are You, O Possessor of '
          'majesty and honor.',
      transliteration:
          'Astaghfirullah (3x). Allahumma anta as-salamu, wa minka '
          'as-salamu, tabarakta ya dha-l-jalali wa-l-ikram.',
    ),
    // Hisnul Muslim no. 66 (Mahrus Ali, IslamHouse).
    'id': const DuaLanguageText(
      translation:
          'Aku minta ampun kepada Allah (dibaca tiga kali). Ya Allah, '
          'Engkau pemberi keselamatan, dan dari-Mu keselamatan, Maha '
          'Suci Engkau, wahai Tuhan Yang Maha Agung dan Maha Mulia.',
    ),
  },
);

final tahlilAfterSalah = DuaEntry(
  id: 'after_salah_tahlil',
  idTransliteration:
      'Lā ilāha illallāhu waḥdahu lā syarīka lah, lahul-mulku wa lahul-ḥamdu wa huwa \'alā kulli syay\'in qadīr. Allāhumma lā māni\'a limā a\'ṭayta, wa lā mu\'ṭiya limā mana\'ta, wa lā yanfa\'u dzal-jaddi minkal-jadd.',
  title: 'Declaring Allah\u2019s oneness after salah',
  arabic:
      'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ '
      'وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا '
      'مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ '
      'ذَا الْجَدِّ مِنْكَ الْجَدُّ',
  source:
      'Sahih al-Bukhari 844 / Sahih Muslim 593 (narrated by al-Mughirah ibn Shu\u2019bah)',
  sourceType: DuaSourceType.authenticHadith,
  subcategoryIds: ['other_adhkar_after_salah'],
  verifiedLanguages: {'ar', 'en'},
  texts: {
    'ar': const DuaLanguageText(translation: 'لَا إِلَهَ إِلَّا اللَّهُ...'),
    'en': const DuaLanguageText(
      translation:
          'There is no god but Allah alone, with no partner. To Him '
          'belongs sovereignty and to Him belongs all praise, and He has '
          'power over all things. O Allah, none can withhold what You '
          'give, and none can give what You withhold, and no wealth or '
          'might can benefit anyone against You.',
      transliteration:
          'La ilaha illa Allah wahdahu la sharika lah, lahu-l-mulku wa '
          'lahu-l-hamdu wa huwa \u2019ala kulli shay\u2019in qadir. Allahumma la '
          'mani\u2019a lima a\u2019tayta, wa la mu\u2019tiya lima mana\u2019ta, wa la '
          'yanfa\u2019u dha-l-jaddi minka-l-jadd.',
    ),
  },
);

final ayatulKursiAfterSalah = DuaEntry(
  id: 'after_salah_ayatul_kursi',
  idTransliteration:
      'Allāhu lā ilāha illā Huwa, al-Ḥayyul-Qayyūm. Lā ta\'khudzuhu sinatun wa lā nawm. Lahu mā fis-samāwāti wa mā fil-arḍ. Man dzal-ladzī yasyfa\'u \'indahu illā bi-idznih. Ya\'lamu mā bayna aydīhim wa mā khalfahum, wa lā yuḥīṭūna bisyay\'in min \'ilmihi illā bimā syā\'. Wasi\'a kursiyyuhus-samāwāti wal-arḍ, wa lā ya\'ūduhu ḥifẓuhumā, wa Huwal-\'Aliyyul-\'Aẓīm.',
  title: 'Ayat al-Kursi after salah',
  arabic:
      'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ '
      'سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ '
      'مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ '
      'أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ '
      'إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ '
      'وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
  source:
      'Qur\u2019an 2:255; recitation after salah per Sunan an-Nasa\u2019i / '
      'Hisn al-Muslim',
  sourceType: DuaSourceType.quran,
  subcategoryIds: ['other_adhkar_after_salah'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(
      translation:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ '
          'سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ',
    ),
    'en': const DuaLanguageText(
      translation:
          'Allah — there is no deity except Him, the Ever-Living, the '
          'Sustainer of existence. Neither drowsiness overtakes Him nor '
          'sleep. To Him belongs whatever is in the heavens and whatever '
          'is on the earth. Who is it that can intercede with Him except '
          'by His permission? He knows what is before them and what will '
          'be after them, and they encompass not a thing of His knowledge '
          'except for what He wills. His Kursi extends over the heavens '
          'and the earth, and their preservation tires Him not. And He is '
          'the Most High, the Most Great. Recited in full after each '
          'obligatory prayer.',
      transliteration:
          'Allahu la ilaha illa Huwa, al-Hayyu-l-Qayyum. La ta\u2019khudhuhu '
          'sinatun wa la nawm. Lahu ma fi-s-samawati wa ma fi-l-ard. Man '
          'dha-lladhi yashfa\u2019u \u2019indahu illa bi-idhnih. Ya\u2019lamu ma '
          'bayna aydihim wa ma khalfahum, wa la yuhituna bi-shay\u2019in min '
          '\u2019ilmihi illa bima sha\u2019. Wasi\u2019a kursiyyuhu-s-samawati '
          'wa-l-ard, wa la ya\u2019uduhu hifdhuhuma, wa Huwa-l-\u2019Aliyyu-l-'
          '\u2019Adhim.',
    ),
    // Hisnul Muslim no. 71 (Mahrus Ali, IslamHouse), plus its note that
    // this is read after every obligatory prayer.
    'id': const DuaLanguageText(
      translation:
          'Allah, tidak ada Tuhan (yang berhak disembah), melainkan Dia '
          'yang hidup kekal, lagi terus menerus mengurus (makhluk-Nya). '
          'Tidak mengantuk dan tidak tidur. Kepunyaan-Nya apa yang di '
          'langit dan di bumi. Tiada yang dapat memberi syafaat di sisi '
          'Allah tanpa seizin-Nya. Allah mengetahui apa-apa yang ada di '
          'hadapan mereka dan di belakang mereka. Dan mereka tidak '
          'mengetahui apa-apa dari ilmu Allah, melainkan apa yang '
          'dikehendaki-Nya. Kursi Allah meliputi langit dan bumi. Dan '
          'Allah tidak merasa berat memelihara keduanya. Dan Allah Maha '
          'Tinggi lagi Maha Besar. Dibaca setiap selesai salat fardu.',
    ),
  },
);

final threeQulsAfterSalah = DuaEntry(
  id: 'after_salah_three_quls',
  idTransliteration:
      'Qul Huwallāhu Aḥad. Allāhuṣ-Ṣamad. Lam yalid wa lam yūlad. Wa lam yakun lahu kufuwan aḥad.\n\nQul a\'ūdzu bi-Rabbil-falaq. Min syarri mā khalaq. Wa min syarri ghāsiqin idzā waqab. Wa min syarrin-naffātsāti fil-\'uqad. Wa min syarri ḥāsidin idzā ḥasad.\n\nQul a\'ūdzu bi-Rabbin-nās. Malikin-nās. Ilāhin-nās. Min syarril-waswāsil-khannās. Alladzī yuwaswisu fī ṣudūrin-nās. Minal-jinnati wan-nās.',
  title: 'Al-Ikhlas, al-Falaq, and an-Nas after salah',
  arabic:
      'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ '
      'يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ\n\n'
      'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ '
      'غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ '
      'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ\n\n'
      'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ '
      'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ '
      'النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ',
  source: 'Sunan Abi Dawud 1523 / Hisn al-Muslim',
  sourceType: DuaSourceType.quran,
  repetitions: 1,
  subcategoryIds: ['other_adhkar_after_salah'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(translation: 'سورة الإخلاص، الفلق، الناس'),
    'en': const DuaLanguageText(
      translation:
          'Recite Surat al-Ikhlas, al-Falaq, and an-Nas once each after '
          'every obligatory prayer (three times each after Fajr and '
          'Maghrib, per some narrations).',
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
    // Hisnul Muslim no. 70 (Mahrus Ali): these three surahs are read
    // after every obligatory prayer. The three-times note matches the
    // English already on this entry.
    'id': const DuaLanguageText(
      translation:
          'Bacalah surah Al-Ikhlas, Al-Falaq, dan An-Nas masing-masing '
          'sekali setiap selesai salat fardu (tiga kali masing-masing '
          'setelah Subuh dan Magrib, menurut sebagian riwayat).',
    ),
  },
);

final subhanallahBeforeSleepingNote = DuaEntry(
  id: 'after_salah_other_forms_note',
  idTransliteration: 'Subḥānallāh. Alḥamdulillāh. Allāhu Akbar.',
  title: 'Other authentic counts (33/33/34 and 25/25/25/25)',
  arabic:
      'مُعَقِّبَاتٌ لَا يَخِيبُ قَائِلُهُنَّ... ثَلَاثٌ وَثَلَاثُونَ تَسْبِيحَةً '
      'وَثَلَاثٌ وَثَلَاثُونَ تَحْمِيدَةً وَأَرْبَعٌ وَثَلَاثُونَ تَكْبِيرَةً',
  source: 'Sahih Muslim 596 (narrated by Ka\u2019b ibn \u2019Ujrah)',
  sourceType: DuaSourceType.authenticHadith,
  subcategoryIds: ['tasbih_tahmid_takbir'],
  verifiedLanguages: {'ar', 'en', 'id'},
  texts: {
    'ar': const DuaLanguageText(
      translation: 'مُعَقِّبَاتٌ لَا يَخِيبُ قَائِلُهُنَّ...',
    ),
    'en': const DuaLanguageText(
      translation:
          'There are certain things, the sayer of which after every '
          'prescribed prayer will never be disappointed: tasbih '
          '(Subhanallah) thirty-three times, tahmid (Alhamdulillah) '
          'thirty-three times, and takbir (Allahu Akbar) thirty-four '
          'times \u2014 an authentic alternative count to the 33/33/33+tahlil '
          'form above; either is correct Sunnah.',
      transliteration: 'Subhanallah. Alhamdulillah. Allahu Akbar.',
    ),
    // HadeethEnc 6259. The last sentence is this entry's own note that
    // either count is Sunnah.
    'id': const DuaLanguageText(
      translation:
          'Ada beberapa zikir pengiring, tidak akan rugi orang yang '
          'mengucapkannya atau melakukannya di akhir setiap salat wajib, '
          'yaitu 33 kali tasbih (Subhanallah), 33 kali tahmid '
          '(Alhamdulillah), dan 34 kali takbir (Allahu Akbar). Ini '
          'hitungan lain yang sahih, selain 33 kali, 33 kali, 33 kali '
          'lalu tahlil. Keduanya adalah sunnah.',
    ),
  },
);

final kAfterSalahEntries = <DuaEntry>[
  tasbihTahmidTakbir,
  istighfarAfterSalam,
  tahlilAfterSalah,
  ayatulKursiAfterSalah,
  threeQulsAfterSalah,
  subhanallahBeforeSleepingNote,
];

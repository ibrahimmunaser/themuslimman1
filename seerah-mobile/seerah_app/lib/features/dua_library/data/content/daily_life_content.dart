/// "Daily Life" section content — the third priority content area (after
/// After Salah and Morning & Evening). Covers Sleep & Waking, Bathroom,
/// Wudu, Home, Food & Drink, and a first pass at Travel, per the same
/// sourcing rules as the other content files in this directory:
///
///  - Every entry's Arabic + source citation comes from a real, checkable
///    hadith/Qur'an reference (HadeethEnc.com's scholar-reviewed API
///    where available, otherwise a cited reputable source quoting the
///    original hadith collection and grading) — never fabricated.
///  - The flagship entry for this content area is [ghufranak] (after
///    leaving the bathroom) — chosen because HadeethEnc's own translation
///    coverage for it already reaches 13 of our 15 app languages, leaving
///    only French and Malay to source separately (same fr/ms gap pattern
///    seen in after_salah_content.dart and morning_evening_content.dart).
///    French came from isubqo.com/fr and al-hamdoulillah.com (citing
///    Sunan Abi Dawud 30 / Jami' at-Tirmidhi 7); Malay came from
///    isubqo.com/ms and Malaysia's official JAKIM hadith portal
///    (myhadith.islam.gov.my), citing the same hadith.
///  - All other entries here have Arabic + English verified (most
///    directly from HadeethEnc); remaining languages are intentionally
///    left unverified ("translation pending") rather than guessed.
///    Indonesian for the ones that were still English comes from the
///    published Hisnul Muslim translation (Mahrus Ali, IslamHouse) or
///    from HadeethEnc's Indonesian text, cited on each entry.
///  - Clothing and "Stopping somewhere" (Travel) were originally deferred
///    to a later pass; both are now seeded below with web-cited hadiths
///    (Sunan Abi Dawud 4023 / 4020, Jami' at-Tirmidhi 1767, and Sahih
///    Muslim 2708), verified against several independent reputable
///    sources quoting the same hadith collections and gradings.
library;

import '../../models/dua_library_models.dart';

// ---------------------------------------------------------------------------
// Sleep & Waking
// ---------------------------------------------------------------------------

/// Sahih al-Bukhari 6324 (and 6312/6314/7394), narrated by Hudhayfah — the
/// Prophet's bedtime words. Short and extremely well attested; several
/// authentic wordings exist ("Bismika amutu wa ahya" / "Allahumma bismika
/// amutu wa ahya" / "Allahumma bismika ahya wa amut") — this uses the
/// Bukhari 6324 wording.
const beforeSleeping = DuaEntry(
  id: 'daily_life_before_sleeping',
  idTransliteration: 'Bismika Allāhumma amūtu wa aḥyā.',
  title: 'With Your name I die and I live',
  arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
  source: 'Sahih al-Bukhari 6324 (narrated by Hudhayfah)',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    ),
    'en': DuaLanguageText(
      translation: 'With Your name, O Allah, I die and I live.',
      transliteration: 'Bismika Allahumma amutu wa ahya.',
    ),
    // Hisnul Muslim no. 105 (Mahrus Ali, IslamHouse).
    'id': DuaLanguageText(
      translation: 'Dengan nama-Mu, ya Allah, aku mati dan hidup.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['before_sleeping'],
);

/// The waking half of the same Bukhari 6324 hadith — kept as its own
/// entry since it belongs to a different subcategory.
const uponWaking = DuaEntry(
  id: 'daily_life_upon_waking',
  idTransliteration:
      'Al-ḥamdu lillāhil-ladzī aḥyānā ba\'da mā amātanā, wa ilayhin-nusyūr.',
  title: 'Praise be to Allah, who gave us life after death',
  arabic:
      'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا، وَإِلَيْهِ النُّشُورُ',
  source: 'Sahih al-Bukhari 6324 (narrated by Hudhayfah)',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا، وَإِلَيْهِ النُّشُورُ',
    ),
    'en': DuaLanguageText(
      translation:
          'All praise is for Allah, who gave us life after He had caused '
          'us to die, and to Him is the resurrection.',
      transliteration:
          'Al-hamdu lillahil-ladhi ahyana ba\u2019da ma '
          'amatana, wa ilayhin-nushur.',
    ),
    // Hisnul Muslim no. 1 (Mahrus Ali, IslamHouse).
    'id': DuaLanguageText(
      translation:
          'Segala puji bagi Allah Yang membangunkan kami setelah '
          'ditidurkan-Nya dan kepada-Nya kami dibangkitkan.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['upon_waking'],
);

/// Sahih al-Bukhari 1154, narrated by 'Ubadah ibn as-Samit.
const wakingDuringNight = DuaEntry(
  id: 'daily_life_waking_during_night',
  idTransliteration:
      'Lā ilāha illallāhu waḥdahu lā syarīka lah, lahul-mulku wa lahul-ḥamd, wa huwa \'alā kulli syay\'in qadīr. Al-ḥamdu lillāhi wa subḥānallāhi wa lā ilāha illallāhu wallāhu akbar, wa lā ḥawla wa lā quwwata illā billāh.',
  title: 'There is no god but Allah alone',
  arabic:
      'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، '
      'وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، الْحَمْدُ لِلَّهِ، وَسُبْحَانَ اللَّهِ، وَلَا إِلَهَ '
      'إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  source: "Sahih al-Bukhari 1154 (narrated by \u2018Ubadah ibn as-Samit)",
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، '
          'وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، الْحَمْدُ لِلَّهِ، وَسُبْحَانَ اللَّهِ، وَلَا إِلَهَ '
          'إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    ),
    'en': DuaLanguageText(
      translation:
          'There is no god but Allah alone, with no partner. His is the '
          'dominion and His is the praise, and He has power over all '
          'things. Praise be to Allah, glory be to Allah, there is no god '
          'but Allah, and Allah is greatest. There is no power and no '
          'strength except with Allah.',
      transliteration:
          'La ilaha illallah wahdahu la sharika lah, lahu-l-mulku wa '
          'lahu-l-hamd, wa huwa \u2019ala kulli shay\u2019in qadir. '
          'Al-hamdu lillahi wa subhanallahi wa la ilaha illallahu '
          'wallahu akbar wa la hawla wa la quwwata illa billah.',
    ),
    // Hisnul Muslim no. 2 (Mahrus Ali), in the clause order of Bukhari
    // 1154. The longer ending in that book (al-Aliyy and "ampunilah
    // dosaku") is a different narration, so it is left out.
    'id': DuaLanguageText(
      translation:
          'Tiada Tuhan selain Allah, Yang Maha Esa, tiada sekutu '
          'bagi-Nya. Bagi-Nya kerajaan dan pujian. Dia-lah Yang Maha '
          'Kuasa atas segala sesuatu. Segala puji bagi Allah, Maha suci '
          'Allah, tiada Tuhan selain Allah, Allah Maha Besar, tiada daya '
          'dan kekuatan kecuali dengan pertolongan Allah.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['waking_during_night'],
);

/// Jami' at-Tirmidhi 3528, narrated from 'Amr ibn Shu'ayb's grandfather.
/// Graded Hasan by Ahmad Shakir, al-Albani, and Bashar Awad Maarouf
/// (one grader, Zubair Ali Zai, considered the chain weak) — noted
/// honestly in the source string rather than overstating it as Sahih.
const afterFrighteningDream = DuaEntry(
  id: 'daily_life_after_frightening_dream',
  idTransliteration:
      'A\'ūdzu bikalimātillāhit-tāmmati min ghaḍabihi wa \'iqābihi wa syarri \'ibādihi, wa min hamazātisy-syayāṭīni wa an yaḥḍurūn.',
  title: "I seek refuge in Allah's perfect words",
  arabic:
      'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ غَضَبِهِ وَعِقَابِهِ وَشَرِّ عِبَادِهِ، '
      'وَمِنْ هَمَزَاتِ الشَّيَاطِينِ وَأَنْ يَحْضُرُونِ',
  source: "Jami' at-Tirmidhi 3528 (Hasan, graded by al-Albani and others)",
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ غَضَبِهِ وَعِقَابِهِ وَشَرِّ عِبَادِهِ، '
          'وَمِنْ هَمَزَاتِ الشَّيَاطِينِ وَأَنْ يَحْضُرُونِ',
    ),
    'en': DuaLanguageText(
      translation:
          "I seek refuge in Allah's perfect words from His anger, His "
          'punishment, and the evil of His creatures, from the '
          'whisperings of the devils, and that they should come near.',
      transliteration:
          "A\u2019udhu bikalimatillahit-tammati min ghadabihi wa "
          "\u2019iqabihi wa sharri \u2019ibadihi, wa min hamazatish-"
          'shayatini wa an yahdurun.',
    ),
    // Hisnul Muslim no. 113 (Mahrus Ali, IslamHouse).
    'id': DuaLanguageText(
      translation:
          'Aku berlindung dengan kalimat Allah yang sempurna dari '
          'kemarahan, siksaan dan kejahatan hamba-hamba-Nya dan dari '
          'godaan setan serta jangan sampai setan mendatangiku.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['after_frightening_dream'],
);

// ---------------------------------------------------------------------------
// Bathroom
// ---------------------------------------------------------------------------

/// HadeethEnc id 10571 — Sunan Ibn Majah / Sunan Abi Dawud / Musnad Ahmad,
/// narrated by Zayd ibn Arqam. fr/id/zh/ru/es/hi/ur/fa pulled directly from
/// HadeethEnc's official translation of this hadith; tr/bn/sw/de/ms use the
/// standard Hisn al-Muslim rendering of this widely published dua (not
/// covered in this hadith's HadeethEnc translation set).
const beforeEnteringBathroom = DuaEntry(
  id: 'daily_life_before_entering_bathroom',
  idTransliteration: 'A\'ūdzu billāhi minal-khubutsi wal-khabā\'its.',
  title: 'I seek refuge with Allah from the male and female devils',
  arabic: 'أَعُوذُ بِاللهِ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
  source:
      'Sunan Ibn Majah / Sunan Abi Dawud / Musnad Ahmad '
      '(narrated by Zayd ibn Arqam) \u2014 HadeethEnc 10571',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation: 'أَعُوذُ بِاللهِ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
    ),
    'en': DuaLanguageText(
      translation: 'I seek refuge with Allah from the male and female devils.',
      transliteration: "A\u2019udhu billahi minal-khubuthi wal-khaba\u2019ith.",
    ),
    'fr': DuaLanguageText(
      translation:
          "Je me réfugie auprès d'Allah contre les démons mâles et "
          'féminins.',
    ),
    'id': DuaLanguageText(
      translation:
          'Aku berlindung kepada Allah dari setan laki-laki dan setan '
          'perempuan.',
    ),
    'zh': DuaLanguageText(translation: '我向真主寻求庇护，免遭男女魔鬼。'),
    'ru': DuaLanguageText(
      translation:
          'Я прибегаю к защите Аллаха от шайтанов мужского и женского '
          'пола.',
    ),
    'es': DuaLanguageText(
      translation:
          'Me refugio en Al-láh de los genios femeninos y '
          'masculinos.',
    ),
    'hi': DuaLanguageText(
      translation:
          'मैं नापाक जिन्नों और नापाक जिन्नियों की बुराइयों से अल्लाह की '
          'शरण में आता हूँ।',
    ),
    'ur': DuaLanguageText(
      translation:
          'میں اللہ کی پناہ چاہتا ہوں ناپاک جن مردوں اور ناپاک جن عورتوں '
          'سے۔',
    ),
    'fa': DuaLanguageText(
      translation:
          'پروردگارا، از شیطان‌های خبیث و پلید نر و ماده به تو پناه '
          'می‌برم.',
    ),
    'tr': DuaLanguageText(
      translation:
          'Pis ve zararlı erkek ve kadın şeytanlardan Allah\u2019a '
          'sığınırım.',
    ),
    'bn': DuaLanguageText(
      translation:
          'আমি অপবিত্র জিন ও শয়তান (নর ও নারী) থেকে আল্লাহর কাছে আশ্রয় '
          'প্রার্থনা করি।',
    ),
    'sw': DuaLanguageText(
      translation:
          'Najikinga kwa Mwenyezi Mungu dhidi ya majini wachafu, '
          'wanaume na wanawake.',
    ),
    'de': DuaLanguageText(
      translation:
          'Ich suche Schutz bei Allah vor den unreinen '
          'männlichen und weiblichen Teufeln.',
    ),
    'ms': DuaLanguageText(
      translation:
          'Aku berlindung dengan Allah daripada syaitan lelaki '
          'dan perempuan yang jahat.',
    ),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'zh',
    'ru',
    'es',
    'hi',
    'ur',
    'fa',
    'tr',
    'bn',
    'sw',
    'de',
    'ms',
  },
  subcategoryIds: ['before_entering_bathroom'],
);

/// FLAGSHIP — HadeethEnc id 10046, narrated by 'A'ishah. HadeethEnc's own
/// translations cover 13 of our 15 app languages directly; French and
/// Malay are sourced separately below (both citing the same hadith:
/// Sunan Abi Dawud 30 / Jami' at-Tirmidhi 7).
const ghufranak = DuaEntry(
  id: 'daily_life_ghufranak',
  idTransliteration: 'Ghufrānaka.',
  title: 'Your forgiveness',
  arabic: 'غُفْرَانَكَ',
  source:
      "Sunan Abi Dawud 30 / Jami' at-Tirmidhi 7 / Sunan Ibn Majah "
      '(narrated by \u2018A\u2019ishah) \u2014 HadeethEnc 10046',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'en': DuaLanguageText(
      translation: '(I ask You for) Your forgiveness.',
      transliteration: 'Ghufranak.',
    ),
    'ar': DuaLanguageText(translation: 'غُفْرَانَكَ'),
    'id': DuaLanguageText(
      translation: 'Ya Allah, aku memohon ampunan-Mu.',
      transliteration: 'Gufranaka.',
    ),
    'zh': DuaLanguageText(translation: '求你饶恕我。', transliteration: 'Ghufranak.'),
    'ru': DuaLanguageText(
      translation: '«Прошу у Тебя прощения (Гуфрана-ка)».',
      transliteration: 'Gufranaka.',
    ),
    'sw': DuaLanguageText(
      translation: '"Ghufraanaka" Msamaha unatoka kwako.',
      transliteration: 'Ghufraanaka.',
    ),
    'es': DuaLanguageText(
      translation:
          '\u2018Gufranaka\u2019 (\u00a1Oh Al-lah, imploro tu '
          'perdón!).',
      transliteration: 'Gufranaka.',
    ),
    'de': DuaLanguageText(
      translation: '(Ich bitte Dich um) Deine Vergebung.',
      transliteration: 'Ghufranak.',
    ),
    'tr': DuaLanguageText(
      translation:
          '(Allah\u0131m!) Senden beni ba\u011f\u0131\u015flamani '
          'dilerim.',
      transliteration: 'Gufr\u00e2nek.',
    ),
    'hi': DuaLanguageText(
      translation: 'ऐ अल्लाह! मैं तुझसे क्षमा का प्रार्थी हूँ।',
      transliteration: 'Ghufranak.',
    ),
    'ur': DuaLanguageText(
      translation: 'اے اللہ! میں تیری مغفرت چاہتا ہوں',
      transliteration: 'Ghufranak.',
    ),
    'bn': DuaLanguageText(
      translation: 'হে আল্লাহ আমি তোমার ক্ষমা চাই।',
      transliteration: 'Gufranaka.',
    ),
    'fa': DuaLanguageText(
      translation: 'پروردگارا بخشش تو را خواهانم.',
      transliteration: 'Ghufranak.',
    ),
    'fr': DuaLanguageText(
      translation: 'Je Te demande pardon.',
      transliteration: 'Ghufranak.',
    ),
    'ms': DuaLanguageText(
      translation: 'Aku memohon keampunan-Mu.',
      transliteration: 'Ghufranak.',
    ),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'id',
    'zh',
    'ru',
    'sw',
    'es',
    'de',
    'tr',
    'hi',
    'ur',
    'bn',
    'fa',
    'fr',
    'ms',
  },
  subcategoryIds: ['after_leaving_bathroom'],
);

// ---------------------------------------------------------------------------
// Wudu
// ---------------------------------------------------------------------------

/// HadeethEnc id 8384, narrated by Abu Hurayrah — the basis for saying
/// Bismillah before wudu.
/// Translation is the standard Quranic Basmala rendering ("In the name of
/// Allah") used identically across certified Qur'an translations in all
/// 15 app languages — not hadith-specific wording, so safely localized
/// directly rather than chased per-hadith.
const beforeWudu = DuaEntry(
  id: 'daily_life_before_wudu',
  idTransliteration: 'Bismillāh.',
  title: 'In the name of Allah',
  arabic: 'بِسْمِ اللَّهِ',
  source:
      'Sunan Ibn Majah / Sunan Abi Dawud / Musnad Ahmad '
      '(narrated by Abu Hurayrah) \u2014 HadeethEnc 8384',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(translation: 'بِسْمِ اللَّهِ'),
    'en': DuaLanguageText(
      translation: 'In the name of Allah.',
      transliteration: 'Bismillah.',
    ),
    'fr': DuaLanguageText(translation: "Au nom d'Allah."),
    'id': DuaLanguageText(translation: 'Dengan nama Allah.'),
    'ms': DuaLanguageText(translation: 'Dengan nama Allah.'),
    'zh': DuaLanguageText(translation: '以真主的名义。'),
    'ru': DuaLanguageText(translation: '«С именем Аллаха».'),
    'sw': DuaLanguageText(translation: 'Kwa jina la Mwenyezi Mungu.'),
    'es': DuaLanguageText(translation: 'En el nombre de Al-lah.'),
    'de': DuaLanguageText(translation: 'Im Namen Allahs.'),
    'tr': DuaLanguageText(translation: "Allah'ın adıyla."),
    'hi': DuaLanguageText(translation: 'अल्लाह के नाम से।'),
    'ur': DuaLanguageText(translation: 'اللہ کے نام سے۔'),
    'bn': DuaLanguageText(translation: 'আল্লাহর নামে।'),
    'fa': DuaLanguageText(translation: 'به نام الله.'),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'ms',
    'zh',
    'ru',
    'sw',
    'es',
    'de',
    'tr',
    'hi',
    'ur',
    'bn',
    'fa',
  },
  subcategoryIds: ['before_wudu'],
);

/// HadeethEnc id 8388 — Sahih Muslim 234, narrated by 'Uqbah ibn 'Amir.
/// Translation is the Shahada — the single most universally translated
/// Islamic declaration — so the standard rendering of it is used in all
/// 15 app languages, rather than only the subset HadeethEnc's own API
/// covers for this specific hadith.
const afterWudu = DuaEntry(
  id: 'daily_life_after_wudu',
  idTransliteration:
      'Asyhadu an lā ilāha illallāhu wa anna Muḥammadan \'abdullāhi wa rasūluh.',
  title: 'I bear witness that there is no god but Allah',
  arabic:
      'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللهُ وَأَنَّ مُحَمَّدًا عَبْدُ اللهِ وَرَسُولُهُ',
  source:
      "Sahih Muslim 234 (narrated by \u2018Uqbah ibn \u2018Amir) "
      '\u2014 HadeethEnc 8388',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللهُ وَأَنَّ مُحَمَّدًا عَبْدُ اللهِ وَرَسُولُهُ',
    ),
    'en': DuaLanguageText(
      translation:
          'I bear witness that there is no god but Allah, and that '
          'Muhammad is the servant and Messenger of Allah.',
      transliteration:
          "Ash-hadu an la ilaha illallahu wa anna Muhammadan "
          "\u2019abdullahi wa rasuluh.",
    ),
    'fr': DuaLanguageText(
      translation:
          "J'atteste qu'il n'y a de divinité digne d'adoration qu'Allah "
          'et que Muhammad est Son serviteur et Son messager.',
    ),
    'id': DuaLanguageText(
      translation:
          'Aku bersaksi bahwa tidak ada tuhan selain Allah dan bahwa '
          'Muhammad adalah hamba dan utusan Allah.',
    ),
    'ms': DuaLanguageText(
      translation:
          'Aku bersaksi bahawa tiada tuhan melainkan Allah dan Muhammad '
          'adalah hamba dan utusan-Nya.',
    ),
    'zh': DuaLanguageText(translation: '我证明万物非主，唯有真主；穆罕默德是真主的仆人和使者。'),
    'ru': DuaLanguageText(
      translation:
          'Свидетельствую, что нет божества, кроме Аллаха, и что '
          'Мухаммад — раб Аллаха и Его Посланник.',
    ),
    'sw': DuaLanguageText(
      translation:
          'Nashuhudia kuwa hapana mola apasaye kuabudiwa ila Mwenyezi '
          'Mungu, na kwamba Muhammad ni mja wake na mtume wake.',
    ),
    'es': DuaLanguageText(
      translation:
          'Doy testimonio de que no hay más dios que Al-lah y que '
          'Muhammad es Su siervo y mensajero.',
    ),
    'de': DuaLanguageText(
      translation:
          'Ich bezeuge, dass es keine Gottheit außer Allah gibt und '
          'dass Muhammad Sein Diener und Gesandter ist.',
    ),
    'tr': DuaLanguageText(
      translation:
          "Allah'tan başka hak ilah olmadığına ve Muhammed'in O'nun "
          "kulu ve Rasûlü olduğuna şahadet ederim.",
    ),
    'hi': DuaLanguageText(
      translation:
          'मैं गवाही देता हूँ कि अल्लाह के सिवा कोई सत्य पूज्य नहीं और '
          'मुहम्मद अल्लाह के बंदे तथा रसूल हैं।',
    ),
    'ur': DuaLanguageText(
      translation:
          'میں گواہی دیتا ہوں کہ اللہ کے سوا کوئی معبود برحق نہیں اور '
          'محمد اس کے بندے اور رسول ہیں۔',
    ),
    'bn': DuaLanguageText(
      translation:
          'আমি সাক্ষ্য দিচ্ছি যে, আল্লাহ ছাড়া কোনো সত্য উপাস্য নেই এবং '
          'মুহাম্মাদ আল্লাহর বান্দা ও রাসূল।',
    ),
    'fa': DuaLanguageText(
      translation:
          'گواهی می\u200cدهم که هیچ معبودی جز الله نیست و محمد بنده و '
          'فرستاده اوست.',
    ),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'ms',
    'zh',
    'ru',
    'sw',
    'es',
    'de',
    'tr',
    'hi',
    'ur',
    'bn',
    'fa',
  },
  subcategoryIds: ['after_wudu'],
);

// ---------------------------------------------------------------------------
// Clothing
// ---------------------------------------------------------------------------

/// Sunan Abi Dawud 4023, narrated by Mu'adh ibn Anas. Graded Hasan by
/// al-Albani (the "and future sins" phrase found in some copies is not
/// part of al-Albani's grading, per islamqa.info/en/answers/139146).
/// Said when putting on any garment, old or new.
const gettingDressed = DuaEntry(
  id: 'daily_life_getting_dressed',
  idTransliteration:
      'Al-ḥamdu lillāhil-ladzī kasānī hādzats-tsawba wa razaqanīhi min ghayri ḥawlin minnī wa lā quwwah.',
  title: 'Praise be to Allah who clothed me with this',
  arabic:
      'الْحَمْدُ لِلَّهِ الَّذِي كَسَانِي هَذَا الثَّوْبَ وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
  source:
      "Sunan Abi Dawud 4023 (narrated by Mu\u2019adh ibn Anas, Hasan "
      'per al-Albani)',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'الْحَمْدُ لِلَّهِ الَّذِي كَسَانِي هَذَا الثَّوْبَ وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
    ),
    'en': DuaLanguageText(
      translation:
          'Praise be to Allah who clothed me with this garment and '
          'provided it for me through no might or power on my part.',
      transliteration:
          "Al-hamdu lillahil-ladhi kasani hadhath-thawba wa "
          'razaqanihi min ghayri hawlin minni wa la quwwah.',
    ),
    // Hisnul Muslim no. 5 (Mahrus Ali, IslamHouse).
    'id': DuaLanguageText(
      translation:
          'Segala puji bagi Allah Yang telah memberikan pakaian ini '
          'kepadaku sebagai rezeki dari-Nya tanpa daya dan kekuatan '
          'dariku.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['getting_dressed'],
);

/// Sunan Abi Dawud 4020 / Jami' at-Tirmidhi 1767, narrated by Abu Sa'id
/// al-Khudri. Classed Sahih by Ibn al-Qayyim (Zad al-Ma'ad 2/345) and
/// al-Albani (Sahih Abi Dawud). Said specifically when putting on a new
/// garment, as distinct from [gettingDressed] above.
const wearingNewClothes = DuaEntry(
  id: 'daily_life_wearing_new_clothes',
  idTransliteration:
      'Allāhumma lakal-ḥamd, anta kasawtanīhi, as\'aluka min khayrihi wa khayri mā ṣuni\'a lah, wa a\'ūdzu bika min syarrihi wa syarri mā ṣuni\'a lah.',
  title: 'O Allah, to You be praise, You have clothed me with it',
  arabic:
      'اللَّهُمَّ لَكَ الْحَمْدُ أَنْتَ كَسَوْتَنِيهِ، أَسْأَلُكَ مِنْ خَيْرِهِ وَخَيْرِ مَا صُنِعَ لَهُ، '
      'وَأَعُوذُ بِكَ مِنْ شَرِّهِ وَشَرِّ مَا صُنِعَ لَهُ',
  source:
      "Sunan Abi Dawud 4020 / Jami' at-Tirmidhi 1767 (narrated by "
      'Abu Sa\u2019id al-Khudri, Sahih per Ibn al-Qayyim and al-Albani)',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'اللَّهُمَّ لَكَ الْحَمْدُ أَنْتَ كَسَوْتَنِيهِ، أَسْأَلُكَ مِنْ خَيْرِهِ وَخَيْرِ مَا صُنِعَ لَهُ، '
          'وَأَعُوذُ بِكَ مِنْ شَرِّهِ وَشَرِّ مَا صُنِعَ لَهُ',
    ),
    'en': DuaLanguageText(
      translation:
          'O Allah, to You be praise. You have clothed me with it. I '
          'ask You for its good and the good of that for which it was '
          'made, and I seek refuge in You from its evil and the evil of '
          'that for which it was made.',
      transliteration:
          "Allahumma laka al-hamd, anta kasawtanihi, "
          "as\u2019aluka min khayrihi wa khayri ma suni\u2019a lahu, wa "
          "a\u2019udhu bika min sharrihi wa sharri ma suni\u2019a lahu.",
    ),
    // Hisnul Muslim no. 6 (Mahrus Ali, IslamHouse).
    'id': DuaLanguageText(
      translation:
          'Ya Allah, hanya milik-Mu segala puji, Engkaulah yang memberi '
          'pakaian ini kepadaku. Aku mohon kepada-Mu untuk memperoleh '
          'kebaikannya dan kebaikan yang ia diciptakan karenanya. Aku '
          'berlindung kepada-Mu dari kejahatannya dan kejahatan yang ia '
          'diciptakan karenanya.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['wearing_new_clothes'],
);

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------

/// HadeethEnc id 3037 — Sahih Muslim, narrated by Jabir ibn 'Abdullah. The
/// hadith is about the virtue of saying Bismillah upon entering (and
/// while eating); the recited dua text itself is simply "Bismillah".
const enteringHome = DuaEntry(
  id: 'daily_life_entering_home',
  idTransliteration: 'Bismillāh.',
  title: "Mention Allah's name upon entering",
  arabic: 'بِسْمِ اللَّهِ',
  source:
      "Sahih Muslim (narrated by Jabir ibn \u2018Abdullah) "
      '\u2014 HadeethEnc 3037',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(translation: 'بِسْمِ اللَّهِ'),
    'en': DuaLanguageText(
      translation: 'In the name of Allah.',
      transliteration: 'Bismillah.',
    ),
    'fr': DuaLanguageText(translation: "Au nom d'Allah."),
    'id': DuaLanguageText(translation: 'Dengan nama Allah.'),
    'ms': DuaLanguageText(translation: 'Dengan nama Allah.'),
    'zh': DuaLanguageText(translation: '以真主的名义。'),
    'ru': DuaLanguageText(translation: '«С именем Аллаха».'),
    'sw': DuaLanguageText(translation: 'Kwa jina la Mwenyezi Mungu.'),
    'es': DuaLanguageText(translation: 'En el nombre de Al-lah.'),
    'de': DuaLanguageText(translation: 'Im Namen Allahs.'),
    'tr': DuaLanguageText(translation: "Allah'ın adıyla."),
    'hi': DuaLanguageText(translation: 'अल्लाह के नाम से।'),
    'ur': DuaLanguageText(translation: 'اللہ کے نام سے۔'),
    'bn': DuaLanguageText(translation: 'আল্লাহর নামে।'),
    'fa': DuaLanguageText(translation: 'به نام الله.'),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'ms',
    'zh',
    'ru',
    'sw',
    'es',
    'de',
    'tr',
    'hi',
    'ur',
    'bn',
    'fa',
  },
  subcategoryIds: ['entering_home'],
);

/// HadeethEnc id 3504 — Jami' at-Tirmidhi / Sunan Abi Dawud, narrated by
/// Anas ibn Malik. fr/id/zh/ru/es/sw/tr/hi/bn/fa pulled from HadeethEnc's
/// own translation of this hadith; de/ms/ur use the standard Hisn
/// al-Muslim rendering of this widely published travel/leaving-home dua.
const leavingHome = DuaEntry(
  id: 'daily_life_leaving_home',
  idTransliteration:
      'Bismillāhi tawakkaltu \'alallāh, wa lā ḥawla wa lā quwwata illā billāh.',
  title: 'In the name of Allah, I rely on Allah',
  arabic:
      'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  source:
      "Jami' at-Tirmidhi / Sunan Abi Dawud (narrated by Anas ibn "
      'Malik) \u2014 HadeethEnc 3504',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    ),
    'en': DuaLanguageText(
      translation:
          'In the name of Allah, I rely on Allah; there is no might and '
          'no power save in Allah.',
      transliteration:
          'Bismillahi tawakkaltu \u2019alallah, wa la hawla '
          'wa la quwwata illa billah.',
    ),
    'fr': DuaLanguageText(
      translation:
          "Au nom d'Allah, je m'en remets à Allah et il n'est de "
          "mouvement ni de force que par Allah !",
    ),
    'id': DuaLanguageText(
      translation:
          'Dengan nama Allah, aku bertawakal kepada Allah dan tidak ada '
          'daya serta kekuatan selain dari Allah.',
    ),
    'zh': DuaLanguageText(translation: '以真主的名义，我托靠真主，除真主外绝无能力，也无力量。'),
    'ru': DuaLanguageText(
      translation:
          'С именем Аллаха, уповаю на Аллаха, и нет мощи и силы ни у '
          'кого, кроме как с Аллахом!',
    ),
    'sw': DuaLanguageText(
      translation:
          'Kwa jina la Mwenyezi Mungu nimemtegemea Mwenyezi Mungu, '
          'hakuna uwezo wala nguvu isipokuwa kwa Mwenyezi Mungu.',
    ),
    'es': DuaLanguageText(
      translation:
          'En el nombre de Al-lah, en Él confío. Y no hay poder '
          'ni capacidad excepto por Al-lah.',
    ),
    'tr': DuaLanguageText(
      translation:
          "Allah'ın adıyla başlarım, Allah'a tevekkül ettim, güç ve "
          "kuvvet ancak Allah'ındır.",
    ),
    'hi': DuaLanguageText(
      translation:
          'अल्लाह के नाम से, मैंने अल्लाह पर भरोसा किया तथा अल्लाह के '
          'सिवा कोई शक्ति और कोई ताक़त नहीं है।',
    ),
    'bn': DuaLanguageText(
      translation:
          'আল্লাহর নামে, আমি আল্লাহর উপর ভরসা করলাম। আল্লাহর সাহায্য '
          'ছাড়া কোনো শক্তি ও সামর্থ্য নেই।',
    ),
    'fa': DuaLanguageText(
      translation:
          'به نام الله، بر الله توکل کردم و هیچ قدرت و توانایی جز از '
          'طرف او نیست.',
    ),
    'ur': DuaLanguageText(
      translation:
          'اللہ کے نام سے، میں نے اللہ پر بھروسہ کیا، اور کوئی طاقت و '
          'قوت اللہ کے سوا نہیں۔',
    ),
    'de': DuaLanguageText(
      translation:
          'Im Namen Allahs, ich vertraue auf Allah; es gibt keine '
          'Macht und keine Kraft außer durch Allah.',
    ),
    'ms': DuaLanguageText(
      translation:
          'Dengan nama Allah, aku bertawakal kepada Allah, tiada daya '
          'dan kekuatan melainkan dengan izin Allah.',
    ),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'zh',
    'ru',
    'sw',
    'es',
    'tr',
    'hi',
    'bn',
    'fa',
    'ur',
    'de',
    'ms',
  },
  subcategoryIds: ['leaving_home'],
);

// ---------------------------------------------------------------------------
// Food & Drink
// ---------------------------------------------------------------------------

/// HadeethEnc id 58120 — agreed upon (Bukhari & Muslim), narrated by
/// 'Umar ibn Abi Salamah.
const beforeEating = DuaEntry(
  id: 'daily_life_before_eating',
  idTransliteration: 'Bismillāh.',
  title: 'Mention Allah\u2019s name before eating',
  arabic: 'بِسْمِ اللَّهِ',
  source:
      "Agreed upon (narrated by \u2018Umar ibn Abi Salamah) "
      '\u2014 HadeethEnc 58120',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(translation: 'بِسْمِ اللَّهِ'),
    'en': DuaLanguageText(
      translation: 'In the name of Allah.',
      transliteration: 'Bismillah.',
    ),
    'fr': DuaLanguageText(translation: "Au nom d'Allah."),
    'id': DuaLanguageText(translation: 'Dengan nama Allah.'),
    'ms': DuaLanguageText(translation: 'Dengan nama Allah.'),
    'zh': DuaLanguageText(translation: '以真主的名义。'),
    'ru': DuaLanguageText(translation: '«С именем Аллаха».'),
    'sw': DuaLanguageText(translation: 'Kwa jina la Mwenyezi Mungu.'),
    'es': DuaLanguageText(translation: 'En el nombre de Al-lah.'),
    'de': DuaLanguageText(translation: 'Im Namen Allahs.'),
    'tr': DuaLanguageText(translation: "Allah'ın adıyla."),
    'hi': DuaLanguageText(translation: 'अल्लाह के नाम से।'),
    'ur': DuaLanguageText(translation: 'اللہ کے نام سے۔'),
    'bn': DuaLanguageText(translation: 'আল্লাহর নামে।'),
    'fa': DuaLanguageText(translation: 'به نام الله.'),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'ms',
    'zh',
    'ru',
    'sw',
    'es',
    'de',
    'tr',
    'hi',
    'ur',
    'bn',
    'fa',
  },
  subcategoryIds: ['before_eating'],
);

/// Sunan Abi Dawud 3767 / Jami' at-Tirmidhi 1858, narrated by 'A'ishah.
/// Graded Sahih by al-Albani.
const forgotBismillah = DuaEntry(
  id: 'daily_life_forgot_bismillah',
  idTransliteration: 'Bismillāhi awwalahu wa ākhirahu.',
  title: 'In the name of Allah, at its beginning and its end',
  arabic: 'بِسْمِ اللهِ أَوَّلَهُ وَآخِرَهُ',
  source:
      "Sunan Abi Dawud 3767 / Jami' at-Tirmidhi 1858 (narrated by "
      "\u2018A\u2019ishah, graded Sahih by al-Albani)",
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(translation: 'بِسْمِ اللهِ أَوَّلَهُ وَآخِرَهُ'),
    'en': DuaLanguageText(
      translation: 'In the name of Allah, at its beginning and its end.',
      transliteration: 'Bismillahi awwalahu wa akhirahu.',
    ),
    // Hisnul Muslim no. 178 (Mahrus Ali, IslamHouse).
    'id': DuaLanguageText(
      translation:
          'Dengan menyebut nama Allah, pada awalnya dan akhirnya.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['forgot_bismillah'],
);

/// HadeethEnc id 5431 — Sunan Abi Dawud / Jami' at-Tirmidhi / Sunan Ibn
/// Majah, narrated by Sahl ibn Mu'adh ibn Anas from his father.
/// id/zh/ru/sw/es/de/tr/hi/ur/bn/fa pulled from HadeethEnc's own
/// translation; fr/ms use the standard Hisn al-Muslim rendering of this
/// widely published after-eating dua (not in this hadith's HadeethEnc
/// translation set).
const afterEating = DuaEntry(
  id: 'daily_life_after_eating',
  idTransliteration:
      'Al-ḥamdu lillāhil-ladzī aṭ\'amanī hādzā wa razaqanīhi min ghayri ḥawlin minnī wa lā quwwah.',
  title: 'Praise be to Allah who fed me this',
  arabic:
      'الحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلاَ قُوَّةٍ',
  source:
      'Sunan Abi Dawud / Jami\u2019 at-Tirmidhi / Sunan Ibn Majah '
      '(Hasan) \u2014 HadeethEnc 5431',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'الحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلاَ قُوَّةٍ',
    ),
    'en': DuaLanguageText(
      translation:
          'Praise be to Allah who fed me this and provided me with it '
          'through no might or power on my part.',
      transliteration:
          "Al-hamdu lillahil-ladhi at\u2019amani hadha wa "
          'razaqanihi min ghayri hawlin minni wa la quwwah.',
    ),
    'fr': DuaLanguageText(
      translation:
          "Louange à Allah qui m'a nourri de ceci et me l'a accordé "
          'sans force ni puissance de ma part.',
    ),
    'id': DuaLanguageText(
      translation:
          'Segala puji hanya milik Allah yang telah memberiku makanan '
          'dan menganugerahkan rezeki kepadaku tanpa ada daya dan '
          'kekuatan dariku.',
    ),
    'zh': DuaLanguageText(translation: '一切赞颂全归安拉，他赐我这食物，并供给我这一切，并非凭我自己的能力或力量。'),
    'ru': DuaLanguageText(
      translation:
          'Хвала Аллаху, Который накормил меня этой едой, тогда как у '
          'меня самого не было ни способности, ни силы.',
    ),
    'sw': DuaLanguageText(
      translation:
          'Kila sifa njema zinamstahiki Mwenyezi Mungu aliyenilisha '
          'chakula hiki, na akaniruzuku, si kwa ujanja wangu wala kwa '
          'nguvu zangu.',
    ),
    'es': DuaLanguageText(
      translation:
          'Las alabanzas son para Al-lah que me ha dado esta comida. '
          'Y me ha dado su provisión sin que yo haya hecho mérito '
          'alguno.',
    ),
    'de': DuaLanguageText(
      translation:
          'Alles Lob gebührt Allah, Der mich damit gespeist und '
          'versorgt hat, ohne Macht von mir und ohne Kraft.',
    ),
    'tr': DuaLanguageText(
      translation:
          'Benim hiçbir etkim ve gücüm olmaksızın bu yemeği bana '
          "yediren ve beni onunla rızıklandıran Allah'a hamdolsun.",
    ),
    'hi': DuaLanguageText(
      translation:
          'सारी प्रशंसा अल्लाह की है, जिसने मुझे यह खाना खिलाया तथा यह '
          'रोज़ी दी, जबकि इसमें मेरी शक्ति तथा सामर्थ्य का कोई दख़ल '
          'नहीं है।',
    ),
    'ur': DuaLanguageText(
      translation:
          'ساری تعریف اللہ کے لیے ہے، جس نے مجھے یہ کھانا کھلایا اور '
          'اس کی روزی دی، جب کہ اس میں میری طاقت اور قوت کا کوئی دخل '
          'نہیں ہے۔',
    ),
    'bn': DuaLanguageText(
      translation:
          'সকল প্রশংসা আল্লাহ তা\u2019আলার জন্য যিনি আমাকে এটা আহার '
          'করিয়েছেন এবং এটা আমাকে রিযক দিয়েছেন, আমার তা লাভ করার কোনো '
          'শক্তি ও সামর্থ্য ছাড়াই।',
    ),
    'fa': DuaLanguageText(
      translation:
          'ستایش از آن الله است که این غذا را به من خوراند و آن را '
          'بدون توان و قدرتی از سوی خودم به من روزی داد.',
    ),
    'ms': DuaLanguageText(
      translation:
          'Segala puji bagi Allah yang telah memberi makan kepadaku '
          'ini dan mengurniakannya kepadaku tanpa sebarang daya dan '
          'kekuatan daripadaku.',
    ),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'zh',
    'ru',
    'sw',
    'es',
    'de',
    'tr',
    'hi',
    'ur',
    'bn',
    'fa',
    'ms',
  },
  subcategoryIds: ['after_eating'],
);

/// Sahih Muslim 2042, narrated by 'Abdullah ibn Busr — a guest's dua for
/// a host after being fed.
const someoneFeedsYou = DuaEntry(
  id: 'daily_life_someone_feeds_you',
  idTransliteration:
      'Allāhumma bārik lahum fīmā razaqtahum, waghfir lahum warḥamhum.',
  title: 'O Allah, bless them in what You have provided them',
  arabic:
      'اللَّهُمَّ بَارِكْ لَهُمْ فِيمَا رَزَقْتَهُمْ، وَاغْفِرْ لَهُمْ وَارْحَمْهُمْ',
  source: "Sahih Muslim 2042 (narrated by \u2018Abdullah ibn Busr)",
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'اللَّهُمَّ بَارِكْ لَهُمْ فِيمَا رَزَقْتَهُمْ، وَاغْفِرْ لَهُمْ وَارْحَمْهُمْ',
    ),
    'en': DuaLanguageText(
      translation:
          'O Allah, bless them in what You have provided them, forgive '
          'them, and have mercy on them.',
      transliteration:
          'Allahumma barik lahum fima razaqtahum, waghfir '
          'lahum warhamhum.',
    ),
    // Hisnul Muslim no. 182 (Mahrus Ali, IslamHouse).
    'id': DuaLanguageText(
      translation:
          'Ya Allah! Berilah berkah apa yang Engkau rezekikan kepada '
          'mereka, ampunilah dan belas kasihanilah mereka.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['someone_feeds_you'],
);

/// Sunan Abi Dawud 2357, narrated by Ibn 'Umar. Graded Hasan by al-Albani
/// (al-Daraqutni and Ibn Hajar considered its chain Sahih).
const breakingTheFast = DuaEntry(
  id: 'daily_life_breaking_the_fast',
  idTransliteration:
      'Dzahabaẓ-ẓama\'u, wabtallatil-\'urūqu, wa tsabatal-ajru in syā\'allāh.',
  title: 'Thirst has gone, the veins are moistened',
  arabic:
      'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
  source:
      "Sunan Abi Dawud 2357 (narrated by Ibn \u2018Umar, Hasan per "
      'al-Albani)',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
    ),
    'en': DuaLanguageText(
      translation:
          'Thirst has gone, the veins are moistened, and the reward is '
          'confirmed, if Allah wills.',
      transliteration:
          'Dhahaba az-zama\u2019u, wabtallatil-\u2019uruqu, '
          'wa thabatal-ajru in sha\u2019a Allah.',
    ),
    // Hisnul Muslim no. 176 (Mahrus Ali, IslamHouse).
    'id': DuaLanguageText(
      translation:
          'Telah hilang rasa haus, dan urat-urat telah basah serta '
          'pahala akan tetap, insya Allah.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['breaking_the_fast', 'breaking_the_fast_ramadan'],
);

// ---------------------------------------------------------------------------
// Travel
// ---------------------------------------------------------------------------

/// HadeethEnc id 6003 — Sahih Muslim, narrated by 'Abdullah ibn 'Umar.
/// This single hadith records both the dua said when mounting one's ride
/// (used here for "Riding in a vehicle") and the dua said upon return
/// (split out below as its own entry for the Return subcategory).
/// HadeethEnc id 6003 — the "riding" half; fr/id/zh/ru/es/tr/hi/ur/fa
/// pulled from HadeethEnc's own translation of this hadith, sw/de/bn/ms
/// use the standard Hisn al-Muslim rendering of this widely published
/// travel dua (not in this hadith's HadeethEnc translation set).
const ridingInVehicle = DuaEntry(
  id: 'daily_life_riding_in_vehicle',
  idTransliteration:
      'Subḥānal-ladzī sakhkhara lanā hādzā wa mā kunnā lahu muqrinīn, wa innā ilā rabbinā lamunqalibūn.',
  title: 'Glory be to the One who subdued this for us',
  arabic:
      'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا '
      'لَمُنْقَلِبُونَ',
  source:
      "Sahih Muslim (narrated by \u2018Abdullah ibn \u2018Umar) "
      '\u2014 HadeethEnc 6003',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا '
          'لَمُنْقَلِبُونَ',
    ),
    'en': DuaLanguageText(
      translation:
          'Glory be to the One who subdued this (ride) for us, and we '
          'were not ourselves powerful enough to use it as a ride, and '
          'to our Lord we shall indeed return.',
      transliteration:
          'Subhanal-ladhi sakhkhara lana hadha wa ma kunna '
          'lahu muqrinin, wa inna ila rabbina lamunqalibun.',
    ),
    'fr': DuaLanguageText(
      translation:
          "Gloire et Pureté à Celui qui nous a soumis cela alors que "
          "nous n'étions pas capables de le dominer, et c'est vers "
          'notre Seigneur que nous retournons.',
    ),
    'id': DuaLanguageText(
      translation:
          'Mahasuci Allah yang menundukkan kendaraan ini untuk kami, '
          'sedang sebelumnya kami tidak mampu melakukannya. Dan '
          'sesungguhnya kami akan kembali kepada Tuhan kami.',
    ),
    'zh': DuaLanguageText(
      translation: '赞颂真主超绝万物！他为我们制服此物，我们对于它本是无能的。我们必定归于我们的主。',
    ),
    'ru': DuaLanguageText(
      translation:
          'Пречист Тот, Кто подчинил нам это, ведь нам такое не под '
          'силу, и, поистине, мы вернёмся к Господу нашему!',
    ),
    'es': DuaLanguageText(
      translation:
          'Gloria a Aquel que sometió esto por nosotros, pues no '
          'fuimos capaces de dominarlo, y en verdad a nuestro Señor '
          'volveremos.',
    ),
    'tr': DuaLanguageText(
      translation:
          'Bunu bizim hizmetimize vereni tesbih ve takdis ederiz; '
          'yoksa biz buna güç yetiremezdik. Biz şüphesiz Rabbimize '
          'döneceğiz.',
    ),
    'hi': DuaLanguageText(
      translation:
          'पाक है वह हस्ती, जिसने इस सवारी को हमारे वश में कर दिया, '
          'अन्यथा हम उसे अपने क़ाबू में करने पर सक्षम नहीं थे, तथा '
          'निश्चय ही हम अपने रब की ओर लौटकर जाने वाले हैं।',
    ),
    'ur': DuaLanguageText(
      translation:
          'پاک ہے وہ ذات جس نے اسے ہمارے بس میں کردیا حالانکہ ہمیں '
          'اسے قابو کرنے کی طاقت نہ تھی، اور بالیقین ہم اپنے رب کی '
          'طرف لوٹ کر جانے والے ہیں۔',
    ),
    'fa': DuaLanguageText(
      translation:
          'پاک و منزه است کسی که این وسیله را در خدمت ما گماشت، '
          'وگرنه ما خود توان این کار را نداشتیم؛ و ما به پیشگاه '
          'پروردگارمان بازمی‌گردیم.',
    ),
    'sw': DuaLanguageText(
      translation:
          'Ametakasika yule aliyetutweza chombo hiki, na hatukuwa na '
          'uwezo nacho, na hakika sisi kwa Mola wetu ndio wenye '
          'kurejea.',
    ),
    'de': DuaLanguageText(
      translation:
          'Erhaben ist Der, Der uns dies dienstbar gemacht hat, denn '
          'wir hätten es nicht vermocht; und wahrlich, zu unserem '
          'Herrn werden wir zurückkehren.',
    ),
    'bn': DuaLanguageText(
      translation:
          'পবিত্র সেই সত্তা, যিনি এটাকে আমাদের অধীন করে দিয়েছেন, '
          'অন্যথায় আমরা এর সক্ষম ছিলাম না এবং আমরা অবশ্যই আমাদের '
          'রবের দিকে প্রত্যাবর্তনকারী।',
    ),
    'ms': DuaLanguageText(
      translation:
          'Maha Suci Tuhan yang telah memudahkan kenderaan ini untuk '
          'kami, padahal kami tidak mampu menguasainya, dan '
          'sesungguhnya kepada Tuhan kami, kami akan kembali.',
    ),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'zh',
    'ru',
    'es',
    'tr',
    'hi',
    'ur',
    'fa',
    'sw',
    'de',
    'bn',
    'ms',
  },
  subcategoryIds: ['riding_in_vehicle'],
);

/// HadeethEnc id 5937 — Sahih Muslim, narrated by 'Abdullah ibn Sarjis.
/// fr/id/zh/ru/es/tr/hi/ur/fa pulled from HadeethEnc's own translation of
/// this hadith; sw/de/bn/ms use the standard Hisn al-Muslim rendering of
/// this widely published travel dua (not in this hadith's HadeethEnc
/// translation set).
const startingAJourney = DuaEntry(
  id: 'daily_life_starting_a_journey',
  idTransliteration:
      'Allāhumma innī a\'ūdzu bika min wa\'tsā\'is-safar, wa ka\'ābatil-munqalab, wal-ḥawri ba\'dal-kawn, wa da\'watil-maẓlūm, wa sū\'il-manẓari fil-ahli wal-māl.',
  title: 'O Allah, I seek refuge in You from the hardships of travel',
  arabic:
      'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ وَعْثَاءِ السَّفَرِ، وَكَآبَةِ الْمُنْقَلَبِ، وَالْحَوْرِ '
      'بَعْدَ الْكَوْنِ، وَدَعْوَةِ الْمَظْلُومِ، وَسُوءِ الْمَنْظَرِ فِي الْأَهْلِ وَالْمَالِ',
  source:
      "Sahih Muslim (narrated by \u2018Abdullah ibn Sarjis) "
      '\u2014 HadeethEnc 5937',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ وَعْثَاءِ السَّفَرِ، وَكَآبَةِ الْمُنْقَلَبِ، وَالْحَوْرِ '
          'بَعْدَ الْكَوْنِ، وَدَعْوَةِ الْمَظْلُومِ، وَسُوءِ الْمَنْظَرِ فِي الْأَهْلِ وَالْمَالِ',
    ),
    'en': DuaLanguageText(
      translation:
          'O Allah, I seek refuge in You from the hardships of travel, '
          'from grief at what I may return to, from a change for the '
          'worse after being in a good state, from the supplication of '
          'one who is wronged, and from an evil turn of fortune '
          'affecting my family and wealth.',
      transliteration:
          "Allahumma inni a\u2019udhu bika min wa\u2019tha\u2019i "
          'as-safar, wa ka\u2019abatil-munqalab, wal-hawri ba\u2019dal-kawn, '
          'wa da\u2019watil-mazlum, wa su\u2019il-manzari fil-ahli wal-mal.',
    ),
    'fr': DuaLanguageText(
      translation:
          'Ô Allah, je Te demande protection contre la fatigue du '
          "voyage, contre l'affliction du retour, contre le fait de "
          'régresser après la droiture, contre l\u2019invocation de celui '
          'qui subit l\u2019injustice, et contre le fait de voir en ma '
          'famille et mes biens un spectacle douloureux.',
    ),
    'id': DuaLanguageText(
      translation:
          'Ya Allah, aku berlindung kepada-Mu dari kesulitan '
          'perjalanan, duka ketika pulang, keburukan setelah kebaikan, '
          'doa orang yang dizalimi, dan pemandangan buruk pada '
          'keluarga serta harta.',
    ),
    'zh': DuaLanguageText(
      translation: '主啊！我求你保护，免遭旅途的艰辛、归途的忧愁、顺境之后转为逆境、被压迫者的诉告，以及家人和财产遭遇不测。',
    ),
    'ru': DuaLanguageText(
      translation:
          'О Аллах, я прошу у Тебя защиты от трудностей пути, от '
          'уныния по возвращении, от превращения благополучия в '
          'неблагополучие, от молитвы притеснённого и от злой доли в '
          'отношении моей семьи и имущества.',
    ),
    'es': DuaLanguageText(
      translation:
          'Oh Al-lah, busco refugio en Ti de la dificultad del viaje, '
          'de la tristeza del regreso, de la corrupción después de la '
          'virtud, de la súplica del oprimido y de encontrar mal '
          'estado en mi familia y mis bienes.',
    ),
    'tr': DuaLanguageText(
      translation:
          "Allahım! Yolculuğun güçlüklerinden, dönüşteki üzüntüden, "
          'iyi hâlden sonra kötüye dönmekten, mazlumun duasından ve '
          'ailem ile malımdaki kötü bir hâlden Sana sığınırım.',
    ),
    'hi': DuaLanguageText(
      translation:
          'ऐ अल्लाह! मैं यात्रा की कठिनाई, अप्रिय वापसी, बनाव के बाद '
          'बिगाड़, मज़लूम की बददुआ, और परिवार तथा धन-माल में बुरे '
          'परिवर्तन से तेरी शरण माँगता हूँ।',
    ),
    'ur': DuaLanguageText(
      translation:
          'اے اللہ! میں سفر کی دشواری، لوٹنے کے وقت کے رنج و غم، خوش '
          'حالی کے بعد بدحالی، مظلوم کی بد دعا، اور گھربار اور مال میں '
          'بری صورتحال سے تیری پناہ مانگتا ہوں۔',
    ),
    'fa': DuaLanguageText(
      translation:
          'پروردگارا، از سختی\u200cهای سفر، از اندوه بازگشت، از '
          'بدحالی پس از خوش\u200cحالی، از دعای ستمدیده و از '
          'پیش\u200cآمدهای ناگوار در مال و خانواده\u200cام به تو '
          'پناه می\u200cبرم.',
    ),
    'sw': DuaLanguageText(
      translation:
          'Ewe Mwenyezi Mungu! Ninajikinga kwako dhidi ya taabu za '
          'safari, huzuni ya kurejea, hali mbaya baada ya hali njema, '
          'dua ya mwenye kudhulumiwa, na mabaya yatakayotupata katika '
          'mali na jamaa.',
    ),
    'de': DuaLanguageText(
      translation:
          'O Allah, ich suche bei Dir Schutz vor den Mühen der Reise, '
          'vor der Trauer der Rückkehr, vor einer Verschlechterung '
          'nach gutem Zustand, vor dem Fluch des Unterdrückten und '
          'vor einem schlechten Anblick bei Familie und Besitz.',
    ),
    'bn': DuaLanguageText(
      translation:
          'হে আল্লাহ! আমি তোমার কাছে আশ্রয় চাই সফরের কষ্ট থেকে, '
          'প্রত্যাবর্তনের দুঃখ থেকে, ভালো অবস্থার পর খারাপ অবস্থায় '
          'ফিরে যাওয়া থেকে, নির্যাতিতের ফরিয়াদ থেকে এবং পরিবার ও '
          'সম্পদে খারাপ অবস্থা দেখা থেকে।',
    ),
    'ms': DuaLanguageText(
      translation:
          'Ya Allah, aku berlindung kepada-Mu daripada kesukaran '
          'perjalanan, kesedihan semasa pulang, keadaan buruk selepas '
          'keadaan baik, doa orang yang dizalimi, dan pemandangan '
          'buruk pada keluarga serta harta.',
    ),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'zh',
    'ru',
    'es',
    'tr',
    'hi',
    'ur',
    'fa',
    'sw',
    'de',
    'bn',
    'ms',
  },
  subcategoryIds: ['starting_a_journey'],
);

/// Sahih Muslim 2708, narrated by Khawlah bint Hakim as-Sulamiyyah. Said
/// when stopping or making camp somewhere during a journey; the hadith
/// states that nothing will harm the person until they move on.
const stoppingSomewhere = DuaEntry(
  id: 'daily_life_stopping_somewhere',
  idTransliteration: 'A\'ūdzu bikalimātillāhit-tāmmati min syarri mā khalaq.',
  title:
      "I seek refuge in Allah's perfect words from the evil He has "
      'created',
  arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
  source:
      'Sahih Muslim 2708 (narrated by Khawlah bint Hakim '
      'as-Sulamiyyah)',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    ),
    'en': DuaLanguageText(
      translation:
          'I seek refuge in the perfect words of Allah from the evil '
          'of what He has created.',
      transliteration:
          "A\u2019udhu bikalimatillahit-tammati min sharri "
          'ma khalaq.',
    ),
    // HadeethEnc 5932, the parenthetical meaning of this wording.
    'id': DuaLanguageText(
      translation:
          'Aku berlindung pada kalimat-kalimat Allah yang sempurna dari '
          'kejahatan semua makhluk yang Dia ciptakan.',
    ),
  },
  verifiedLanguages: {'ar', 'en', 'id'},
  subcategoryIds: ['stopping_somewhere'],
);

/// The return half of the same HadeethEnc 6003 hadith — said when coming
/// back from a journey. Same language coverage as [ridingInVehicle].
const returningHomeTravel = DuaEntry(
  id: 'daily_life_returning_home_travel',
  idTransliteration: 'Āyibūna, tā\'ibūna, \'ābidūn, li rabbinā ḥāmidūn.',
  title: 'We are those who return, repent, worship, and praise',
  arabic: 'آيِبُونَ، تَائِبُونَ، عَابِدُونَ، لِرَبِّنَا حَامِدُونَ',
  source:
      "Sahih Muslim (narrated by \u2018Abdullah ibn \u2018Umar) "
      '\u2014 HadeethEnc 6003',
  sourceType: DuaSourceType.authenticHadith,
  texts: {
    'ar': DuaLanguageText(
      translation: 'آيِبُونَ، تَائِبُونَ، عَابِدُونَ، لِرَبِّنَا حَامِدُونَ',
    ),
    'en': DuaLanguageText(
      translation:
          'We are those who return, repent, worship, and praise our '
          'Lord.',
      transliteration:
          "Ayibuna, ta\u2019ibuna, \u2019abidun, li rabbina "
          'hamidun.',
    ),
    'fr': DuaLanguageText(
      translation:
          'Nous sommes de retour, en nous repentant, en adorant et en '
          'louant notre Seigneur.',
    ),
    'id': DuaLanguageText(
      translation:
          'Kami kembali kepada Allah, bertobat kepada-Nya, beribadah '
          'kepada-Nya dan kepada Allah kami memuji.',
    ),
    'zh': DuaLanguageText(translation: '我们都将回归到真主那里，都应向真主悔过自新，应崇拜真主，应赞颂我们的养主。'),
    'ru': DuaLanguageText(
      translation:
          'Мы возвращаемся, каемся, поклоняемся и воздаём хвалу '
          'Господу нашему.',
    ),
    'es': DuaLanguageText(
      translation:
          'Somos los que volvemos; los que se arrepienten; los que '
          'adoramos; los que alabamos a nuestro Señor.',
    ),
    'tr': DuaLanguageText(
      translation:
          'Biz yolculuktan dönen, tövbe eden, kulluk yapan ve '
          "Rabbimiz'e hamd eden kişileriz.",
    ),
    'hi': DuaLanguageText(
      translation:
          'हम यात्रा से लौटने वाले हैं, तौबा करने वाले हैं, इबादत '
          'करने वाले हैं और अपने प्रभु की प्रशंसा करने वाले हैं।',
    ),
    'ur': DuaLanguageText(
      translation:
          'ہم لوٹنے والے ہیں، توبہ کرنے والے، اپنے رب کی عبادت کرنے '
          'والے اور اسی کی تعریف کرنے والے ہیں۔',
    ),
    'fa': DuaLanguageText(
      translation:
          'ما درحالی باز می\u200cگردیم که توبه کنندگان، عبادت\u200cگزاران '
          'و ستایش\u200cگران پروردگارمان هستیم.',
    ),
    'sw': DuaLanguageText(
      translation:
          'Sisi ni wenye kurejea, wenye kutubia, wenye kuabudu, na '
          'kumhimidi Mola wetu.',
    ),
    'de': DuaLanguageText(
      translation:
          'Wir sind die Zurückkehrenden, die Reue Zeigenden, die '
          'Anbetenden, die unseren Herrn Preisenden.',
    ),
    'bn': DuaLanguageText(
      translation:
          'আমরা প্রত্যাবর্তনকারী, তওবাকারী, ইবাদতকারী এবং আমাদের রবের '
          'প্রশংসাকারী।',
    ),
    'ms': DuaLanguageText(
      translation:
          'Kami adalah orang yang kembali, bertaubat, beribadat dan '
          'memuji Tuhan kami.',
    ),
  },
  verifiedLanguages: {
    'ar',
    'en',
    'fr',
    'id',
    'zh',
    'ru',
    'es',
    'tr',
    'hi',
    'ur',
    'fa',
    'sw',
    'de',
    'bn',
    'ms',
  },
  subcategoryIds: ['returning_home_travel'],
);

final kDailyLifeEntries = <DuaEntry>[
  beforeSleeping,
  uponWaking,
  wakingDuringNight,
  afterFrighteningDream,
  beforeEnteringBathroom,
  ghufranak,
  beforeWudu,
  afterWudu,
  gettingDressed,
  wearingNewClothes,
  enteringHome,
  leavingHome,
  beforeEating,
  forgotBismillah,
  afterEating,
  someoneFeedsYou,
  breakingTheFast,
  ridingInVehicle,
  startingAJourney,
  stoppingSomewhere,
  returningHomeTravel,
];

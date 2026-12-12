// ERAS / PARTS are referenced across the app; the SCREAMING_CASE names are
// kept on purpose rather than churning every call site.
// ignore_for_file: constant_identifier_names

import '../models/part_model.dart';

const List<EraModel> ERAS = [
  EraModel(
    id: 'pre-islamic',
    name: 'Pre-Islamic Arabia',
    nameAr: 'الجزيرة قبل الإسلام',
    mood: 'The world awaiting transformation',
    atmosphere:
        'A vast Arabian landscape — tribal fires, ancient trade routes, and a people without a guide.',
    themeWords: ['Tribes', 'Trade Routes', 'Desert Arabia', 'Jahiliyyah'],
  ),
  EraModel(
    id: 'birth-early-life',
    name: 'Birth & Early Life',
    nameAr: 'المولد والنشأة',
    mood: 'A life chosen before time',
    atmosphere:
        'The arrival of a man whose life would become the light of the world.',
    themeWords: ['Lineage', 'Noble Birth', 'Providence', 'Early Signs'],
  ),
  EraModel(
    id: 'early-revelation',
    name: 'Beginning of Revelation',
    nameAr: 'بداية الوحي',
    mood: 'The first light descends on the mountain',
    atmosphere:
        'A silent cave. A trembling heart. The word that split history in two.',
    themeWords: ['Revelation', 'Iqra', 'Cave Hira', 'The Call'],
  ),
  EraModel(
    id: 'makkah-persecution',
    name: 'Makkah — Persecution',
    nameAr: 'مكة — الاضطهاد',
    mood: 'Tested by fire, refined by faith',
    atmosphere:
        'Every stone thrown, every taunt endured — a community forged under the most intense pressure.',
    themeWords: ['Persecution', 'Steadfastness', 'Sacrifice', 'Resilience'],
  ),
  EraModel(
    id: 'hijrah',
    name: 'The Hijrah',
    nameAr: 'الهجرة',
    mood: 'A journey that changed the course of history',
    atmosphere: 'By night they left. By dawn they had changed history.',
    themeWords: ['Migration', 'The Route', 'Desert Path', 'New Beginning'],
  ),
  EraModel(
    id: 'madinah',
    name: 'Madinah Period',
    nameAr: 'المرحلة المدنية',
    mood: 'Building the first Islamic civilization',
    atmosphere:
        'From a city of welcome, the Prophet ﷺ built a society — brick by brick, heart by heart.',
    themeWords: ['Brotherhood', 'Governance', 'The Mosque', 'Constitution'],
  ),
  EraModel(
    id: 'campaigns',
    name: 'Major Campaigns',
    nameAr: 'الغزوات الكبرى',
    mood: 'The trials of the Ummah in the arena of history',
    atmosphere:
        'On the plains of history, the Ummah was tested — and through every trial, something enduring was built.',
    themeWords: ['Badr', 'Uhud', 'Strategy', 'Defense', 'Expansion'],
  ),
  EraModel(
    id: 'final-years',
    name: 'Final Years',
    nameAr: 'السنوات الأخيرة والإرث',
    mood: 'The mission fulfilled — the legacy eternal',
    atmosphere:
        'The journey reaches its horizon. A final sermon. A final breath. And a message that would last forever.',
    themeWords: ['Conquest', 'Farewell', 'Completion', 'Eternity'],
  ),
];

const List<PartModel> PARTS = [
  // Pre-Islamic Arabia
  PartModel(
    partNumber: 1,
    title: 'The Pre-Islamic Arabian Context',
    subtitle: 'Setting the Stage',
    titleAr: 'السياق العربي قبل الإسلام',
    subtitleAr: 'تمهيد المشهد',
    era: 'pre-islamic',
    description:
        'An overview of the Arabian Peninsula — its geography, peoples, and the conditions that made it the soil into which the final revelation would be planted.',
  ),
  PartModel(
    partNumber: 2,
    title: 'Arab Tribes and Their Migrations',
    subtitle: 'Origins of a People',
    titleAr: 'القبائل العربية وهجراتها',
    subtitleAr: 'أصول شعب',
    era: 'pre-islamic',
    description:
        'The genealogical and migratory history of the Arab tribes — who they were, where they came from, and the tribal identity that defined their world.',
  ),
  PartModel(
    partNumber: 3,
    title: 'Political Structures in Pre-Islamic Yemen',
    subtitle: 'Kingdoms of the South',
    titleAr: 'البُنى السياسية في اليمن قبل الإسلام',
    subtitleAr: 'ممالك الجنوب',
    era: 'pre-islamic',
    description:
        'The political landscape of southern Arabia, the rise and fall of its kingdoms, and how Yemen\'s rulers fit into the broader regional order before Islam.',
  ),
  PartModel(
    partNumber: 4,
    title: 'The Kingdom of Hirah',
    subtitle: 'A Persian-Arab Buffer State',
    titleAr: 'مملكة الحيرة',
    subtitleAr: 'دولة حاجزة فارسية–عربية',
    era: 'pre-islamic',
    description:
        'Hirah: the Arab client kingdom under Persian suzerainty, its role as a frontier buffer between empires, and how it shaped Arab political consciousness.',
  ),
  PartModel(
    partNumber: 5,
    title: 'The Ghassanids of Syria',
    subtitle: 'Arab Clients of Byzantium',
    titleAr: 'الغساسنة في الشام',
    subtitleAr: 'عملاء العرب لبيزنطة',
    era: 'pre-islamic',
    description:
        'The Ghassanid dynasty — Arab rulers in Syria under Byzantine influence — and the role they played in the geopolitical tensions that surrounded early Islam.',
  ),
  PartModel(
    partNumber: 6,
    title: 'Makkah\'s Guardians Before Islam',
    subtitle: 'Custodianship of the Sacred City',
    titleAr: 'حُرّاس مكة قبل الإسلام',
    subtitleAr: 'الولاية على البلد الحرام',
    era: 'pre-islamic',
    description:
        'The story of how the Quraysh came to control Makkah and the Ka\'bah — the political arrangements, the custodial duties, and the prestige that came with it.',
  ),
  PartModel(
    partNumber: 7,
    title: 'From Monotheism to Idolatry',
    subtitle: 'How Arabia Lost the Faith of Ibrahim ﷺ',
    titleAr: 'من التوحيد إلى الوثنية',
    subtitleAr: 'كيف فارقت الجزيرة ملة إبراهيم ﷺ',
    era: 'pre-islamic',
    description:
        'The religious transformation of the Arabs — from the pure monotheism of Ibrahim to a system of polytheism and idol-worship that filled the Ka\'bah with statues.',
  ),
  PartModel(
    partNumber: 8,
    title: 'The Religious Landscape of Pre-Islamic Arabia',
    subtitle: 'A Complex Tapestry of Belief',
    titleAr: 'المشهد الديني في الجزيرة قبل الإسلام',
    subtitleAr: 'نسيج معقّد من المعتقدات',
    era: 'pre-islamic',
    description:
        'Beyond idolatry: the full spectrum of religious practice in Arabia before Islam — hanifs, Jewish and Christian communities, soothsayers, and superstition.',
  ),
  PartModel(
    partNumber: 9,
    title: 'Pre-Islamic Arabian Society',
    subtitle: 'Tribes, Honor, and Custom',
    titleAr: 'المجتمع العربي قبل الإسلام',
    subtitleAr: 'القبيلة والشرف والعُرف',
    era: 'pre-islamic',
    description:
        'The social structure of Arabia — the centrality of the tribe, the code of honor, the role of women, and the moral contradictions of a society shaped by jahiliyyah.',
  ),
  PartModel(
    partNumber: 10,
    title: 'The Socio-Economic World Before Islam',
    subtitle: 'Poverty, Trade, and Ethics',
    titleAr: 'العالم الاجتماعي والاقتصادي قبل الإسلام',
    subtitleAr: 'الفقر والتجارة والأخلاق',
    era: 'pre-islamic',
    description:
        'The economic realities of pre-Islamic Arabia — trade routes, class divisions, the treatment of the poor and vulnerable, and the ethical voids that Islam would fill.',
  ),

  // Birth & Early Life
  PartModel(
    partNumber: 11,
    title: 'The Lineage of the Prophet ﷺ',
    subtitle: 'A Noble Chain of Ancestry',
    titleAr: 'نسب النبي ﷺ',
    subtitleAr: 'سلسلة شرف عريق',
    era: 'birth-early-life',
    description:
        'Tracing the genealogy of the Prophet Muhammad ﷺ — the chain of nobility from Adam through Ibrahim and Ismail to the man chosen to carry the final message.',
  ),
  PartModel(
    partNumber: 12,
    title: 'The Family of Hashim',
    subtitle: 'Custodians of Makkah',
    titleAr: 'آل هاشم',
    subtitleAr: 'سدنة مكة',
    era: 'birth-early-life',
    description:
        'The Hashimite line — the Prophet\'s immediate family tree, their role in Makkah, and the figures who would shape his earliest years.',
  ),
  PartModel(
    partNumber: 13,
    title: 'The Early Life of the Prophet ﷺ',
    subtitle: 'A Childhood Under Divine Care',
    titleAr: 'نشأة النبي ﷺ المبكرة',
    subtitleAr: 'طفولة في كنف العناية الإلهية',
    era: 'birth-early-life',
    description:
        'The birth of the Prophet ﷺ, the death of his father before birth, his years with his wet-nurse Halimah, and the early signs of divine protection.',
  ),
  PartModel(
    partNumber: 14,
    title: 'The Character of Muhammad ﷺ Before Prophethood',
    subtitle: 'Al-Ameen — The Trustworthy One',
    titleAr: 'أخلاق محمد ﷺ قبل النبوة',
    subtitleAr: 'الأمين',
    era: 'birth-early-life',
    description:
        'How the Prophet ﷺ was known in Makkah before revelation — his honesty, his moral character, his aversion to idolatry, and why his people called him al-Ameen.',
  ),

  // Early Revelation
  PartModel(
    partNumber: 15,
    title: 'The First Revelation',
    subtitle: 'Iqra! — The Night That Changed the World',
    titleAr: 'الوحي الأول',
    subtitleAr: 'اقرأ! — الليلة التي غيّرت العالم',
    era: 'early-revelation',
    description:
        'The Prophet ﷺ retreats to Cave Hira. Angel Jibreel appears. The first verses of the Quran are delivered. Every detail of this momentous night examined.',
  ),
  PartModel(
    partNumber: 16,
    title: 'The Nature of Prophetic Revelation',
    subtitle: 'How the Quran Was Sent Down',
    titleAr: 'طبيعة الوحي النبوي',
    subtitleAr: 'كيف نزل القرآن',
    era: 'early-revelation',
    description:
        'The multiple forms in which revelation came to the Prophet ﷺ — the ringing of a bell, the vision, the direct speech — and what each meant for his mission.',
  ),
  PartModel(
    partNumber: 17,
    title: 'The Early Phases of the Call to Islam',
    subtitle: 'A Secret Mission in Makkah',
    titleAr: 'المراحل الأولى للدعوة',
    subtitleAr: 'دعوة سرّية في مكة',
    era: 'early-revelation',
    description:
        'Islam spreads quietly in its first phase — house by house, heart by heart. Who were the earliest believers and how did they come to accept the faith?',
  ),
  PartModel(
    partNumber: 18,
    title: 'The Islamic Call and the Establishment of Prayer',
    subtitle: 'The First Rituals of Worship',
    titleAr: 'الدعوة وإقامة الصلاة',
    subtitleAr: 'أوائل شعائر العبادة',
    era: 'early-revelation',
    description:
        'How the early Muslim community began to worship — the establishment of the prayer, its early forms, and its role in building the first community of believers.',
  ),
  PartModel(
    partNumber: 19,
    title: 'The Transition to Open Preaching',
    subtitle: 'Taking the Message Public',
    titleAr: 'الانتقال إلى الجهر بالدعوة',
    subtitleAr: 'إعلان الرسالة علنًا',
    era: 'early-revelation',
    description:
        'The command comes: announce what you have been ordered. How the Prophet ﷺ navigated the transition from private dawah to public proclamation in Makkah.',
  ),
  PartModel(
    partNumber: 20,
    title: 'The Public Proclamation in Makkah',
    subtitle: 'Quraysh Hears the Call',
    titleAr: 'الإعلان العام في مكة',
    subtitleAr: 'قريش تسمع النداء',
    era: 'early-revelation',
    description:
        'The Prophet ﷺ climbs Mount Safa and calls out to Quraysh. The first public declaration of Islam and the reactions it provoked — from curiosity to outright hostility.',
  ),

  // Makkah Persecution
  PartModel(
    partNumber: 21,
    title: 'Quraysh\'s Opposition Strategies',
    subtitle: 'How They Fought the Message',
    titleAr: 'استراتيجيات قريش في المعارضة',
    subtitleAr: 'كيف حاربوا الرسالة',
    era: 'makkah-persecution',
    description:
        'The Quraysh\'s systematic campaign against Islam — mockery, accusations of madness, economic pressure, and misinformation — and how these tactics were countered.',
  ),
  PartModel(
    partNumber: 22,
    title: 'The Persecution of Early Muslims',
    subtitle: 'A Price Paid for Faith',
    titleAr: 'اضطهاد المسلمين الأوائل',
    subtitleAr: 'ثمن الإيمان',
    era: 'makkah-persecution',
    description:
        'The brutal torture of the weakest Muslims in Makkah — Bilal, Sumayyah, Yasir, and others — and what their steadfastness reveals about the nature of faith.',
  ),
  PartModel(
    partNumber: 23,
    title: 'Early Muslim Strategies: Secrecy and Migration',
    subtitle: 'Surviving in Makkah',
    titleAr: 'استراتيجيات المسلمين: السرّ والهجرة',
    subtitleAr: 'البقاء في مكة',
    era: 'makkah-persecution',
    description:
        'How the early community survived — the use of Dar al-Arqam, the first migration to Abyssinia, and the brilliant speech of Ja\'far ibn Abi Talib before the Negus.',
  ),
  PartModel(
    partNumber: 24,
    title: 'Quraysh\'s Campaign Against Islam in Abyssinia',
    subtitle: 'The Diplomatic Battle Abroad',
    titleAr: 'حملة قريش ضد الإسلام في الحبشة',
    subtitleAr: 'المعركة الدبلوماسية في الخارج',
    era: 'makkah-persecution',
    description:
        'Quraysh sends emissaries to the Negus to demand the return of the Muslim refugees. The confrontation in the king\'s court and its remarkable outcome.',
  ),
  PartModel(
    partNumber: 25,
    title: 'The Escalation of Hostilities in Makkah',
    subtitle: 'When Words Were No Longer Enough',
    titleAr: 'تصاعد العداء في مكة',
    subtitleAr: 'حين لم تعد الكلمات كافية',
    era: 'makkah-persecution',
    description:
        'As the dawah grows, Quraysh\'s response intensifies. The tightening of the siege on Muslims and the Prophet ﷺ, and the community\'s response to mounting pressure.',
  ),
  PartModel(
    partNumber: 26,
    title: 'The Conversions of Hamzah and Umar رضي الله عنهما',
    subtitle: 'Two Giants Embrace Islam',
    titleAr: 'إسلام حمزة وعمر رضي الله عنهما',
    subtitleAr: 'عملاقان يدخلان الإسلام',
    era: 'makkah-persecution',
    description:
        'The Islam of Hamzah ibn Abd al-Muttalib and then Umar ibn al-Khattab — two powerful Qurayshi men whose conversions transformed the balance of power in Makkah.',
  ),
  PartModel(
    partNumber: 27,
    title: 'Quraysh\'s Shifting Strategies and Clan Politics',
    subtitle: 'The Internal Dynamics of Opposition',
    titleAr: 'تحوّل استراتيجيات قريش وسياسة البطون',
    subtitleAr: 'ديناميات المعارضة الداخلية',
    era: 'makkah-persecution',
    description:
        'As earlier tactics fail, Quraysh adapts. The political negotiations, the attempts to buy out the Prophet ﷺ, and the tribal dynamics that complicated their resistance.',
  ),
  PartModel(
    partNumber: 28,
    title: 'The Quraysh Boycott of Banu Hashim',
    subtitle: 'Three Years of Siege and Starvation',
    titleAr: 'مقاطعة قريش لبني هاشم',
    subtitleAr: 'ثلاث سنوات من الحصار والجوع',
    era: 'makkah-persecution',
    description:
        'The economic and social boycott against the Prophet\'s ﷺ clan — written in parchment and hung in the Ka\'bah — and the three grueling years spent in Shi\'b Abi Talib.',
  ),
  PartModel(
    partNumber: 29,
    title: 'The Final Negotiations in Makkah',
    subtitle: 'Quraysh\'s Last Attempts at Compromise',
    titleAr: 'المفاوضات الأخيرة في مكة',
    subtitleAr: 'آخر محاولات قريش للمساومة',
    era: 'makkah-persecution',
    description:
        'With the message growing, Quraysh makes its final offers of compromise — power, wealth, and honor. The Prophet ﷺ refuses. The lines are drawn permanently.',
  ),
  PartModel(
    partNumber: 30,
    title: 'The Year of Grief',
    subtitle: 'The Death of Khadijah and Abu Talib',
    titleAr: 'عام الحزن',
    subtitleAr: 'وفاة خديجة وأبي طالب',
    era: 'makkah-persecution',
    description:
        'The Prophet ﷺ loses his wife, his greatest supporter, and his protector in the same year. The personal devastation and the political vulnerability this created.',
  ),
  PartModel(
    partNumber: 31,
    title: 'The Journey to Taif',
    subtitle: 'Rejection and Divine Mercy',
    titleAr: 'الرحلة إلى الطائف',
    subtitleAr: 'الرفض ورحمة الله',
    era: 'makkah-persecution',
    description:
        'The Prophet ﷺ travels alone to Taif seeking support — and is pelted with rocks by its people. The dua he made that day. What the Angel of the Mountains offered. What he chose.',
  ),
  PartModel(
    partNumber: 32,
    title: 'Pre-Hijrah Da\'wah in Makkah',
    subtitle: 'Seeking a New Home for Islam',
    titleAr: 'الدعوة قبل الهجرة في مكة',
    subtitleAr: 'البحث عن موطن جديد للإسلام',
    era: 'makkah-persecution',
    description:
        'The Prophet ﷺ approaches tribes during Hajj season, seeking protection and support. The encounters that slowly opened the door toward Madinah.',
  ),
  PartModel(
    partNumber: 33,
    title: 'The Eleventh Year of Prophethood',
    subtitle: 'On the Eve of the Great Change',
    titleAr: 'السنة الحادية عشرة من النبوة',
    subtitleAr: 'على أعتاب التحوّل العظيم',
    era: 'makkah-persecution',
    description:
        'The final period in Makkah before the hijrah — the small signs of hope, the growing urgency, and how the pieces began moving toward the momentous migration.',
  ),
  PartModel(
    partNumber: 34,
    title: 'The Isra and Mi\'raj',
    subtitle: 'The Night Journey and Ascension',
    titleAr: 'الإسراء والمعراج',
    subtitleAr: 'الرحلة الليلية والعروج',
    era: 'makkah-persecution',
    description:
        'The Prophet ﷺ is taken by night from Makkah to Jerusalem, then ascends through the seven heavens. One of the most profound events in the entire Seerah.',
  ),

  // Hijrah
  PartModel(
    partNumber: 35,
    title: 'The First Pledge of Aqabah',
    subtitle: 'Yathrib Answers the Call',
    titleAr: 'بيعة العقبة الأولى',
    subtitleAr: 'يثرب تجيب النداء',
    era: 'hijrah',
    description:
        'A group from Yathrib embraces Islam at Makkah and makes the first pledge of allegiance — the seed of what would become the Ummah\'s new home.',
  ),
  PartModel(
    partNumber: 36,
    title: 'The Second Pledge of Aqabah',
    subtitle: 'A Covenant of Protection',
    titleAr: 'بيعة العقبة الثانية',
    subtitleAr: 'ميثاق الحماية',
    era: 'hijrah',
    description:
        'Seventy-three men and two women from Yathrib make a formal pledge of protection to the Prophet ﷺ — a political covenant that made the Hijrah possible.',
  ),
  PartModel(
    partNumber: 37,
    title: 'The Quraysh Plot and the Decision to Migrate',
    subtitle: 'The Night of Departure',
    titleAr: 'مؤامرة قريش وقرار الهجرة',
    subtitleAr: 'ليلة الخروج',
    era: 'hijrah',
    description:
        'Quraysh convenes its council and plots to kill the Prophet ﷺ. The divine command to leave. How the assassination was foiled. The Prophet ﷺ and Abu Bakr slip away in the night.',
  ),
  PartModel(
    partNumber: 38,
    title: 'The Migration to Madinah',
    subtitle: 'A Journey That Changed the World',
    titleAr: 'الهجرة إلى المدينة',
    subtitleAr: 'رحلة غيّرت العالم',
    era: 'hijrah',
    description:
        'From Cave Thawr to the arrival in Quba — the three-day journey of the Prophet ﷺ and Abu Bakr, the people they met, and the city that awaited them with open arms.',
  ),

  // Madinah
  PartModel(
    partNumber: 39,
    title: 'The Foundation of the Madinan Community',
    subtitle: 'Building a New Civilization',
    titleAr: 'أساس المجتمع المدني',
    subtitleAr: 'بناء حضارة جديدة',
    era: 'madinah',
    description:
        'The Prophet ﷺ arrives in Madinah and begins constructing the foundations of a new society — the mosque, the brotherhood between emigrants and helpers, and the social covenant.',
  ),
  PartModel(
    partNumber: 40,
    title: 'The Foundation of Islamic Society in Madinah',
    subtitle: 'Brotherhood, Mosque, and Market',
    titleAr: 'تأسيس المجتمع الإسلامي في المدينة',
    subtitleAr: 'الأخوة والمسجد والسوق',
    era: 'madinah',
    description:
        'The practical building of the early Madinan community — the physical construction of the mosque, the pairing of Muhajirun and Ansar, and the first economic arrangements.',
  ),
  PartModel(
    partNumber: 41,
    title: 'The Charter and Ethical Foundations of Madinah',
    subtitle: 'A New Social Order',
    titleAr: 'الصحيفة والأسس الأخلاقية للمدينة',
    subtitleAr: 'نظام اجتماعي جديد',
    era: 'madinah',
    description:
        'The Prophet ﷺ establishes the Constitution of Madinah — the world\'s first written multi-community social contract. Its terms, its parties, and its revolutionary implications.',
  ),
  PartModel(
    partNumber: 42,
    title: 'The Pact of Madinah',
    subtitle: 'Islam and Inter-Community Relations',
    titleAr: 'ميثاق المدينة',
    subtitleAr: 'الإسلام وعلاقات الجماعات',
    era: 'madinah',
    description:
        'An in-depth analysis of how the Prophet ﷺ structured relationships between Muslims, Jewish tribes, and other communities in Madinah.',
  ),
  PartModel(
    partNumber: 43,
    title: 'The Transition to Armed Defense',
    subtitle: 'When Fighting Became Lawful',
    titleAr: 'الانتقال إلى الدفاع المسلّح',
    subtitleAr: 'حين أُذن بالقتال',
    era: 'madinah',
    description:
        'The Quranic permission for defensive combat — its conditions, its context, and the profound shift it represented from years of patient endurance in Makkah.',
  ),
  PartModel(
    partNumber: 44,
    title: 'Pre-Badr Military and Political Developments',
    subtitle: 'The Stage Is Set',
    titleAr: 'التطورات العسكرية والسياسية قبل بدر',
    subtitleAr: 'المشهد يتهيّأ',
    era: 'madinah',
    description:
        'The small expeditions and skirmishes before Badr — the first Islamic military operations, their purposes, and how they set the stage for the defining confrontation.',
  ),

  // Campaigns
  PartModel(
    partNumber: 45,
    title: 'The Battle of Badr',
    subtitle: 'The Day of Criterion',
    titleAr: 'غزوة بدر',
    subtitleAr: 'يوم الفرقان',
    era: 'campaigns',
    description:
        '313 Muslims against 1,000 Qurayshi fighters on the plains of Badr. The divine intervention, the turning points, and why this battle is the single most important military event in the Seerah.',
  ),
  PartModel(
    partNumber: 46,
    title: 'The Battle of Badr: A Redefinition of Loyalty',
    subtitle: 'Who Stood With Allah?',
    titleAr: 'بدر: إعادة تعريف الولاء',
    subtitleAr: 'من وقف مع الله؟',
    era: 'campaigns',
    description:
        'The human stories within Badr — how families were split, how old loyalties collapsed, and what this battle revealed about the nature of true allegiance to faith.',
  ),
  PartModel(
    partNumber: 47,
    title: 'The Aftermath of Badr',
    subtitle: 'Prisoners, Ransom, and Consequences',
    titleAr: 'ما بعد بدر',
    subtitleAr: 'الأسرى والفداء والنتائج',
    era: 'campaigns',
    description:
        'How the Prophet ﷺ handled the prisoners of Badr, the debate over their fate, and the far-reaching consequences of Badr\'s outcome.',
  ),
  PartModel(
    partNumber: 48,
    title: 'The Strategic Environment After Badr',
    subtitle: 'A Changed Landscape',
    titleAr: 'البيئة الاستراتيجية بعد بدر',
    subtitleAr: 'مشهد متغيّر',
    era: 'campaigns',
    description:
        'The defeat at Badr sent shockwaves through Arabia. This part examines how Quraysh, the Jewish tribes, and the hypocrites responded to the new Muslim reality.',
  ),
  PartModel(
    partNumber: 49,
    title: 'The Political and Social Landscape After Badr',
    subtitle: 'Madinah\'s New Reality',
    titleAr: 'المشهد السياسي والاجتماعي بعد بدر',
    subtitleAr: 'واقع المدينة الجديد',
    era: 'campaigns',
    description:
        'The internal dynamics of Madinah after Badr — the position of the Ansar, the tensions with the Jewish tribes, and the emergence of the hypocrites.',
  ),
  PartModel(
    partNumber: 50,
    title: 'Post-Badr Conflicts: Banu Qaynuqa and the Sawiq Expedition',
    subtitle: 'The Embers of Opposition',
    titleAr: 'صراعات ما بعد بدر: بنو قينقاع وغزوة السويق',
    subtitleAr: 'جمرات المعارضة',
    era: 'campaigns',
    description:
        'Quraysh regroups while Banu Qaynuqa breaks its covenant in Madinah. The Prophet\'s ﷺ decisive responses and what they reveal about how he managed threats.',
  ),
  PartModel(
    partNumber: 51,
    title: 'Early Community Actions in the Third Year AH',
    subtitle: 'Consolidating the Ummah',
    titleAr: 'أعمال المجتمع المبكرة في السنة الثالثة للهجرة',
    subtitleAr: 'ترسيخ الأمة',
    era: 'campaigns',
    description:
        'The expeditions and events of the third year — how the Muslim community continued to build its strength while managing an increasingly hostile regional environment.',
  ),
  PartModel(
    partNumber: 52,
    title: 'Military Confrontations Preceding Uhud',
    subtitle: 'Quraysh Prepares for Revenge',
    titleAr: 'المواجهات العسكرية قبل أحد',
    subtitleAr: 'قريش تستعد للثأر',
    era: 'campaigns',
    description:
        'Quraysh burns with humiliation after Badr. This part examines how they built the coalition that would march on Madinah at Uhud.',
  ),
  PartModel(
    partNumber: 53,
    title: 'The Battle of Uhud: Mobilization and Strategy',
    subtitle: 'The Armies Gather',
    titleAr: 'غزوة أحد: التعبئة والاستراتيجية',
    subtitleAr: 'الجيوش تتجمّع',
    era: 'campaigns',
    description:
        'The strategic deliberation before Uhud — the Prophet\'s vision, the debate over fighting inside or outside Madinah, and the formation of the Muslim army.',
  ),
  PartModel(
    partNumber: 54,
    title: 'Preparations for the Battle of Uhud',
    subtitle: 'The Prophet\'s Army Takes Shape',
    titleAr: 'الاستعدادات لغزوة أحد',
    subtitleAr: 'جيش النبي يتشكّل',
    era: 'campaigns',
    description:
        'The composition of the Muslim force, the command structure, and the desertion of Abdullah ibn Ubayy and its impact on the army\'s size.',
  ),
  PartModel(
    partNumber: 55,
    title: 'Force Dispositions at Uhud',
    subtitle: 'Strategy at the Foot of the Mountain',
    titleAr: 'توزيع القوات في أحد',
    subtitleAr: 'الاستراتيجية عند سفح الجبل',
    era: 'campaigns',
    description:
        'How the Prophet ﷺ positioned his army, the critical role of the archers on the hilltop, and the explicit command that would — when disobeyed — change everything.',
  ),
  PartModel(
    partNumber: 56,
    title: 'The Opening of the Battle of Uhud',
    subtitle: 'A Decisive Engagement Begins',
    titleAr: 'افتتاح معركة أحد',
    subtitleAr: 'بداية مواجهة حاسمة',
    era: 'campaigns',
    description:
        'The initial Muslim advance at Uhud — the fall of Quraysh\'s standard-bearers one by one, the early Muslim momentum, and the near-certain victory that seemed to be unfolding.',
  ),
  PartModel(
    partNumber: 57,
    title: 'The Great Reversal at Uhud',
    subtitle: 'How Victory Became Defeat',
    titleAr: 'الانقلاب العظيم في أحد',
    subtitleAr: 'كيف صارت النصرة هزيمة',
    era: 'campaigns',
    description:
        'The archers descend from their position. Khalid ibn al-Walid seizes the gap. In minutes, a Muslim victory becomes a military disaster. The most important lesson of the entire Seerah.',
  ),
  PartModel(
    partNumber: 58,
    title: 'The Defense of the Prophet ﷺ at Uhud',
    subtitle: 'Hearts That Would Not Waver',
    titleAr: 'الدفاع عن النبي ﷺ في أحد',
    subtitleAr: 'قلوب لم تتزعزع',
    era: 'campaigns',
    description:
        'With the Prophet ﷺ isolated and wounded, a small group forms a human shield around him. Their individual stories of sacrifice — among the most moving in all of the Seerah.',
  ),
  PartModel(
    partNumber: 59,
    title: 'The Aftermath of the Battle of Uhud',
    subtitle: 'Grief, Lessons, and Resolve',
    titleAr: 'ما بعد غزوة أحد',
    subtitleAr: 'الحزن والدروس والعزيمة',
    era: 'campaigns',
    description:
        'The immediate aftermath — the mutilation of Muslim martyrs, the grief of the survivors, and how the Prophet ﷺ guided his community through one of its darkest moments.',
  ),
  PartModel(
    partNumber: 60,
    title: 'The Expedition of Hamra\' al-Asad',
    subtitle: 'A Display of Strength After Defeat',
    titleAr: 'غزوة حمراء الأسد',
    subtitleAr: 'إظهار القوة بعد الهزيمة',
    era: 'campaigns',
    description:
        'The day after Uhud, wounded and exhausted, the Prophet ﷺ calls his army to march again. A demonstration of psychological resilience that deterred Quraysh.',
  ),
  PartModel(
    partNumber: 61,
    title: 'Post-Uhud Military Engagements',
    subtitle: 'The Battles That Followed',
    titleAr: 'المواجهات العسكرية بعد أحد',
    subtitleAr: 'المعارك التي تلت',
    era: 'campaigns',
    description:
        'The series of military operations and confrontations in the months after Uhud — how the Muslim community regrouped and the shape of their military response evolved.',
  ),
  PartModel(
    partNumber: 62,
    title: 'Military and Diplomatic Developments in Years 4–5 AH',
    subtitle: 'The Landscape Continues to Shift',
    titleAr: 'التطورات العسكرية والدبلوماسية في السنتين 4–5 هـ',
    subtitleAr: 'المشهد يواصل التغيّر',
    era: 'campaigns',
    description:
        'The complex military and political developments of the fourth and fifth years after Hijrah — new alliances, new threats, and the escalating coalition against Madinah.',
  ),
  PartModel(
    partNumber: 63,
    title: 'The Battle of the Confederates',
    subtitle: 'Ten Thousand at the Gates of Madinah',
    titleAr: 'غزوة الأحزاب',
    subtitleAr: 'عشرة آلاف على أبواب المدينة',
    era: 'campaigns',
    description:
        'A coalition of 10,000 lays siege to Madinah. Salman al-Farisi\'s trench. The near-betrayal by Banu Quraydhah. The wind of Allah that ended the siege.',
  ),
  PartModel(
    partNumber: 64,
    title: 'The Expedition Against Banu Quraydhah',
    subtitle: 'Accountability and Justice',
    titleAr: 'غزوة بني قريظة',
    subtitleAr: 'المحاسبة والعدل',
    era: 'campaigns',
    description:
        'After the Confederates depart, the Prophet ﷺ turns to Banu Quraydhah — who had broken their treaty during the siege. The judgment of Sa\'d ibn Mu\'adh.',
  ),
  PartModel(
    partNumber: 65,
    title: 'The Ghazwah of Banu al-Mustaliq',
    subtitle: 'Hypocrisy Exposed',
    titleAr: 'غزوة بني المصطلق',
    subtitleAr: 'انكشاف النفاق',
    era: 'campaigns',
    description:
        'The campaign against Banu al-Mustaliq becomes the backdrop for two defining crises: the slander against Aisha رضي الله عنها and the full unveiling of the hypocrites.',
  ),
  PartModel(
    partNumber: 66,
    title: 'Strategic and Diplomatic Operations in 6 AH',
    subtitle: 'Maneuvering Before Hudaybiyah',
    titleAr: 'العمليات الاستراتيجية والدبلوماسية في السنة 6 هـ',
    subtitleAr: 'التحرّك قبل الحديبية',
    era: 'campaigns',
    description:
        'The diplomatic and military maneuvers of the sixth year — the expeditions, the negotiations, and the careful positioning that set the stage for the Treaty of Hudaybiyah.',
  ),
  PartModel(
    partNumber: 67,
    title: 'The Treaty of al-Hudaybiyah',
    subtitle: 'A Clear Victory in Disguise',
    titleAr: 'صلح الحديبية',
    subtitleAr: 'فتح مبين في ثوب معاهدة',
    era: 'campaigns',
    description:
        'The Prophet ﷺ sets out for Umrah and is stopped at Hudaybiyah. The treaty\'s terms shock the companions. Allah calls it a \'clear victory.\' Why?',
  ),
  PartModel(
    partNumber: 68,
    title: 'The Socio-Political Impact of Hudaybiyah',
    subtitle: 'A Treaty That Transformed Arabia',
    titleAr: 'الأثر الاجتماعي والسياسي للحديبية',
    subtitleAr: 'معاهدة حوّلت الجزيرة',
    era: 'campaigns',
    description:
        'In the two years after Hudaybiyah, more people entered Islam than in all the years before it. This part examines why.',
  ),
  PartModel(
    partNumber: 69,
    title: 'Post-Hudaybiyah Strategy and Diplomatic Outreach',
    subtitle: 'Islam Goes Global',
    titleAr: 'استراتيجية ما بعد الحديبية والدعوة الدبلوماسية',
    subtitleAr: 'الإسلام ينطلق عالميًا',
    era: 'campaigns',
    description:
        'With Hudaybiyah providing security, the Prophet ﷺ launches an unprecedented diplomatic offensive — letters to the rulers of the world.',
  ),
  PartModel(
    partNumber: 70,
    title: 'Correspondence with Egypt: The Muqawqas',
    subtitle: 'Letters to the Powerful',
    titleAr: 'المراسلة مع مصر: المقوقس',
    subtitleAr: 'رسائل إلى الأقوياء',
    era: 'campaigns',
    description:
        'The Prophet\'s ﷺ letter to the Muqawqas of Egypt — his careful reception, his half-measures, and what the exchange reveals about how worldly power responds to divine truth.',
  ),
  PartModel(
    partNumber: 71,
    title: 'Letters to Kisra and Yemen\'s Leadership',
    subtitle: 'East and South Receive the Call',
    titleAr: 'الرسائل إلى كسرى وزعماء اليمن',
    subtitleAr: 'الشرق والجنوب يتلقّيان النداء',
    era: 'campaigns',
    description:
        'The Prophet\'s ﷺ letter to Kisra, the Persian emperor — and his furious response. Then the remarkable conversion of Yemen\'s leadership that followed.',
  ),
  PartModel(
    partNumber: 72,
    title: 'The Prophetic Letter to Heraclius',
    subtitle: 'Caesar Is Confronted with Islam',
    titleAr: 'الرسالة النبوية إلى هرقل',
    subtitleAr: 'قيصر يُواجَه بالإسلام',
    era: 'campaigns',
    description:
        'The detailed story of the Prophet\'s ﷺ letter to the Byzantine Emperor — Abu Sufyan\'s account of his encounter with Heraclius, and what the emperor knew but could not act on.',
  ),
  PartModel(
    partNumber: 73,
    title: 'Correspondence with al-Bahrayn',
    subtitle: 'The Eastern Arabian Response',
    titleAr: 'المراسلة مع البحرين',
    subtitleAr: 'استجابة شرق الجزيرة',
    era: 'campaigns',
    description:
        'The invitation to the rulers of al-Bahrayn — and their acceptance of Islam, making them among the earliest regional leaders to enter the faith.',
  ),
  PartModel(
    partNumber: 74,
    title: 'Correspondence with Yamamah',
    subtitle: 'The Heart of Arabia Addressed',
    titleAr: 'المراسلة مع اليمامة',
    subtitleAr: 'نداء إلى قلب الجزيرة',
    era: 'campaigns',
    description:
        'The Prophet\'s ﷺ letter to Hawdha ibn Ali of Yamamah — a proud leader who demanded political concessions in exchange for Islam — and the Prophet\'s response.',
  ),
  PartModel(
    partNumber: 75,
    title: 'The Letter to al-Harith al-Ghassani',
    subtitle: 'Syria Hears the Call',
    titleAr: 'الرسالة إلى الحارث الغسّاني',
    subtitleAr: 'الشام تسمع النداء',
    era: 'campaigns',
    description:
        'The invitation to the Ghassanid ruler in Syria — a client of Byzantium — and the confrontation it triggered, setting the stage for future northern expeditions.',
  ),
  PartModel(
    partNumber: 76,
    title: 'Prophetic Diplomacy: The Kings of Oman',
    subtitle: 'The Sea Kingdom Receives the Message',
    titleAr: 'الدبلوماسية النبوية: ملوك عُمان',
    subtitleAr: 'مملكة البحر تتلقّى الرسالة',
    era: 'campaigns',
    description:
        'The Prophet\'s ﷺ diplomatic outreach to Oman\'s rulers and the extraordinary response of a people on the edge of Arabia\'s eastern coast.',
  ),
  PartModel(
    partNumber: 77,
    title: 'The Dhu Qarad Expedition',
    subtitle: 'Defending Madinah\'s Outskirts',
    titleAr: 'غزوة ذي قَرَد',
    subtitleAr: 'الدفاع عن أطراف المدينة',
    era: 'campaigns',
    description:
        'A raid on Madinah\'s grazing lands triggers a swift Muslim response — an expedition that demonstrates the Prophet\'s ﷺ vigilance in protecting the community\'s security.',
  ),
  PartModel(
    partNumber: 78,
    title: 'The Conquest of Khaybar',
    subtitle: 'The Fortresses Fall',
    titleAr: 'فتح خيبر',
    subtitleAr: 'سقوط الحصون',
    era: 'campaigns',
    description:
        'The Muslim army marches on the fortified Jewish strongholds of Khaybar. The role of Ali رضي الله عنه. The poisoned meat. The settlement that followed.',
  ),
  PartModel(
    partNumber: 79,
    title: 'The Khaybar Campaign: Strategic Analysis',
    subtitle: 'A New Phase of Strength',
    titleAr: 'حملة خيبر: تحليل استراتيجي',
    subtitleAr: 'مرحلة جديدة من القوة',
    era: 'campaigns',
    description:
        'An analytical look at the Khaybar campaign — its strategic motivations, the military operations, and what the victory meant for the Muslim position in the Hijaz.',
  ),
  PartModel(
    partNumber: 80,
    title: 'Conquest of Khaybar: Aftermath and Legacy',
    subtitle: 'What Khaybar Changed',
    titleAr: 'فتح خيبر: الآثار والإرث',
    subtitleAr: 'ما الذي غيّرته خيبر',
    era: 'campaigns',
    description:
        'The consequences of Khaybar — the agricultural arrangements, the return of emigrants from Abyssinia, and the marriage of Safiyyah رضي الله عنها.',
  ),
  PartModel(
    partNumber: 81,
    title: 'Post-Coalition Military Campaigns',
    subtitle: 'Clearing the Path to Makkah',
    titleAr: 'الحملات العسكرية بعد الأحزاب',
    subtitleAr: 'تمهيد الطريق إلى مكة',
    era: 'campaigns',
    description:
        'The military operations that followed Khaybar — consolidating Muslim influence and removing remaining obstacles on the road to the conquest of Makkah.',
  ),
  PartModel(
    partNumber: 82,
    title: 'Northern Expeditions in the 8th Year AH',
    subtitle: 'Setting the Stage for the Great Conquest',
    titleAr: 'الغزوات الشمالية في السنة الثامنة للهجرة',
    subtitleAr: 'تمهيد للفتح الأعظم',
    era: 'campaigns',
    description:
        'The northern expeditions of the eighth year — including the engagement at Mu\'tah — and how they revealed both Muslim resolve and the limits of their current reach.',
  ),

  // Final Years
  PartModel(
    partNumber: 83,
    title: 'The Road to the Conquest of Makkah',
    subtitle: 'The Treaty Broken, the Time Has Come',
    titleAr: 'الطريق إلى فتح مكة',
    subtitleAr: 'نُقض العهد وحان الوقت',
    era: 'final-years',
    description:
        'Quraysh breaks the Treaty of Hudaybiyah by attacking a Muslim-allied tribe. The Prophet ﷺ prepares in secret for the greatest campaign of his life.',
  ),
  PartModel(
    partNumber: 84,
    title: 'The Conquest of Makkah',
    subtitle: 'Twenty Years Come Full Circle',
    titleAr: 'فتح مكة',
    subtitleAr: 'عشرون عامًا تكتمل الدائرة',
    era: 'final-years',
    description:
        'Ten thousand Muslims march on the city that expelled them. The bloodless entry. The Prophet ﷺ at the Ka\'bah. His announcement of general amnesty to those who had tormented him.',
  ),
  PartModel(
    partNumber: 85,
    title: 'The Battles of Hunayn and Ta\'if',
    subtitle: 'Pride Before the Fall, Mercy in Victory',
    titleAr: 'غزوتا حنين والطائف',
    subtitleAr: 'الغرور قبل السقوط، والرحمة في النصر',
    era: 'final-years',
    description:
        'Days after the conquest, a new test. The confident Muslim army is ambushed at Hunayn. Their near-collapse. The rally. The siege of Ta\'if and the wisdom of the Prophet ﷺ.',
  ),
  PartModel(
    partNumber: 86,
    title: 'The Distribution at al-Ji\'ranah',
    subtitle: 'Wisdom in Victory\'s Aftermath',
    titleAr: 'التوزيع في الجِعرانة',
    subtitleAr: 'حكمة في أعقاب النصر',
    era: 'final-years',
    description:
        'The distribution of Hunayn\'s spoils — the large gifts to newly-converted Qurayshi leaders, the discontent of the Ansar, and the Prophet\'s ﷺ profound address.',
  ),
  PartModel(
    partNumber: 87,
    title: 'Post-Hunayn: The Hawazin Delegation',
    subtitle: 'Mercy and Forgiveness',
    titleAr: 'ما بعد حنين: وفد هوازن',
    subtitleAr: 'الرحمة والعفو',
    era: 'final-years',
    description:
        'The Hawazin tribe, defeated at Hunayn, sends a delegation to request the return of their captives. The Prophet\'s ﷺ response demonstrates the mercy at the heart of his character.',
  ),
  PartModel(
    partNumber: 88,
    title: 'Strategic Consolidation in the 9th Year AH',
    subtitle: 'A Peninsula United Under Islam',
    titleAr: 'الترسيخ الاستراتيجي في السنة التاسعة للهجرة',
    subtitleAr: 'جزيرة موحّدة تحت راية الإسلام',
    era: 'final-years',
    description:
        'The ninth year after Hijrah — the \'Year of Delegations\' begins. Arabia\'s political landscape transformed. How the Prophet ﷺ consolidated the Muslim state.',
  ),
  PartModel(
    partNumber: 89,
    title: 'The Tabuk Expedition: A Response to Byzantium',
    subtitle: 'Marching North to the Frontier',
    titleAr: 'غزوة تبوك: ردّ على بيزنطة',
    subtitleAr: 'الزحف شمالًا إلى الثغر',
    era: 'final-years',
    description:
        'Amid extreme heat, the Prophet ﷺ calls for an expedition to the northern frontier against Byzantine power. The difficult mobilization and what it revealed about the Ummah.',
  ),
  PartModel(
    partNumber: 90,
    title: 'The Tabuk Expedition: Jaysh al-Usrah',
    subtitle: 'The Army of Hardship',
    titleAr: 'غزوة تبوك: جيش العسرة',
    subtitleAr: 'جيش المشقّة',
    era: 'final-years',
    description:
        'The conditions of the Tabuk expedition were brutal. Yet the believers went. This part examines the sacrifices, the hardships, and the examples of extraordinary faith.',
  ),
  PartModel(
    partNumber: 91,
    title: 'The Tabuk Expedition: Consequences and Revelations',
    subtitle: 'What Tabuk Revealed',
    titleAr: 'غزوة تبوك: النتائج والكشوف',
    subtitleAr: 'ما الذي كشفته تبوك',
    era: 'final-years',
    description:
        'The Tabuk expedition exposed the hypocrites definitively. The revelation of Surah al-Tawbah. The story of the three companions left behind. The enduring lessons.',
  ),
  PartModel(
    partNumber: 92,
    title: 'The Proclamation of Bara\'ah',
    subtitle: 'The Ninth Year Hajj and the End of Shirk in Makkah',
    titleAr: 'إعلان البراءة',
    subtitleAr: 'حجّ السنة التاسعة ونهاية الشرك في مكة',
    era: 'final-years',
    description:
        'Abu Bakr leads the Hajj. Ali رضي الله عنه proclaims the verses of Bara\'ah — a formal declaration that Makkah is now forever purified of polytheism.',
  ),
  PartModel(
    partNumber: 93,
    title: 'The Prophet\'s Military Campaigns: Leadership and Ethics',
    subtitle: 'A Legacy of Justice',
    titleAr: 'غزوات النبي ﷺ: القيادة والأخلاق',
    subtitleAr: 'إرث من العدل',
    era: 'final-years',
    description:
        'A comprehensive examination of the Prophet\'s ﷺ military leadership — the rules of engagement, the treatment of enemies, the protection of civilians.',
  ),
  PartModel(
    partNumber: 94,
    title: 'The Mass Embrace of Islam',
    subtitle: 'All of Arabia Enters the Faith',
    titleAr: 'دخول الناس في دين الله أفواجًا',
    subtitleAr: 'الجزيرة كلها تدخل في الإيمان',
    era: 'final-years',
    description:
        'The rapid and widespread acceptance of Islam following the Conquest of Makkah — how and why an entire peninsula transformed its religion within two years.',
  ),
  PartModel(
    partNumber: 95,
    title: 'The Year of Delegations',
    subtitle: 'The Tribes Come to Madinah',
    titleAr: 'عام الوفود',
    subtitleAr: 'القبائل تأتي إلى المدينة',
    era: 'final-years',
    description:
        'Delegation after delegation arrives in Madinah from across Arabia. Their stories, their conversations with the Prophet ﷺ, and the diversity of paths that led people to Islam.',
  ),
  PartModel(
    partNumber: 96,
    title: 'The Impact and Legacy of the Islamic Call',
    subtitle: 'A Mission That Reshaped the World',
    titleAr: 'أثر الدعوة الإسلامية وإرثها',
    subtitleAr: 'رسالة أعادت تشكيل العالم',
    era: 'final-years',
    description:
        'A reflection on what the Prophetic mission achieved — the scale of transformation it produced in Arabia and beyond, and what made it historically singular.',
  ),
  PartModel(
    partNumber: 97,
    title: 'The Farewell Pilgrimage',
    subtitle: 'The Final Hajj of the Prophet ﷺ',
    titleAr: 'حجّة الوداع',
    subtitleAr: 'آخر حجّ للنبي ﷺ',
    era: 'final-years',
    description:
        'More than 100,000 Muslims gather for the Prophet\'s ﷺ only Hajj as Prophet. His Farewell Sermon. The verse completing the religion. The silent awareness that the end was near.',
  ),
  PartModel(
    partNumber: 98,
    title: 'The Expedition of Usamah ibn Zayd',
    subtitle: 'A Final Command to His Companions',
    titleAr: 'سرية أسامة بن زيد',
    subtitleAr: 'أمر أخير لصحابته',
    era: 'final-years',
    description:
        'While gravely ill, the Prophet ﷺ insists on the dispatch of Usamah\'s expedition. His companions\' hesitation. His insistence. What this final command reveals about his character.',
  ),
  PartModel(
    partNumber: 99,
    title: 'The Final Days of the Prophet ﷺ',
    subtitle: 'The Beloved Departs',
    titleAr: 'الأيام الأخيرة للنبي ﷺ',
    subtitleAr: 'رحيل الحبيب',
    era: 'final-years',
    description:
        'The illness, the final visits to companions\' graves, the last sermons, the death of the Prophet ﷺ in the lap of Aisha رضي الله عنها, and the Ummah\'s unimaginable grief.',
  ),
  PartModel(
    partNumber: 100,
    title: 'The Household of the Prophet ﷺ',
    subtitle: 'Those He Left Behind',
    titleAr: 'آل بيت النبي ﷺ',
    subtitleAr: 'من تركهم من بعده',
    era: 'final-years',
    description:
        'A final portrait of the Prophet\'s ﷺ wives, children, and closest family — who they were, what they meant to him, and the legacies they carried after his passing.',
  ),
];

List<PartModel> getPartsByEra(String era) =>
    PARTS.where((p) => p.era == era).toList();

List<Map<String, dynamic>>? _eraGroupsCache;

/// [ERAS]/[PARTS] are static const data that never changes at runtime, so
/// this only needs to be computed once instead of on every rebuild of every
/// screen that calls it (dashboard + progress screens both call this).
List<Map<String, dynamic>> getEraGroups() {
  return _eraGroupsCache ??= ERAS
      .map((era) {
        return {'era': era, 'parts': getPartsByEra(era.id)};
      })
      .where((g) => (g['parts'] as List).isNotEmpty)
      .toList();
}

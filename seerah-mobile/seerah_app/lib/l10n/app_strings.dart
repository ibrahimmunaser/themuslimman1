/// Lightweight localization dictionary for the Seerah app.
///
/// Course languages match the website (en / ar / fr plus the twelve
/// translated courses). A full `flutter gen-l10n` /
/// ARB pipeline would be pure overhead — this is a plain Dart map with a
/// single lookup helper — `t(lang, key)` — used throughout the UI instead
/// of hardcoded English strings.
library;

import 'course_numbers.dart';
import 'course_packs.dart';

const Map<String, Map<String, String>> _kStrings = {
  // ── Bottom navigation ────────────────────────────────────────────────────
  'navHome': {'en': 'Home', 'ar': 'الرئيسية', 'fr': 'Accueil'},
  'navSeerah': {'en': 'Seerah', 'ar': 'السيرة', 'fr': 'Sîra'},
  'navQuran': {'en': 'Quran', 'ar': 'القرآن', 'fr': 'Coran'},
  'navSalah': {'en': 'Salah', 'ar': 'الصلاة', 'fr': 'Salat'},
  'navLessons': {'en': 'Lessons', 'ar': 'الدروس', 'fr': 'Leçons'},
  'navResources': {'en': 'Resources', 'ar': 'الموارد', 'fr': 'Ressources'},
  'navReference': {'en': 'Reference', 'ar': 'المراجع', 'fr': 'Référence'},
  'navProgress': {'en': 'Progress', 'ar': 'التقدم', 'fr': 'Progression'},
  'qiblaShort': {'en': 'Qibla', 'ar': 'القبلة', 'fr': 'Qibla'},
  'continuePartNamed': {
    'en': 'Continue Part {n}: {title}',
    'ar': 'تابع الجزء {n}: {title}',
    'fr': 'Continuer la partie {n} : {title}',
  },
  'nextPrayer': {
    'en': 'Next prayer',
    'ar': 'الصلاة التالية',
    'fr': 'Prochaine prière',
  },
  'prayerTimesUnavailable': {
    'en': 'Set your location to see prayer times',
    'ar': 'حدد موقعك لعرض أوقات الصلاة',
    'fr': 'Définissez votre position pour voir les horaires',
  },
  'nOfNCompleted': {
    'en': '{done} of {total} parts completed',
    'ar': '{done} من {total} أجزاء مكتملة',
    'fr': '{done} parties sur {total} terminées',
    'id': '{done} dari {total} bagian selesai',
  },

  // ── Common ───────────────────────────────────────────────────────────────
  'back': {'en': 'Back', 'ar': 'رجوع', 'fr': 'Retour'},
  'language': {'en': 'Language', 'ar': 'اللغة', 'fr': 'Langue'},
  'appearance': {
    'en': 'Appearance',
    'ar': 'المظهر',
    'fr': 'Apparence',
    'id': 'Tampilan',
  },
  'themeBlackGold': {
    'en': 'Black & Gold',
    'ar': 'أسود وذهبي',
    'fr': 'Noir et or',
    'id': 'Hitam & Emas',
    'ms': 'Hitam & Emas',
    'zh': '黑金',
    'ru': 'Чёрный и золотой',
    'sw': 'Nyeusi na Dhahabu',
    'es': 'Negro y Dorado',
    'de': 'Schwarz & Gold',
    'tr': 'Siyah ve Altın',
    'hi': 'काला और सुनहरा',
    'ur': 'کالا اور سنہرا',
    'bn': 'কালো ও সোনালি',
    'fa': 'مشکی و طلایی',
  },
  'themeEmeraldNight': {
    'en': 'Emerald Night',
    'ar': 'ليل زمردي',
    'fr': 'Nuit émeraude',
    'id': 'Malam Zamrud',
    'ms': 'Malam Zamrud',
    'zh': '翡翠之夜',
    'ru': 'Изумрудная ночь',
    'sw': 'Usiku wa Zumaridi',
    'es': 'Noche Esmeralda',
    'de': 'Smaragdnacht',
    'tr': 'Zümrüt Gece',
    'hi': 'पन्ना रात्रि',
    'ur': 'زمردی رات',
    'bn': 'পান্না রাত',
    'fa': 'شب زمردی',
  },
  'themeMidnightBlue': {
    'en': 'Midnight Blue',
    'ar': 'أزرق منتصف الليل',
    'fr': 'Bleu de minuit',
    'id': 'Biru Tengah Malam',
    'ms': 'Biru Tengah Malam',
    'zh': '午夜蓝',
    'ru': 'Полуночный синий',
    'sw': 'Bluu ya Usiku wa Manane',
    'es': 'Azul Medianoche',
    'de': 'Mitternachtsblau',
    'tr': 'Gece Yarısı Mavisi',
    'hi': 'मध्यरात्रि नीला',
    'ur': 'نصف شب نیلا',
    'bn': 'মধ্যরাতের নীল',
    'fa': 'آبی نیمه\u200cشب',
  },
  'themeRoyalPlum': {
    'en': 'Royal Plum',
    'ar': 'بنفسجي ملكي',
    'fr': 'Prune royale',
    'id': 'Ungu Kerajaan',
    'ms': 'Ungu Diraja',
    'zh': '皇家紫',
    'ru': 'Королевская слива',
    'sw': 'Zambarau ya Kifalme',
    'es': 'Ciruela Real',
    'de': 'Königspflaume',
    'tr': 'Kraliyet Eriği',
    'hi': 'शाही बेर',
    'ur': 'شاہی آلوبخارا',
    'bn': 'রাজকীয় বরই',
    'fa': 'آلوی سلطنتی',
  },
  'themeWarmMocha': {
    'en': 'Warm Mocha',
    'ar': 'موكا دافئ',
    'fr': 'Moka chaleureux',
    'id': 'Moka Hangat',
    'ms': 'Moka Hangat',
    'zh': '暖摩卡',
    'ru': 'Тёплая мокка',
    'sw': 'Moka ya Joto',
    'es': 'Moca Cálido',
    'de': 'Warmer Mocha',
    'tr': 'Sıcak Mokka',
    'hi': 'गर्म मोका',
    'ur': 'گرم موکا',
    'bn': 'উষ্ণ মোকা',
    'fa': 'موکای گرم',
  },
  'themeIvoryForest': {
    'en': 'Ivory & Forest',
    'ar': 'عاجي وغابي',
    'fr': 'Ivoire et forêt',
    'id': 'Gading & Hutan',
    'ms': 'Gading & Hutan',
    'zh': '象牙与森林',
    'ru': 'Слоновая кость и лес',
    'sw': 'Pembe na Msitu',
    'es': 'Marfil y Bosque',
    'de': 'Elfenbein & Wald',
    'tr': 'Fildişi ve Orman',
    'hi': 'हाथीदांत और वन',
    'ur': 'ہاتھی دانت اور جنگل',
    'bn': 'হাতির দাঁত ও বন',
    'fa': 'عاجی و جنگلی',
  },
  'themeSoftSage': {
    'en': 'Soft Sage',
    'ar': 'أخضر مريمية هادئ',
    'fr': 'Sauge douce',
    'id': 'Sage Lembut',
    'ms': 'Sage Lembut',
    'zh': '柔和鼠尾草',
    'ru': 'Нежный шалфей',
    'sw': 'Kijani Laini cha Sage',
    'es': 'Salvia Suave',
    'de': 'Sanftes Salbeigrün',
    'tr': 'Yumuşak Adaçayı',
    'hi': 'मुलायम सेज',
    'ur': 'نرم سیج',
    'bn': 'নরম সেজ',
    'fa': 'مریم\u200cگلی ملایم',
  },
  'themeSandTerracotta': {
    'en': 'Sand & Terracotta',
    'ar': 'رملي وطيني',
    'fr': 'Sable et terre cuite',
    'id': 'Pasir & Terakota',
    'ms': 'Pasir & Terakota',
    'zh': '沙色与赤陶',
    'ru': 'Песочный и терракотовый',
    'sw': 'Mchanga na Terakota',
    'es': 'Arena y Terracota',
    'de': 'Sand & Terrakotta',
    'tr': 'Kum ve Terrakota',
    'hi': 'रेत और टेराकोटा',
    'ur': 'ریت اور ٹیراکوٹا',
    'bn': 'বালি ও টেরাকোটা',
    'fa': 'شنی و سفالی',
  },
  'themeObsidianSilver': {
    'en': 'Obsidian & Silver',
    'ar': 'سبج وفضي',
    'fr': 'Obsidienne et argent',
    'id': 'Obsidian & Perak',
    'ms': 'Obsidian & Perak',
    'zh': '黑曜石与银',
    'ru': 'Обсидиан и серебро',
    'sw': 'Obsidiani na Fedha',
    'es': 'Obsidiana y Plata',
    'de': 'Obsidian & Silber',
    'tr': 'Obsidyen ve Gümüş',
    'hi': 'ऑब्सीडियन और चांदी',
    'ur': 'اوبسیڈین اور چاندی',
    'bn': 'অবসিডিয়ান ও রুপা',
    'fa': 'ابسیدین و نقره\u200cای',
  },
  'themeOceanTeal': {
    'en': 'Ocean Teal',
    'ar': 'أزرق محيطي',
    'fr': 'Bleu océan',
    'id': 'Teal Samudra',
    'ms': 'Teal Lautan',
    'zh': '海洋青',
    'ru': 'Океанический бирюзовый',
    'sw': 'Rangi ya Bahari ya Teal',
    'es': 'Turquesa Oceánico',
    'de': 'Ozean-Türkis',
    'tr': 'Okyanus Camgöbeği',
    'hi': 'महासागर टील',
    'ur': 'سمندری فیروزی',
    'bn': 'সমুদ্র টিল',
    'fa': 'فیروزه\u200cای اقیانوسی',
  },
  'themeBurgundyRose': {
    'en': 'Burgundy & Rose',
    'ar': 'عنابي ووردي',
    'fr': 'Bordeaux et rose',
    'id': 'Burgundi & Mawar',
    'ms': 'Burgundi & Mawar',
    'zh': '酒红与玫瑰',
    'ru': 'Бордовый и розовый',
    'sw': 'Zambarau Nyekundu na Waridi',
    'es': 'Borgoña y Rosa',
    'de': 'Burgund & Rosé',
    'tr': 'Bordo ve Gül',
    'hi': 'बरगंडी और गुलाब',
    'ur': 'برگنڈی اور گلابی',
    'bn': 'বার্গান্ডি ও গোলাপ',
    'fa': 'زرشکی و رز',
  },
  'themePearlSapphire': {
    'en': 'Pearl & Sapphire',
    'ar': 'لؤلؤي وياقوتي',
    'fr': 'Perle et saphir',
    'id': 'Mutiara & Safir',
    'ms': 'Mutiara & Nilam',
    'zh': '珍珠与蓝宝石',
    'ru': 'Жемчуг и сапфир',
    'sw': 'Lulu na Yakuti',
    'es': 'Perla y Zafiro',
    'de': 'Perle & Saphir',
    'tr': 'İnci ve Safir',
    'hi': 'मोती और नीलम',
    'ur': 'موتی اور نیلم',
    'bn': 'মুক্তা ও নীলকান্তমণি',
    'fa': 'مروارید و یاقوت کبود',
  },
  'themeBlushRosewood': {
    'en': 'Blush & Rosewood',
    'ar': 'وردي وخشب الورد',
    'fr': 'Rose poudré et bois de rose',
    'id': 'Merah Muda & Kayu Mawar',
    'ms': 'Merah Jambu & Kayu Mawar',
    'zh': '腮红与玫瑰木',
    'ru': 'Румянец и розовое дерево',
    'sw': 'Waridi Hafifu na Mti wa Waridi',
    'es': 'Rubor y Palo de Rosa',
    'de': 'Blush & Rosenholz',
    'tr': 'Allık ve Gül Ağacı',
    'hi': 'ब्लश और रोज़वुड',
    'ur': 'بلش اور روزووڈ',
    'bn': 'ব্লাশ ও রোজউড',
    'fa': 'صورتی ملایم و چوب گل سرخ',
  },
  'themeOliveLinen': {
    'en': 'Olive & Linen',
    'ar': 'زيتوني وكتاني',
    'fr': 'Olive et lin',
    'id': 'Zaitun & Linen',
    'ms': 'Zaitun & Linen',
    'zh': '橄榄与亚麻',
    'ru': 'Оливковый и льняной',
    'sw': 'Zaituni na Kitani',
    'es': 'Oliva y Lino',
    'de': 'Olive & Leinen',
    'tr': 'Zeytin ve Keten',
    'hi': 'जैतून और लिनन',
    'ur': 'زیتونی اور کتان',
    'bn': 'জলপাই ও লিনেন',
    'fa': 'زیتونی و کتانی',
  },
  'themeLavenderMist': {
    'en': 'Lavender Mist',
    'ar': 'ضباب الخزامى',
    'fr': 'Brume de lavande',
    'id': 'Kabut Lavender',
    'ms': 'Kabus Lavender',
    'zh': '薰衣草薄雾',
    'ru': 'Лавандовый туман',
    'sw': 'Ukungu wa Lavender',
    'es': 'Niebla de Lavanda',
    'de': 'Lavendelnebel',
    'tr': 'Lavanta Sisi',
    'hi': 'लैवेंडर धुंध',
    'ur': 'لیونڈر دھند',
    'bn': 'ল্যাভেন্ডার কুয়াশা',
    'fa': 'مه اسطوخودوس',
  },
  'themePetalPink': {
    'en': 'Petal Pink',
    'ar': 'وردي البتلات',
    'fr': 'Rose pétale',
    'id': 'Merah Muda Kelopak',
    'ms': 'Merah Jambu Kelopak',
    'zh': '花瓣粉',
    'ru': 'Розовый лепесток',
    'sw': 'Waridi wa Petali',
    'es': 'Rosa Pétalo',
    'de': 'Blütenrosa',
    'tr': 'Taç Yaprak Pembesi',
    'hi': 'पंखुड़ी गुलाबी',
    'ur': 'پنکھڑی گلابی',
    'bn': 'পাপড়ি গোলাপি',
    'fa': 'صورتی گلبرگ',
  },
  'themePeachBloom': {
    'en': 'Peach Bloom',
    'ar': 'خوخي مزهر',
    'fr': 'Pêche en fleur',
    'id': 'Mekar Persik',
    'ms': 'Mekar Pic',
    'zh': '蜜桃绽放',
    'ru': 'Персиковое цветение',
    'sw': 'Peachi Inayochanua',
    'es': 'Flor de Durazno',
    'de': 'Pfirsichblüte',
    'tr': 'Şeftali Çiçeği',
    'hi': 'आड़ू खिलना',
    'ur': 'آڑو کا پھول',
    'bn': 'পীচ ফুল',
    'fa': 'شکوفه هلو',
  },
  'cancel': {'en': 'Cancel', 'ar': 'إلغاء', 'fr': 'Annuler'},
  'save': {'en': 'Save', 'ar': 'حفظ', 'fr': 'Enregistrer'},
  'done': {'en': 'Done', 'ar': 'تم', 'fr': 'Terminé'},
  'edit': {'en': 'Edit', 'ar': 'تعديل', 'fr': 'Modifier'},
  'delete': {'en': 'Delete', 'ar': 'حذف', 'fr': 'Supprimer'},
  'close': {'en': 'Close', 'ar': 'إغلاق', 'fr': 'Fermer'},
  'ok': {'en': 'OK', 'ar': 'حسنًا', 'fr': 'OK'},
  'clear': {'en': 'Clear', 'ar': 'مسح', 'fr': 'Effacer'},
  'retry': {'en': 'Retry', 'ar': 'إعادة المحاولة', 'fr': 'Réessayer'},
  'tryAgain': {'en': 'Try Again', 'ar': 'حاول مرة أخرى', 'fr': 'Réessayer'},
  'viewPlans': {
    'en': 'View Plans',
    'ar': 'عرض الخطط',
    'fr': 'Voir les formules',
  },
  'continueLearning': {
    'en': 'Continue Learning',
    'ar': 'استمر في التعلم',
    'fr': 'Continuer l\'apprentissage',
  },
  'goBack': {'en': 'Go Back', 'ar': 'رجوع', 'fr': 'Retour'},
  'next': {'en': 'Next', 'ar': 'التالي', 'fr': 'Suivant'},
  'prev': {'en': 'Prev', 'ar': 'السابق', 'fr': 'Préc.'},
  'searchEllipsis': {'en': 'Search…', 'ar': 'بحث…', 'fr': 'Rechercher…'},
  'parts': {'en': 'parts', 'ar': 'جزء', 'fr': 'parties'},
  'partsLabel': {'en': 'Parts', 'ar': 'الأجزاء', 'fr': 'Parties'},
  'nPartsSuffix': {'en': '{n} parts', 'ar': '{n} جزء', 'fr': '{n} parties'},
  'locked': {'en': 'Locked', 'ar': 'مغلق', 'fr': 'Verrouillé'},
  'studied': {'en': 'Studied', 'ar': 'تمت دراسته', 'fr': 'Étudié'},
  'completed': {'en': 'Completed', 'ar': 'مكتمل', 'fr': 'Terminé'},
  'signIn': {'en': 'Sign In', 'ar': 'تسجيل الدخول', 'fr': 'Se connecter'},
  'verifyingPurchaseBody': {
    'en':
        "Verifying your purchase — this can take up to a minute. Please don't close the app.",
    'ar':
        'جارٍ التحقق من شرائك — قد يستغرق ذلك حتى دقيقة واحدة. يرجى عدم إغلاق التطبيق.',
  },
  'pendingPurchasesPlural': {
    'en':
        'You have {n} pending purchases — tap Claim to unlock access. No account required.',
    'ar':
        'لديك {n} عمليات شراء معلّقة — اضغط على مطالبة لفتح الوصول. لا حاجة لحساب.',
    'fr':
        'You have {n} pending purchases — tap Claim to unlock access. No account required.',
  },
  'pendingPurchaseSingular': {
    'en':
        'You have a pending purchase — tap Claim to unlock access. No account required.',
    'ar':
        'لديك عملية شراء معلّقة — اضغط على مطالبة لفتح الوصول. لا حاجة لحساب.',
    'fr':
        'You have a pending purchase — tap Claim to unlock access. No account required.',
  },
  'claim': {'en': 'Claim', 'ar': 'مطالبة', 'fr': 'Réclamer'},
  'offlineBannerBody': {
    'en':
        "Couldn't reach the server — showing your last saved progress. Pull down to retry.",
    'ar':
        'تعذّر الوصول إلى الخادم — يتم عرض آخر تقدّم محفوظ. اسحب للأسفل لإعادة المحاولة.',
  },

  // ── Welcome screen ───────────────────────────────────────────────────────
  'welcomeTitleLine1': {
    'en': 'Complete Seerah',
    'ar': 'السيرة الكاملة',
    'fr': 'Sîra complète',
  },
  'welcomeReturning': {
    'en': 'Sign in',
    'ar': 'تسجيل الدخول',
    'fr': 'Se connecter',
  },
  'welcomeCourseHeadline': {
    'en': '100-Part Seerah Course',
    'ar': 'دورة السيرة المكوّنة من ١٠٠ جزء',
    'fr': 'Cours de Sîra en 100 parties',
  },
  'welcomeTagline': {
    'en': 'Learn the life of the\nProphet Muhammad ﷺ\nin 100 structured parts',
    'ar': 'تعلّم سيرة\nالنبي محمد ﷺ\nفي ١٠٠ جزء منظّم',
    'fr': 'Apprenez la vie du\nProphète Muhammad ﷺ\nen 100 parties structurées',
  },
  'welcomeFormats': {
    'en': 'Watch, listen, or read',
    'ar': 'شاهد أو استمع أو اقرأ',
    'fr': 'Regarder, écouter ou lire',
  },
  'welcomeStartFree': {
    'en': 'Watch the First Revelation — Free',
    'ar': 'شاهد الوحي الأول — مجانًا',
    'fr': 'Regardez la Première Révélation — gratuitement',
  },
  'welcomeStartFull': {
    'en': 'Start Full Course',
    'ar': 'ابدأ الدورة الكاملة',
    'fr': 'Commencer le cours complet',
  },
  'welcomeTour': {
    'en': 'Welcome Tour',
    'ar': 'جولة الترحيب',
    'fr': 'Visite de bienvenue',
  },
  'welcomeAlreadyAccess': {
    'en': 'Already have access? Sign in',
    'ar': 'لديك وصول بالفعل؟ سجّل الدخول',
    'fr': 'Vous avez déjà accès ? Connectez-vous',
  },
  'welcomeRestore': {
    'en': 'Restore purchase',
    'ar': 'استرجاع الشراء',
    'fr': 'Restaurer l\'achat',
  },
  'welcomeRestoreSuccess': {
    'en': 'Purchase restored! Full access unlocked.',
    'ar': 'تم استرجاع الشراء! تم فتح الوصول الكامل.',
    'fr': 'Achat restauré ! Accès complet débloqué.',
  },
  'welcomeRestoreNone': {
    'en': 'No previous purchases found.',
    'ar': 'لم يتم العثور على عمليات شراء سابقة.',
    'fr': 'Aucun achat précédent trouvé.',
  },
  'welcomeRestoreError': {
    'en': 'Could not restore purchases. Please try again.',
    'ar': 'تعذّر استرجاع المشتريات. حاول مرة أخرى.',
    'fr': 'Impossible de restaurer les achats. Veuillez réessayer.',
  },
  'welcomeSubtext': {
    'en':
        'Video lessons, quizzes, flashcards, and progress tracking — built to help you learn step by step.',
    'ar':
        'دروس فيديو، اختبارات، بطاقات تعليمية، وتتبّع للتقدم — صُمم لمساعدتك على التعلم خطوة بخطوة.',
    'fr':
        'Leçons vidéo, quiz, flashcards et suivi de progression — pour apprendre étape par étape.',
  },
  'featureWatchListenRead': {
    'en': 'Watch, listen, or read',
    'ar': 'شاهد أو استمع أو اقرأ',
    'fr': 'Regarder, écouter ou lire',
  },
  'featureWatchListenReadDetail': {
    'en': 'Video · Audio · Reading',
    'ar': 'فيديو · صوت · قراءة',
    'fr': 'Vidéo · Audio · Lecture',
  },
  'featurePracticeReview': {
    'en': 'Practice and review',
    'ar': 'تدرّب وراجع',
    'fr': 'S\'exercer et réviser',
  },
  'featurePracticeReviewDetail': {
    'en': 'Flashcards · Quizzes · Slides',
    'ar': 'بطاقات تعليمية · اختبارات · شرائح',
    'fr': 'Flashcards · Quiz · Diapositives',
  },
  'featureTrackProgress': {
    'en': 'Track your progress',
    'ar': 'تابع تقدّمك',
    'fr': 'Suivre votre progression',
  },
  'featureTrackProgressDetail': {
    'en': 'Pick up where you left off',
    'ar': 'استمر من حيث توقفت',
    'fr': 'Reprenez où vous vous êtes arrêté',
  },

  // ── Landing / pricing screen ─────────────────────────────────────────────
  'choosePlan': {
    'en': 'Choose your plan',
    'ar': 'اختر خطتك',
    'fr': 'Choisissez votre formule',
  },
  'purchaseCancelled': {
    'en': 'Purchase cancelled.',
    'ar': 'تم إلغاء الشراء.',
    'fr': 'Achat annulé.',
  },
  'noPurchasesToRestore': {
    'en': 'No previous purchases found to restore.',
    'ar': 'لم يتم العثور على مشتريات سابقة للاسترجاع.',
    'fr': 'Aucun achat précédent à restaurer.',
  },
  'jazakAllahKhayran': {
    'en': 'JazakAllahu Khayran!',
    'ar': 'جزاك الله خيرًا!',
    'fr': 'JazakAllahu Khayran !',
  },
  'purchaseSuccessBody': {
    'en':
        'Your purchase was successful. Full access has been unlocked. May Allah bless your learning.',
    'ar': 'تم شراؤك بنجاح. تم فتح الوصول الكامل. بارك الله في تعلّمك.',
    'fr':
        'Votre achat a réussi. L\'accès complet est débloqué. Qu\'Allah bénisse votre apprentissage.',
  },
  'startLearning': {
    'en': 'Start Learning',
    'ar': 'ابدأ التعلم',
    'fr': 'Commencer à apprendre',
  },
  'whatsIncluded': {'en': "What's included", 'ar': 'ما الذي يشمله'},
  'includedVideos': {
    'en': '100 structured video lessons',
    'ar': '١٠٠ درس فيديو منظّم',
    'fr': '100 leçons vidéo structurées',
  },
  'includedNotes': {
    'en': 'Reading notes & briefings',
    'ar': 'ملاحظات قراءة وموجزات',
    'fr': 'Notes de lecture et briefings',
  },
  'includedQuizzes': {
    'en': 'Quizzes & flashcards',
    'ar': 'اختبارات وبطاقات تعليمية',
    'fr': 'Quiz et flashcards',
  },
  'includedLifetime': {
    'en': 'Cancel anytime',
    'ar': 'يمكن الإلغاء في أي وقت',
    'fr': 'Annulez à tout moment',
  },
  'includedProgress': {
    'en': 'Progress tracking',
    'ar': 'تتبّع التقدم',
    'fr': 'Suivi de progression',
  },
  'couldNotStartCheckout': {
    'en': 'Could not start checkout. Please try again.',
    'ar': 'تعذّر بدء الدفع. حاول مرة أخرى.',
    'fr': 'Impossible de démarrer le paiement. Veuillez réessayer.',
  },
  'purchaseAlreadyProcessing': {
    'en':
        'A purchase is already being processed. Please wait for it to finish.',
    'ar': 'يتم معالجة عملية شراء بالفعل. يرجى الانتظار حتى تنتهي.',
    'fr': 'Un achat est déjà en cours. Veuillez patienter.',
  },
  'noAccountRequired': {
    'en': 'No account required to purchase. Tap a plan to buy.',
    'ar': 'لا حاجة لحساب للشراء. اضغط على خطة للشراء.',
    'fr': 'Aucun compte requis pour acheter. Touchez une formule pour acheter.',
  },
  'restorePurchases': {
    'en': 'Restore Purchases',
    'ar': 'استرجاع المشتريات',
    'fr': 'Restaurer les achats',
  },
  'alreadyLearningSignIn': {
    'en': 'Already learning on another device? Sign in',
    'ar': 'تتعلّم بالفعل على جهاز آخر؟ سجّل الدخول',
    'fr': 'Vous apprenez déjà sur un autre appareil ? Connectez-vous',
  },
  'alreadyLearningPrompt': {
    'en': 'Already learning on another device?',
    'ar': 'تتعلّم بالفعل على جهاز آخر؟',
    'fr': 'Vous apprenez déjà sur un autre appareil ?',
  },
  'planMonthly': {'en': 'Monthly', 'ar': 'شهري', 'fr': 'Mensuel'},
  'planLifetime': {'en': 'Lifetime', 'ar': 'مدى الحياة', 'fr': 'À vie'},
  'mostPopular': {
    'en': 'Popular',
    'ar': 'رائج',
    'fr': 'Populaire',
    'id': 'Populer',
    'ms': 'Popular',
    'zh': '热门',
    'ru': 'Популярно',
    'sw': 'Maarufu',
    'es': 'Popular',
    'de': 'Beliebt',
    'tr': 'Popüler',
    'hi': 'लोकप्रिय',
    'ur': 'مقبول',
    'bn': 'জনপ্রিয়',
    'fa': 'محبوب',
  },
  // Lifetime plan badge. Kept in this map for every course language so the
  // other 12 don't fall through to English.
  'recommended': {
    'en': 'Keep Forever',
    'ar': 'احتفظ به للأبد',
    'fr': 'Gardez-le pour toujours',
    'id': 'Simpan Selamanya',
    'ms': 'Simpan Selamanya',
    'zh': '永久保留',
    'ru': 'Оставьте навсегда',
    'sw': 'Weka Milele',
    'es': 'Consérvalo para siempre',
    'de': 'Für immer behalten',
    'tr': 'Sonsuza Kadar Sakla',
    'hi': 'हमेशा के लिए रखें',
    'ur': 'ہمیشہ کے لیے رکھیں',
    'bn': 'চিরকালের জন্য রাখুন',
    'fa': 'برای همیشه نگه دارید',
  },
  'oneLearnerPayOnce': {
    'en': '1 learner • pay once, own forever',
    'ar': 'متعلّم واحد • دفعة واحدة، امتلاك دائم',
    'fr': '1 apprenant • payer une fois, pour toujours',
  },
  'oneLearnerCancelAnytime': {
    'en': '1 learner • cancel anytime',
    'ar': 'متعلّم واحد • إلغاء في أي وقت',
    'fr': '1 apprenant • annuler à tout moment',
  },
  'payOnce': {'en': 'pay once', 'ar': 'دفعة واحدة', 'fr': 'payer une fois'},
  'perMonth': {'en': '/month', 'ar': '/شهر', 'fr': '/mois'},
  'instantAccess': {
    'en': 'Instant access',
    'ar': 'وصول فوري',
    'fr': 'Accès immédiat',
  },
  'cancelAnytime': {
    'en': 'Cancel anytime',
    'ar': 'إلغاء في أي وقت',
    'fr': 'Annuler à tout moment',
  },
  // Trust-badge pill used instead of "cancelAnytime" next to the Lifetime
  // plan specifically — there's nothing to "cancel" on a one-time,
  // non-renewing purchase, so that wording was a leftover from when this
  // screen also offered monthly plans.
  'oneTimePayment': {
    'en': 'One-time payment',
    'ar': 'دفعة واحدة',
    'fr': 'Paiement unique',
  },
  // Button label inside the plan card — gives the purchase action an
  // unmistakable, explicit tap target instead of relying on the whole row
  // being tappable with only a small trailing chevron as the cue.
  'getFullAccess': {
    'en': 'Get Full Access',
    'ar': 'احصل على الوصول الكامل',
    'fr': 'Obtenir l\'accès complet',
  },
  // Headline the plan screens lead with — replaces the generic "Choose your
  // plan" title so the page opens on the value proposition instead of a
  // label. ﷺ is the Arabic honorific for the Prophet Muhammad.
  // All 9 entries below are hand-translated for all 15 supported course
  // languages (see kCourseLangOptions in course_langs.dart) rather than
  // left to the auto-translation fallback in t(): these are brand-new
  // strings (or, for planScreenSubtitle, a changed English source string)
  // that cannot already exist in the generated assets/i18n/*.json phrase
  // packs, which only translate English text that existed at generation
  // time. Without an explicit entry here, t() would silently render these
  // in English for every language below except ar/fr.
  'planHeadline': {
    'en': "Learn the Prophet's ﷺ life, in order.",
    'ar': 'تعرّف على سيرة النبي ﷺ بالترتيب.',
    'fr': "Découvrez la vie du Prophète ﷺ, dans l'ordre.",
    'id': 'Pelajari kehidupan Nabi ﷺ secara berurutan.',
    'ms': 'Pelajari kehidupan Nabi ﷺ secara tersusun.',
    'zh': '按顺序学习先知ﷺ的生平。',
    'ru': 'Изучайте жизнь Пророка ﷺ по порядку.',
    'sw': 'Jifunze maisha ya Mtume ﷺ kwa mpangilio.',
    'es': 'Aprende la vida del Profeta ﷺ en orden.',
    'de': 'Lerne das Leben des Propheten ﷺ in der richtigen Reihenfolge.',
    'tr': 'Peygamberimizin ﷺ hayatını sırasıyla öğrenin.',
    'hi': 'पैगंबर ﷺ के जीवन को क्रम से सीखें।',
    'ur': 'نبی ﷺ کی زندگی کو ترتیب سے سیکھیں۔',
    'bn': 'নবী ﷺ-এর জীবন ক্রমানুসারে শিখুন।',
    'fa': 'زندگی پیامبر ﷺ را به ترتیب بیاموزید.',
  },
  // Short value-proposition line shown under [planHeadline] so the page
  // leads with what the learner gets, not straight into the plan rows.
  'planScreenSubtitle': {
    'en': 'The complete 100-part Seerah course',
    'ar': 'دورة السيرة الكاملة المكوّنة من ١٠٠ جزء',
    'fr': 'Le cours complet de la Sira en 100 parties',
    'id': 'Kursus Seerah lengkap, 100 bagian',
    'ms': 'Kursus Seerah lengkap, 100 bahagian',
    'zh': '完整的100集先知传记课程',
    'ru': 'Полный курс Сиры из 100 частей',
    'sw': 'Kozi kamili ya Seerah ya sehemu 100',
    'es': 'El curso completo de la Seerah en 100 partes',
    'de': 'Der komplette Seerah-Kurs mit 100 Teilen',
    'tr': '100 bölümden oluşan eksiksiz Siyer kursu',
    'hi': 'संपूर्ण 100-भागों वाला सीरह कोर्स',
    'ur': 'مکمل 100 حصوں پر مشتمل سیرت کورس',
    'bn': 'সম্পূর্ণ ১০০-পর্বের সীরাহ কোর্স',
    'fa': 'دوره کامل سیره در ۱۰۰ بخش',
  },
  // Three compact benefit chips shown above the plan rows — the redesigned
  // page states what the learner gets before the price, rather than after.
  'benefitVideos': {
    'en': 'Video lessons & visual summaries',
    'ar': 'دروس فيديو وملخصات مرئية',
    'fr': 'Leçons vidéo et résumés visuels',
    'id': 'Pelajaran video & ringkasan visual',
    'ms': 'Pelajaran video & ringkasan visual',
    'zh': '视频课程与图文摘要',
    'ru': 'Видеоуроки и наглядные сводки',
    'sw': 'Masomo ya video na muhtasari wa picha',
    'es': 'Lecciones en video y resúmenes visuales',
    'de': 'Videolektionen & visuelle Zusammenfassungen',
    'tr': 'Video dersler ve görsel özetler',
    'hi': 'वीडियो पाठ और विज़ुअल सारांश',
    'ur': 'ویڈیو اسباق اور تصویری خلاصے',
    'bn': 'ভিডিও পাঠ এবং ভিজ্যুয়াল সারসংক্ষেপ',
    'fa': 'درس‌های ویدیویی و خلاصه‌های تصویری',
  },
  'benefitFlashcards': {
    'en': 'Flashcards & quizzes',
    'ar': 'بطاقات تعليمية واختبارات',
    'fr': 'Flashcards et quiz',
    'id': 'Kartu hafalan & kuis',
    'ms': 'Kad imbas & kuiz',
    'zh': '闪卡与测验',
    'ru': 'Карточки и тесты',
    'sw': 'Kadi za kukariri na maswali',
    'es': 'Tarjetas didácticas y cuestionarios',
    'de': 'Lernkarten & Quizze',
    'tr': 'Bilgi kartları ve testler',
    'hi': 'फ्लैशकार्ड और क्विज़',
    'ur': 'فلیش کارڈز اور کوئزز',
    'bn': 'ফ্ল্যাশকার্ড এবং কুইজ',
    'fa': 'فلش‌کارت‌ها و آزمون‌ها',
  },
  'benefit15Languages': {
    'en': '15 languages',
    'ar': '١٥ لغة',
    'fr': '15 langues',
    'id': '15 bahasa',
    'ms': '15 bahasa',
    'zh': '15种语言',
    'ru': '15 языков',
    'sw': 'Lugha 15',
    'es': '15 idiomas',
    'de': '15 Sprachen',
    'tr': '15 dil',
    'hi': '15 भाषाएं',
    'ur': '15 زبانیں',
    'bn': '১৫টি ভাষা',
    'fa': '۱۵ زبان',
  },
  // Caption under the compact Lifetime plan row specifically — kept off the
  // Monthly row, which uses the existing [cancelAnytime] string instead, so
  // each plan's own promise isn't implied to apply to both.
  'lifetimeAccessCaption': {
    'en': 'Lifetime access',
    'ar': 'وصول مدى الحياة',
    'fr': 'Accès à vie',
    'id': 'Akses selamanya',
    'ms': 'Akses sepanjang hayat',
    'zh': '终身访问',
    'ru': 'Доступ навсегда',
    'sw': 'Ufikiaji wa maisha yote',
    'es': 'Acceso de por vida',
    'de': 'Lebenslanger Zugang',
    'tr': 'Ömür boyu erişim',
    'hi': 'जीवनभर एक्सेस',
    'ur': 'تاحیات رسائی',
    'bn': 'লাইফটাইম অ্যাক্সেস',
    'fa': 'دسترسی مادام‌العمر',
  },
  // Suffix appended directly after the store-formatted Lifetime price, e.g.
  // "$48.99 once" — mirrors how [perMonth] suffixes the Monthly price.
  'onceSuffix': {
    'en': 'once',
    'ar': 'دفعة واحدة',
    'fr': 'une fois',
    'id': 'sekali',
    'ms': 'sekali',
    'zh': '一次性',
    'ru': 'единоразово',
    'sw': 'mara moja',
    'es': 'pago único',
    'de': 'einmalig',
    'tr': 'tek seferlik',
    'hi': 'एकमुश्त',
    'ur': 'یک بار',
    'bn': 'একবার',
    'fa': 'یک‌بار',
  },
  // Single shared CTA button below the two compact plan rows — its label
  // switches with whichever row is currently selected.
  'getLifetimeAccessCta': {
    'en': 'Get Lifetime Access',
    'ar': 'احصل على الوصول مدى الحياة',
    'fr': "Obtenir l'accès à vie",
    'id': 'Dapatkan Akses Selamanya',
    'ms': 'Dapatkan Akses Sepanjang Hayat',
    'zh': '获取终身访问权限',
    'ru': 'Получить доступ навсегда',
    'sw': 'Pata Ufikiaji wa Maisha Yote',
    'es': 'Obtener acceso de por vida',
    'de': 'Lebenslangen Zugang erhalten',
    'tr': 'Ömür Boyu Erişim Al',
    'hi': 'लाइफटाइम एक्सेस प्राप्त करें',
    'ur': 'تاحیات رسائی حاصل کریں',
    'bn': 'লাইফটাইম অ্যাক্সেস নিন',
    'fa': 'دریافت دسترسی مادام‌العمر',
  },
  'subscribeMonthlyCta': {
    'en': 'Subscribe Monthly',
    'ar': 'اشترك شهريًا',
    'fr': "S'abonner mensuellement",
    'id': 'Berlangganan Bulanan',
    'ms': 'Melanggan Bulanan',
    'zh': '按月订阅',
    'ru': 'Оформить подписку помесячно',
    'sw': 'Jisajili kwa Mwezi',
    'es': 'Suscribirse mensualmente',
    'de': 'Monatlich abonnieren',
    'tr': 'Aylık Abone Ol',
    'hi': 'मासिक सब्सक्राइब करें',
    'ur': 'ماہانہ سبسکرائب کریں',
    'bn': 'মাসিক সাবস্ক্রাইব করুন',
    'fa': 'اشتراک ماهانه',
  },
  'watchPart1': {
    'en': 'Watch the First Revelation',
    'ar': 'شاهد الوحي الأول',
    'fr': 'Regarder la Première Révélation',
  },
  'part1NoAccountNeeded': {
    'en': 'The First Revelation · No account needed',
    'ar': 'الوحي الأول · لا حاجة لحساب',
    'fr': 'La Première Révélation · Aucun compte requis',
  },
  'part1AlwaysFree': {
    'en': 'The First Revelation — Always Free',
    'ar': 'الوحي الأول — مجاني دائمًا',
    'fr': 'La Première Révélation — Toujours gratuite',
  },
  'chooseYourPlan': {
    'en': 'Choose Your Plan',
    'ar': 'اختر خطتك',
    'fr': 'Choisissez votre formule',
  },
  'youHaveFullAccess': {
    'en': 'You have full access to the course',
    'ar': 'لديك وصول كامل إلى الدورة',
    'fr': 'You have full access to the course',
  },
  'couldNotRestore': {
    'en': 'Could not restore. Please try again.',
    'ar': 'تعذّر الاسترجاع. حاول مرة أخرى.',
    'fr': 'Could not restore. Please try again.',
  },
  'refundInstantCancel': {
    'en': '{refund}  ·  Instant access  ·  One-time payment',
    'ar': '{refund}  ·  وصول فوري  ·  دفعة واحدة',
    'fr': '{refund}  ·  Instant access  ·  One-time payment',
  },
  'included100Videos': {
    'en': '100 structured video lessons',
    'ar': '١٠٠ درس فيديو منظّم',
    'fr': '100 structured video lessons',
  },
  'includedReadingNotes': {
    'en': 'Reading notes & briefings',
    'ar': 'ملاحظات قرائية وموجزات',
    'fr': 'Reading notes & briefings',
  },
  'includedQuizzesFlashcards': {
    'en': 'Quizzes & flashcards',
    'ar': 'اختبارات وبطاقات تعليمية',
    'fr': 'Quizzes & flashcards',
  },
  'includedProgress8Eras': {
    'en': 'Progress tracking across all 8 eras',
    'ar': 'تتبّع التقدم عبر جميع العصور الثمانية',
    'fr': 'Progress tracking across all 8 eras',
  },
  'includedSlidesMindmaps': {
    'en': 'Slides, mindmaps, and infographics',
    'ar': 'شرائح وإنفوغرافيك',
    'fr': 'Diapositives et infographies',
  },
  'includedLifetimeOption': {
    'en': 'Lifetime access option available',
    'ar': 'خيار الوصول مدى الحياة متوفر',
    'fr': 'Lifetime access option available',
  },
  'includedCancelAnytime': {
    'en': 'Cancel anytime, no lock-in',
    'ar': 'ألغِ في أي وقت، بلا التزام',
    'fr': 'Annulez à tout moment, sans engagement',
  },
  'monthlyVsLifetime': {
    'en': 'Monthly vs lifetime',
    'ar': 'شهري مقابل مدى الحياة',
    'fr': 'Monthly vs lifetime',
  },
  'lowerUpfrontCost': {
    'en': 'Lower upfront cost',
    'ar': 'تكلفة أولية أقل',
    'fr': 'Lower upfront cost',
  },
  'cancelFromStoreAccount': {
    'en': 'Cancel anytime from your store account',
    'ar': 'إلغاء في أي وقت من حساب متجرك',
    'fr': 'Cancel anytime from your store account',
  },
  'payOnceKeepForever': {
    'en': 'Pay once, keep access forever',
    'ar': 'ادفع مرة واحدة واحتفظ بالوصول للأبد',
    'fr': 'Pay once, keep access forever',
  },
  'oneTime': {'en': 'one-time', 'ar': 'دفعة واحدة', 'fr': 'one-time'},
  'only': {
    'en': 'Only',
    'ar': 'فقط',
    'fr': 'Seulement',
    'id': 'Hanya',
    'ms': 'Hanya',
    'zh': '只要',
    'ru': 'Всего',
    'sw': 'Tu',
    'es': 'Solo',
    'de': 'Nur',
    'tr': 'Sadece',
    'hi': 'सिर्फ़',
    'ur': 'صرف',
    'bn': 'মাত্র',
    'fa': 'فقط',
  },
  'bestLongTermValue': {
    'en': 'Best long-term value if you plan to study for years',
    'ar': 'أفضل قيمة على المدى الطويل إن كنت تخطط للدراسة لسنوات',
    'fr': 'Best long-term value if you plan to study for years',
  },
  'wantToPreviewFirst': {
    'en': 'Want to preview first?',
    'ar': 'تريد معاينة أولًا؟',
    'fr': 'Want to preview first?',
  },
  'watchPart1FreeNoPurchase': {
    'en': 'Watch the First Revelation — Free. No purchase needed',
    'ar': 'شاهد الوحي الأول — مجانًا. لا حاجة للشراء',
    'fr': 'Regardez la Première Révélation — gratuitement. Aucun achat requis',
  },
  'pricingQuestions': {
    'en': 'Pricing questions',
    'ar': 'أسئلة حول التسعير',
    'fr': 'Pricing questions',
  },
  'faqWhatIncludedQ': {
    'en': 'What is included?',
    'ar': 'ما الذي يشمله الاشتراك؟',
    'fr': 'What is included?',
  },
  'faqWhatIncludedA': {
    'en':
        'Every plan includes the full 100-part Seerah course with video lessons, readings, quizzes, flashcards, summaries, mind maps, and progress tracking.',
    'ar':
        'تشمل كل خطة دورة السيرة الكاملة المكوّنة من ١٠٠ جزء مع دروس فيديو وقراءات واختبارات وبطاقات تعليمية وملخصات وخرائط ذهنية وتتبّع للتقدم.',
    'fr':
        'Every plan includes the full 100-part Seerah course with video lessons, readings, quizzes, flashcards, summaries, mind maps, and progress tracking.',
  },
  'faqCancelAnytimeQ': {
    'en': 'Can I cancel anytime?',
    'ar': 'هل يمكنني الإلغاء في أي وقت؟',
    'fr': 'Can I cancel anytime?',
  },
  'faqCancelAnytimeA': {
    'en':
        'Existing monthly subscriptions can still be canceled anytime from your App Store or Google Play settings. New purchases are lifetime only.',
    'ar':
        'لا يزال بإمكانك إلغاء الاشتراكات الشهرية الحالية في أي وقت من إعدادات متجر آبل أو جوجل بلاي. المشتريات الجديدة مدى الحياة فقط.',
    'fr':
        'Existing monthly subscriptions can still be canceled anytime from your App Store or Google Play settings. New purchases are lifetime only.',
  },
  'faqRefundGuaranteeQ': {
    'en': 'Is there a refund guarantee?',
    'ar': 'هل هناك ضمان استرجاع الأموال؟',
    'fr': 'Is there a refund guarantee?',
  },
  'faqPart1FreeQ': {
    'en': 'Is there a free preview?',
    'ar': 'هل هناك معاينة مجانية؟',
    'fr': 'Y a-t-il un aperçu gratuit ?',
  },
  'faqPart1FreeA': {
    'en':
        'Yes. The First Revelation is completely free with no account required. Watch it before choosing a plan.',
    'ar':
        'نعم. الوحي الأول مجاني تمامًا ولا يتطلب حسابًا. شاهده قبل اختيار خطة.',
    'fr':
        'Oui. La Première Révélation est entièrement gratuite, sans compte requis. Regardez-la avant de choisir un plan.',
  },
  'faqMonthlyVsLifetimeQ': {
    'en': "What's the difference between monthly and lifetime?",
    'ar': 'ما الفرق بين الخطة الشهرية والخطة مدى الحياة؟',
  },
  'faqMonthlyVsLifetimeA': {
    'en':
        'New purchases are lifetime only — pay once, access forever. Existing monthly subscribers keep their plan until they cancel or upgrade.',
    'ar':
        'المشتريات الجديدة مدى الحياة فقط — دفعة واحدة، وصول للأبد. مشتركو الخطط الشهرية الحاليون يحتفظون بخطتهم حتى الإلغاء أو الترقية.',
    'fr':
        'Les nouveaux achats sont à vie uniquement — un paiement, un accès pour toujours. Les abonnés mensuels existants gardent leur formule jusqu’à l’annulation ou le passage à vie.',
  },
  'checkConnectionRetrySupport': {
    'en':
        'Check your internet connection, then tap Retry. If this keeps happening, contact support@themuslimman.com.',
    'ar':
        'تحقق من اتصالك بالإنترنت، ثم اضغط إعادة المحاولة. إذا استمرت المشكلة، تواصل مع support@themuslimman.com.',
    'fr':
        'Check your internet connection, then tap Retry. If this keeps happening, contact support@themuslimman.com.',
  },
  'videoPlaybackError': {
    'en': 'Video playback error. Please check your connection and try again.',
    'ar': 'خطأ في تشغيل الفيديو. تحقق من اتصالك وحاول مرة أخرى.',
    'fr': 'Video playback error. Please check your connection and try again.',
  },
  'checkConnectionRetry': {
    'en':
        'Check your internet connection, then tap Retry. If this keeps happening, contact support@themuslimman.com.',
    'ar':
        'تحقق من اتصالك بالإنترنت، ثم اضغط على إعادة المحاولة. إذا استمرت المشكلة، تواصل مع support@themuslimman.com.',
    'fr':
        'Check your internet connection, then tap Retry. If this keeps happening, contact support@themuslimman.com.',
  },

  // ── Login / Signup ───────────────────────────────────────────────────────
  'signInToSeerah': {
    'en': 'Sign in to Seerah',
    'ar': 'سجّل الدخول إلى السيرة',
    'fr': 'Sign in to Seerah',
  },
  'signInLinkPurchase': {
    'en':
        'Sign in or create a free account to link your Seerah purchase and access the course on the app and website.',
    'ar':
        'سجّل الدخول أو أنشئ حسابًا مجانيًا لربط شراء السيرة والوصول إلى الدورة في التطبيق وعلى الموقع.',
    'fr':
        'Connectez-vous ou créez un compte gratuit pour lier votre achat Seerah et accéder au cours dans l\'application et sur le site.',
    'id':
        'Masuk atau buat akun gratis untuk menautkan pembelian Seerah Anda dan mengakses kursus di aplikasi dan situs web.',
    'ms':
        'Log masuk atau cipta akaun percuma untuk menghubungkan pembelian Seerah anda dan mengakses kursus di aplikasi dan laman web.',
    'zh': '登录或创建免费账户，以关联您的 Seerah 购买，并在应用和网站上访问课程。',
    'ru':
        'Войдите или создайте бесплатную учётную запись, чтобы привязать покупку Seerah и открыть курс в приложении и на сайте.',
    'sw':
        'Ingia au unda akaunti ya bure ili kuunganisha ununuzi wako wa Seerah na kufikia kozi kwenye programu na tovuti.',
    'es':
        'Inicia sesión o crea una cuenta gratuita para vincular tu compra de Seerah y acceder al curso en la aplicación y en el sitio web.',
    'de':
        'Melde dich an oder erstelle ein kostenloses Konto, um deinen Seerah-Kauf zu verknüpfen und den Kurs in der App und auf der Website zu öffnen.',
    'tr':
        'Giriş yapın veya ücretsiz bir hesap oluşturun; Seerah satın alımınızı bağlayın ve kursa uygulamada ve web sitesinde erişin.',
    'hi':
        'साइन इन करें या एक मुफ़्त खाता बनाएँ, ताकि अपनी Seerah खरीदारी जोड़ सकें और ऐप व वेबसाइट पर कोर्स खोल सकें।',
    'ur':
        'سائن ان کریں یا مفت اکاؤنٹ بنائیں تاکہ اپنی سیرۃ کی خریداری منسلک کریں اور کورس ایپ اور ویب سائٹ پر کھول سکیں۔',
    'bn':
        'সাইন ইন করুন বা একটি বিনামূল্যের অ্যাকাউন্ট তৈরি করুন, যাতে আপনার সিরাহ কেনাকাটা যুক্ত হয় এবং অ্যাপ ও ওয়েবসাইটে কোর্স খুলতে পারেন।',
    'fa':
        'وارد شوید یا یک حساب رایگان بسازید تا خرید سیره را پیوند دهید و به دوره در برنامه و وب‌سایت دسترسی داشته باشید.',
  },
  'email': {'en': 'Email', 'ar': 'البريد الإلكتروني', 'fr': 'Email'},
  'password': {'en': 'Password', 'ar': 'كلمة المرور', 'fr': 'Password'},
  'enterValidEmail': {
    'en': 'Enter a valid email',
    'ar': 'أدخل بريدًا إلكترونيًا صحيحًا',
    'fr': 'Enter a valid email',
  },
  'passwordMinChars': {
    'en': 'Password must be at least 8 characters',
    'ar': 'يجب أن تتكون كلمة المرور من ٨ أحرف على الأقل',
    'fr': 'Password must be at least 8 characters',
  },
  'forgotPassword': {
    'en': 'Forgot password?',
    'ar': 'نسيت كلمة المرور؟',
    'fr': 'Forgot password?',
  },
  'purchaseOnThisDevice': {
    'en': 'Purchase on this device',
    'ar': 'الشراء على هذا الجهاز',
    'fr': 'Achat sur cet appareil',
    'id': 'Pembelian di perangkat ini',
    'ms': 'Pembelian pada peranti ini',
    'zh': '此设备上的购买',
    'ru': 'Покупка на этом устройстве',
    'sw': 'Ununuzi kwenye kifaa hiki',
    'es': 'Compra en este dispositivo',
    'de': 'Kauf auf diesem Gerät',
    'tr': 'Bu cihazdaki satın alım',
    'hi': 'इस डिवाइस पर खरीदारी',
    'ur': 'اس ڈیوائس پر خریداری',
    'bn': 'এই ডিভাইসে কেনাকাটা',
    'fa': 'خرید روی این دستگاه',
  },
  'guestHasAccessWarning': {
    'en':
        'This device already has course access. Create a free account to keep it on this purchase, or sign in and we will link the verified purchase to that account for the app and the website.',
    'ar':
        'هذا الجهاز يملك وصولًا للدورة بالفعل. أنشئ حسابًا مجانيًا للإبقاء عليه مع هذا الشراء، أو سجّل الدخول وسنربط الشراء الموثّق بذلك الحساب للتطبيق والموقع.',
    'fr':
        'Cet appareil a déjà accès au cours. Créez un compte gratuit pour le conserver avec cet achat, ou connectez-vous et nous lierons l\'achat vérifié à ce compte pour l\'application et le site.',
    'id':
        'Perangkat ini sudah memiliki akses kursus. Buat akun gratis untuk menyimpannya pada pembelian ini, atau masuk dan kami akan menautkan pembelian yang terverifikasi ke akun itu untuk aplikasi dan situs web.',
    'ms':
        'Peranti ini sudah mempunyai akses kursus. Cipta akaun percuma untuk mengekalkannya pada pembelian ini, atau log masuk dan kami akan menghubungkan pembelian yang disahkan ke akaun itu untuk aplikasi dan laman web.',
    'zh': '此设备已拥有课程访问权限。创建免费账户以保留在此次购买上，或登录，我们会把已验证的购买关联到该账户，以便在应用和网站上使用。',
    'ru':
        'На этом устройстве уже есть доступ к курсу. Создайте бесплатную учётную запись, чтобы сохранить его за этой покупкой, или войдите — мы привяжем проверенную покупку к этой учётной записи для приложения и сайта.',
    'sw':
        'Kifaa hiki tayari kina ufikiaji wa kozi. Unda akaunti ya bure ili kuiweka kwenye ununuzi huu, au ingia nasi tutaunganisha ununuzi uliothibitishwa kwenye akaunti hiyo kwa programu na tovuti.',
    'es':
        'Este dispositivo ya tiene acceso al curso. Crea una cuenta gratuita para conservarlo con esta compra, o inicia sesión y vincularemos la compra verificada a esa cuenta para la aplicación y el sitio web.',
    'de':
        'Dieses Gerät hat bereits Kurszugang. Erstelle ein kostenloses Konto, um ihn bei diesem Kauf zu behalten, oder melde dich an — wir verknüpfen den geprüften Kauf mit diesem Konto für die App und die Website.',
    'tr':
        'Bu cihazda kurs erişimi zaten var. Bu satın alımda kalması için ücretsiz hesap oluşturun veya giriş yapın; doğrulanmış satın alımı uygulama ve web sitesi için o hesaba bağlarız.',
    'hi':
        'इस डिवाइस पर कोर्स की पहुँच पहले से है। इसे इस खरीदारी पर रखने के लिए मुफ़्त खाता बनाएँ, या साइन इन करें और हम सत्यापित खरीदारी को उस खाते से ऐप और वेबसाइट के लिए जोड़ देंगे।',
    'ur':
        'اس ڈیوائس پر کورس تک رسائی پہلے سے ہے۔ اسے اس خریداری پر رکھنے کے لیے مفت اکاؤنٹ بنائیں، یا سائن ان کریں اور ہم تصدیق شدہ خریداری کو اس اکاؤنٹ سے ایپ اور ویب سائٹ کے لیے جوڑ دیں گے۔',
    'bn':
        'এই ডিভাইসে ইতিমধ্যে কোর্সের অ্যাক্সেস আছে। এই কেনাকাটায় রাখতে একটি বিনামূল্যের অ্যাকাউন্ট তৈরি করুন, অথবা সাইন ইন করুন এবং আমরা যাচাই করা কেনাকাটাটি অ্যাপ ও ওয়েবসাইটের জন্য সেই অ্যাকাউন্টে যুক্ত করব।',
    'fa':
        'این دستگاه از قبل به دوره دسترسی دارد. یک حساب رایگان بسازید تا روی همین خرید بماند، یا وارد شوید تا خرید تأییدشده را برای برنامه و وب‌سایت به آن حساب پیوند دهیم.',
  },
  'createAccount': {
    'en': 'Create Account',
    'ar': 'إنشاء حساب',
    'fr': 'Create Account',
  },
  'createAccountSyncDevices': {
    'en': 'Create account to sync across devices (optional)',
    'ar': 'إنشاء حساب للمزامنة عبر الأجهزة (اختياري)',
    'fr': 'Créer un compte pour synchroniser entre appareils (facultatif)',
  },
  'viewPlansNoAccount': {
    'en': 'View plans — no account needed',
    'ar': 'عرض الخطط — لا حاجة لحساب',
    'fr': 'Voir les formules — aucun compte requis',
    'id': 'Lihat paket — akun tidak diperlukan',
    'ms': 'Lihat pelan — akaun tidak diperlukan',
    'zh': '查看方案 — 无需账户',
    'ru': 'Смотреть тарифы — аккаунт не нужен',
    'sw': 'Tazama mipango — akaunti haihitajiki',
    'es': 'Ver planes — no se necesita cuenta',
    'de': 'Tarife ansehen — kein Konto nötig',
    'tr': 'Planları gör — hesap gerekmez',
    'hi': 'प्लान देखें — खाते की ज़रूरत नहीं',
    'ur': 'منصوبے دیکھیں — اکاؤنٹ کی ضرورت نہیں',
    'bn': 'প্ল্যান দেখুন — অ্যাকাউন্ট লাগবে না',
    'fa': 'مشاهدهٔ طرح‌ها — حساب لازم نیست',
  },
  'websiteAccessPrompt': {
    'en': 'Access your course on the website too.',
    'ar': 'استخدم دورتك على الموقع أيضًا.',
    'fr': 'Accédez aussi à votre cours sur le site.',
    'id': 'Akses kursus Anda di situs web juga.',
    'ms': 'Akses kursus anda di laman web juga.',
    'zh': '也可以在网站上访问您的课程。',
    'ru': 'Откройте курс и на сайте.',
    'sw': 'Fikia kozi yako kwenye tovuti pia.',
    'es': 'Accede también a tu curso en el sitio web.',
    'de': 'Öffne deinen Kurs auch auf der Website.',
    'tr': 'Kursuna web sitesinden de eriş.',
    'hi': 'अपना कोर्स वेबसाइट पर भी खोलें।',
    'ur': 'اپنا کورس ویب سائٹ پر بھی کھولیں۔',
    'bn': 'ওয়েবসাইটেও আপনার কোর্স খুলুন।',
    'fa': 'دوره را در وب‌سایت هم ببینید.',
  },
  'notNow': {
    'en': 'Not now',
    'ar': 'ليس الآن',
    'fr': 'Pas maintenant',
    'id': 'Nanti saja',
    'ms': 'Bukan sekarang',
    'zh': '暂时不要',
    'ru': 'Не сейчас',
    'sw': 'Sio sasa',
    'es': 'Ahora no',
    'de': 'Nicht jetzt',
    'tr': 'Şimdi değil',
    'hi': 'अभी नहीं',
    'ur': 'ابھی نہیں',
    'bn': 'এখন নয়',
    'fa': 'حالا نه',
  },
  'createYourAccount': {
    'en': 'Create Your Account',
    'ar': 'أنشئ حسابك',
    'fr': 'Create Your Account',
  },
  'saveYourProgress': {
    'en': 'Save Your Progress',
    'ar': 'حفظ تقدّمك',
    'fr': 'Save Your Progress',
  },
  'familyPlanConfirmedBody': {
    'en':
        'Your Family plan is confirmed. Create an account — anyone in your household can sign in with it and add their own learner profile (up to 5).',
    'ar':
        'تم تأكيد خطتك العائلية. أنشئ حسابًا — يمكن لأي فرد في منزلك تسجيل الدخول به وإضافة ملفه التعليمي الخاص (حتى ٥).',
    'fr':
        'Your Family plan is confirmed. Create an account — anyone in your household can sign in with it and add their own learner profile (up to 5).',
  },
  'purchaseConfirmedCreateAccount': {
    'en':
        'Your purchase is confirmed. Create an account so you can sign in on Android, iOS, and the website.',
    'ar':
        'تم تأكيد شرائك. أنشئ حسابًا لتتمكن من تسجيل الدخول على أندرويد وآيفون والموقع.',
    'fr':
        'Your purchase is confirmed. Create an account so you can sign in on Android, iOS, and the website.',
  },
  'createAccountAnyDevice': {
    'en': 'Create an account to access your course from any device.',
    'ar': 'أنشئ حسابًا للوصول إلى دورتك من أي جهاز.',
    'fr': 'Create an account to access your course from any device.',
  },
  'fullName': {'en': 'Full Name', 'ar': 'الاسم الكامل', 'fr': 'Full Name'},
  'enterYourName': {
    'en': 'Enter your name',
    'ar': 'أدخل اسمك',
    'fr': 'Enter your name',
  },
  'signInInstead': {
    'en': 'Sign In Instead',
    'ar': 'سجّل الدخول بدلًا من ذلك',
    'fr': 'Sign In Instead',
  },
  'skipForNow': {'en': 'Skip for now', 'ar': 'تخطّ الآن', 'fr': 'Skip for now'},
  'alreadyHaveAccount': {
    'en': 'Already have an account?',
    'ar': 'لديك حساب بالفعل؟',
    'fr': 'Already have an account?',
  },
  'signInLower': {'en': 'Sign in', 'ar': 'سجّل الدخول', 'fr': 'Sign in'},
  'agreeTermsPrefix': {
    'en':
        'By continuing you agree to our Terms of Use (EULA) and Privacy Policy.',
    'ar': 'بالمواصلة، فإنك توافق على شروط الاستخدام وسياسة الخصوصية.',
    'fr':
        'By continuing you agree to our Terms of Use (EULA) and Privacy Policy.',
  },
  'byContinuingYouAgreeToOur': {
    'en': 'By continuing you agree to our ',
    'ar': 'بالمواصلة، فإنك توافق على ',
    'fr': 'By continuing you agree to our ',
  },
  'andConnector': {'en': ' and ', 'ar': ' و ', 'fr': ' and '},
  'termsOfUse': {
    'en': 'Terms of Use (EULA)',
    'ar': 'شروط الاستخدام',
    'fr': 'Terms of Use (EULA)',
  },
  'privacyPolicy': {
    'en': 'Privacy Policy',
    'ar': 'سياسة الخصوصية',
    'fr': 'Privacy Policy',
  },
  'couldntSendVerification': {
    'en': "Couldn't send verification email",
    'ar': 'تعذّر إرسال بريد التحقق',
  },
  'checkYourEmail': {
    'en': 'Check your email',
    'ar': 'تحقق من بريدك الإلكتروني',
    'fr': 'Check your email',
  },
  'gotIt': {'en': 'Got it', 'ar': 'حسنًا', 'fr': 'Got it'},
  'verifyEmailFailedBody': {
    'en':
        "Your account was created, but we couldn't send a verification email to {email} right now. The First Revelation is free to explore right away, and if you purchase a plan we'll verify your email automatically — otherwise, use \"Resend Email\" from your profile once you're signed in.",
    'ar':
        'تم إنشاء حسابك، ولكن تعذّر إرسال بريد التحقق إلى {email} الآن. الوحي الأول مجاني للاستكشاف فورًا، وإذا اشتريت خطة سنتحقق من بريدك تلقائيًا — وإلا، استخدم "إعادة إرسال البريد" من ملفك الشخصي بعد تسجيل الدخول.',
  },
  'verifyEmailSentBody': {
    'en':
        "We've sent a verification link to {email}. The First Revelation is free to explore right away. If you purchase a plan before verifying, we'll verify your email for you automatically — otherwise, click the link so you can also sign in from other devices.",
    'ar':
        'أرسلنا رابط تحقق إلى {email}. الوحي الأول مجاني للاستكشاف فورًا. إذا اشتريت خطة قبل التحقق، سنتحقق من بريدك تلقائيًا — وإلا، اضغط على الرابط لتتمكن من تسجيل الدخول من أجهزة أخرى أيضًا.',
  },
  'showPassword': {
    'en': 'Show password',
    'ar': 'إظهار كلمة المرور',
    'fr': 'Show password',
  },
  'hidePassword': {
    'en': 'Hide password',
    'ar': 'إخفاء كلمة المرور',
    'fr': 'Hide password',
  },
  'forgotPasswordTitle': {
    'en': 'Forgot Password',
    'ar': 'نسيت كلمة المرور',
    'fr': 'Forgot Password',
  },
  'forgotPasswordPrompt': {
    'en': "Enter your email and we'll send you a reset link",
    'ar': 'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة التعيين',
    'fr': 'Entrez votre e-mail et nous vous enverrons un lien',
  },
  'sendResetLink': {
    'en': 'Send Reset Link',
    'ar': 'إرسال رابط إعادة التعيين',
    'fr': 'Envoyer le lien',
  },
  'resetLinkSent': {
    'en':
        "If an account exists with this email, you'll receive a link to reset your password.",
    'ar':
        'إذا كان هناك حساب بهذا البريد، ستصلك رسالة فيها رابط لإعادة تعيين كلمة المرور.',
    'fr':
        'Si un compte existe avec cet e-mail, vous recevrez un lien pour réinitialiser votre mot de passe.',
  },
  'resetLinkHint': {
    'en': 'Check your spam folder, and make sure the email is correct.',
    'ar': 'تحقق من مجلد الرسائل غير المرغوب فيها، وتأكد من صحة البريد.',
    'fr': 'Vérifiez les indésirables et que l\'e-mail est correct.',
  },
  'backToSignIn': {
    'en': 'Back to Sign In',
    'ar': 'العودة لتسجيل الدخول',
    'fr': 'Retour à la connexion',
  },
  'resetEmailFailed': {
    'en': 'Could not send the reset email. Please try again.',
    'ar': 'تعذر إرسال رسالة إعادة التعيين. حاول مرة أخرى.',
    'fr': 'Impossible d\'envoyer l\'e-mail. Veuillez réessayer.',
  },

  // ── Dashboard ────────────────────────────────────────────────────────────
  'profile': {'en': 'Profile', 'ar': 'الملف الشخصي', 'fr': 'Profil'},
  'assalamAlaykum': {
    'en': 'As-salamu alaykum,',
    'ar': 'السلام عليكم،',
    'fr': 'As-salamu alaykum,',
  },
  'student': {'en': 'Student', 'ar': 'طالب', 'fr': 'Student'},
  'dashboardIntro': {
    'en': 'Continue your journey through the life of the Prophet ﷺ.',
    'ar': 'استمر في رحلتك عبر سيرة النبي ﷺ.',
    'fr': 'Continue your journey through the life of the Prophet ﷺ.',
  },
  'dashboardFreeIntro': {
    'en': 'Part 15, The First Revelation, is free — begin the Seerah today.',
    'ar': 'الجزء ١٥، الوحي الأول، مجاني — ابدأ السيرة النبوية اليوم.',
    'fr':
        'La partie 15, la Première Révélation, est gratuite — commencez la Sîra dès aujourd\'hui.',
  },
  'freePartStartDescription': {
    'en':
        'Begin with the First Revelation — the night in Cave Hira — then follow the Seerah as one connected story.',
    'ar': 'ابدأ بالوحي الأول في غار حراء، ثم تابع السيرة النبوية كقصة متكاملة.',
    'fr':
        'Commencez par la Première Révélation, la nuit dans la grotte de Hira, puis suivez la Sîra comme un récit continu.',
  },
  'fullAccess': {'en': 'Full Access', 'ar': 'وصول كامل', 'fr': 'Full Access'},
  'eras': {'en': 'Eras', 'ar': 'العصور', 'fr': 'Eras'},
  'resources': {'en': 'Resources', 'ar': 'الموارد', 'fr': 'Resources'},
  'reference': {'en': 'Reference', 'ar': 'المراجع', 'fr': 'Reference'},
  'references': {
    'en': 'References',
    'ar': 'المراجع',
    'fr': 'Références',
    'es': 'Referencias',
    'de': 'Quellen',
    'tr': 'Kaynaklar',
    'ur': 'حوالہ جات',
    'id': 'Referensi',
    'ms': 'Rujukan',
    'hi': 'संदर्भ',
    'bn': 'তথ্যসূত্র',
    'fa': 'منابع',
    'ru': 'Источники',
    'zh': '参考资料',
    'sw': 'Marejeleo',
  },
  'freeSample': {
    'en': 'Free sample',
    'ar': 'عينة مجانية',
    'fr': 'Échantillon gratuit',
    'id': 'Contoh gratis',
  },
  'continueLearningTitle': {
    'en': 'Continue Learning',
    'ar': 'استمر في التعلم',
    'fr': 'Continue Learning',
  },
  'continueLabel': {'en': 'Continue', 'ar': 'استمر', 'fr': 'Continue'},
  'pickUpWhereLeftOff': {
    'en': 'Pick up where you left off',
    'ar': 'استمر من حيث توقفت',
    'fr': 'Pick up where you left off',
  },
  'startHere': {'en': 'Start here', 'ar': 'ابدأ هنا', 'fr': 'Start here'},
  'freeStartHere': {
    'en': 'Free — Start Here',
    'ar': 'مجاني — ابدأ هنا',
    'fr': 'Free — Start Here',
  },
  'resumeUnlockContinue': {
    'en': 'Resume — Unlock to Continue',
    'ar': 'استمر — افتح الوصول للمواصلة',
    'fr': 'Resume — Unlock to Continue',
  },
  'upNext': {'en': 'Up next', 'ar': 'التالي', 'fr': 'Up next'},
  'quickAccess': {
    'en': 'Quick Access',
    'ar': 'وصول سريع',
    'fr': 'Quick Access',
  },
  'lessons': {'en': 'Lessons', 'ar': 'الدروس', 'fr': 'Leçons'},
  'myProgress': {'en': 'My Progress', 'ar': 'تقدّمي', 'fr': 'My Progress'},
  'unlockAllParts': {
    'en': 'Unlock All {n} Parts',
    'ar': 'افتح جميع الأجزاء ({n})',
    'fr': 'Unlock All {n} Parts',
  },
  'unlockAllPartsBody': {
    'en':
        'Get full access to the Seerah course — videos, reading notes, flashcards, and quizzes for every part.',
    'ar':
        'احصل على وصول كامل لدورة السيرة — فيديوهات، ملاحظات قراءة، بطاقات تعليمية، واختبارات لكل جزء.',
    'fr':
        'Obtenez un accès complet au cours de la Sîra — vidéos, notes de lecture, flashcards et quiz pour chaque partie.',
  },
  'courseOverview': {
    'en': 'Course Overview',
    'ar': 'نظرة عامة على الدورة',
    'fr': 'Course Overview',
  },
  'allErasOfSeerah': {
    'en': 'All {n} eras of the Seerah',
    'ar': 'جميع عصور السيرة ({n})',
    'fr': 'All {n} eras of the Seerah',
  },

  // ── Course screen ────────────────────────────────────────────────────────
  'searchPartsEllipsis': {
    'en': 'Search parts…',
    'ar': 'ابحث عن الأجزاء…',
    'fr': 'Rechercher des parties…',
  },
  'noPartsFound': {
    'en': 'No parts found',
    'ar': 'لم يتم العثور على أجزاء',
    'fr': 'Aucune partie trouvée',
  },
  'tryDifferentSearch': {
    'en': 'Try a different search term or browse by era.',
    'ar': 'حاول استخدام كلمة بحث مختلفة أو تصفّح حسب العصر.',
    'fr': 'Essayez une autre recherche',
  },

  // ── Part hub screen ──────────────────────────────────────────────────────
  'watchPartN': {
    'en': 'Watch — Part {n}',
    'ar': 'شاهد — الجزء {n}',
    'fr': 'Watch — Part {n}',
  },
  'briefingPartN': {
    'en': 'Briefing — Part {n}',
    'ar': 'الموجز — الجزء {n}',
    'fr': 'Briefing — Part {n}',
  },
  'keyFactsPartN': {
    'en': 'Key Facts — Part {n}',
    'ar': 'أهم الحقائق — الجزء {n}',
    'fr': 'Key Facts — Part {n}',
  },
  'readPartN': {
    'en': 'Read — Part {n}',
    'ar': 'اقرأ — الجزء {n}',
    'fr': 'Read — Part {n}',
  },
  'flashcardsPartN': {
    'en': 'Flashcards — Part {n}',
    'ar': 'البطاقات التعليمية — الجزء {n}',
    'fr': 'Flashcards — Part {n}',
  },
  'quizPartN': {
    'en': 'Quiz — Part {n}',
    'ar': 'الاختبار — الجزء {n}',
    'fr': 'Quiz — Part {n}',
  },
  'slidesPartN': {
    'en': 'Slides — Part {n}',
    'ar': 'الشرائح — الجزء {n}',
    'fr': 'Slides — Part {n}',
  },
  'infographicsPartN': {
    'en': 'Infographics — Part {n}',
    'ar': 'الإنفوغرافيك — الجزء {n}',
    'fr': 'Infographics — Part {n}',
  },
  'audioPartN': {
    'en': 'Audio — Part {n}',
    'ar': 'الصوت — الجزء {n}',
    'fr': 'Audio — Part {n}',
  },
  'listenPartN': {
    'en': 'Listen — Part {n}',
    'ar': 'استمع — الجزء {n}',
    'fr': 'Listen — Part {n}',
  },
  'mindmapPartN': {
    'en': 'Mindmap — Part {n}',
    'ar': 'الخريطة الذهنية — الجزء {n}',
    'fr': 'Mindmap — Part {n}',
  },
  'partNotAvailable': {
    'en': "Part {n} isn't available right now. Please try again.",
    'ar': 'الجزء {n} غير متاح حاليًا. حاول مرة أخرى.',
  },
  'assetNotAvailableGeneric': {
    'en': "{title} isn't available right now. Please try again.",
    'ar': '{title} غير متاح حاليًا. حاول مرة أخرى.',
  },
  'notAvailable': {
    'en': 'Not available',
    'ar': 'غير متاح',
    'fr': 'Not available',
  },
  'studyMaterials': {
    'en': 'Study materials',
    'ar': 'المواد التعليمية',
    'fr': 'Study Materials',
  },
  'watch': {'en': 'Watch', 'ar': 'شاهد', 'fr': 'Watch'},
  'fullVideoLecture': {
    'en': 'Full video lecture',
    'ar': 'محاضرة فيديو كاملة',
    'fr': 'Full video lecture',
  },
  'watchCompleteLesson': {
    'en': 'Watch the complete lesson with visuals',
    'ar': 'شاهد الدرس الكامل مع الرسومات',
    'fr': 'Watch the complete lesson with visuals',
  },
  'listen': {'en': 'Listen', 'ar': 'استمع', 'fr': 'Listen'},
  'audioLesson': {'en': 'Audio lesson', 'ar': 'درس صوتي', 'fr': 'Audio lesson'},
  'read': {'en': 'Read', 'ar': 'اقرأ', 'fr': 'Read'},
  'studyNotes': {
    'en': 'Study notes',
    'ar': 'ملاحظات الدراسة',
    'fr': 'Study notes',
  },
  'slides': {'en': 'Slides', 'ar': 'الشرائح', 'fr': 'Diapositives'},
  'visuals': {
    'en': 'Visuals',
    'ar': 'المرئيات',
    'fr': 'Visuels',
    'id': 'Gambar',
    'ms': 'Visual',
    'zh': '图示',
    'ru': 'Наглядно',
    'sw': 'Picha',
    'es': 'Visuales',
    'de': 'Grafiken',
    'tr': 'Görseller',
    'hi': 'दृश्य',
    'ur': 'بصری',
    'bn': 'ভিজ্যুয়াল',
    'fa': 'تصویرها',
  },
  'visualPresentation': {
    'en': 'Visual presentation',
    'ar': 'عرض مرئي',
    'fr': 'Visual presentation',
  },
  'infographics': {
    'en': 'Infographics',
    'ar': 'الإنفوغرافيك',
    'fr': 'Infographics',
  },
  'visualSummary': {
    'en': 'Visual summary',
    'ar': 'ملخص مرئي',
    'fr': 'Visual summary',
  },
  'mindmap': {
    'en': 'Mind Map',
    'ar': 'الخريطة الذهنية',
    'fr': 'Carte mentale',
    'id': 'Peta Pikiran',
    'ms': 'Peta Minda',
    'zh': '思维导图',
    'ru': 'Карта идей',
    'sw': 'Ramani ya Mawazo',
    'es': 'Mapa mental',
    'de': 'Mindmap',
    'tr': 'Zihin Haritası',
    'hi': 'माइंड मैप',
    'ur': 'ذہنی نقشہ',
    'bn': 'মাইন্ড ম্যাপ',
    'fa': 'نقشهٔ ذهنی',
  },
  'visualOverviewConcepts': {
    'en': 'Visual overview of key concepts',
    'ar': 'نظرة مرئية على المفاهيم الأساسية',
    'fr': 'Visual overview of key concepts',
  },
  'practiceReview': {
    'en': 'Practice & Review',
    'ar': 'التدريب والمراجعة',
    'fr': 'Practice & Review',
  },
  'flashcards': {
    'en': 'Flashcards',
    'ar': 'البطاقات التعليمية',
    'fr': 'Flashcards',
  },
  'spacedRepetitionCards': {
    'en': 'Spaced-repetition cards',
    'ar': 'بطاقات التكرار المتباعد',
    'fr': 'Spaced-repetition cards',
  },
  'reviewFlipCards': {
    'en': 'Review key facts with flip cards',
    'ar': 'راجع أهم الحقائق ببطاقات القلب',
    'fr': 'Review key facts with flip cards',
  },
  'quiz': {'en': 'Quiz', 'ar': 'الاختبار', 'fr': 'Quiz'},
  'testYourKnowledge': {
    'en': 'Test your knowledge',
    'ar': 'اختبر معرفتك',
    'fr': 'Test your knowledge',
  },
  'mcqInstantFeedback': {
    'en': 'Multiple-choice questions with instant feedback',
    'ar': 'أسئلة اختيار من متعدد مع تغذية راجعة فورية',
    'fr': 'Multiple-choice questions with instant feedback',
  },
  'continueFullCourse': {
    'en': 'Continue the full {n}-part course',
    'ar': 'استمر في الدورة الكاملة المكوّنة من {n} جزءًا',
    'fr': 'Continue the full {n}-part course',
  },
  'unlockFullAccessBody': {
    'en':
        'You started the path. Unlock the full course for {only} {price}/month to continue the Seerah step by step.',
    'ar':
        'لقد بدأت الطريق. افتح الدورة الكاملة مقابل {only} {price} شهريًا لمواصلة السيرة خطوة بخطوة.',
    'fr':
        'Vous avez commencé le chemin. Débloquez le cours complet pour {only} {price}/mois afin de continuer la Sîra étape par étape.',
  },
  'unlockFullAccessBodyPlain': {
    'en':
        'You started the path. Unlock the full course with a monthly subscription to continue the Seerah step by step.',
    'ar':
        'لقد بدأت الطريق. افتح الدورة الكاملة باشتراك شهري لمواصلة السيرة خطوة بخطوة.',
    'fr':
        'Vous avez commencé le chemin. Débloquez le cours complet avec un abonnement mensuel pour continuer la Sîra étape par étape.',
  },
  'unlockFullAccess': {
    'en': 'Unlock full access',
    'ar': 'افتح الوصول الكامل',
    'fr': 'Unlock full access',
  },
  'getTheFullCourse': {
    'en': 'Get the full course',
    'ar': 'احصل على الدورة كاملة',
    'fr': 'Accéder au cours complet',
  },
  // ── Bottom nav lock dialog (Lessons/Resources/Reference/Progress gated
  // behind a plan for guests/no-access users — Home and Part 15 stay free) ──
  'lockedNavBody': {
    'en':
        'Pick a plan to unlock Lessons, Resources, Reference, and Progress — The First Revelation (Part 15) stays free either way.',
    'ar':
        'اختر خطة لفتح الدروس والموارد والمرجع والتقدم — الوحي الأول (الجزء 15) يبقى مجانيًا على أي حال.',
    'fr':
        'Choisissez une formule pour débloquer Leçons, Ressources, Référence et Progrès — La Première Révélation (Partie 15) reste gratuite.',
  },
  'partN': {'en': 'Part {n}', 'ar': 'الجزء {n}', 'fr': 'Part {n}'},
  'requiresFullAccessBody': {
    'en':
        'This part requires full access.\nUnlock all {n} parts of the Seerah course with a monthly subscription.',
    'ar':
        'يتطلب هذا الجزء وصولًا كاملًا.\nافتح جميع أجزاء دورة السيرة ({n}) باشتراك شهري.',
    'fr':
        'Cette partie nécessite un accès complet.\nDébloquez les {n} parties du cours de la Sîra avec un abonnement mensuel.',
  },
  'lifetimeAccessTitle': {
    'en': 'Lifetime access',
    'ar': 'وصول مدى الحياة',
    'fr': 'Lifetime access',
  },
  'noSubscriptionNoRenewal': {
    'en': 'No subscription. No renewal.',
    'ar': 'بلا اشتراك. بلا تجديد.',
    'fr': 'No subscription. No renewal.',
  },
  'faqIsSubscriptionQ': {
    'en': 'Is this a subscription?',
    'ar': 'هل هذا اشتراك؟',
    'fr': 'Is this a subscription?',
  },
  'faqIsSubscriptionA': {
    'en':
        'No. Lifetime access is {only} {price}. You keep access forever with no renewal.',
    'ar':
        'لا. الوصول مدى الحياة {only} {price}. تحتفظ بالوصول للأبد دون تجديد.',
    'fr':
        'Non. L’accès à vie, c’est {only} {price}. Vous conservez l’accès pour toujours, sans renouvellement.',
  },
  'faqIsSubscriptionAPlain': {
    'en':
        'Your choice — pay monthly (cancel anytime), or pay once for lifetime access with no subscription at all.',
    'ar':
        'الخيار لك — ادفع شهريًا (ألغِ في أي وقت)، أو ادفع مرة واحدة للحصول على وصول مدى الحياة بلا أي اشتراك.',
    'fr':
        'À vous de choisir — payez mensuellement (annulez à tout moment), ou payez une seule fois pour un accès à vie sans aucun abonnement.',
  },

  // ── Video tab ────────────────────────────────────────────────────────────
  'unableToLoadVideoConnection': {
    'en': 'Unable to load video.\nPlease check your connection and try again.',
    'ar': 'تعذّر تحميل الفيديو.\nتحقق من اتصالك وحاول مرة أخرى.',
    'fr': 'Unable to load video.\nPlease check your connection and try again.',
  },
  'unableToLoadVideoSub': {
    'en':
        "Unable to load video.\nMake sure you're signed in with an active subscription.",
    'ar': 'تعذّر تحميل الفيديو.\nتأكد من تسجيل الدخول باشتراك فعّال.',
  },
  'videoNotAvailableYet': {
    'en': 'Video not available for this part yet.',
    'ar': 'الفيديو غير متاح لهذا الجزء حتى الآن.',
    'fr': 'Video not available for this part yet.',
  },
  'couldNotInitVideo': {
    'en': 'Could not initialize video player.',
    'ar': 'تعذّر تهيئة مشغّل الفيديو.',
    'fr': 'Could not initialize video player.',
  },
  'videoUnavailable': {
    'en': 'Video unavailable',
    'ar': 'الفيديو غير متاح',
    'fr': 'Video unavailable',
  },

  // ── Read tab ─────────────────────────────────────────────────────────────
  'briefing': {
    'en': 'Briefing',
    'ar': 'الموجز',
    'fr': 'Notes',
    'id': 'Catatan',
  },
  'jumpToSection': {
    'en': 'Jump to section',
    'ar': 'انتقل إلى قسم',
    'fr': 'Aller à la section',
    'id': 'Lompat ke bagian',
    'ms': 'Lompat ke bahagian',
    'zh': '跳到章节',
    'ru': 'Перейти к разделу',
    'sw': 'Ruka hadi sehemu',
    'es': 'Ir a la sección',
    'de': 'Zum Abschnitt',
    'tr': 'Bölüme git',
    'hi': 'अनुभाग पर जाएँ',
    'ur': 'حصے پر جائیں',
    'bn': 'অংশে যান',
    'fa': 'برو به بخش',
  },
  'studyGuide': {
    'en': 'Study Guide',
    'ar': 'دليل الدراسة',
    'fr': 'Study Guide',
  },
  'keyFacts': {'en': 'Key Facts', 'ar': 'أهم الحقائق', 'fr': 'Key Facts'},
  'failedToLoadContent': {
    'en': 'Failed to load content',
    'ar': 'تعذّر تحميل المحتوى',
    'fr': 'Failed to load content',
  },
  'sectionNotAvailable': {
    'en': '{section} not available for this part',
    'ar': '{section} غير متاح لهذا الجزء',
    'fr': '{section} not available for this part',
  },

  // ── Flashcards tab ───────────────────────────────────────────────────────
  'flashcardsUnavailable': {
    'en': 'Flashcards unavailable',
    'ar': 'البطاقات التعليمية غير متاحة',
    'fr': 'Flashcards unavailable',
  },
  'noFlashcardsForPart': {
    'en': 'No flashcards for this part',
    'ar': 'لا توجد بطاقات تعليمية لهذا الجزء',
    'fr': 'No flashcards for this part',
  },
  'levelLabel': {'en': 'Level:', 'ar': 'المستوى:', 'fr': 'Level:'},
  'easy': {'en': 'Easy', 'ar': 'سهل', 'fr': 'Easy'},
  'medium': {'en': 'Medium', 'ar': 'متوسط', 'fr': 'Medium'},
  'hard': {'en': 'Hard', 'ar': 'صعب', 'fr': 'Hard'},
  'countCards': {'en': '{n} cards', 'ar': '{n} بطاقة', 'fr': '{n} cards'},
  'restart': {'en': 'Restart', 'ar': 'إعادة البدء', 'fr': 'Restart'},
  'question': {'en': 'QUESTION', 'ar': 'السؤال', 'fr': 'QUESTION'},
  'answer': {'en': 'ANSWER', 'ar': 'الإجابة', 'fr': 'ANSWER'},
  'tapToRevealAnswer': {
    'en': 'Tap to reveal answer',
    'ar': 'اضغط لإظهار الإجابة',
    'fr': 'Tap to reveal answer',
  },
  'flipCard': {'en': 'Flip card', 'ar': 'اقلب البطاقة', 'fr': 'Flip card'},
  'showQuestion': {
    'en': 'Show question',
    'ar': 'إظهار السؤال',
    'fr': 'Show question',
  },
  'flashcardAnswer': {
    'en': 'Flashcard answer',
    'ar': 'إجابة البطاقة',
    'fr': 'Flashcard answer',
  },
  'flashcardQuestion': {
    'en': 'Flashcard question',
    'ar': 'سؤال البطاقة',
    'fr': 'Flashcard question',
  },
  'doubleTapShowQuestion': {
    'en': 'Double tap to show question',
    'ar': 'اضغط مرتين لإظهار السؤال',
    'fr': 'Double tap to show question',
  },
  'doubleTapRevealAnswer': {
    'en': 'Double tap to reveal answer',
    'ar': 'اضغط مرتين لإظهار الإجابة',
    'fr': 'Double tap to reveal answer',
  },

  // ── Quiz tab ─────────────────────────────────────────────────────────────
  'quizUnavailable': {
    'en': 'Quiz unavailable',
    'ar': 'الاختبار غير متاح',
    'fr': 'Quiz unavailable',
  },
  'noQuizForPartYet': {
    'en': 'No quiz for this part yet',
    'ar': 'لا يوجد اختبار لهذا الجزء حتى الآن',
    'fr': 'No quiz for this part yet',
  },
  'questionXofY': {
    'en': 'Question {x} of {y}',
    'ar': 'السؤال {x} من {y}',
    'fr': 'Question {x} of {y}',
  },
  'scoreLabel': {'en': 'Score: {n}', 'ar': 'النتيجة: {n}', 'fr': 'Score: {n}'},
  'nextQuestion': {
    'en': 'Next Question',
    'ar': 'السؤال التالي',
    'fr': 'Next Question',
  },
  'seeResults': {'en': 'See Results', 'ar': 'عرض النتائج', 'fr': 'See Results'},
  'submitAnswer': {
    'en': 'Submit Answer',
    'ar': 'إرسال الإجابة',
    'fr': 'Submit Answer',
  },
  'wellDone': {'en': 'Well done!', 'ar': 'أحسنت!', 'fr': 'Well done!'},
  'keepGoing': {'en': 'Keep going!', 'ar': 'واصل التقدم!', 'fr': 'Keep going!'},
  'scoreOutOfCorrect': {
    'en': '{score} out of {total} correct',
    'ar': '{score} من {total} صحيحة',
    'fr': '{score} out of {total} correct',
  },
  'passedWithPct': {
    'en': 'You passed with {pct}%',
    'ar': 'لقد نجحت بنسبة {pct}٪',
    'fr': 'You passed with {pct}%',
  },
  'need80ToPass': {
    'en': 'Need 80% to pass — try again!',
    'ar': 'تحتاج إلى ٨٠٪ للنجاح — حاول مرة أخرى!',
    'fr': 'Need 80% to pass — try again!',
  },

  // ── Slides tab ───────────────────────────────────────────────────────────
  'slidesUnavailable': {
    'en': 'Slides unavailable',
    'ar': 'الشرائح غير متاحة',
    'fr': 'Slides unavailable',
  },
  'noSlidesForDeck': {
    'en': 'No slides for this deck',
    'ar': 'لا توجد شرائح لهذه المجموعة',
    'fr': 'No slides for this deck',
  },
  'presented': {'en': 'Presented', 'ar': 'العرض', 'fr': 'Presented'},
  'detailed': {'en': 'Detailed', 'ar': 'مفصّل', 'fr': 'Detailed'},
  'slideN': {'en': 'Slide {n}', 'ar': 'الشريحة {n}', 'fr': 'Slide {n}'},
  'swipeToNavigate': {
    'en': 'Swipe to navigate',
    'ar': 'اسحب للتنقل',
    'fr': 'Swipe to navigate',
  },

  // ── Audio tab ────────────────────────────────────────────────────────────
  'audioUnavailable': {
    'en': 'Audio unavailable',
    'ar': 'الصوت غير متاح',
    'fr': 'Audio unavailable',
  },
  'audioNotAvailableYet': {
    'en': 'Audio not available for this part yet.',
    'ar': 'الصوت غير متاح لهذا الجزء حتى الآن.',
    'fr': 'Audio not available for this part yet.',
  },
  'audioPlaybackError': {
    'en': 'Audio playback error. Please check your connection and try again.',
    'ar': 'خطأ في تشغيل الصوت. تحقق من اتصالك وحاول مرة أخرى.',
    'fr': 'Audio playback error. Please check your connection and try again.',
  },
  'audioLessonTitle': {
    'en': 'Audio Lesson',
    'ar': 'الدرس الصوتي',
    'fr': 'Audio Lesson',
  },
  'audioLessonListenGo': {
    'en': 'Audio Lesson • Listen on the go',
    'ar': 'درس صوتي • استمع أثناء التنقل',
    'fr': 'Audio Lesson • Listen on the go',
  },
  'rewind15': {
    'en': 'Rewind 15 seconds',
    'ar': 'إرجاع ١٥ ثانية',
    'fr': 'Rewind 15 seconds',
  },
  'play': {'en': 'Play', 'ar': 'تشغيل', 'fr': 'Play'},
  'pause': {'en': 'Pause', 'ar': 'إيقاف مؤقت', 'fr': 'Pause'},
  'forward15': {
    'en': 'Forward 15 seconds',
    'ar': 'تقديم ١٥ ثانية',
    'fr': 'Forward 15 seconds',
  },
  'couldNotLoadAudio': {
    'en': 'Could not load audio.',
    'ar': 'تعذّر تحميل الصوت.',
    'fr': 'Could not load audio.',
  },

  // ── Mindmap tab ──────────────────────────────────────────────────────────
  'pinchToZoom': {
    'en': 'Pinch to zoom',
    'ar': 'قرّب أو بعّد للتكبير',
    'fr': 'Pinch to zoom',
  },
  'mindmapUnavailable': {
    'en': 'Mindmap unavailable',
    'ar': 'الخريطة الذهنية غير متاحة',
    'fr': 'Mindmap unavailable',
  },

  // ── Infographics tab ─────────────────────────────────────────────────────
  'standard': {'en': 'Standard', 'ar': 'قياسي', 'fr': 'Standard'},
  'concise': {'en': 'Concise', 'ar': 'مختصر', 'fr': 'Concise'},
  'bentoGrid': {'en': 'Bento Grid', 'ar': 'شبكة بينتو', 'fr': 'Bento Grid'},
  'infographicsUnavailable': {
    'en': 'Infographics unavailable',
    'ar': 'الإنفوغرافيك غير متاح',
    'fr': 'Infographics unavailable',
  },

  // ── Resources screen ─────────────────────────────────────────────────────
  'deepenUnderstanding': {
    'en': 'Deepen your understanding of the Seerah',
    'ar': 'عمّق فهمك للسيرة النبوية',
    'fr': 'Deepen your understanding of the Seerah',
  },
  'resourceTypesStat': {
    'en': '{n} resource types • {parts} parts each',
    'ar': '{n} نوع من الموارد • {parts} جزءًا لكل نوع',
    'fr': '{n} resource types • {parts} parts each',
  },
  'videos': {'en': 'Videos', 'ar': 'الفيديوهات', 'fr': 'Videos'},
  'watchFullVideoLesson': {
    'en': 'Watch each part as a full video lesson',
    'ar': 'شاهد كل جزء كدرس فيديو كامل',
    'fr': 'Watch each part as a full video lesson',
  },
  'audio': {'en': 'Audio', 'ar': 'الصوت', 'fr': 'Audio'},
  'listenEveryLessonGo': {
    'en': 'Listen to every lesson on the go',
    'ar': 'استمع إلى كل درس أثناء التنقل',
    'fr': 'Listen to every lesson on the go',
  },
  'briefings': {'en': 'Briefings', 'ar': 'الموجزات', 'fr': 'Briefings'},
  'inDepthStudyNotes': {
    'en': 'In-depth study notes for every part',
    'ar': 'ملاحظات دراسة متعمقة لكل جزء',
    'fr': 'In-depth study notes for every part',
  },
  'essentialFactsNumbered': {
    'en': 'Essential facts from each lesson, numbered',
    'ar': 'الحقائق الأساسية من كل درس، مرقّمة',
    'fr': 'Essential facts from each lesson, numbered',
  },
  'detailedSlideDecks': {
    'en': 'Detailed slide decks for every lesson',
    'ar': 'شرائح مفصّلة لكل درس',
    'fr': 'Detailed slide decks for every lesson',
  },
  'visualSummaryEachPart': {
    'en': 'Visual summary for each part',
    'ar': 'ملخص مرئي لكل جزء',
    'fr': 'Visual summary for each part',
  },
  'mindmaps': {'en': 'Mindmaps', 'ar': 'الخرائط الذهنية', 'fr': 'Mindmaps'},
  'visualOverviewsConnecting': {
    'en': 'Visual overviews connecting key concepts',
    'ar': 'نظرات مرئية تربط المفاهيم الأساسية',
    'fr': 'Visual overviews connecting key concepts',
  },
  'spacedRepFlipCards': {
    'en': 'Spaced-repetition flip cards for every lesson',
    'ar': 'بطاقات قلب بالتكرار المتباعد لكل درس',
    'fr': 'Spaced-repetition flip cards for every lesson',
  },
  'quizzes': {'en': 'Quizzes', 'ar': 'الاختبارات', 'fr': 'Quizzes'},
  'testKnowledgeAfterLesson': {
    'en': 'Test your knowledge after each lesson',
    'ar': 'اختبر معرفتك بعد كل درس',
    'fr': 'Test your knowledge after each lesson',
  },
  'nPassed': {'en': '{n} passed', 'ar': '{n} ناجح', 'fr': '{n} passed'},
  'nViewedStudied': {
    'en': '{n} studied',
    'ar': '{n} تمت دراسته',
    'fr': '{n} studied',
  },
  'continueWatching': {
    'en': 'Continue Watching',
    'ar': 'استمر في المشاهدة',
    'fr': 'Continue Watching',
  },
  'nPartsTapToOpen': {
    'en': '{n} parts  •  Tap any part to open {type}',
    'ar': '{n} جزء  •  اضغط على أي جزء لفتح {type}',
    'fr': '{n} parts  •  Tap any part to open {type}',
  },

  // ── Reference screens ────────────────────────────────────────────────────
  'referenceLibrary': {
    'en': 'Reference Library',
    'ar': 'مكتبة المراجع',
    'fr': 'Reference Library',
  },
  'familyHousehold': {
    'en': 'Family & Household',
    'ar': 'الأسرة والبيت',
    'fr': 'Family & Household',
  },
  'wivesChildrenHousehold': {
    'en': 'Wives, children, and household of the Prophet ﷺ',
    'ar': 'زوجات وأبناء وأهل بيت النبي ﷺ',
    'fr': 'Wives, children, and household of the Prophet ﷺ',
  },
  'wivesOfProphet': {
    'en': 'Wives of the Prophet ﷺ (Mothers of the Believers)',
    'ar': 'زوجات النبي ﷺ (أمهات المؤمنين)',
    'fr': 'Wives of the Prophet ﷺ (Mothers of the Believers)',
  },
  'hadChildrenWithProphet': {
    'en': 'Had children with the Prophet ﷺ',
    'ar': 'ولدت للنبي ﷺ أبناءً',
    'fr': 'Had children with the Prophet ﷺ',
  },
  'childrenOfProphet': {
    'en': 'Children of the Prophet ﷺ',
    'ar': 'أبناء النبي ﷺ',
    'fr': 'Children of the Prophet ﷺ',
  },
  'notFound': {'en': 'Not Found', 'ar': 'غير موجود', 'fr': 'Not Found'},
  'sectionNotYetAvailable': {
    'en': 'Section not yet available.',
    'ar': 'القسم غير متاح حتى الآن.',
    'fr': 'Section not yet available.',
  },
  'motherLabel': {
    'en': 'Mother: {name}',
    'ar': 'الأم: {name}',
    'fr': 'Mother: {name}',
  },
  'historicalNote': {
    'en': 'Historical Note',
    'ar': 'ملاحظة تاريخية',
    'fr': 'Historical Note',
  },
  'rayhanaNote': {
    'en':
        'Some scholars counted Rayhana bint Zayd among the wives of the Prophet ﷺ while others considered her differently. Her status is noted here as a matter of historical difference of opinion.',
    'ar':
        'اعتبر بعض العلماء ريحانة بنت زيد من زوجات النبي ﷺ، بينما رأى آخرون غير ذلك. حالتها مذكورة هنا كخلاف تاريخي في الرأي.',
    'fr':
        'Some scholars counted Rayhana bint Zayd among the wives of the Prophet ﷺ while others considered her differently. Her status is noted here as a matter of historical difference of opinion.',
  },
  'timelineOfSeerah': {
    'en': 'Timeline of the Seerah',
    'ar': 'الخط الزمني للسيرة',
    'fr': 'Timeline of the Seerah',
  },
  'datesApproximate': {
    'en': 'Dates before the Hijrah are approximate in the Gregorian calendar.',
    'ar': 'التواريخ قبل الهجرة تقريبية بالتقويم الميلادي.',
    'fr': 'Dates before the Hijrah are approximate in the Gregorian calendar.',
  },
  'keyPeople': {'en': 'Key People', 'ar': 'أبرز الشخصيات', 'fr': 'Key People'},
  'searchPeopleEllipsis': {
    'en': 'Search people…',
    'ar': 'ابحث عن شخصية…',
    'fr': 'Search people…',
  },
  'clearSearch': {
    'en': 'Clear search',
    'ar': 'مسح البحث',
    'fr': 'Clear search',
  },
  'all': {'en': 'All', 'ar': 'الكل', 'fr': 'All'},
  'noResultsFound': {
    'en': 'No results found',
    'ar': 'لم يتم العثور على نتائج',
    'fr': 'No results found',
  },
  'battlesExpeditions': {
    'en': 'Battles and Expeditions',
    'ar': 'الغزوات والسرايا',
    'fr': 'Battles and Expeditions',
  },
  'majorMilitaryEvents': {
    'en': 'Major military events in the life of the Prophet ﷺ',
    'ar': 'أهم الأحداث العسكرية في حياة النبي ﷺ',
    'fr': 'Major military events in the life of the Prophet ﷺ',
  },
  'miraclesAndSigns': {
    'en': 'Miracles and Signs',
    'ar': 'المعجزات والآيات',
    'fr': 'Miracles and Signs',
  },
  'verifiedNarrations': {
    'en':
        "Verified narrations from the Qur'an, Sahih al-Bukhari, and Sahih Muslim only.",
    'ar': 'روايات موثقة من القرآن الكريم وصحيح البخاري وصحيح مسلم فقط.',
  },
  'sourceVerification': {
    'en': 'Source Verification',
    'ar': 'التحقق من المصدر',
    'fr': 'Source Verification',
  },
  'sourceVerificationBody': {
    'en':
        "Only miracles with clear evidence from the Qur'an or Sahih al-Bukhari/Muslim are listed here. Popular stories without verified chains have been excluded.",
    'ar':
        'لا يُدرج هنا سوى المعجزات التي لها دليل واضح من القرآن أو صحيح البخاري/مسلم. تم استثناء القصص الشائعة التي لا سند موثّق لها.',
  },
  'terms': {'en': 'Terms', 'ar': 'المصطلحات', 'fr': 'Terms'},
  'searchTermsEllipsis': {
    'en': 'Search terms…',
    'ar': 'ابحث عن المصطلحات…',
    'fr': 'Search terms…',
  },
  'placesAndMaps': {
    'en': 'Places and Maps',
    'ar': 'الأماكن والخرائط',
    'fr': 'Places and Maps',
  },
  'keyCitiesRoutes': {
    'en': 'Key cities, routes, and locations in the Seerah',
    'ar': 'أهم المدن والطرق والمواقع في السيرة',
    'fr': 'Key cities, routes, and locations in the Seerah',
  },
  'tribesAndLineage': {
    'en': 'Tribes and Lineage',
    'ar': 'القبائل والنسب',
    'fr': 'Tribes and Lineage',
  },
  'prophetLineageAndTribes': {
    'en': "The Prophet's ﷺ lineage and major Arab tribes",
    'ar': 'نسب النبي ﷺ وأهم القبائل العربية',
  },
  'prophetLineageSummary': {
    'en': "The Prophet's ﷺ Lineage (Summary)",
    'ar': 'نسب النبي ﷺ (ملخص)',
  },
  'qurayshClansMakkah': {
    'en': 'Quraysh Clans of Makkah',
    'ar': 'بطون قريش في مكة',
    'fr': 'Quraysh Clans of Makkah',
  },
  'majorTribesMadinahAnsar': {
    'en': 'Major Tribes of Madinah (Ansar)',
    'ar': 'أهم قبائل المدينة (الأنصار)',
    'fr': 'Major Tribes of Madinah (Ansar)',
  },
  'jewishTribesMadinah': {
    'en': 'Jewish Tribes of Madinah',
    'ar': 'القبائل اليهودية في المدينة',
    'fr': 'Jewish Tribes of Madinah',
  },

  // ── Progress screen ──────────────────────────────────────────────────────
  'myProgressTitle': {'en': 'My Progress', 'ar': 'تقدّمي', 'fr': 'My Progress'},
  'courseMap': {'en': 'Course Map', 'ar': 'خريطة الدورة', 'fr': 'Course Map'},
  'quickLinks': {'en': 'Quick Links', 'ar': 'روابط سريعة', 'fr': 'Quick Links'},
  'learningTips': {
    'en': 'Learning Tips',
    'ar': 'نصائح للتعلم',
    'fr': 'Learning Tips',
  },
  'partsStudied': {
    'en': 'Parts Studied',
    'ar': 'الأجزاء المدروسة',
    'fr': 'Parts Studied',
  },
  'partsStudiedOfTotal': {
    'en': '{viewed} of {total} parts studied',
    'ar': '{viewed} من {total} أجزاء مدروسة',
    'fr': '{viewed} of {total} parts studied',
  },
  'quizzesLabel': {'en': 'Quizzes', 'ar': 'الاختبارات', 'fr': 'Quizzes'},
  'percentComplete': {
    'en': '{n}% complete',
    'ar': '{n}٪ مكتمل',
    'fr': '{n}% complete',
  },
  'quizzesPassed': {
    'en': 'Quizzes Passed',
    'ar': 'الاختبارات المجتازة',
    'fr': 'Quizzes Passed',
  },
  'unlockFullProgress': {
    'en': 'Unlock Full Progress',
    'ar': 'افتح التقدم الكامل',
    'fr': 'Unlock Full Progress',
  },
  'unlockFullProgressBody': {
    'en':
        'Get access to all {parts} parts across {eras} eras. Videos, reading, flashcards, and quizzes for every lesson.',
    'ar':
        'احصل على وصول لجميع الأجزاء ({parts}) عبر العصور ({eras}). فيديوهات وقراءة وبطاقات تعليمية واختبارات لكل درس.',
    'fr':
        'Get access to all {parts} parts across {eras} eras. Videos, reading, flashcards, and quizzes for every lesson.',
  },
  'quizHistory': {
    'en': 'Quiz History',
    'ar': 'سجل الاختبارات',
    'fr': 'Quiz History',
  },
  'seeAllScores': {
    'en': 'See all scores',
    'ar': 'عرض جميع النتائج',
    'fr': 'See all scores',
  },
  'certificate': {'en': 'Certificate', 'ar': 'الشهادة', 'fr': 'Certificate'},
  'viewRequirements': {
    'en': 'View requirements',
    'ar': 'عرض المتطلبات',
    'fr': 'View requirements',
  },
  'tipWatchFirstTitle': {
    'en': 'Watch first',
    'ar': 'شاهد أولًا',
    'fr': 'Watch first',
  },
  'tipWatchFirstBody': {
    'en':
        'Start each part by watching the video. It gives you the full context and narrative.',
    'ar': 'ابدأ كل جزء بمشاهدة الفيديو. فهو يمنحك السياق الكامل والسرد.',
    'fr':
        'Start each part by watching the video. It gives you the full context and narrative.',
  },
  'tipListenGoTitle': {
    'en': 'Listen on the go',
    'ar': 'استمع أثناء التنقل',
    'fr': 'Listen on the go',
  },
  'tipListenGoBody': {
    'en':
        'Use the audio version while commuting or doing other tasks to reinforce what you learned.',
    'ar':
        'استخدم النسخة الصوتية خلال التنقل أو أثناء أداء مهام أخرى لترسيخ ما تعلمته.',
    'fr':
        'Use the audio version while commuting or doing other tasks to reinforce what you learned.',
  },
  'tipReadBriefingTitle': {
    'en': 'Read the briefing',
    'ar': 'اقرأ الموجز',
    'fr': 'Read the briefing',
  },
  'tipReadBriefingBody': {
    'en':
        'Go through the briefing notes and key facts to solidify the main points.',
    'ar': 'راجع ملاحظات الموجز وأهم الحقائق لترسيخ النقاط الأساسية.',
    'fr':
        'Go through the briefing notes and key facts to solidify the main points.',
  },
  'tipStudySlidesTitle': {
    'en': 'Study the slides',
    'ar': 'ادرس الشرائح',
    'fr': 'Study the slides',
  },
  'tipStudySlidesBody': {
    'en':
        'Review the slide decks and infographics for a visual summary of each lesson.',
    'ar': 'راجع الشرائح والإنفوغرافيك للحصول على ملخص مرئي لكل درس.',
    'fr':
        'Review the slide decks and infographics for a visual summary of each lesson.',
  },
  'tipCheckMindmapTitle': {
    'en': 'Check the mindmap',
    'ar': 'راجع الخريطة الذهنية',
    'fr': 'Check the mindmap',
  },
  'tipCheckMindmapBody': {
    'en':
        'Use the mindmap to see how concepts in a lesson connect to each other.',
    'ar':
        'استخدم الخريطة الذهنية لمعرفة كيفية ارتباط المفاهيم في الدرس ببعضها.',
    'fr':
        'Use the mindmap to see how concepts in a lesson connect to each other.',
  },
  'tipReviewFlashcardsTitle': {
    'en': 'Review with flashcards',
    'ar': 'راجع بالبطاقات التعليمية',
    'fr': 'Review with flashcards',
  },
  'tipReviewFlashcardsBody': {
    'en': 'Go through the flashcards to lock in the most important facts.',
    'ar': 'راجع البطاقات التعليمية لترسيخ أهم الحقائق.',
    'fr': 'Go through the flashcards to lock in the most important facts.',
  },
  'tipTestYourselfTitle': {
    'en': 'Test yourself',
    'ar': 'اختبر نفسك',
    'fr': 'Test yourself',
  },
  'tipTestYourselfBody': {
    'en': "Take the quiz to see what you've truly retained. Aim for 80%+.",
    'ar': 'أدِّ الاختبار لمعرفة ما رسخ فعلًا في ذهنك. استهدف ٨٠٪ أو أكثر.',
  },
  'tipGoInOrderTitle': {
    'en': 'Go in order',
    'ar': 'اتبع الترتيب',
    'fr': 'Go in order',
  },
  'tipGoInOrderBody': {
    'en': 'The Seerah is a connected story. Each era builds on the one before.',
    'ar': 'السيرة قصة متصلة. كل عصر يُبنى على ما قبله.',
    'fr': 'The Seerah is a connected story. Each era builds on the one before.',
  },

  // ── Quiz history / certificate ───────────────────────────────────────────
  'quizHistoryTitle': {
    'en': 'Quiz History',
    'ar': 'سجل الاختبارات',
    'fr': 'Quiz History',
  },
  'failedToLoadProgress': {
    'en': 'Failed to load progress',
    'ar': 'تعذّر تحميل التقدم',
    'fr': 'Failed to load progress',
  },
  'noQuizzesTakenYet': {
    'en': 'No quizzes taken yet',
    'ar': 'لم يتم إجراء أي اختبار حتى الآن',
    'fr': 'No quizzes taken yet',
  },
  'completePartQuizToSee': {
    'en': 'Complete a part quiz to see your scores here.',
    'ar': 'أكمل اختبار أحد الأجزاء لترى نتائجك هنا.',
    'fr': 'Complete a part quiz to see your scores here.',
  },
  'attempted': {'en': 'Attempted', 'ar': 'محاولات', 'fr': 'Attempted'},
  'passed': {'en': 'Passed', 'ar': 'ناجح', 'fr': 'Passed'},
  'avgScore': {'en': 'Avg Score', 'ar': 'المتوسط', 'fr': 'Avg Score'},
  'certificateTitle': {
    'en': 'Certificate',
    'ar': 'الشهادة',
    'fr': 'Certificate',
  },
  'certOfCompletion': {
    'en': 'Certificate of Completion',
    'ar': 'شهادة إتمام',
    'fr': 'Certificate of Completion',
  },
  'certLocked': {
    'en': 'Certificate Locked',
    'ar': 'الشهادة مغلقة',
    'fr': 'Certificate Locked',
  },
  'completeSeerahOfProphet': {
    'en': 'The Complete Seerah of the Prophet ﷺ',
    'ar': 'السيرة الكاملة للنبي ﷺ',
    'fr': 'The Complete Seerah of the Prophet ﷺ',
  },
  'hasSuccessfullyCompleted': {
    'en':
        'has successfully completed all {n} parts\nof the Seerah of the Prophet Muhammad ﷺ',
    'ar': 'أكمل بنجاح جميع أجزاء ({n})\nسيرة النبي محمد ﷺ',
    'fr':
        'has successfully completed all {n} parts\nof the Seerah of the Prophet Muhammad ﷺ',
  },
  'shareCertificate': {
    'en': 'Share Certificate',
    'ar': 'مشاركة الشهادة',
    'fr': 'Share Certificate',
  },
  'preparingEllipsis': {
    'en': 'Preparing…',
    'ar': 'جارٍ التحضير…',
    'fr': 'Preparing…',
  },
  'requirements': {
    'en': 'Requirements',
    'ar': 'المتطلبات',
    'fr': 'Requirements',
  },
  'studyAllParts': {
    'en': 'Study all {n} parts',
    'ar': 'ادرس جميع الأجزاء ({n})',
    'fr': 'Study all {n} parts',
  },
  'passQuizForNParts': {
    'en': 'Pass the quiz (80%+) for {req}+ of the {n} parts',
    'ar': 'اجتز الاختبار (٨٠٪+) لـ {req}+ من أجزاء الدورة ({n})',
    'fr': 'Pass the quiz (80%+) for {req}+ of the {n} parts',
  },
  'keepStudyingBody': {
    'en':
        'Keep studying and passing quizzes. Your certificate will unlock automatically when you meet all requirements.',
    'ar':
        'استمر في الدراسة واجتياز الاختبارات. ستُفتح شهادتك تلقائيًا عند استيفاء جميع المتطلبات.',
    'fr':
        'Keep studying and passing quizzes. Your certificate will unlock automatically when you meet all requirements.',
  },
  'couldNotShareCertificate': {
    'en': 'Could not share certificate. Please try again.',
    'ar': 'تعذّرت مشاركة الشهادة. حاول مرة أخرى.',
    'fr': 'Could not share certificate. Please try again.',
  },
  'completedCourseShareText': {
    'en': 'I completed The Complete Seerah of the Prophet ﷺ course! 🎓',
    'ar': 'أكملت دورة السيرة الكاملة للنبي ﷺ! 🎓',
    'fr': 'I completed The Complete Seerah of the Prophet ﷺ course! 🎓',
  },
  'myCertificateSubject': {
    'en': 'My Seerah Certificate of Completion',
    'ar': 'شهادة إتمام دورة السيرة الخاصة بي',
    'fr': 'My Seerah Certificate of Completion',
  },

  // ── Profile / Profiles ───────────────────────────────────────────────────
  'guest': {'en': 'Guest', 'ar': 'ضيف', 'fr': 'Guest'},
  'noAccountYet': {
    'en': 'No account yet',
    'ar': 'لا يوجد حساب حتى الآن',
    'fr': 'No account yet',
  },
  'freePlan': {'en': 'Free Plan', 'ar': 'الخطة المجانية', 'fr': 'Free Plan'},
  'learnerProfile': {
    'en': 'Learner Profile',
    'ar': 'الملف التعليمي',
    'fr': 'Learner Profile',
  },
  'myProfile': {'en': 'My Profile', 'ar': 'ملفي الشخصي', 'fr': 'My Profile'},
  'tapToSwitchLearner': {
    'en': 'Tap to switch learner',
    'ar': 'اضغط لتبديل المتعلّم',
    'fr': 'Tap to switch learner',
  },
  'manageProfiles': {
    'en': 'Manage Profiles',
    'ar': 'إدارة الملفات',
    'fr': 'Manage Profiles',
  },
  'account': {'en': 'Account', 'ar': 'الحساب', 'fr': 'Compte'},
  'changePassword': {
    'en': 'Change Password',
    'ar': 'تغيير كلمة المرور',
    'fr': 'Change Password',
  },
  'currentPassword': {
    'en': 'Current password',
    'ar': 'كلمة المرور الحالية',
    'fr': 'Mot de passe actuel',
  },
  'enterCurrentPassword': {
    'en': 'Enter current password',
    'ar': 'أدخل كلمة المرور الحالية',
    'fr': 'Saisir le mot de passe actuel',
  },
  'newPasswordField': {
    'en': 'New password',
    'ar': 'كلمة المرور الجديدة',
    'fr': 'Nouveau mot de passe',
  },
  'atLeast8Chars': {
    'en': 'At least 8 characters',
    'ar': '٨ أحرف على الأقل',
    'fr': 'Au moins 8 caractères',
  },
  'confirmNewPassword': {
    'en': 'Confirm new password',
    'ar': 'تأكيد كلمة المرور الجديدة',
    'fr': 'Confirmer le nouveau mot de passe',
  },
  'reenterNewPassword': {
    'en': 'Re-enter new password',
    'ar': 'أعد إدخال كلمة المرور الجديدة',
    'fr': 'Ressaisir le nouveau mot de passe',
  },
  'passwordsMatch': {
    'en': 'Passwords match',
    'ar': 'كلمتا المرور متطابقتان',
    'fr': 'Les mots de passe correspondent',
  },
  'passwordsDontMatch': {
    'en': "Passwords don't match",
    'ar': 'كلمتا المرور غير متطابقتين',
    'fr': 'Les mots de passe ne correspondent pas',
  },
  'updatePasswordButton': {
    'en': 'Update Password',
    'ar': 'تحديث كلمة المرور',
    'fr': 'Mettre à jour le mot de passe',
  },
  'passwordUpdatedSuccess': {
    'en': 'Password updated successfully.',
    'ar': 'تم تحديث كلمة المرور بنجاح.',
    'fr': 'Mot de passe mis à jour avec succès.',
  },
  'saving': {'en': 'Saving…', 'ar': 'جارٍ الحفظ…', 'fr': 'Enregistrement…'},
  'couldNotUpdatePassword': {
    'en': 'Could not update password. Please try again.',
    'ar': 'تعذّر تحديث كلمة المرور. يرجى المحاولة مرة أخرى.',
    'fr': 'Impossible de mettre à jour le mot de passe. Veuillez réessayer.',
  },
  'billingSubscription': {
    'en': 'Billing & Subscription',
    'ar': 'الفواتير والاشتراك',
    'fr': 'Billing & Subscription',
  },
  'currentPlan': {
    'en': 'Current Plan',
    'ar': 'خطتك الحالية',
    'fr': 'Plan actuel',
  },
  'individualPlan': {
    'en': 'Individual Plan',
    'ar': 'الخطة الفردية',
    'fr': 'Plan Individuel',
  },
  'familyPlan': {
    'en': 'Family Plan',
    'ar': 'خطة العائلة',
    'fr': 'Plan Famille',
  },
  'lifetimeAccess': {
    'en': 'Lifetime access',
    'ar': 'وصول مدى الحياة',
    'fr': 'Accès à vie',
  },
  'renewsOn': {
    'en': 'Renews {date}',
    'ar': 'يُجدَّد: {date}',
    'fr': 'Se renouvelle le {date}',
  },
  'cancelsOn': {
    'en': 'Cancels {date}',
    'ar': 'ينتهي: {date}',
    'fr': 'Se termine le {date}',
  },
  'billedViaAppStore': {
    'en': 'Billed through the App Store — see Settings for the exact amount.',
    'ar': 'تتم الفوترة عبر App Store — راجع الإعدادات لمعرفة المبلغ بالضبط.',
    'fr': "Facturé via l'App Store — voir Réglages pour le montant exact.",
  },
  'billedViaPlayStore': {
    'en':
        'Billed through Google Play — see your subscriptions for the exact amount.',
    'ar': 'تتم الفوترة عبر Google Play — راجع اشتراكاتك لمعرفة المبلغ بالضبط.',
    'fr':
        'Facturé via Google Play — voir vos abonnements pour le montant exact.',
  },
  'accountSettings': {
    'en': 'Account settings',
    'ar': 'إعدادات الحساب',
    'fr': 'Paramètres du compte',
  },
  'exitGuestMode': {
    'en': 'Exit Guest Mode',
    'ar': 'الخروج من وضع الضيف',
    'fr': 'Quitter le mode invité',
  },
  'exitGuestModeQuestion': {
    'en': 'Exit Guest Mode?',
    'ar': 'الخروج من وضع الضيف؟',
    'fr': 'Quitter le mode invité ?',
  },
  'giftCourse': {
    'en': 'Gift the course',
    'ar': 'إهداء الدورة',
    'fr': 'Offrir le cours',
  },
  'support': {'en': 'Support', 'ar': 'الدعم', 'fr': 'Support'},
  'helpAndFaq': {
    'en': 'Help & FAQ',
    'ar': 'المساعدة والأسئلة الشائعة',
    'fr': 'Help & FAQ',
  },
  'contactUs': {'en': 'Contact Us', 'ar': 'اتصل بنا', 'fr': 'Contact Us'},
  'legal': {'en': 'Legal', 'ar': 'قانوني', 'fr': 'Legal'},

  // ── Help & FAQ (native screen — see help_faq_screen.dart) ──────────────
  // English/Arabic/French copied verbatim from the website's /help page
  // (app/help/page.tsx); the other 12 languages copied from the matching
  // entries in the website's shell phrase pack (data/i18n/shell/*.json) so
  // the wording matches exactly rather than relying on a best-effort
  // fallback translation.
  'faqCatGettingStarted': {
    'en': 'Getting Started',
    'ar': 'البدء',
    'fr': 'Pour commencer',
    'id': 'Memulai',
    'ms': 'Bermula',
    'zh': '入门指南',
    'ru': 'Начало работы',
    'sw': 'Kuanza',
    'es': 'Primeros Pasos',
    'de': 'Erste Schritte',
    'tr': 'Başlarken',
    'hi': 'शुरुआत करें',
    'ur': 'شروع کریں',
    'bn': 'শুরু করা যাক',
    'fa': 'شروع به کار',
  },
  'faqCatAccountBilling': {
    'en': 'Account & Billing',
    'ar': 'الحساب والفواتير',
    'fr': 'Compte et facturation',
    'id': 'Akun & Tagihan',
    'ms': 'Akaun & Bil',
    'zh': '账户与账单',
    'ru': 'Аккаунт и оплата',
    'sw': 'Akaunti na Malipo',
    'es': 'Cuenta y Facturación',
    'de': 'Konto & Abrechnung',
    'tr': 'Hesap ve Faturalandırma',
    'hi': 'खाता और बिलिंग',
    'ur': 'اکاؤنٹ اور بلنگ',
    'bn': 'অ্যাকাউন্ট ও বিলিং',
    'fa': 'حساب کاربری و صورتحساب',
  },
  'faqCatCourseAccess': {
    'en': 'Course Access',
    'ar': 'الوصول إلى الدورة',
    'fr': 'Accès au cours',
    'id': 'Akses Kursus',
    'ms': 'Akses Kursus',
    'zh': '课程权限',
    'ru': 'Доступ к курсу',
    'sw': 'Ufikiaji wa Kozi',
    'es': 'Acceso al Curso',
    'de': 'Kurszugang',
    'tr': 'Kurs Erişimi',
    'hi': 'कोर्स एक्सेस',
    'ur': 'کورس تک رسائی',
    'bn': 'কোর্স অ্যাক্সেস',
    'fa': 'دسترسی به دوره',
  },
  'faqCatCertificate': {
    'en': 'Certificate',
    'ar': 'الشهادة',
    'fr': 'Certificat',
    'id': 'Sertifikat',
    'ms': 'Sijil',
    'zh': '证书',
    'ru': 'Сертификат',
    'sw': 'Cheti',
    'es': 'Certificado',
    'de': 'Zertifikat',
    'tr': 'Sertifika',
    'hi': 'प्रमाणपत्र',
    'ur': 'سرٹیفکیٹ',
    'bn': 'সার্টিফিকেট',
    'fa': 'گواهینامه',
  },
  'helpFaqSubtitle': {
    'en': 'Find answers to common questions about your course',
    'ar': 'ابحث عن إجابات للأسئلة الشائعة حول دورتك',
    'fr': 'Trouvez des réponses aux questions fréquentes sur votre cours',
    'id': 'Temukan jawaban atas pertanyaan umum seputar kursus Anda',
    'ms': 'Dapatkan jawapan kepada soalan lazim mengenai kursus anda',
    'zh': '查找关于课程的常见问题解答',
    'ru': 'Ответы на частые вопросы о вашем курсе',
    'sw': 'Pata majibu ya maswali ya kawaida kuhusu kozi yako',
    'es': 'Encuentra respuestas a las preguntas frecuentes sobre tu curso',
    'de': 'Antworten auf häufige Fragen zu Ihrem Kurs',
    'tr': 'Kursunuzla ilgili sık sorulan soruların yanıtlarını bulun',
    'hi': 'अपने कोर्स से जुड़े सामान्य सवालों के जवाब पाएँ',
    'ur': 'اپنے کورس سے متعلق عام سوالات کے جوابات تلاش کریں',
    'bn': 'আপনার কোর্স সম্পর্কে সাধারণ প্রশ্নের উত্তর খুঁজুন',
    'fa': 'پاسخ پرسش‌های پرتکرار درباره دوره خود را بیابید',
  },
  'faqQAccess': {
    'en': 'How do I access my course?',
    'ar': 'كيف أصل إلى دورتي؟',
    'fr': 'Comment accéder à mon cours ?',
    'id': 'Bagaimana cara mengakses kursus saya?',
    'ms': 'Bagaimana cara untuk mengakses kursus saya?',
    'zh': '如何访问我的课程？',
    'ru': 'Как мне получить доступ к курсу?',
    'sw': 'Ninawezaje kufikia kozi yangu?',
    'es': '¿Cómo accedo a mi curso?',
    'de': 'Wie greife ich auf meinen Kurs zu?',
    'tr': 'Kursuma nasıl erişebilirim?',
    'hi': 'मैं अपने कोर्स तक कैसे पहुँचूँ?',
    'ur': 'میں اپنے کورس تک کیسے رسائی حاصل کروں؟',
    'bn': 'আমি কীভাবে আমার কোর্সে প্রবেশ করব?',
    'fa': 'چگونه به دوره خود دسترسی پیدا کنم؟',
  },
  'faqAAccess': {
    'en':
        'After purchasing, you can access your course from the Dashboard or My Courses page. Simply click on the course card to start learning.',
    'ar':
        'بعد الشراء، يمكنك الوصول إلى دورتك من لوحة التحكم. فقط انقر على بطاقة الدورة لبدء التعلم.',
    'fr':
        "Après l'achat, vous pouvez accéder à votre cours depuis le Tableau de bord. Cliquez simplement sur la carte du cours pour commencer.",
    'id':
        'Setelah membeli, Anda dapat mengakses kursus dari halaman Dasbor atau Kursus Saya. Cukup klik kartu kursus untuk mulai belajar.',
    'ms':
        'Selepas pembelian, anda boleh mengakses kursus daripada halaman Papan Pemuka atau Kursus Saya. Cuma klik kad kursus untuk mula belajar.',
    'zh': '购买后，您可以在「控制面板」或「我的课程」页面访问课程。只需点击课程卡片即可开始学习。',
    'ru':
        'После покупки вы можете открыть курс на странице «Личный кабинет» или «Мои курсы». Просто нажмите на карточку курса, чтобы начать обучение.',
    'sw':
        'Baada ya kununua, unaweza kufikia kozi yako kutoka ukurasa wa Dashibodi au Kozi Zangu. Bonyeza kadi ya kozi ili uanze kujifunza.',
    'es':
        'Después de comprar, puedes acceder a tu curso desde el Panel o la página Mis Cursos. Simplemente haz clic en la tarjeta del curso para comenzar a aprender.',
    'de':
        'Nach dem Kauf finden Sie Ihren Kurs im Dashboard oder auf der Seite „Meine Kurse“. Klicken Sie einfach auf die Kurskarte, um mit dem Lernen zu beginnen.',
    'tr':
        'Satın aldıktan sonra kursunuza Kontrol Paneli veya Kurslarım sayfasından erişebilirsiniz. Öğrenmeye başlamak için kurs kartına tıklamanız yeterlidir.',
    'hi':
        'खरीदने के बाद, आप अपना कोर्स डैशबोर्ड या "मेरे कोर्स" पेज से देख सकते हैं। सीखना शुरू करने के लिए बस कोर्स कार्ड पर क्लिक करें।',
    'ur':
        'خریداری کے بعد، آپ اپنے کورس تک ڈیش بورڈ یا "میرے کورسز" صفحے سے رسائی حاصل کر سکتے ہیں۔ سیکھنا شروع کرنے کے لیے بس کورس کارڈ پر کلک کریں۔',
    'bn':
        'কেনার পর, আপনি ড্যাশবোর্ড বা "আমার কোর্স" পেজ থেকে আপনার কোর্সে প্রবেশ করতে পারবেন। শেখা শুরু করতে কেবল কোর্স কার্ডে ক্লিক করুন।',
    'fa':
        'پس از خرید، می‌توانید از طریق داشبورد یا صفحه «دوره‌های من» به دوره خود دسترسی داشته باشید. برای شروع یادگیری فقط کافی است روی کارت دوره کلیک کنید.',
  },
  'faqQIncludes': {
    'en': 'What does Complete Seerah Early Access include?',
    'ar': 'ما الذي يتضمنه الوصول الكامل للسيرة النبوية؟',
    'fr': "Que comprend l'accès complet à Complete Seerah ?",
    'id': 'Apa saja yang termasuk dalam Akses Awal Complete Seerah?',
    'ms': 'Apakah yang termasuk dalam Akses Awal Complete Seerah?',
    'zh': 'Complete Seerah 抢先体验包含哪些内容？',
    'ru': 'Что включает ранний доступ Complete Seerah?',
    'sw': 'Ufikiaji wa Mapema wa Complete Seerah unajumuisha nini?',
    'es': '¿Qué incluye el Acceso Anticipado a Complete Seerah?',
    'de': 'Was beinhaltet der Complete Seerah Early Access?',
    'tr': 'Complete Seerah Erken Erişimi neleri kapsar?',
    'hi': 'Complete Seerah अर्ली एक्सेस में क्या शामिल है?',
    'ur': 'Complete Seerah ابتدائی رسائی میں کیا شامل ہے؟',
    'bn': 'Complete Seerah আর্লি অ্যাক্সেসে কী অন্তর্ভুক্ত আছে?',
    'fa': 'دسترسی زودهنگام Complete Seerah شامل چه موارد است؟',
  },
  'faqAIncludes': {
    'en':
        'You get the full 100-part Seerah journey: video lessons, briefings, quizzes, flashcards, mind maps, visual resources, study guides, reports, and guided progress tracking. Full access from day one.',
    'ar':
        'تحصل على رحلة السيرة النبوية الكاملة في ١٠٠ جزء: دروس فيديو، ملخصات، اختبارات، بطاقات تعليمية، خرائط ذهنية، موارد مرئية، أدلة دراسية، تقارير، وتتبع التقدم. وصول كامل منذ اليوم الأول.',
    'fr':
        "Vous obtenez le parcours complet de la Sîra en 100 parties : leçons vidéo, briefings, quiz, flashcards, cartes mentales, ressources visuelles, guides d'étude, rapports et suivi de progression. Accès complet dès le premier jour.",
    'id':
        'Anda mendapatkan perjalanan Seerah lengkap 100 bagian: pelajaran video, ringkasan, kuis, kartu hafalan, peta pikiran, sumber visual, panduan belajar, laporan, dan pelacakan progres terpandu. Akses penuh sejak hari pertama.',
    'ms':
        'Anda akan mendapat perjalanan Seerah penuh 100 bahagian: pelajaran video, ringkasan, kuiz, kad imbas, peta minda, sumber visual, panduan belajar, laporan, dan penjejakan kemajuan berpandu. Akses penuh sejak hari pertama.',
    'zh':
        '您将获得完整的 100 部分 Seerah 学习之旅：视频课程、简报、测验、记忆卡、思维导图、视觉资源、学习指南、报告以及引导式进度跟踪。从第一天起即可完整访问。',
    'ru':
        'Вы получаете полное путешествие по Сире из 100 частей: видеоуроки, краткие обзоры, тесты, карточки, интеллект-карты, визуальные материалы, учебные пособия, отчёты и управляемое отслеживание прогресса. Полный доступ с первого дня.',
    'sw':
        'Unapata safari kamili ya Seerah yenye sehemu 100: masomo ya video, muhtasari, maswali, kadi za kukariri, ramani za mawazo, rasilimali za kuona, miongozo ya kujifunza, ripoti, na ufuatiliaji wa maendeleo ulioongozwa. Ufikiaji kamili tangu siku ya kwanza.',
    'es':
        'Obtienes el recorrido completo de la Seerah en 100 partes: videolecciones, resúmenes, cuestionarios, tarjetas de memoria, mapas mentales, recursos visuales, guías de estudio, informes y seguimiento guiado del progreso. Acceso completo desde el primer día.',
    'de':
        'Sie erhalten die vollständige 100-teilige Sira-Reise: Videolektionen, Kurzfassungen, Quiz, Lernkarten, Mindmaps, visuelle Materialien, Studienleitfäden, Berichte und geführte Fortschrittsverfolgung. Voller Zugang von Tag eins an.',
    'tr':
        'Tam 100 bölümlük Siyer yolculuğunu alırsınız: video dersler, özetler, sınavlar, bilgi kartları, zihin haritaları, görsel kaynaklar, çalışma kılavuzları, raporlar ve yönlendirilmiş ilerleme takibi. İlk günden tam erişim.',
    'hi':
        'आपको पूरे 100-भाग वाले सीरा सफ़र का अनुभव मिलता है: वीडियो पाठ, सार, क्विज़, फ़्लैशकार्ड, माइंड मैप, विज़ुअल संसाधन, स्टडी गाइड, रिपोर्ट, और निर्देशित प्रगति ट्रैकिंग। पहले दिन से पूरी एक्सेस।',
    'ur':
        'آپ کو مکمل 100 حصوں والے سیرت کے سفر تک رسائی ملتی ہے: ویڈیو اسباق، خلاصے، کوئز، فلیش کارڈز، ذہنی نقشے، بصری وسائل، اسٹڈی گائیڈز، رپورٹس، اور رہنما پیش رفت ٹریکنگ۔ پہلے دن سے مکمل رسائی۔',
    'bn':
        'আপনি সম্পূর্ণ 100-পর্বের সিরাহ যাত্রা পাবেন: ভিডিও পাঠ, সারাংশ, কুইজ, ফ্ল্যাশকার্ড, মাইন্ড ম্যাপ, ভিজ্যুয়াল রিসোর্স, স্টাডি গাইড, রিপোর্ট এবং গাইডেড অগ্রগতি ট্র্যাকিং। প্রথম দিন থেকেই পূর্ণ অ্যাক্সেস।',
    'fa':
        'شما سفر کامل 100 بخشی سیره را دریافت می‌کنید: درس‌های ویدیویی، خلاصه‌ها، کوئیزها، فلش‌کارت‌ها، نقشه‌های ذهنی، منابع تصویری، راهنماهای مطالعه، گزارش‌ها و پیگیری هدایت‌شده پیشرفت. دسترسی کامل از روز اول.',
  },
  'faqQStructure': {
    'en': 'How are lessons structured?',
    'ar': 'كيف تُبنى الدروس؟',
    'fr': 'Comment les leçons sont-elles structurées ?',
    'id': 'Bagaimana struktur pelajarannya?',
    'ms': 'Bagaimana struktur pelajarannya?',
    'zh': '课程结构是怎样的？',
    'ru': 'Как устроены уроки?',
    'sw': 'Masomo yamepangwaje?',
    'es': '¿Cómo están estructuradas las lecciones?',
    'de': 'Wie sind die Lektionen aufgebaut?',
    'tr': 'Dersler nasıl yapılandırılmıştır?',
    'hi': 'पाठ किस तरह संरचित हैं?',
    'ur': 'اسباق کس طرح ترتیب دیے گئے ہیں؟',
    'bn': 'পাঠগুলো কীভাবে সাজানো হয়েছে?',
    'fa': 'ساختار درس‌ها چگونه است؟',
  },
  'faqAStructure': {
    'en':
        'Each part includes a video lesson, briefing, study guide, flashcards, quiz, mind map, slides, infographics, and reports — everything you need to learn, review, and retain each part.',
    'ar':
        'كل جزء يشمل: درس فيديو، ملخص، دليل دراسي، بطاقات تعليمية، اختبار، خريطة ذهنية، شرائح، رسوم معلوماتية، وتقارير — كل ما تحتاجه للتعلم والمراجعة والاحتفاظ.',
    'fr':
        "Chaque partie comprend une leçon vidéo, un briefing, un guide d'étude, des flashcards, un quiz, une carte mentale, des diapositives, des infographies et des rapports — tout ce qu'il faut pour apprendre, réviser et mémoriser.",
    'id':
        'Setiap bagian mencakup pelajaran video, ringkasan, panduan belajar, kartu hafalan, kuis, peta pikiran, slide, infografis, dan laporan — semua yang Anda butuhkan untuk mempelajari, meninjau, dan mengingat setiap bagian.',
    'ms':
        'Setiap bahagian merangkumi pelajaran video, ringkasan, panduan belajar, kad imbas, kuiz, peta minda, slaid, infografik, dan laporan — segala yang anda perlukan untuk belajar, mengulang kaji, dan mengingati setiap bahagian.',
    'zh': '每个部分都包含视频课程、简报、学习指南、记忆卡、测验、思维导图、幻灯片、信息图和报告——学习、复习并牢记每个部分所需的一切。',
    'ru':
        'Каждая часть включает видеоурок, краткий обзор, учебное пособие, карточки, тест, интеллект-карту, слайды, инфографику и отчёты — всё необходимое, чтобы изучить, повторить и запомнить материал.',
    'sw':
        'Kila sehemu ina somo la video, muhtasari, mwongozo wa kujifunza, kadi za kukariri, maswali, ramani ya mawazo, slaidi, michoro ya taarifa, na ripoti — kila unachohitaji kujifunza, kupitia, na kukumbuka kila sehemu.',
    'es':
        'Cada parte incluye una videolección, un resumen, una guía de estudio, tarjetas de memoria, un cuestionario, un mapa mental, diapositivas, infografías e informes: todo lo que necesitas para aprender, repasar y retener cada parte.',
    'de':
        'Jeder Teil enthält eine Videolektion, eine Kurzfassung, einen Studienleitfaden, Lernkarten, ein Quiz, eine Mindmap, Folien, Infografiken und Berichte — alles, was Sie brauchen, um jeden Teil zu lernen, zu wiederholen und zu behalten.',
    'tr':
        'Her bölüm; bir video ders, özet, çalışma kılavuzu, bilgi kartları, sınav, zihin haritası, slaytlar, infografikler ve raporlar içerir — her bölümü öğrenmek, tekrar etmek ve akılda tutmak için gereken her şey.',
    'hi':
        'हर भाग में एक वीडियो पाठ, सार, स्टडी गाइड, फ़्लैशकार्ड, क्विज़, माइंड मैप, स्लाइड, इन्फोग्राफिक और रिपोर्ट शामिल हैं — हर भाग को सीखने, दोहराने और याद रखने के लिए ज़रूरी हर चीज़।',
    'ur':
        'ہر حصے میں ایک ویڈیو سبق، خلاصہ، اسٹڈی گائیڈ، فلیش کارڈز، کوئز، ذہنی نقشہ، سلائیڈز، انفوگرافکس اور رپورٹس شامل ہیں — ہر حصے کو سیکھنے، دہرانے اور یاد رکھنے کے لیے درکار ہر چیز۔',
    'bn':
        'প্রতিটি পর্বে রয়েছে একটি ভিডিও পাঠ, সারাংশ, স্টাডি গাইড, ফ্ল্যাশকার্ড, কুইজ, মাইন্ড ম্যাপ, স্লাইড, ইনফোগ্রাফিক এবং রিপোর্ট — প্রতিটি পর্ব শেখা, পুনরালোচনা এবং মনে রাখার জন্য প্রয়োজনীয় সবকিছু।',
    'fa':
        'هر بخش شامل یک درس ویدیویی، خلاصه، راهنمای مطالعه، فلش‌کارت، کوئیز، نقشه ذهنی، اسلاید، اینفوگرافیک و گزارش است — هر آنچه برای یادگیری، مرور و به‌خاطرسپاری هر بخش نیاز دارید.',
  },
  // Payment-options Q&A is reworded for the app (no live price embedded —
  // the website's version substitutes a live Stripe price here, which this
  // native screen can't easily mirror) to point at Billing & Subscription
  // instead. Not sourced from the website pack, so only en/ar/fr are hand
  // written — same convention as every other app-only string in this file.
  'faqQPayment': {
    'en': 'What payment options are available?',
    'ar': 'ما خيارات الدفع المتاحة؟',
    'fr': 'Quelles options de paiement sont disponibles ?',
  },
  'faqAPayment': {
    'en':
        'You can view current pricing and manage your plan anytime from Billing & Subscription in your Account.',
    'ar':
        'يمكنك عرض الأسعار الحالية وإدارة خطتك في أي وقت من خلال "الفواتير والاشتراك" في حسابك.',
    'fr':
        'Vous pouvez consulter les tarifs actuels et gérer votre forfait à tout moment depuis « Facturation et abonnement » dans votre compte.',
  },
  'faqQRefund': {
    'en': "What's your refund policy?",
    'ar': 'ما سياسة الاسترداد؟',
    'fr': 'Quelle est votre politique de remboursement ?',
    'id': 'Bagaimana kebijakan pengembalian dana Anda?',
    'ms': 'Apakah dasar bayaran balik anda?',
    'zh': '你们的退款政策是什么？',
    'ru': 'Какова ваша политика возврата средств?',
    'sw': 'Sera yenu ya kurejesha pesa ni ipi?',
    'es': '¿Cuál es vuestra política de reembolso?',
    'de': 'Wie lautet Ihre Rückerstattungsrichtlinie?',
    'tr': 'İade politikanız nedir?',
    'hi': 'आपकी रिफ़ंड पॉलिसी क्या है?',
    'ur': 'آپ کی رقم کی واپسی کی پالیسی کیا ہے؟',
    'bn': 'আপনাদের রিফান্ড নীতি কী?',
    'fa': 'سیاست بازگشت وجه شما چیست؟',
  },
  'faqARefund': {
    'en':
        "We offer a 7-Day Clarity Guarantee. If the course isn't what you expected, email us within 7 days for a full refund.",
    'ar':
        'نقدم ضمان الوضوح لمدة ٧ أيام. إذا لم تكن الدورة كما توقعت، راسلنا خلال ٧ أيام لاسترداد كامل المبلغ.',
    'fr':
        "Nous offrons une garantie de clarté de 7 jours. Si le cours n'est pas ce que vous attendiez, écrivez-nous dans les 7 jours pour un remboursement intégral.",
    'id':
        'Kami menawarkan Jaminan Kejelasan 7 Hari. Jika kursus ini tidak sesuai dengan harapan Anda, kirimkan email kepada kami dalam waktu 7 hari untuk mendapatkan pengembalian dana penuh.',
    'ms':
        'Kami menawarkan Jaminan Kejelasan 7 Hari. Jika kursus ini tidak seperti yang anda jangkakan, e-mel kami dalam tempoh 7 hari untuk bayaran balik penuh.',
    'zh': '我们提供 7 天满意保证。如果课程未达到您的预期，请在 7 天内发邮件联系我们，即可获得全额退款。',
    'ru':
        'Мы предоставляем 7-дневную гарантию удовлетворённости. Если курс не оправдал ваших ожиданий, напишите нам на email в течение 7 дней — мы вернём деньги в полном объёме.',
    'sw':
        'Tunatoa Dhamana ya Uwazi ya Siku 7. Ikiwa kozi hii si kama ulivyotarajia, tutumie barua pepe ndani ya siku 7 ili upate kurejeshewa pesa kikamilifu.',
    'es':
        'Ofrecemos una Garantía de Claridad de 7 días. Si el curso no es lo que esperabas, escríbenos por correo electrónico dentro de los 7 días para obtener un reembolso completo.',
    'de':
        'Wir bieten eine 7-tägige Klarheits-Garantie. Entspricht der Kurs nicht Ihren Erwartungen, schreiben Sie uns innerhalb von 7 Tagen für eine vollständige Rückerstattung.',
    'tr':
        '7 Günlük Netlik Garantisi sunuyoruz. Kurs beklediğiniz gibi değilse, tam iade için 7 gün içinde bize e-posta gönderin.',
    'hi':
        'हम 7-दिन की स्पष्टता गारंटी देते हैं। यदि कोर्स आपकी उम्मीदों पर खरा नहीं उतरता, तो पूरे रिफ़ंड के लिए 7 दिनों के भीतर हमें ईमेल करें।',
    'ur':
        'ہم 7 دن کی وضاحت کی ضمانت دیتے ہیں۔ اگر کورس آپ کی توقع کے مطابق نہ ہو تو مکمل رقم کی واپسی کے لیے 7 دن کے اندر ہمیں ای میل کریں۔',
    'bn':
        'আমরা 7 দিনের স্বচ্ছতা গ্যারান্টি দিই। কোর্সটি যদি আপনার প্রত্যাশার মতো না হয়, তাহলে সম্পূর্ণ রিফান্ডের জন্য 7 দিনের মধ্যে আমাদের ইমেইল করুন।',
    'fa':
        'ما ضمانت شفافیت 7 روزه ارائه می‌دهیم. اگر دوره مطابق انتظار شما نبود، برای بازگشت کامل وجه ظرف 7 روز به ما ایمیل بزنید.',
  },
  'faqQOrder': {
    'en': 'Can I access parts in any order?',
    'ar': 'هل يمكنني الوصول إلى الأجزاء بأي ترتيب؟',
    'fr': "Puis-je accéder aux parties dans n'importe quel ordre ?",
    'id': 'Bisakah saya mengakses bagian dalam urutan apa pun?',
    'ms': 'Bolehkah saya mengakses bahagian mengikut sebarang susunan?',
    'zh': '可以不按顺序学习各个部分吗？',
    'ru': 'Можно ли проходить части в любом порядке?',
    'sw': 'Je, ninaweza kufikia sehemu kwa mpangilio wowote?',
    'es': '¿Puedo acceder a las partes en cualquier orden?',
    'de': 'Kann ich die Teile in beliebiger Reihenfolge aufrufen?',
    'tr': 'Bölümlere istediğim sırayla erişebilir miyim?',
    'hi': 'क्या मैं भागों को किसी भी क्रम में देख सकता/सकती हूँ?',
    'ur': 'کیا میں حصوں کو کسی بھی ترتیب میں دیکھ سکتا/سکتی ہوں؟',
    'bn': 'আমি কি পর্বগুলো যেকোনো ক্রমে দেখতে পারব?',
    'fa': 'آیا می‌توانم بخش‌ها را به هر ترتیبی مشاهده کنم؟',
  },
  'faqAOrder': {
    'en':
        'Yes — all 100 parts are immediately accessible once your plan is active. You can jump to any lesson at any time. The parts are numbered to help you follow the Seerah chronologically, but there are no locks or requirements between lessons.',
    'ar':
        'نعم — جميع الـ ١٠٠ جزء متاحة فور تفعيل خطتك. يمكنك الانتقال إلى أي درس في أي وقت. الأجزاء مرقّمة لمساعدتك على متابعة السيرة بشكل تسلسلي.',
    'fr':
        "Oui — les 100 parties sont immédiatement accessibles une fois votre plan actif. Vous pouvez aller à n'importe quelle leçon à tout moment. Les parties sont numérotées pour suivre la Sîra chronologiquement, mais il n'y a pas de verrous entre les leçons.",
    'id':
        'Ya — semua 100 bagian dapat langsung diakses begitu paket Anda aktif. Anda dapat melompat ke pelajaran mana pun kapan saja. Bagian-bagian diberi nomor untuk membantu Anda mengikuti Seerah secara kronologis, tetapi tidak ada kunci atau persyaratan antar pelajaran.',
    'ms':
        'Ya — kesemua 100 bahagian boleh diakses serta-merta sebaik sahaja pelan anda aktif. Anda boleh melompat ke mana-mana pelajaran pada bila-bila masa. Bahagian-bahagian diberi nombor untuk membantu anda mengikuti Seerah secara kronologi, tetapi tiada kunci atau syarat antara pelajaran.',
    'zh':
        '是的——只要您的套餐生效，全部 100 个部分即可立即访问。您可以随时跳转到任意一节课。各部分均按编号排列，便于您按时间顺序学习 Seerah，但各课程之间没有锁定或先修要求。',
    'ru':
        'Да — все 100 частей становятся доступны сразу после активации вашего тарифа. Вы можете перейти к любому уроку в любой момент. Части пронумерованы, чтобы вам было удобнее следить за Сирой в хронологическом порядке, но между уроками нет блокировок или обязательных условий.',
    'sw':
        'Ndiyo — sehemu zote 100 zinapatikana mara tu mpango wako unapoamilishwa. Unaweza kuruka kwenda somo lolote wakati wowote. Sehemu zimepangwa kwa namba ili kukusaidia kufuatilia Seerah kwa mpangilio wa matukio, lakini hakuna vifungo au masharti kati ya masomo.',
    'es':
        'Sí: las 100 partes están disponibles de inmediato en cuanto tu plan esté activo. Puedes pasar a cualquier lección en cualquier momento. Las partes están numeradas para ayudarte a seguir la Seerah en orden cronológico, pero no hay bloqueos ni requisitos entre lecciones.',
    'de':
        'Ja — sobald Ihr Plan aktiv ist, sind alle 100 Teile sofort zugänglich. Sie können jederzeit zu jeder Lektion springen. Die Teile sind nummeriert, damit Sie die Sira chronologisch verfolgen können, es gibt jedoch keine Sperren oder Voraussetzungen zwischen den Lektionen.',
    'tr':
        "Evet — planınız etkinleştirildiğinde tüm 100 bölüme hemen erişebilirsiniz. İstediğiniz zaman herhangi bir derse geçebilirsiniz. Bölümler, Siyer'i kronolojik olarak takip etmenize yardımcı olmak için numaralandırılmıştır, ancak dersler arasında kilit veya ön koşul yoktur.",
    'hi':
        'हाँ — आपका प्लान सक्रिय होते ही सभी 100 भाग तुरंत उपलब्ध हो जाते हैं। आप किसी भी समय किसी भी पाठ पर जा सकते हैं। भागों को क्रमांकित किया गया है ताकि आप सीरा को कालानुक्रमिक रूप से समझ सकें, लेकिन पाठों के बीच कोई लॉक या शर्त नहीं है।',
    'ur':
        'جی ہاں — آپ کا پلان فعال ہوتے ہی تمام 100 حصے فوری طور پر دستیاب ہو جاتے ہیں۔ آپ کسی بھی وقت کسی بھی سبق پر جا سکتے ہیں۔ حصوں کو نمبر دیے گئے ہیں تاکہ آپ سیرت کو ترتیب وار سمجھ سکیں، لیکن اسباق کے درمیان کوئی لاک یا شرط نہیں ہے۔',
    'bn':
        'হ্যাঁ — আপনার প্ল্যান সক্রিয় হওয়ার সাথে সাথেই সব 100টি পর্ব সঙ্গে সঙ্গে উপলব্ধ হয়ে যায়। আপনি যেকোনো সময় যেকোনো পাঠে যেতে পারেন। পর্বগুলো ক্রমানুসারে সাজানো হয়েছে যাতে আপনি সিরাহ কালানুক্রমিকভাবে অনুসরণ করতে পারেন, কিন্তু পাঠের মধ্যে কোনো লক বা শর্ত নেই।',
    'fa':
        'بله — به‌محض فعال شدن طرح شما، همه 100 بخش فوراً در دسترس قرار می‌گیرند. می‌توانید در هر زمان به هر درسی بروید. بخش‌ها شماره‌گذاری شده‌اند تا بتوانید سیره را به ترتیب زمانی دنبال کنید، اما هیچ قفل یا پیش‌نیازی بین درس‌ها وجود ندارد.',
  },
  'faqQCertHow': {
    'en': 'How do I earn a certificate?',
    'ar': 'كيف أحصل على شهادة؟',
    'fr': 'Comment obtenir un certificat ?',
    'id': 'Bagaimana cara mendapatkan sertifikat?',
    'ms': 'Bagaimana cara untuk mendapatkan sijil?',
    'zh': '如何获得证书？',
    'ru': 'Как получить сертификат?',
    'sw': 'Ninawezaje kupata cheti?',
    'es': '¿Cómo obtengo un certificado?',
    'de': 'Wie erhalte ich ein Zertifikat?',
    'tr': 'Sertifikayı nasıl kazanırım?',
    'hi': 'मुझे प्रमाणपत्र कैसे मिलेगा?',
    'ur': 'مجھے سرٹیفکیٹ کیسے ملے گا؟',
    'bn': 'আমি কীভাবে সার্টিফিকেট পাব?',
    'fa': 'چگونه گواهینامه دریافت کنم؟',
  },
  'faqACertHow': {
    'en':
        'Complete all required lessons in your plan. Complete users must also pass all quizzes with at least 70%. Your certificate will then be available in the Certificate section.',
    'ar':
        'أكمل جميع الدروس المطلوبة في خطتك. يجب أيضاً اجتياز جميع الاختبارات بنسبة ٧٠٪ على الأقل. بعدها ستكون شهادتك متاحة في قسم الشهادات.',
    'fr':
        'Complétez toutes les leçons requises de votre plan. Les utilisateurs avec accès complet doivent aussi réussir tous les quiz avec au moins 70 %. Votre certificat sera ensuite disponible dans la section Certificat.',
    'id':
        'Selesaikan semua pelajaran wajib dalam paket Anda. Pengguna Complete juga harus lulus semua kuis dengan nilai minimal 70%. Sertifikat Anda akan tersedia di bagian Sertifikat.',
    'ms':
        'Selesaikan semua pelajaran wajib dalam pelan anda. Pengguna Complete juga perlu lulus semua kuiz dengan sekurang-kurangnya 70%. Sijil anda kemudian akan tersedia di bahagian Sijil.',
    'zh': '完成您所在方案中的所有必修课程。Complete 用户还须在所有测验中取得至少 70% 的成绩，之后即可在「证书」板块领取证书。',
    'ru':
        'Пройдите все обязательные уроки в вашем тарифе. Пользователям тарифа Complete также нужно сдать все тесты минимум на 70%. После этого сертификат появится в разделе «Сертификат».',
    'sw':
        'Kamilisha masomo yote yanayohitajika katika mpango wako. Watumiaji wa Complete lazima pia wafaulu maswali yote kwa angalau 70%. Cheti chako kitapatikana kwenye sehemu ya Cheti.',
    'es':
        'Completa todas las lecciones obligatorias de tu plan. Los usuarios del plan Complete también deben aprobar todos los cuestionarios con al menos un 70%. Tu certificado estará disponible en la sección Certificado.',
    'de':
        'Schließen Sie alle erforderlichen Lektionen Ihres Plans ab. Nutzer des Complete-Plans müssen außerdem alle Quizze mit mindestens 70 % bestehen. Ihr Zertifikat ist anschließend im Bereich „Zertifikat“ verfügbar.',
    'tr':
        'Planınızdaki tüm gerekli dersleri tamamlayın. Complete plan kullanıcılarının ayrıca tüm sınavları en az %70 ile geçmesi gerekir. Bunun ardından sertifikanız Sertifika bölümünde kullanıma hazır olacaktır.',
    'hi':
        'अपने प्लान के सभी आवश्यक पाठ पूरे करें। Complete प्लान वाले उपयोगकर्ताओं को सभी क्विज़ में कम से कम 70% अंक लाना भी ज़रूरी है। इसके बाद आपका प्रमाणपत्र "प्रमाणपत्र" सेक्शन में उपलब्ध होगा।',
    'ur':
        'اپنے پلان کے تمام ضروری اسباق مکمل کریں۔ Complete پلان والے صارفین کو تمام کوئز میں کم از کم 70% حاصل کرنا بھی ضروری ہے۔ اس کے بعد آپ کا سرٹیفکیٹ "سرٹیفکیٹ" سیکشن میں دستیاب ہوگا۔',
    'bn':
        'আপনার প্ল্যানের সকল আবশ্যক পাঠ সম্পন্ন করুন। Complete প্ল্যানের ব্যবহারকারীদের সকল কুইজে কমপক্ষে ৭০% নম্বর পেতে হবে। এরপর আপনার সার্টিফিকেট "সার্টিফিকেট" সেকশনে উপলব্ধ হবে।',
    'fa':
        'تمام درس‌های لازم در طرح خود را تکمیل کنید. کاربران طرح Complete باید همچنین در تمام کوئیزها حداقل ۷۰٪ کسب کنند. سپس گواهینامه شما در بخش «گواهینامه» در دسترس خواهد بود.',
  },
  'faqQCertOfficial': {
    'en': 'Is the certificate official?',
    'ar': 'هل الشهادة رسمية؟',
    'fr': 'Le certificat est-il officiel ?',
    'id': 'Apakah sertifikatnya resmi?',
    'ms': 'Adakah sijil ini rasmi?',
    'zh': '该证书是正式证书吗？',
    'ru': 'Сертификат является официальным?',
    'sw': 'Je, cheti ni rasmi?',
    'es': '¿El certificado es oficial?',
    'de': 'Ist das Zertifikat offiziell?',
    'tr': 'Sertifika resmi midir?',
    'hi': 'क्या प्रमाणपत्र आधिकारिक है?',
    'ur': 'کیا یہ سرٹیفکیٹ باضابطہ ہے؟',
    'bn': 'সার্টিফিকেটটি কি অফিসিয়াল?',
    'fa': 'آیا این گواهینامه رسمی است؟',
  },
  'faqACertOfficial': {
    'en':
        "Yes, it's an official certificate of completion from The Muslim Man showing you've completed Complete Seerah.",
    'ar':
        'نعم، هي شهادة إتمام رسمية من The Muslim Man تُثبت أنك أكملت دورة السيرة النبوية الكاملة.',
    'fr':
        "Oui, c'est un certificat officiel de réussite de The Muslim Man attestant que vous avez terminé Complete Seerah.",
    'id':
        'Ya, ini adalah sertifikat penyelesaian resmi dari The Muslim Man yang menunjukkan Anda telah menyelesaikan Complete Seerah.',
    'ms':
        'Ya, ini ialah sijil penamatan rasmi daripada The Muslim Man yang menunjukkan anda telah menamatkan Complete Seerah.',
    'zh': '是的，这是由 The Muslim Man 颁发的正式结业证书，证明您已完成 Complete Seerah 课程。',
    'ru':
        'Да, это официальный сертификат о завершении курса от The Muslim Man, подтверждающий, что вы прошли Complete Seerah.',
    'sw':
        'Ndiyo, ni cheti rasmi cha kuhitimu kutoka The Muslim Man kinachoonyesha umekamilisha Complete Seerah.',
    'es':
        'Sí, es un certificado oficial de finalización emitido por The Muslim Man que demuestra que has completado Complete Seerah.',
    'de':
        'Ja, es handelt sich um ein offizielles Abschlusszertifikat von The Muslim Man, das bestätigt, dass Sie Complete Seerah abgeschlossen haben.',
    'tr':
        "Evet, bu The Muslim Man tarafından verilen, Complete Seerah'ı tamamladığınızı gösteren resmî bir tamamlama sertifikasıdır.",
    'hi':
        'हाँ, यह The Muslim Man द्वारा जारी एक आधिकारिक पूर्णता प्रमाणपत्र है, जो दर्शाता है कि आपने Complete Seerah पूरा कर लिया है।',
    'ur':
        'جی ہاں، یہ The Muslim Man کی طرف سے جاری ایک باضابطہ تکمیلی سرٹیفکیٹ ہے، جو ظاہر کرتا ہے کہ آپ نے Complete Seerah مکمل کر لیا ہے۔',
    'bn':
        'হ্যাঁ, এটি The Muslim Man থেকে প্রদত্ত একটি অফিসিয়াল সমাপ্তি সার্টিফিকেট, যা প্রমাণ করে আপনি Complete Seerah সম্পন্ন করেছেন।',
    'fa':
        'بله، این یک گواهینامه رسمی اتمام دوره از طرف The Muslim Man است که نشان می‌دهد شما Complete Seerah را به پایان رسانده‌اید.',
  },

  // ── Contact Us (native screen — see contact_us_screen.dart) ────────────
  // All 15 languages copied verbatim from the website's lib/site-copy.ts,
  // which already hand-translates these into every course language.
  'contactUsSubtitle': {
    'en': "Questions, refund requests, or anything else — we're here to help.",
    'ar': 'أسئلة، طلبات استرداد، أو أي أمر — نحن هنا للمساعدة.',
    'fr':
        'Questions, remboursements ou autre — nous sommes là pour vous aider.',
    'id': 'Pertanyaan, permintaan refund, atau hal lain — kami siap membantu.',
    'ms':
        'Soalan, permintaan bayaran balik, atau apa-apa — kami sedia membantu.',
    'zh': '问题、退款申请或其他事宜 — 我们随时协助。',
    'ru': 'Вопросы, возвраты или другое — мы на связи.',
    'sw': 'Maswali, maombi ya rudisho, au chochote — tuko hapa kusaidia.',
    'es': 'Preguntas, reembolsos o lo que sea — estamos para ayudarte.',
    'de': 'Fragen, Erstattungen oder sonstiges — wir helfen gern.',
    'tr': 'Sorular, iade talepleri veya başka bir şey — yardımcı oluruz.',
    'hi': 'प्रश्न, रिफंड अनुरोध या कुछ और — हम मदद के लिए हैं।',
    'ur': 'سوالات، واپسی کی درخواستیں، یا کچھ اور — ہم مدد کے لیے ہیں۔',
    'bn': 'প্রশ্ন, রিফান্ড অনুরোধ বা অন্য কিছু — আমরা সাহায্যের জন্য আছি।',
    'fa': 'سؤال، درخواست بازپرداخت یا هر چیز دیگر — اینجاییم.',
  },
  'contactEmailCard': {
    'en': 'Email us directly',
    'ar': 'راسلنا مباشرة',
    'fr': 'Écrivez-nous',
    'id': 'Email langsung',
    'ms': 'E-mel terus',
    'zh': '直接发邮件',
    'ru': 'Напишите нам',
    'sw': 'Tututumie barua pepe',
    'es': 'Escríbenos',
    'de': 'Schreib uns',
    'tr': 'Doğrudan e-posta',
    'hi': 'सीधे ईमेल करें',
    'ur': 'براہِ راست ای میل',
    'bn': 'সরাসরি ইমেইল',
    'fa': 'ایمیل مستقیم',
  },
  'contactResponseCard': {
    'en': 'Response time',
    'ar': 'مدة الرد',
    'fr': 'Délai de réponse',
    'id': 'Waktu respons',
    'ms': 'Masa respons',
    'zh': '回复时间',
    'ru': 'Срок ответа',
    'sw': 'Muda wa majibu',
    'es': 'Tiempo de respuesta',
    'de': 'Antwortzeit',
    'tr': 'Yanıt süresi',
    'hi': 'जवाब का समय',
    'ur': 'جواب کا وقت',
    'bn': 'উত্তরের সময়',
    'fa': 'زمان پاسخ',
  },
  'contactResponseTime': {
    'en': 'Usually within 24–48 hours on business days.',
    'ar': 'عادةً خلال ٢٤–٤٨ ساعة في أيام العمل.',
    'fr': 'En général sous 24–48 h les jours ouvrés.',
    'id': 'Biasanya 24–48 jam pada hari kerja.',
    'ms': 'Biasanya dalam 24–48 jam pada hari bekerja.',
    'zh': '通常在工作日的 24–48 小时内。',
    'ru': 'Обычно в течение 24–48 часов в рабочие дни.',
    'sw': 'Kwa kawaida ndani ya masaa 24–48 siku za kazi.',
    'es': 'Normalmente en 24–48 horas en días laborables.',
    'de': 'In der Regel innerhalb von 24–48 Stunden an Werktagen.',
    'tr': 'Genelde iş günlerinde 24–48 saat içinde.',
    'hi': 'आमतौर पर कार्य दिवसों में २४–४८ घंटे में।',
    'ur': 'عام طور پر کار کے دنوں میں ۲۴–۴۸ گھنٹے میں۔',
    'bn': 'সাধারণত কর্মদিবসে ২৪–৪৮ ঘণ্টার মধ্যে।',
    'fa': 'معمولاً در روزهای کاری ظرف ۲۴–۴۸ ساعت.',
  },
  'sendUsAnEmail': {
    'en': 'Send us an email',
    'ar': 'أرسل لنا بريدًا إلكترونيًا',
    'fr': 'Envoyez-nous un e-mail',
    'id': 'Kirim email kepada kami',
    'ms': 'Hantar e-mel kepada kami',
    'zh': '给我们发邮件',
    'ru': 'Отправить нам письмо',
    'sw': 'Tutumie barua pepe',
    'es': 'Envíanos un correo',
    'de': 'Senden Sie uns eine E-Mail',
    'tr': 'Bize e-posta gönderin',
    'hi': 'हमें ईमेल भेजें',
    'ur': 'ہمیں ای میل بھیجیں',
    'bn': 'আমাদের ইমেইল করুন',
    'fa': 'برای ما ایمیل بفرستید',
  },

  // ── Legal screens (native — privacy_policy_screen.dart, terms_of_use_screen.dart) ──
  // Per product decision: the legal text itself stays in English only
  // (standard practice for legal documents — avoids translation-accuracy
  // risk); only the screen chrome translates.
  'legalLastUpdated': {
    'en': 'Last updated: {date}',
    'ar': 'آخر تحديث: {date}',
    'fr': 'Dernière mise à jour : {date}',
  },
  'signOut': {'en': 'Sign Out', 'ar': 'تسجيل الخروج', 'fr': 'Se déconnecter'},
  'signOutQuestion': {
    'en': 'Sign Out?',
    'ar': 'تسجيل الخروج؟',
    'fr': 'Sign Out?',
  },
  'signOutGuestWarning': {
    'en':
        "You're using a guest account with no email or password. Signing out will permanently lose access on this device unless you create an account first. Continue?",
    'ar':
        'أنت تستخدم حساب ضيف بلا بريد إلكتروني أو كلمة مرور. تسجيل الخروج سيؤدي إلى فقدان الوصول على هذا الجهاز بشكل نهائي إلا إذا أنشأت حسابًا أولًا. هل تريد المواصلة؟',
  },
  'needToSignInAgain': {
    'en': 'You will need to sign in again.',
    'ar': 'ستحتاج إلى تسجيل الدخول مرة أخرى.',
    'fr': 'You will need to sign in again.',
  },
  'deleteAccount': {
    'en': 'Delete Account',
    'ar': 'حذف الحساب',
    'fr': 'Delete Account',
  },
  'deleteAccountQuestion': {
    'en': 'Delete Account?',
    'ar': 'حذف الحساب؟',
    'fr': 'Delete Account?',
  },
  'deleteAccountWarning': {
    'en':
        'This permanently deletes your account, progress, and any active subscription. This cannot be undone.',
    'ar':
        'سيؤدي هذا إلى حذف حسابك وتقدّمك وأي اشتراك فعّال بشكل نهائي. لا يمكن التراجع عن هذا الإجراء.',
    'fr':
        'This permanently deletes your account, progress, and any active subscription. This cannot be undone.',
  },
  'appStoreCancelNote': {
    'en':
        '\n\nIf you subscribed through the App Store, this does NOT cancel Apple billing — please also cancel it in Settings > [your name] > Subscriptions on this device.',
    'ar':
        '\n\nإذا كنت مشتركًا عبر متجر آبل، فإن هذا لا يُلغي فوترة آبل — يرجى إلغاء الاشتراك أيضًا من الإعدادات > [اسمك] > الاشتراكات على هذا الجهاز.',
    'fr':
        '\n\nIf you subscribed through the App Store, this does NOT cancel Apple billing — please also cancel it in Settings > [your name] > Subscriptions on this device.',
  },
  'confirmYourPassword': {
    'en': 'Confirm your password',
    'ar': 'أكّد كلمة المرور',
    'fr': 'Confirm your password',
  },
  'versionLabel': {
    'en': 'Version {v}',
    'ar': 'الإصدار {v}',
    'fr': 'Version {v}',
  },
  'manageSubscription': {
    'en': 'Manage Subscription',
    'ar': 'إدارة الاشتراك',
    'fr': 'Manage Subscription',
  },
  'appleSubscriptionBody': {
    'en':
        'Subscriptions purchased through the App Store are managed through your Apple ID.\n\nOn your device: Settings → [Your Name] → Subscriptions.',
    'ar':
        'يتم إدارة الاشتراكات المشتراة عبر متجر آبل من خلال حساب Apple ID الخاص بك.\n\nعلى جهازك: الإعدادات ← [اسمك] ← الاشتراكات.',
    'fr':
        'Subscriptions purchased through the App Store are managed through your Apple ID.\n\nOn your device: Settings → [Your Name] → Subscriptions.',
  },
  'couldNotOpenEmailApp': {
    'en': 'Could not open an email app. Please email us at {email}.',
    'ar': 'تعذّر فتح تطبيق البريد الإلكتروني. راسلنا على {email}.',
    'fr':
        "Impossible d'ouvrir une application d'e-mail. Écrivez-nous à {email}.",
  },
  'couldNotOpenPlayStore': {
    'en':
        'Could not open the Play Store. Open the Play Store app and check Menu → Payments & subscriptions → Subscriptions instead.',
    'ar':
        'تعذّر فتح متجر Play. افتح تطبيق متجر Play وتحقق من القائمة ← الدفعات والاشتراكات ← الاشتراكات.',
    'fr':
        'Could not open the Play Store. Open the Play Store app and check Menu → Payments & subscriptions → Subscriptions instead.',
  },
  'createAccountOptional': {
    'en': 'Create an account (optional)',
    'ar': 'أنشئ حسابًا (اختياري)',
    'fr': 'Create an account (optional)',
  },
  'createAccountOptionalBody': {
    'en':
        'Access your course from other devices. Your purchase already works on this device without this.',
    'ar':
        'يمكنك الوصول إلى دورتك من أجهزة أخرى. يعمل شراؤك على هذا الجهاز بالفعل دون ذلك.',
    'fr':
        'Access your course from other devices. Your purchase already works on this device without this.',
  },
  'verifyYourEmail': {
    'en': 'Verify your email',
    'ar': 'تحقّق من بريدك الإلكتروني',
    'fr': 'Verify your email',
  },
  'verificationEmailSent': {
    'en': 'Verification email sent — check your inbox.',
    'ar': 'تم إرسال بريد التحقق — راجع صندوق الوارد.',
    'fr': 'Verification email sent — check your inbox.',
  },
  'verifyEmailNeededBody': {
    'en':
        'Needed to unlock course content, reset your password, and sign in on other devices.',
    'ar':
        'مطلوب لفتح محتوى الدورة، وإعادة تعيين كلمة المرور، وتسجيل الدخول على أجهزة أخرى.',
    'fr':
        'Needed to unlock course content, reset your password, and sign in on other devices.',
  },
  'resendEmail': {
    'en': 'Resend Email',
    'ar': 'إعادة إرسال البريد',
    'fr': 'Resend Email',
  },
  'whosLearning': {'en': "Who's Learning?", 'ar': 'من يتعلّم؟'},
  'couldNotLoadProfiles': {
    'en': 'Could not load profiles',
    'ar': 'تعذّر تحميل الملفات',
    'fr': 'Could not load profiles',
  },
  'tapProfileToRenameRemove': {
    'en': 'Tap a profile to rename or remove it.',
    'ar': 'اضغط على ملف لإعادة تسميته أو إزالته.',
    'fr': 'Tap a profile to rename or remove it.',
  },
  'addProfile': {'en': 'Add Profile', 'ar': 'إضافة ملف', 'fr': 'Add Profile'},
  'newLearnerProfile': {
    'en': 'New Learner Profile',
    'ar': 'ملف متعلّم جديد',
    'fr': 'New Learner Profile',
  },
  'learnerName': {
    'en': 'Learner name',
    'ar': 'اسم المتعلّم',
    'fr': 'Learner name',
  },
  'add': {'en': 'Add', 'ar': 'إضافة', 'fr': 'Add'},
  'editProfile': {
    'en': 'Edit Profile',
    'ar': 'تعديل الملف',
    'fr': 'Edit Profile',
  },
  'name': {'en': 'Name', 'ar': 'الاسم', 'fr': 'Name'},
  'deleteProfile': {
    'en': 'Delete Profile',
    'ar': 'حذف الملف',
    'fr': 'Delete Profile',
  },
  'deleteProfileQuestion': {
    'en': 'Delete Profile?',
    'ar': 'حذف الملف؟',
    'fr': 'Delete Profile?',
  },
  'deleteProfileWarning': {
    'en': 'This will permanently delete "{name}" and all their progress.',
    'ar': 'سيؤدي هذا إلى حذف "{name}" وكل تقدّمه بشكل نهائي.',
    'fr': 'This will permanently delete "{name}" and all their progress.',
  },
  'avatarLabelSuffix': {
    'en': '{label} avatar',
    'ar': 'صورة رمزية {label}',
    'fr': '{label} avatar',
  },
  'avatarBook': {'en': 'Book', 'ar': 'كتاب', 'fr': 'Book'},
  'avatarMoon': {'en': 'Moon', 'ar': 'هلال', 'fr': 'Moon'},
  'avatarStar': {'en': 'Star', 'ar': 'نجمة', 'fr': 'Star'},
  'avatarFlower': {'en': 'Flower', 'ar': 'زهرة', 'fr': 'Flower'},
  'avatarMosque': {'en': 'Mosque', 'ar': 'مسجد', 'fr': 'Mosque'},
  'avatarLion': {'en': 'Lion', 'ar': 'أسد', 'fr': 'Lion'},
  'avatarLeaf': {'en': 'Leaf', 'ar': 'ورقة', 'fr': 'Leaf'},
  'avatarTarget': {'en': 'Target', 'ar': 'هدف', 'fr': 'Target'},
  'avatarTrophy': {'en': 'Trophy', 'ar': 'كأس', 'fr': 'Trophy'},
  'avatarSparkle': {'en': 'Sparkle', 'ar': 'بريق', 'fr': 'Sparkle'},

  // ── Legal / WebView / refund ─────────────────────────────────────────────
  'couldntLoadPage': {
    'en': "Couldn't load this page. Check your connection and try again.",
    'ar': 'تعذّر تحميل هذه الصفحة. تحقق من اتصالك وحاول مرة أخرى.',
  },
  'privacyPolicyTitle': {
    'en': 'Privacy Policy',
    'ar': 'سياسة الخصوصية',
    'fr': 'Privacy Policy',
  },
  'termsOfUseTitle': {
    'en': 'Terms of Use (EULA)',
    'ar': 'شروط الاستخدام',
    'fr': 'Terms of Use (EULA)',
  },
  'subLegalCompact': {
    'en':
        'Monthly plans are auto-renewing subscriptions that renew unless cancelled 24h before the period ends. Manage or cancel in your App Store or Google Play account settings. ',
    'ar':
        'الخطط الشهرية اشتراكات تتجدد تلقائيًا ما لم يتم إلغاؤها قبل ٢٤ ساعة من انتهاء الفترة. يمكنك إدارة أو إلغاء الاشتراك من إعدادات حسابك في متجر آبل أو متجر جوجل بلاي. ',
    'fr':
        'Les abonnements mensuels se renouvellent automatiquement sauf annulation 24h avant la fin de la période. Gérez ou annulez dans les paramètres de votre compte App Store ou Google Play. ',
  },
  'subLegalFull': {
    'en':
        'Monthly is an auto-renewing 1-month subscription that renews unless cancelled at least 24 hours before the end of the current period. Manage or cancel a subscription in your App Store or Google Play account settings. Payment will be charged to your store account upon purchase confirmation. ',
    'ar':
        'الخطة الشهرية اشتراك شهري يتجدد تلقائيًا ما لم يتم إلغاؤه قبل ٢٤ ساعة على الأقل من انتهاء الفترة الحالية. يمكنك إدارة أو إلغاء الاشتراك من إعدادات حسابك في متجر آبل أو متجر جوجل بلاي. سيتم خصم الدفعة من حساب متجرك عند تأكيد الشراء. ',
    'fr':
        'L’abonnement mensuel est une formule renouvelable automatiquement d’une durée d’un mois, qui se renouvelle sauf annulation au moins 24 heures avant la fin de la période en cours. Gérez ou annulez un abonnement dans les paramètres de votre compte App Store ou Google Play. Le paiement sera débité de votre compte de magasin à la confirmation de l’achat. ',
  },
  'pageNotFound': {
    'en': 'Page not found',
    'ar': 'الصفحة غير موجودة',
    'fr': 'Page introuvable',
  },
  'goHome': {'en': 'Go Home', 'ar': 'الصفحة الرئيسية', 'fr': 'Accueil'},
  'sessionExpiredNotice': {
    'en': 'Your session expired. Please sign in again.',
    'ar': 'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.',
    'fr': 'Your session expired. Please sign in again.',
  },
  'signInFailedSaveSession': {
    'en': 'Sign-in failed to save session. Please try again.',
    'ar': 'فشل تسجيل الدخول في حفظ الجلسة. حاول مرة أخرى.',
    'fr': 'Sign-in failed to save session. Please try again.',
  },
  'signInInterrupted': {
    'en': 'Sign-in was interrupted. Please try again.',
    'ar': 'تمت مقاطعة تسجيل الدخول. حاول مرة أخرى.',
    'fr': 'Sign-in was interrupted. Please try again.',
  },
  'loginFailedCredentials': {
    'en': 'Login failed. Check your credentials.',
    'ar': 'فشل تسجيل الدخول. تحقق من بيانات الاعتماد.',
    'fr': 'Login failed. Check your credentials.',
  },
  'accountCreatedSessionFail': {
    'en': 'Account created but session failed to save. Please sign in.',
    'ar': 'تم إنشاء الحساب ولكن فشل حفظ الجلسة. يرجى تسجيل الدخول.',
    'fr': 'Account created but session failed to save. Please sign in.',
  },
  'accountUpgradeInterrupted': {
    'en': 'Account upgrade was interrupted. Please try again.',
    'ar': 'تمت مقاطعة ترقية الحساب. حاول مرة أخرى.',
    'fr': 'Account upgrade was interrupted. Please try again.',
  },
  'couldNotCreateAccount': {
    'en': 'Could not create account.',
    'ar': 'تعذّر إنشاء الحساب.',
    'fr': 'Could not create account.',
  },
  'couldNotDeleteAccountGeneric': {
    'en': 'Could not delete account.',
    'ar': 'تعذّر حذف الحساب.',
    'fr': 'Could not delete account.',
  },
  'couldNotSendVerificationEmail': {
    'en': 'Could not send verification email.',
    'ar': 'تعذّر إرسال بريد التحقق.',
    'fr': 'Could not send verification email.',
  },
  'somethingWentWrong': {
    'en': 'Something went wrong.',
    'ar': 'حدث خطأ ما.',
    'fr': 'Something went wrong.',
  },
  'somethingWentWrongRetry': {
    'en': 'Something went wrong. Please try again.',
    'ar': 'حدث خطأ ما. حاول مرة أخرى.',
    'fr': 'Something went wrong. Please try again.',
  },
  'iapStoreUnavailableDevice': {
    'en':
        'Store billing is unavailable on this device right now. Please try again, or contact support@themuslimman.com if this continues.',
    'ar':
        'خدمة الفوترة غير متوفرة على هذا الجهاز حاليًا. حاول مرة أخرى، أو تواصل مع support@themuslimman.com إذا استمرت المشكلة.',
    'fr':
        'Store billing is unavailable on this device right now. Please try again, or contact support@themuslimman.com if this continues.',
  },
  'iapCouldNotLoadPlans': {
    'en':
        'We could not load plans from the store. Please check your connection and tap Retry, or contact support@themuslimman.com if this continues.',
    'ar':
        'تعذّر تحميل الخطط من المتجر. تحقق من اتصالك واضغط على إعادة المحاولة، أو تواصل مع support@themuslimman.com إذا استمرت المشكلة.',
    'fr':
        'We could not load plans from the store. Please check your connection and tap Retry, or contact support@themuslimman.com if this continues.',
  },
  'iapPlanTempUnavailable': {
    'en':
        'This plan is temporarily unavailable. Please tap Retry, or contact support@themuslimman.com if this continues.',
    'ar':
        'هذه الخطة غير متوفرة مؤقتًا. اضغط على إعادة المحاولة، أو تواصل مع support@themuslimman.com إذا استمرت المشكلة.',
    'fr':
        'This plan is temporarily unavailable. Please tap Retry, or contact support@themuslimman.com if this continues.',
  },
  'iapPlanCouldNotLoad': {
    'en': 'This plan could not be loaded from the store. Tap Retry.',
    'ar': 'تعذّر تحميل هذه الخطة من المتجر. اضغط على إعادة المحاولة.',
    'fr': 'This plan could not be loaded from the store. Tap Retry.',
  },
  'iapLoadingPlans': {
    'en': 'Loading plans from the store…',
    'ar': 'جارٍ تحميل الخطط من المتجر…',
    'fr': 'Loading plans from the store…',
  },
  'iapStoreUnavailable': {
    'en': 'Store billing unavailable',
    'ar': 'خدمة الفوترة غير متوفرة',
    'fr': 'Store billing unavailable',
  },
  'iapPlansLoadedCount': {
    'en': '{loaded} of {total} plans loaded from the store',
    'ar': 'تم تحميل {loaded} من {total} خطط من المتجر',
    'fr': '{loaded} of {total} plans loaded from the store',
  },
  'iapNotAvailableDevice': {
    'en': 'In-app purchases are not available on this device.',
    'ar': 'عمليات الشراء داخل التطبيق غير متوفرة على هذا الجهاز.',
    'fr': 'In-app purchases are not available on this device.',
  },
  'iapFailedLoadProducts': {
    'en': 'Failed to load products from the store.',
    'ar': 'فشل تحميل المنتجات من المتجر.',
    'fr': 'Failed to load products from the store.',
  },
  'iapCouldNotClaimPurchase': {
    'en': 'Could not claim purchase. Please try again.',
    'ar': 'تعذّر المطالبة بالشراء. حاول مرة أخرى.',
    'fr': 'Could not claim purchase. Please try again.',
  },
  'iapCouldNotStartPurchase': {
    'en': 'Could not start the purchase. Please try again.',
    'ar': 'تعذّر بدء الشراء. حاول مرة أخرى.',
    'fr': 'Could not start the purchase. Please try again.',
  },
  'iapCouldNotRestore': {
    'en': 'Could not restore purchases. Please try again.',
    'ar': 'تعذّر استرجاع المشتريات. حاول مرة أخرى.',
    'fr': 'Could not restore purchases. Please try again.',
  },
  'iapPurchaseFailedRetry': {
    'en': 'Purchase failed. Please try again.',
    'ar': 'فشلت عملية الشراء. حاول مرة أخرى.',
    'fr': 'Purchase failed. Please try again.',
  },
  'iapVerifyFailedRestoreIos': {
    'en':
        'Purchase verification failed. Tap Restore Purchases to try again, or contact support@themuslimman.com.',
    'ar':
        'فشل التحقق من الشراء. اضغط على استرجاع المشتريات للمحاولة مرة أخرى، أو تواصل مع support@themuslimman.com.',
    'fr':
        'Purchase verification failed. Tap Restore Purchases to try again, or contact support@themuslimman.com.',
  },
  'iapVerifyFailedRetry': {
    'en':
        'Purchase verification failed. Please try again or contact support@themuslimman.com',
    'ar':
        'فشل التحقق من الشراء. حاول مرة أخرى أو تواصل مع support@themuslimman.com',
    'fr':
        'Purchase verification failed. Please try again or contact support@themuslimman.com',
  },
  'iapCouldNotVerifyRestoreIos': {
    'en':
        'Could not verify your purchase. Tap Restore Purchases to try again, or contact support@themuslimman.com',
    'ar':
        'تعذّر التحقق من شرائك. اضغط على استرجاع المشتريات للمحاولة مرة أخرى، أو تواصل مع support@themuslimman.com',
    'fr':
        'Could not verify your purchase. Tap Restore Purchases to try again, or contact support@themuslimman.com',
  },
  'iapCouldNotVerifyContact': {
    'en':
        'Could not verify your purchase. Please contact support@themuslimman.com',
    'ar': 'تعذّر التحقق من شرائك. يرجى التواصل مع support@themuslimman.com',
    'fr':
        'Could not verify your purchase. Please contact support@themuslimman.com',
  },
  'iapSessionExpiredRestore': {
    'en':
        'Your session expired. Please close and reopen the app, then try Restore Purchases.',
    'ar':
        'انتهت صلاحية جلستك. يرجى إغلاق التطبيق وإعادة فتحه، ثم حاول استرجاع المشتريات.',
    'fr':
        'Your session expired. Please close and reopen the app, then try Restore Purchases.',
  },
  'iapAlreadyLinkedAccount': {
    'en':
        'This purchase is already linked to an account. If you previously created an account (email/password), please Sign In to restore it — otherwise contact support@themuslimman.com if you need help.',
    'ar':
        'هذا الشراء مرتبط بالفعل بحساب. إذا كنت قد أنشأت حسابًا مسبقًا (بريد إلكتروني/كلمة مرور)، يرجى تسجيل الدخول لاسترجاعه — وإلا تواصل مع support@themuslimman.com إذا احتجت مساعدة.',
    'fr':
        'This purchase is already linked to an account. If you previously created an account (email/password), please Sign In to restore it — otherwise contact support@themuslimman.com if you need help.',
  },
  'iapCouldNotVerifyStore': {
    'en':
        'We could not verify this purchase with the store. Please try Restore Purchases, or contact support@themuslimman.com.',
    'ar':
        'تعذّر التحقق من هذا الشراء مع المتجر. حاول استرجاع المشتريات، أو تواصل مع support@themuslimman.com.',
    'fr':
        'We could not verify this purchase with the store. Please try Restore Purchases, or contact support@themuslimman.com.',
  },
  'iapVerificationFailedGeneric': {
    'en': 'Verification failed',
    'ar': 'فشل التحقق',
    'fr': 'Verification failed',
  },
  'iapAccessNotConfirmed': {
    'en':
        'Purchase was recorded but access could not be confirmed. Please contact support@themuslimman.com',
    'ar':
        'تم تسجيل الشراء ولكن تعذّر تأكيد الوصول. يرجى التواصل مع support@themuslimman.com',
    'fr':
        'Purchase was recorded but access could not be confirmed. Please contact support@themuslimman.com',
  },
  'refundableAppStore': {
    'en': 'Refundable via App Store',
    'ar': 'قابل للاسترداد عبر آب ستور',
    'fr': 'Refundable via App Store',
  },
  'refundableGooglePlay': {
    'en': 'Refundable via Google Play',
    'ar': 'قابل للاسترداد عبر جوجل بلاي',
    'fr': 'Refundable via Google Play',
  },
  'refund7DayGuarantee': {
    'en': '7-day refund guarantee',
    'ar': 'ضمان استرداد لمدة ٧ أيام',
    'fr': '7-day refund guarantee',
  },
  'refundAnswerIos': {
    'en':
        "Yes. Purchases are refunded through Apple — request one at reportaproblem.apple.com or via Settings > [your name] > Subscriptions on your device, generally within 90 days of purchase. We're also happy to help if you have any issues — just reach out.",
    'ar':
        'نعم. تتم عمليات استرداد الأموال عبر آبل — اطلب استردادًا عبر reportaproblem.apple.com أو من خلال الإعدادات > [اسمك] > الاشتراكات على جهازك، وذلك عادةً خلال ٩٠ يومًا من الشراء. نحن أيضًا سعداء بمساعدتك في أي مشكلة — فقط تواصل معنا.',
  },
  'refundAnswerAndroid': {
    'en':
        "Yes. Purchases are refunded through Google Play — request one from the Google Play app under Menu > Payments & subscriptions within 48 hours, or contact Google Play support after that. We're also happy to help if you have any issues — just reach out.",
    'ar':
        'نعم. تتم عمليات استرداد الأموال عبر جوجل بلاي — اطلب استردادًا من تطبيق جوجل بلاي عبر القائمة > الدفعات والاشتراكات خلال ٤٨ ساعة، أو تواصل مع دعم جوجل بلاي بعد ذلك. نحن أيضًا سعداء بمساعدتك في أي مشكلة — فقط تواصل معنا.',
  },
  'refundAnswerDefault': {
    'en':
        'Yes. If the course is not what you expected, contact us within 7 days for a full refund.',
    'ar':
        'نعم. إذا لم تكن الدورة كما توقعت، تواصل معنا خلال ٧ أيام للحصول على استرداد كامل.',
    'fr':
        'Yes. If the course is not what you expected, contact us within 7 days for a full refund.',
  },
  'stillSwitchingProfiles': {
    'en': 'Please wait — still switching profiles.',
    'ar': 'يرجى الانتظار — لا يزال تبديل الملفات جاريًا.',
    'fr': 'Please wait — still switching profiles.',
  },
  'couldNotSwitchProfile': {
    'en': 'Could not switch profile. Please try again.',
    'ar': 'تعذّر تبديل الملف الشخصي. حاول مرة أخرى.',
    'fr': 'Could not switch profile. Please try again.',
  },
  'stillAddingProfile': {
    'en': 'Please wait — still adding a profile.',
    'ar': 'يرجى الانتظار — لا تزال إضافة الملف جارية.',
    'fr': 'Please wait — still adding a profile.',
  },
  'couldNotCreateProfile': {
    'en': 'Could not create profile.',
    'ar': 'تعذّر إنشاء الملف الشخصي.',
    'fr': 'Could not create profile.',
  },
  'couldNotCreateProfileRetry': {
    'en': 'Could not create profile. Please try again.',
    'ar': 'تعذّر إنشاء الملف الشخصي. حاول مرة أخرى.',
    'fr': 'Could not create profile. Please try again.',
  },
  'stillDeletingProfile': {
    'en': 'Please wait — still deleting a profile.',
    'ar': 'يرجى الانتظار — لا يزال حذف الملف جاريًا.',
    'fr': 'Please wait — still deleting a profile.',
  },
  'couldNotDeleteProfile': {
    'en': 'Could not delete profile.',
    'ar': 'تعذّر حذف الملف الشخصي.',
    'fr': 'Could not delete profile.',
  },
  'couldNotDeleteProfileRetry': {
    'en': 'Could not delete profile. Please try again.',
    'ar': 'تعذّر حذف الملف الشخصي. حاول مرة أخرى.',
    'fr': 'Could not delete profile. Please try again.',
  },
  'stillRenamingProfile': {
    'en': 'Please wait — still renaming a profile.',
    'ar': 'يرجى الانتظار — لا تزال إعادة تسمية الملف جارية.',
    'fr': 'Please wait — still renaming a profile.',
  },
  'couldNotRenameProfile': {
    'en': 'Could not rename profile.',
    'ar': 'تعذّر إعادة تسمية الملف الشخصي.',
    'fr': 'Could not rename profile.',
  },
  'couldNotRenameProfileRetry': {
    'en': 'Could not rename profile. Please try again.',
    'ar': 'تعذّر إعادة تسمية الملف الشخصي. حاول مرة أخرى.',
    'fr': 'Could not rename profile. Please try again.',
  },
  'theMuslimMan': {
    'en': 'The Muslim Man',
    'ar': 'ذا مسلم مان',
    'fr': 'The Muslim Man',
  },

  // ── Dua & Dhikr library (ordinary UI chrome, not sacred text — see
  //    dua_taxonomy_strings.dart for the browsable section/category/
  //    subcategory labels) ───────────────────────────────────────────────
  'duaTabTitle': {
    'en': 'Dua',
    'ar': 'الدعاء',
    'fr': 'Invocation',
    'id': 'Doa',
    'ms': 'Doa',
    'zh': '祈祷',
    'ru': 'Дуа',
    'sw': 'Dua',
    'es': 'Súplica',
    'de': 'Bittgebet',
    'tr': 'Dua',
    'hi': 'दुआ',
    'ur': 'دعا',
    'bn': 'দোয়া',
    'fa': 'دعا',
  },
  'searchDuas': {
    'en': 'Search du\u2019as',
    'ar': 'البحث في الأدعية',
    'fr': 'Rechercher des invocations',
    'id': 'Cari doa',
    'ms': 'Cari doa',
    'zh': '搜索祈祷词',
    'ru': 'Поиск дуа',
    'sw': 'Tafuta dua',
    'es': 'Buscar súplicas',
    'de': 'Bittgebete suchen',
    'tr': 'Dua ara',
    'hi': 'दुआ खोजें',
    'ur': 'دعائیں تلاش کریں',
    'bn': 'দোয়া খুঁজুন',
    'fa': 'جستجوی دعا',
  },
  'favorites': {
    'en': 'Favorites',
    'ar': 'المفضلة',
    'fr': 'Favoris',
    'id': 'Favorit',
    'ms': 'Kegemaran',
    'zh': '收藏',
    'ru': 'Избранное',
    'sw': 'Vipendwa',
    'es': 'Favoritos',
    'de': 'Favoriten',
    'tr': 'Favoriler',
    'hi': 'पसंदीदा',
    'ur': 'پسندیدہ',
    'bn': 'প্রিয়',
    'fa': 'موردعلاقه\u200cها',
  },
  'forYourself': {
    'en': 'Dua for Myself',
    'ar': 'دعاء لنفسي',
    'fr': 'Doua pour moi',
    'id': 'Doa untuk Diriku',
    'ms': 'Doa untuk Diri Saya',
    'zh': '为我自己祈祷',
    'ru': 'Дуа для себя',
    'sw': 'Dua kwa ajili yangu',
    'es': 'Dua para mí',
    'de': 'Dua für mich',
    'tr': 'Kendim için dua',
    'hi': 'अपने लिए दुआ',
    'ur': 'اپنے لیے دعا',
    'bn': 'নিজের জন্য দোয়া',
    'fa': 'دعا برای خودم',
  },
  'forYourselfSubtitle': {
    'en': 'Pick a topic, or walk through all of them.',
    'ar': 'اختر موضوعًا، أو مرّ عليها كلها.',
    'fr': 'Choisis un sujet, ou parcours-les tous.',
    'id': 'Pilih satu topik, atau jalani semuanya.',
    'ms': 'Pilih satu topik, atau lalui semuanya.',
    'zh': '选一个主题，或依次走过全部。',
    'ru': 'Выберите тему или пройдите все по очереди.',
    'sw': 'Chagua mada, au pitia zote.',
    'es': 'Elige un tema, o recórrelos todos.',
    'de': 'Wähle ein Thema, oder geh sie alle durch.',
    'tr': 'Bir konu seç, ya da hepsini sırayla geç.',
    'hi': 'एक विषय चुनें, या सब पर चलें।',
    'ur': 'ایک موضوع چنیں، یا سب پر چلیں۔',
    'bn': 'একটি বিষয় বেছে নিন, অথবা সবগুলোতে যান।',
    'fa': 'یک موضوع انتخاب کن، یا همه را یکی‌یکی بگذر.',
  },
  'howAreYouFeeling': {
    'en': 'How are you feeling?',
    'ar': 'كيف تشعر؟',
    'fr': 'Comment vous sentez-vous ?',
    'id': 'Bagaimana perasaanmu?',
    'ms': 'Bagaimana perasaan anda?',
    'zh': '你现在感觉怎么样？',
    'ru': 'Как вы себя чувствуете?',
    'sw': 'Unajisikiaje?',
    'es': '¿Cómo te sientes?',
    'de': 'Wie fühlst du dich?',
    'tr': 'Nasıl hissediyorsun?',
    'hi': 'आप कैसा महसूस कर रहे हैं?',
    'ur': 'آپ کیسا محسوس کر رہے ہیں؟',
    'bn': 'আপনি কেমন অনুভব করছেন?',
    'fa': 'چه احساسی دارید؟',
  },
  'feelingGrateful': {
    'en': 'Grateful',
    'ar': 'شاكر',
    'fr': 'Reconnaissant',
    'id': 'Bersyukur',
    'ms': 'Bersyukur',
    'zh': '感恩',
    'ru': 'Благодарный',
    'sw': 'Nashukuru',
    'es': 'Agradecido',
    'de': 'Dankbar',
    'tr': 'Şükürde',
    'hi': 'शुक्रगुजार',
    'ur': 'شکرگزار',
    'bn': 'কৃতজ্ঞ',
    'fa': 'سپاسگزار',
  },
  'feelingWorried': {
    'en': 'Worried',
    'ar': 'قلق',
    'fr': 'Inquiet',
    'id': 'Khawatir',
    'ms': 'Bimbang',
    'zh': '忧虑',
    'ru': 'Тревожно',
    'sw': 'Nina wasiwasi',
    'es': 'Preocupado',
    'de': 'Besorgt',
    'tr': 'Endişeli',
    'hi': 'चिंतित',
    'ur': 'فکرمند',
    'bn': 'চিন্তিত',
    'fa': 'نگران',
  },
  'feelingSad': {
    'en': 'Sad',
    'ar': 'حزين',
    'fr': 'Triste',
    'id': 'Sedih',
    'ms': 'Sedih',
    'zh': '难过',
    'ru': 'Грустно',
    'sw': 'Nina huzuni',
    'es': 'Triste',
    'de': 'Traurig',
    'tr': 'Üzgün',
    'hi': 'उदास',
    'ur': 'غمگین',
    'bn': 'দুঃখিত',
    'fa': 'غمگین',
  },
  'feelingAngry': {
    'en': 'Angry',
    'ar': 'غاضب',
    'fr': 'En colère',
    'id': 'Marah',
    'ms': 'Marah',
    'zh': '生气',
    'ru': 'Злюсь',
    'sw': 'Nina hasira',
    'es': 'Enojado',
    'de': 'Wütend',
    'tr': 'Öfkeli',
    'hi': 'गुस्सा',
    'ur': 'غصے میں',
    'bn': 'রাগান্বিত',
    'fa': 'عصبانی',
  },
  'feelingAfraid': {
    'en': 'Afraid',
    'ar': 'خائف',
    'fr': 'Effrayé',
    'id': 'Takut',
    'ms': 'Takut',
    'zh': '害怕',
    'ru': 'Мне страшно',
    'sw': 'Nina hofu',
    'es': 'Con miedo',
    'de': 'Ängstlich',
    'tr': 'Korkuyorum',
    'hi': 'डरा हुआ',
    'ur': 'خوفزدہ',
    'bn': 'ভীত',
    'fa': 'ترسیده',
  },
  'feelingSick': {
    'en': 'Sick',
    'ar': 'مريض',
    'fr': 'Malade',
    'id': 'Sakit',
    'ms': 'Sakit',
    'zh': '生病',
    'ru': 'Болею',
    'sw': 'Ninaumwa',
    'es': 'Enfermo',
    'de': 'Krank',
    'tr': 'Hastayım',
    'hi': 'बीमार',
    'ur': 'بیمار',
    'bn': 'অসুস্থ',
    'fa': 'بیمار',
  },
  'feelingInPain': {
    'en': 'In pain',
    'ar': 'أتألم',
    'fr': 'J\'ai mal',
    'id': 'Kesakitan',
    'ms': 'Kesakitan',
    'zh': '疼痛',
    'ru': 'Мне больно',
    'sw': 'Nina maumivu',
    'es': 'Con dolor',
    'de': 'Ich habe Schmerzen',
    'tr': 'Ağrım var',
    'hi': 'दर्द में',
    'ur': 'درد میں',
    'bn': 'ব্যথায়',
    'fa': 'درد دارم',
  },
  'duaMasterIstighfar': {
    'en': 'Master of Istighfar',
    'ar': 'سيد الاستغفار',
    'fr': 'Maître du repentir',
    'id': 'Sayyidul Istighfar',
    'ms': 'Sayyidul Istighfar',
    'zh': '求恕之首',
    'ru': 'Лучшая мольба о прощении',
    'sw': 'Dua bora ya msamaha',
    'es': 'La mejor súplica de perdón',
    'de': 'Die beste Bitte um Vergebung',
    'tr': 'Seyyidü\'l-İstiğfar',
    'hi': 'इस्तिग़फ़ार की सबसे बड़ी दुआ',
    'ur': 'سید الاستغفار',
    'bn': 'সাইয়িদুল ইস্তিগফার',
    'fa': 'سید استغفار',
  },
  'duaForDebt': {
    'en': 'Dua for debt',
    'ar': 'دعاء من الدَّين',
    'fr': 'Invocation contre la dette',
    'id': 'Doa terbebas dari utang',
    'ms': 'Doa terlepas daripada hutang',
    'zh': '摆脱债务的祈祷',
    'ru': 'Дуа от долга',
    'sw': 'Dua ya kuondolewa deni',
    'es': 'Dua por la deuda',
    'de': 'Bittgebet gegen Schulden',
    'tr': 'Borç duası',
    'hi': 'क़र्ज़ से दुआ',
    'ur': 'قرض سے دعا',
    'bn': 'ঋণ থেকে দোয়া',
    'fa': 'دعا برای رهایی از بدهی',
  },
  'duaMyselfHowFeeling': {
    'en': 'How I\'m Feeling',
    'ar': 'كيف أشعر',
    'fr': 'Comment je me sens',
    'id': 'Bagaimana perasaanku',
    'ms': 'Bagaimana perasaan saya',
    'zh': '我的感受',
    'ru': 'Как я себя чувствую',
    'sw': 'Najisikiaje',
    'es': 'Cómo me siento',
    'de': 'Wie ich mich fühle',
    'tr': 'Nasıl hissediyorum',
    'hi': 'मैं कैसा महसूस कर रहा हूँ',
    'ur': 'میں کیسا محسوس کر رہا ہوں',
    'bn': 'আমি কেমন অনুভব করছি',
    'fa': 'چه احساسی دارم',
  },
  'duaMyselfSayyid': {
    'en': 'Sayyid al-Istighfar',
    'ar': 'سيد الاستغفار',
    'fr': 'Sayyid al-Istighfar',
    'id': 'Sayyidul Istighfar',
    'ms': 'Sayyidul Istighfar',
    'zh': '求恕之首',
    'ru': 'Саййид аль-истигфар',
    'sw': 'Sayyid al-Istighfar',
    'es': 'Sayyid al-Istighfar',
    'de': 'Sayyid al-Istighfar',
    'tr': 'Seyyidü\'l-İstiğfar',
    'hi': 'सय्यिद अल-इस्तिग़फ़ार',
    'ur': 'سید الاستغفار',
    'bn': 'সাইয়িদুল ইস্তিগফার',
    'fa': 'سید استغفار',
  },
  'duaMyselfForgiveness': {
    'en': 'Forgiveness and Repentance',
    'ar': 'المغفرة والتوبة',
    'fr': 'Pardon et repentir',
    'id': 'Ampunan dan tobat',
    'ms': 'Keampunan dan taubat',
    'zh': '饶恕与忏悔',
    'ru': 'Прощение и покаяние',
    'sw': 'Msamaha na toba',
    'es': 'Perdón y arrepentimiento',
    'de': 'Vergebung und Reue',
    'tr': 'Bağışlanma ve tövbe',
    'hi': 'माफ़ी और तौबा',
    'ur': 'مغفرت اور توبہ',
    'bn': 'ক্ষমা ও তওবা',
    'fa': 'آمرزش و توبه',
  },
  'duaMyselfDebt': {
    'en': 'Debt and Financial Hardship',
    'ar': 'الدَّين وضيق المال',
    'fr': 'Dette et gêne financière',
    'id': 'Utang dan kesulitan rezeki',
    'ms': 'Hutang dan kesempitan rezeki',
    'zh': '债务与经济困难',
    'ru': 'Долг и материальная нужда',
    'sw': 'Deni na shida ya mali',
    'es': 'Deuda y apuro económico',
    'de': 'Schulden und Geldnot',
    'tr': 'Borç ve geçim sıkıntısı',
    'hi': 'क़र्ज़ और आर्थिक तंगी',
    'ur': 'قرض اور مالی تنگی',
    'bn': 'ঋণ ও আর্থিক কষ্ট',
    'fa': 'بدهی و تنگی روزی',
  },
  'duaMyselfHealth': {
    'en': 'Health and Healing',
    'ar': 'الصحة والشفاء',
    'fr': 'Santé et guérison',
    'id': 'Kesehatan dan kesembuhan',
    'ms': 'Kesihatan dan kesembuhan',
    'zh': '健康与治愈',
    'ru': 'Здоровье и исцеление',
    'sw': 'Afya na uponyaji',
    'es': 'Salud y curación',
    'de': 'Gesundheit und Heilung',
    'tr': 'Sağlık ve şifa',
    'hi': 'सेहत और शिफ़ा',
    'ur': 'صحت اور شفا',
    'bn': 'স্বাস্থ্য ও আরোগ্য',
    'fa': 'سلامت و شفا',
  },
  'duaMyselfGuidance': {
    'en': 'Guidance and Steadfastness',
    'ar': 'الهداية والثبات',
    'fr': 'Guidance et fermeté',
    'id': 'Petunjuk dan keteguhan',
    'ms': 'Petunjuk dan keteguhan',
    'zh': '引导与坚定',
    'ru': 'Прямой путь и стойкость',
    'sw': 'Uongofu na uthabiti',
    'es': 'Guía y firmeza',
    'de': 'Rechtleitung und Standhaftigkeit',
    'tr': 'Hidayet ve sebat',
    'hi': 'हिदायत और थिरता',
    'ur': 'ہدایت اور ثابت قدمی',
    'bn': 'হিদায়াত ও অবিচলতা',
    'fa': 'هدایت و پایداری',
  },
  'duaMyselfProvision': {
    'en': 'Provision and Blessings',
    'ar': 'الرزق والبركة',
    'fr': 'Subsistance et bénédiction',
    'id': 'Rezeki dan berkah',
    'ms': 'Rezeki dan berkat',
    'zh': '给养与吉庆',
    'ru': 'Удел и благодать',
    'sw': 'Riziki na baraka',
    'es': 'Sustento y bendición',
    'de': 'Versorgung und Segen',
    'tr': 'Rızık ve bereket',
    'hi': 'रिज़्क़ और बरकत',
    'ur': 'رزق اور برکت',
    'bn': 'রিযিক ও বরকত',
    'fa': 'روزی و برکت',
  },
  'duaMyselfProtection': {
    'en': 'Protection',
    'ar': 'الحفظ',
    'fr': 'Protection',
    'id': 'Perlindungan',
    'ms': 'Perlindungan',
    'zh': '护佑',
    'ru': 'Защита',
    'sw': 'Ulinzi',
    'es': 'Protección',
    'de': 'Schutz',
    'tr': 'Korunma',
    'hi': 'हिफ़ाज़त',
    'ur': 'حفاظت',
    'bn': 'সুরক্ষা',
    'fa': 'حفاظت',
  },
  'duaMyselfGratitude': {
    'en': 'Gratitude',
    'ar': 'الشكر',
    'fr': 'Gratitude',
    'id': 'Syukur',
    'ms': 'Syukur',
    'zh': '感恩',
    'ru': 'Благодарность',
    'sw': 'Shukrani',
    'es': 'Gratitud',
    'de': 'Dankbarkeit',
    'tr': 'Şükür',
    'hi': 'शुक्र',
    'ur': 'شکر',
    'bn': 'কৃতজ্ঞতা',
    'fa': 'سپاس',
  },
  'duaMyselfDunya': {
    'en': 'This Life and the Hereafter',
    'ar': 'الدنيا والآخرة',
    'fr': 'Cette vie et l\'au-delà',
    'id': 'Dunia dan akhirat',
    'ms': 'Dunia dan akhirat',
    'zh': '今世与后世',
    'ru': 'Эта жизнь и вечная',
    'sw': 'Dunia na akhera',
    'es': 'Esta vida y la otra',
    'de': 'Diesseits und Jenseits',
    'tr': 'Dünya ve ahiret',
    'hi': 'दुनिया और आख़िरत',
    'ur': 'دنیا اور آخرت',
    'bn': 'দুনিয়া ও আখিরাত',
    'fa': 'دنیا و آخرت',
  },
  'duaMyselfEverythingBadge': {
    'en': 'At your own pace',
    'ar': 'على مهلك',
    'fr': 'À votre rythme',
    'id': 'Sesuai waktu Anda',
    'ms': 'Ikut rentak anda',
    'zh': '按自己的节奏',
    'ru': 'В своём темпе',
    'sw': 'Kwa kasi yako',
    'es': 'A tu ritmo',
    'de': 'In deinem Tempo',
    'tr': 'Kendi hızında',
    'hi': 'अपनी गति से',
    'ur': 'اپنی رفتار سے',
    'bn': 'নিজের গতিতে',
    'fa': 'با آهنگ خودتان',
  },
  'duaMyselfIndividualHeading': {
    'en': 'Individual dua',
    'ar': 'دعاء واحد',
    'fr': 'Doua individuelle',
    'id': 'Doa satu per satu',
    'ms': 'Doa satu persatu',
    'zh': '单独的祈祷',
    'ru': 'Отдельное дуа',
    'sw': 'Dua moja',
    'es': 'Dua individual',
    'de': 'Einzelnes Bittgebet',
    'tr': 'Tek dua',
    'hi': 'अलग दुआ',
    'ur': 'الگ دعا',
    'bn': 'আলাদা দোয়া',
    'fa': 'دعای جدا',
  },
  'duaMyselfEverything': {
    'en': 'Start a Guided Dua',
    'ar': 'ابدأ دعاءً موجَّهًا',
    'fr': 'Commencer une doua guidée',
    'id': 'Mulai doa terpandu',
    'ms': 'Mulakan doa berpandu',
    'zh': '开始一段引导祈祷',
    'ru': 'Начать дуа с подсказками',
    'sw': 'Anza dua inayoongozwa',
    'es': 'Empezar una dua guiada',
    'de': 'Ein geführtes Bittgebet beginnen',
    'tr': 'Yönlendirmeli duaya başla',
    'hi': 'मार्गदर्शित दुआ शुरू करें',
    'ur': 'رہنمائی والی دعا شروع کریں',
    'bn': 'পরিচালিত দোয়া শুরু করুন',
    'fa': 'شروع دعای راهنما',
  },
  'duaMyselfEverythingBody': {
    'en': 'A selection of duas for different parts of your life.',
    'ar': 'مجموعة من الأدعية لجوانب مختلفة من حياتك.',
    'fr': 'Une sélection de douas pour différentes parties de votre vie.',
    'id': 'Pilihan doa untuk berbagai bagian hidup Anda.',
    'ms': 'Pilihan doa untuk pelbagai bahagian hidup anda.',
    'zh': '为生活的不同方面准备的一些祈祷。',
    'ru': 'Подборка дуа для разных сторон вашей жизни.',
    'sw': 'Duas zilizochaguliwa kwa sehemu mbalimbali za maisha yako.',
    'es': 'Una selección de duas para distintas partes de tu vida.',
    'de':
        'Eine Auswahl von Bittgebeten für verschiedene Bereiche deines Lebens.',
    'tr': 'Hayatının farklı yanları için seçilmiş dualar.',
    'hi': 'आपकी ज़िंदगी के अलग-अलग हिस्सों के लिए कुछ दुआएँ।',
    'ur': 'آپ کی زندگی کے مختلف حصوں کے لیے چند دعائیں۔',
    'bn': 'আপনার জীবনের বিভিন্ন অংশের জন্য কিছু দোয়া।',
    'fa': 'گزیده‌ای از دعاها برای بخش‌های مختلف زندگی‌تان.',
  },
  'duaMyselfOrChoose': {
    'en': 'Or choose what\u2019s on your heart.',
    'ar': 'أو اختر ما في قلبك.',
    'fr': 'Ou choisissez ce qui est sur votre cœur.',
    'id': 'Atau pilih apa yang ada di hati Anda.',
    'ms': 'Atau pilih apa yang ada di hati anda.',
    'zh': '或者，选择此刻心上的事。',
    'ru': 'Или выберите то, что у вас на сердце.',
    'sw': 'Au chagua lililo moyoni mwako.',
    'es': 'O elige lo que tienes en el corazón.',
    'de': 'Oder wähle, was dir auf dem Herzen liegt.',
    'tr': 'Ya da kalbinde olanı seç.',
    'hi': 'या चुनें कि दिल पर क्या है।',
    'ur': 'یا چنیں کہ دل پر کیا ہے۔',
    'bn': 'অথবা বেছে নিন হৃদয়ে কী আছে।',
    'fa': 'یا آنچه بر دل دارید را انتخاب کنید.',
  },
  'duaMyselfOwnWords': {
    'en': 'In your own words',
    'ar': 'بكلماتك',
    'fr': 'Avec vos mots',
    'id': 'Dengan kata-kata Anda',
    'ms': 'Dengan kata-kata anda',
    'zh': '用自己的话',
    'ru': 'Своими словами',
    'sw': 'Kwa maneno yako',
    'es': 'Con tus palabras',
    'de': 'In deinen eigenen Worten',
    'tr': 'Kendi sözlerinle',
    'hi': 'अपने शब्दों में',
    'ur': 'اپنے الفاظ میں',
    'bn': 'নিজের কথায়',
    'fa': 'با کلمات خودتان',
  },
  'duaMyselfSuggestion': {
    'en': 'Suggestion',
    'ar': 'اقتراح',
    'fr': 'Proposition',
    'id': 'Saran',
    'ms': 'Cadangan',
    'zh': '建议',
    'ru': 'Подсказка',
    'sw': 'Pendekezo',
    'es': 'Sugerencia',
    'de': 'Vorschlag',
    'tr': 'Öneri',
    'hi': 'सुझाव',
    'ur': 'تجویز',
    'bn': 'পরামর্শ',
    'fa': 'پیشنهاد',
  },
  'duaMyselfAuto': {
    'en': 'Auto-advance',
    'ar': 'انتقال تلقائي',
    'fr': 'Avance automatique',
    'id': 'Lanjut otomatis',
    'ms': 'Maju automatik',
    'zh': '自动继续',
    'ru': 'Само переход',
    'sw': 'Endelea kiotomatiki',
    'es': 'Avance automático',
    'de': 'Automatisch weiter',
    'tr': 'Kendiliğinden ilerle',
    'hi': 'अपने आप आगे',
    'ur': 'خود آگے',
    'bn': 'নিজে এগোবে',
    'fa': 'پیشروی خودکار',
  },
  'duaMyselfPrevious': {
    'en': 'Previous',
    'ar': 'السابق',
    'fr': 'Précédent',
    'id': 'Sebelumnya',
    'ms': 'Sebelum ini',
    'zh': '上一个',
    'ru': 'Предыдущее',
    'sw': 'Iliyotangulia',
    'es': 'Anterior',
    'de': 'Vorherige',
    'tr': 'Önceki',
    'hi': 'पिछली',
    'ur': 'پچھلی',
    'bn': 'আগেরটি',
    'fa': 'قبلی',
  },
  'duaMyselfBackToDua': {
    'en': 'Back to the du\'a',
    'ar': 'ارجع إلى الدعاء',
    'fr': 'Revenir à la doua',
    'id': 'Kembali ke doa',
    'ms': 'Kembali kepada doa',
    'zh': '返回这段祈祷',
    'ru': 'Вернуться к дуа',
    'sw': 'Rudi kwenye dua',
    'es': 'Volver a la dua',
    'de': 'Zurück zum Bittgebet',
    'tr': 'Duaya dön',
    'hi': 'दुआ पर वापस',
    'ur': 'دعا پر واپس',
    'bn': 'দোয়ায় ফিরুন',
    'fa': 'بازگشت به دعا',
  },
  'duaMyselfReadHadith': {
    'en': 'Read the full hadith',
    'ar': 'اقرأ الحديث كاملاً',
    'fr': 'Lire le hadith en entier',
    'id': 'Baca hadis selengkapnya',
    'ms': 'Baca hadis penuh',
    'zh': '阅读完整圣训',
    'ru': 'Прочитать хадис целиком',
    'sw': 'Soma hadithi yote',
    'es': 'Leer el hadiz completo',
    'de': 'Den ganzen Hadith lesen',
    'tr': 'Hadisin tamamını oku',
    'hi': 'पूरी हदीस पढ़ें',
    'ur': 'پوری حدیث پڑھیں',
    'bn': 'পুরো হাদিস পড়ুন',
    'fa': 'حدیث کامل را بخوانید',
  },
  'duaMyselfReadRest': {
    'en': 'Read the rest',
    'ar': 'اقرأ الباقي',
    'fr': 'Lire la suite',
    'id': 'Baca lanjutannya',
    'ms': 'Baca yang selebihnya',
    'zh': '阅读其余部分',
    'ru': 'Прочитать остальное',
    'sw': 'Soma vilivyobaki',
    'es': 'Leer el resto',
    'de': 'Den Rest lesen',
    'tr': 'Devamını oku',
    'hi': 'बाकी पढ़ें',
    'ur': 'باقی پڑھیں',
    'bn': 'বাকি অংশ পড়ুন',
    'fa': 'ادامه را بخوانید',
  },
  'duaMyselfPauseScroll': {
    'en': 'Pause scrolling',
    'ar': 'أوقف التمرير',
    'fr': 'Arrêter le défilement',
    'id': 'Jeda guliran',
    'ms': 'Jeda tatalan',
    'zh': '暂停滚动',
    'ru': 'Остановить прокрутку',
    'sw': 'Sitisha usogezaji',
    'es': 'Pausar el desplazamiento',
    'de': 'Scrollen anhalten',
    'tr': 'Kaydırmayı durdur',
    'hi': 'स्क्रॉल रोकें',
    'ur': 'سکرول روکیں',
    'bn': 'স্ক্রল থামান',
    'fa': 'توقف حرکت متن',
  },
  'duaMyselfResumeScroll': {
    'en': 'Resume scrolling',
    'ar': 'تابع التمرير',
    'fr': 'Reprendre le défilement',
    'id': 'Lanjutkan guliran',
    'ms': 'Sambung tatalan',
    'zh': '继续滚动',
    'ru': 'Продолжить прокрутку',
    'sw': 'Endelea kusogeza',
    'es': 'Reanudar el desplazamiento',
    'de': 'Scrollen fortsetzen',
    'tr': 'Kaydırmaya devam et',
    'hi': 'स्क्रॉल फिर चलाएँ',
    'ur': 'سکرول دوبارہ چلائیں',
    'bn': 'স্ক্রল চালু করুন',
    'fa': 'ادامهٔ حرکت متن',
  },
  'duaMyselfYunusTitle': {
    'en': 'The du\'a of Yunus in distress',
    'ar': 'دعاء يونس في الكرب',
    'fr': 'La doua de Yunus dans la détresse',
    'id': 'Doa Yunus dalam kesempitan',
    'ms': 'Doa Yunus ketika sempit',
    'zh': '尤努斯在困苦中的祈祷',
    'ru': 'Дуа Юнуса в беде',
    'sw': 'Dua ya Yunus katika dhiki',
    'es': 'La dua de Yunus en la angustia',
    'de': 'Das Bittgebet von Yunus in der Bedrängnis',
    'tr': 'Yunus\'un sıkıntıdaki duası',
    'hi': 'मुसीबत में यूनुस की दुआ',
    'ur': 'تنگی میں یونس کی دعا',
    'bn': 'সংকটে ইউনুসের দোয়া',
    'fa': 'دعای یونس در سختی',
  },
  'duaMyselfHealingTitle': {
    'en': 'A du\'a asking Allah for healing',
    'ar': 'دعاء تطلب به الشفاء من الله',
    'fr': 'Une doua pour demander à Allah la guérison',
    'id': 'Doa memohon kesembuhan kepada Allah',
    'ms': 'Doa memohon kesembuhan daripada Allah',
    'zh': '向真主祈求治愈的祈祷',
    'ru': 'Дуа с просьбой к Аллаху об исцелении',
    'sw': 'Dua ya kuomba uponyaji kwa Mwenyezi Mungu',
    'es': 'Una dua pidiendo a Allah la curación',
    'de': 'Ein Bittgebet an Allah um Heilung',
    'tr': 'Allah\'tan şifa dilemek için bir dua',
    'hi': 'अल्लाह से शिफ़ा माँगने की दुआ',
    'ur': 'اللہ سے شفا مانگنے کی دعا',
    'bn': 'আল্লাহর কাছে আরোগ্য চাওয়ার দোয়া',
    'fa': 'دعایی برای شفا خواستن از خداوند',
  },
  'duaMyselfHalalTitle': {
    'en': 'Asking for enough through what is halal',
    'ar': 'طلب الكفاية بما أحل الله',
    'fr': 'Demander de suffire par ce qui est licite',
    'id': 'Memohon kecukupan dari yang halal',
    'ms': 'Memohon kecukupan melalui yang halal',
    'zh': '求真主以合法之物使你足够',
    'ru': 'Просить достатка через дозволенное',
    'sw': 'Kuomba ukitosheke kwa halali',
    'es': 'Pedir lo suficiente a través de lo lícito',
    'de': 'Um Genüge durch das Erlaubte bitten',
    'tr': 'Helal olanla yetinmeyi dilemek',
    'hi': 'हलाल से काफ़ी होने की दुआ',
    'ur': 'حلال سے کفایت مانگنا',
    'bn': 'হালালের মাধ্যমে যথেষ্টতা চাওয়া',
    'fa': 'درخواست کفایت از راه حلال',
  },
  'duaMyselfStoppingTitle': {
    'en': 'When stopping at a place',
    'ar': 'عند النزول في مكان',
    'fr': 'En s\'arrêtant quelque part',
    'id': 'Saat singgah di suatu tempat',
    'ms': 'Apabila berhenti di suatu tempat',
    'zh': '在一处停留时',
    'ru': 'Когда останавливаешься где-то',
    'sw': 'Unaposimama mahali',
    'es': 'Al detenerse en un lugar',
    'de': 'Beim Anhalten an einem Ort',
    'tr': 'Bir yerde durunca',
    'hi': 'कहीं रुकने पर',
    'ur': 'کسی جگہ ٹھہرنے پر',
    'bn': 'কোথাও থামলে',
    'fa': 'هنگام توقف در جایی',
  },
  'duaMyselfHardPraiseTitle': {
    'en': 'Praising Allah even when things are difficult',
    'ar': 'حمد الله حتى حين يشتد الأمر',
    'fr': 'Louer Allah même quand c\'est difficile',
    'id': 'Memuji Allah meski keadaan sulit',
    'ms': 'Memuji Allah walaupun keadaan sukar',
    'zh': '即便艰难也赞美真主',
    'ru': 'Хвала Аллаху, даже когда трудно',
    'sw': 'Kumsifu Mwenyezi Mungu hata mambo yakiwa magumu',
    'es': 'Alabar a Allah incluso cuando es difícil',
    'de': 'Allah loben, auch wenn es schwer ist',
    'tr': 'Zor olsa da Allah\'a hamd etmek',
    'hi': 'मुश्किल में भी अल्लाह की तारीफ़',
    'ur': 'مشکل میں بھی اللہ کی حمد',
    'bn': 'কঠিন সময়েও আল্লাহর প্রশংসা',
    'fa': 'ستایش خداوند حتی وقتی کار دشوار است',
  },
  'duaMyselfNoteGrateful': {
    'en':
        'The Prophet ﷺ took Mu\'adh\'s hand, told him that he loved him, and taught him to say this after every prayer.',
    'ar':
        'أخذ النبي ﷺ بيد معاذ، وأخبره أنه يحبه، وعلّمه أن يقول هذا بعد كل صلاة.',
    'fr':
        'Le Prophète ﷺ prit la main de Mu\'adh, lui dit qu\'il l\'aimait, et lui apprit à dire ceci après chaque prière.',
    'id':
        'Nabi ﷺ memegang tangan Mu\'adz, mengatakan bahwa beliau mencintainya, dan mengajarinya doa ini setelah setiap salat.',
    'ms':
        'Nabi ﷺ memegang tangan Mu\'adz, memberitahu bahawa Baginda mengasihinya, dan mengajarinya doa ini selepas setiap solat.',
    'zh': '先知 ﷺ 握住穆阿兹的手，告诉他他爱他，并教他在每次礼拜后念这段。',
    'ru':
        'Пророк ﷺ взял Муаза за руку, сказал, что любит его, и научил говорить это после каждой молитвы.',
    'sw':
        'Mtume ﷺ alimshika Muadh mkono, akamwambia anampenda, na akamfundisha kusema hii baada ya kila swala.',
    'es':
        'El Profeta ﷺ tomó la mano de Mu\'adh, le dijo que lo amaba y le enseñó a decir esto después de cada oración.',
    'de':
        'Der Prophet ﷺ nahm Mu\'adh bei der Hand, sagte ihm, dass er ihn liebe, und lehrte ihn, dies nach jedem Gebet zu sagen.',
    'tr':
        'Peygamber ﷺ Muaz\'ın elini tuttu, onu sevdiğini söyledi ve bunu her namazdan sonra söylemesini öğretti.',
    'hi':
        'नबी ﷺ ने मुआज़ का हाथ पकड़ा, कहा कि वे उनसे मुहब्बत करते हैं, और हर नमाज़ के बाद यह पढ़ना सिखाया।',
    'ur':
        'نبی ﷺ نے معاذ کا ہاتھ پکڑا، بتایا کہ وہ ان سے محبت کرتے ہیں، اور ہر نماز کے بعد یہ پڑھنا سکھایا۔',
    'bn':
        'নবী ﷺ মুআযের হাত ধরে বললেন তিনি তাকে ভালোবাসেন, এবং প্রতি নামাজের পর এটি বলতে শেখালেন।',
    'fa':
        'پیامبر ﷺ دست معاذ را گرفت، گفت که او را دوست دارد، و آموخت که این را پس از هر نماز بگوید.',
  },
  'duaMyselfNoteWorried': {
    'en':
        'Yunus, peace be upon him, called with these words in the darkness, and Allah answered him and rescued him from anguish.',
    'ar':
        'نادى يونس عليه السلام بهذه الكلمات في الظلمات، فاستجاب الله له ونجّاه من الغم.',
    'fr':
        'Yunus, que la paix soit sur lui, appela avec ces mots dans les ténèbres, et Allah l\'exauça et le délivra de l\'angoisse.',
    'id':
        'Yunus, alaihissalam, menyeru dengan kata-kata ini dalam kegelapan, lalu Allah mengabulkannya dan menyelamatkannya dari kesedihan.',
    'ms':
        'Yunus, alaihissalam, menyeru dengan kata-kata ini dalam kegelapan, lalu Allah memperkenankannya dan menyelamatkannya daripada kesedihan.',
    'zh': '尤努斯（愿他平安）在黑暗中这样呼求，真主应答了他，并把他从忧苦中救出。',
    'ru':
        'Юнус, мир ему, воззвал этими словами во тьме, и Аллах ответил ему и спас его от тоски.',
    'sw':
        'Yunus, amani iwe juu yake, aliomba kwa maneno haya gizani, na Mwenyezi Mungu akamwitikia na kumwokoa kutoka katika dhiki.',
    'es':
        'Yunus, la paz sea con él, llamó con estas palabras en la oscuridad, y Allah le respondió y lo rescató de la angustia.',
    'de':
        'Yunus, Friede sei auf ihm, rief mit diesen Worten in der Dunkelheit, und Allah erhörte ihn und rettete ihn aus dem Kummer.',
    'tr':
        'Yunus, aleyhisselam, karanlıkta bu sözlerle çağırdı. Allah onu kabul etti ve sıkıntıdan kurtardı.',
    'hi':
        'यूनुस, उन पर सलाम हो, ने अंधेरे में ये शब्द कहे, और अल्लाह ने उनकी सुनी और उन्हें ग़म से निकाल लिया।',
    'ur':
        'یونس علیہ السلام نے اندھیروں میں یہ کلمات کہے، اللہ نے ان کی دعا قبول کی اور انہیں غم سے نکالا۔',
    'bn':
        'ইউনুস আলাইহিস সালাম অন্ধকারে এই কথাগুলো বলে ডাকলেন, আল্লাহ তার ডাকে সাড়া দিলেন এবং তাকে দুঃখ থেকে উদ্ধার করলেন।',
    'fa':
        'یونس، درود بر او، در تاریکی‌ها با این کلمات ندا داد، و خداوند او را اجابت کرد و از اندوه نجات داد.',
  },
  'duaMyselfNoteSad': {
    'en':
        'These are the opening words of a longer du\'a the Prophet ﷺ used to say.',
    'ar': 'هذه بداية دعاء أطول كان النبي ﷺ يقوله.',
    'fr':
        'Ce sont les premiers mots d\'une doua plus longue que le Prophète ﷺ avait l\'habitude de dire.',
    'id':
        'Ini adalah awal dari doa yang lebih panjang yang biasa diucapkan Nabi ﷺ.',
    'ms':
        'Ini ialah permulaan doa yang lebih panjang yang biasa dibaca oleh Nabi ﷺ.',
    'zh': '这是先知 ﷺ 常念的一段较长祈祷的开头。',
    'ru': 'Это начало более длинного дуа, которое Пророк ﷺ часто произносил.',
    'sw':
        'Haya ni maneno ya kwanza ya dua ndefu ambayo Mtume ﷺ alikuwa akiisema.',
    'es':
        'Estas son las primeras palabras de una dua más larga que el Profeta ﷺ solía decir.',
    'de':
        'Das sind die ersten Worte eines längeren Bittgebets, das der Prophet ﷺ zu sprechen pflegte.',
    'tr':
        'Bunlar, Peygamber ﷺ\'in söylediği daha uzun bir duanın ilk sözleridir.',
    'hi': 'ये एक लंबी दुआ के शुरू के शब्द हैं जो नबी ﷺ पढ़ा करते थे।',
    'ur': 'یہ ایک لمبی دعا کے شروع کے الفاظ ہیں جو نبی ﷺ پڑھا کرتے تھے۔',
    'bn': 'এগুলো একটি দীর্ঘ দোয়ার শুরুর কথা, যা নবী ﷺ বলতেন।',
    'fa': 'این آغاز دعای بلندتری است که پیامبر ﷺ می‌گفت.',
  },
  'duaMyselfNoteSadMore': {
    'en':
        'The rest asks refuge from inability and laziness, from cowardice and miserliness, from the burden of debt, and from being overpowered by people.',
    'ar':
        'وباقي الدعاء استعاذة من العجز والكسل، والجبن والبخل، وضَلَع الدَّين، وغلبة الرجال.',
    'fr':
        'La suite demande protection contre l\'incapacité et la paresse, la lâcheté et l\'avarice, le poids de la dette, et le fait d\'être dominé par les gens.',
    'id':
        'Lanjutannya memohon perlindungan dari lemah dan malas, takut dan kikir, beban utang, dan dikuasai orang.',
    'ms':
        'Selebihnya memohon perlindungan daripada lemah dan malas, penakut dan bakhil, beban hutang, dan dikuasai manusia.',
    'zh': '后面求护佑免于无能与懒惰、怯懦与吝啬、债务的重压，以及被人制伏。',
    'ru':
        'Дальше — убежище от бессилия и лени, трусости и скупости, бремени долга и того, чтобы люди взяли верх.',
    'sw':
        'Kilichobaki ni kujikinga na uwezo pungufu na uvivu, woga na ubakhili, mzigo wa deni, na watu kukushinda.',
    'es':
        'Lo demás pide refugio de la incapacidad y la pereza, la cobardía y la tacañería, la carga de la deuda y que las personas te dominen.',
    'de':
        'Der Rest sucht Schutz vor Unvermögen und Trägheit, Feigheit und Geiz, der Last der Schulden und davor, von Menschen überwältigt zu werden.',
    'tr':
        'Devamı acizlikten, tembellikten, korkaklıktan, cimrilikten, borç yükünden ve insanların ezmesinden sığınmadır.',
    'hi':
        'आगे अक्षमता और आलस, कायरता और कंजूसी, क़र्ज़ के बोझ, और लोगों के दबाने से पनाह माँगी गई है।',
    'ur':
        'آگے عاجزی اور سستی، بزدلی اور بخل، قرض کے بوجھ، اور لوگوں کے دبانے سے پناہ مانگی گئی ہے۔',
    'bn':
        'বাকি অংশে অক্ষমতা ও অলসতা, ভীরুতা ও কৃপণতা, ঋণের বোঝা এবং মানুষের চাপ থেকে আশ্রয় চাওয়া হয়েছে।',
    'fa':
        'ادامه، پناه از ناتوانی و تنبلی، ترس و بخل، بار بدهی، و چیرگی مردم است.',
  },
  'duaMyselfNoteAngry': {
    'en':
        'The Prophet ﷺ taught these words when he saw a man overcome by anger.',
    'ar': 'علّم النبي ﷺ هذه الكلمات حين رأى رجلاً قد اشتد به الغضب.',
    'fr':
        'Le Prophète ﷺ enseigna ces mots en voyant un homme submergé par la colère.',
    'id':
        'Nabi ﷺ mengajarkan kata-kata ini ketika melihat seorang lelaki dikuasai marah.',
    'ms':
        'Nabi ﷺ mengajar kata-kata ini apabila melihat seorang lelaki dikuasai marah.',
    'zh': '先知 ﷺ 看见一个人被愤怒压倒时，教了这句话。',
    'ru':
        'Пророк ﷺ научил этим словам, увидев человека, которого охватил гнев.',
    'sw': 'Mtume ﷺ alifundisha maneno haya alipomwona mtu amezidiwa na hasira.',
    'es':
        'El Profeta ﷺ enseñó estas palabras al ver a un hombre vencido por la ira.',
    'de':
        'Der Prophet ﷺ lehrte diese Worte, als er einen Mann sah, den der Zorn überwältigt hatte.',
    'tr': 'Peygamber ﷺ öfkeye kapılmış bir adam görünce bu sözleri öğretti.',
    'hi':
        'नबी ﷺ ने ये शब्द तब सिखाए जब उन्होंने एक आदमी को ग़ुस्से से बेक़ाबू देखा।',
    'ur':
        'نبی ﷺ نے یہ کلمات اس وقت سکھائے جب انہوں نے ایک آدمی کو غصے سے مغلوب دیکھا۔',
    'bn': 'নবী ﷺ একজন মানুষকে রাগে আচ্ছন্ন দেখে এই কথাগুলো শেখালেন।',
    'fa':
        'پیامبر ﷺ این کلمات را وقتی آموخت که مردی را دید خشم بر او چیره شده بود.',
  },
  'duaMyselfNoteAfraid': {
    'en':
        'Believers said this when they were warned that people had gathered against them.',
    'ar': 'قالها المؤمنون حين حُذِّروا أن الناس قد جمعوا لهم.',
    'fr':
        'Des croyants dirent cela lorsqu\'on les avertit que des gens s\'étaient rassemblés contre eux.',
    'id':
        'Orang-orang beriman mengucapkannya ketika diperingatkan bahwa orang-orang telah berkumpul untuk menyerang mereka.',
    'ms':
        'Orang beriman mengucapkannya apabila diberi amaran bahawa orang ramai telah berkumpul menentang mereka.',
    'zh': '信士们在被警告有人聚集起来对付他们时说了这句话。',
    'ru':
        'Верующие сказали это, когда их предупредили, что люди собрались против них.',
    'sw':
        'Waumini walisema hivi walipoonywa kwamba watu wamekusanyika kuwapinga.',
    'es':
        'Los creyentes dijeron esto cuando se les advirtió que la gente se había reunido contra ellos.',
    'de':
        'Gläubige sagten dies, als sie gewarnt wurden, dass sich Leute gegen sie gesammelt hatten.',
    'tr':
        'Müminler, insanların kendilerine karşı toplandığı uyarılınca bunu söylediler.',
    'hi':
        'मोमिनों ने यह तब कहा जब उन्हें चेतावनी दी गई कि लोग उनके खिलाफ जमा हो गए हैं।',
    'ur':
        'مومنوں نے یہ تب کہا جب انہیں خبر دی گئی کہ لوگ ان کے خلاف جمع ہو گئے ہیں۔',
    'bn':
        'মুমিনরা এটি বলেছিল যখন তাদের সতর্ক করা হয়েছিল যে লোকেরা তাদের বিরুদ্ধে জড়ো হয়েছে।',
    'fa':
        'مؤمنان این را گفتند وقتی هشدار داده شد که مردم علیه آنان گرد آمده‌اند.',
  },
  'duaMyselfNoteSick': {
    'en': 'The Prophet ﷺ said this when someone in his household was ill.',
    'ar': 'كان النبي ﷺ يقول هذا إذا مرض أحد من أهله.',
    'fr':
        'Le Prophète ﷺ disait ceci lorsque quelqu\'un de sa famille était malade.',
    'id': 'Nabi ﷺ mengucapkan ini ketika ada orang di rumahnya yang sakit.',
    'ms': 'Nabi ﷺ mengucapkan ini apabila seseorang dalam keluarganya sakit.',
    'zh': '先知 ﷺ 在家里有人生病时念这段。',
    'ru': 'Пророк ﷺ говорил это, когда кто-то из его семьи болел.',
    'sw': 'Mtume ﷺ alisema hivi mtu wa nyumbani kwake alipokuwa mgonjwa.',
    'es': 'El Profeta ﷺ decía esto cuando alguien de su casa estaba enfermo.',
    'de': 'Der Prophet ﷺ sagte dies, wenn jemand aus seinem Haus krank war.',
    'tr': 'Peygamber ﷺ evinden biri hastalanınca bunu söylerdi.',
    'hi': 'नबी ﷺ यह तब पढ़ते थे जब उनके घर में कोई बीमार होता।',
    'ur': 'نبی ﷺ یہ تب پڑھتے تھے جب ان کے گھر میں کوئی بیمار ہوتا۔',
    'bn': 'নবী ﷺ এটি বলতেন যখন তাঁর ঘরের কেউ অসুস্থ হতেন।',
    'fa': 'پیامبر ﷺ این را می‌گفت وقتی کسی از خانواده‌اش بیمار می‌شد.',
  },
  'duaMyselfNotePain': {
    'en': 'Place your hand where it hurts.',
    'ar': 'ضع يدك على موضع الألم.',
    'fr': 'Posez votre main là où vous avez mal.',
    'id': 'Letakkan tangan Anda di tempat yang sakit.',
    'ms': 'Letakkan tangan anda di tempat yang sakit.',
    'zh': '把手放在疼痛的地方。',
    'ru': 'Положите руку туда, где болит.',
    'sw': 'Weka mkono wako mahali unapohisi maumivu.',
    'es': 'Pon la mano donde te duele.',
    'de': 'Lege deine Hand dorthin, wo es weh tut.',
    'tr': 'Elini acıyan yere koy.',
    'hi': 'हाथ वहाँ रखें जहाँ दर्द हो।',
    'ur': 'ہاتھ وہاں رکھیں جہاں درد ہو۔',
    'bn': 'যেখানে ব্যথা, সেখানে হাত রাখুন।',
    'fa': 'دستتان را جایی بگذارید که درد می‌کند.',
  },
  'duaMyselfPainThree': {
    'en': 'Say three times',
    'ar': 'قُلها ثلاث مرات',
    'fr': 'Dites-le trois fois',
    'id': 'Ucapkan tiga kali',
    'ms': 'Ucapkan tiga kali',
    'zh': '念三遍',
    'ru': 'Скажите три раза',
    'sw': 'Sema mara tatu',
    'es': 'Dilo tres veces',
    'de': 'Sag es dreimal',
    'tr': 'Üç kez söyle',
    'hi': 'तीन बार कहें',
    'ur': 'تین بار کہیں',
    'bn': 'তিনবার বলুন',
    'fa': 'سه بار بگویید',
  },
  'duaMyselfPainSeven': {
    'en': 'Then say seven times',
    'ar': 'ثم قُلها سبع مرات',
    'fr': 'Puis dites-le sept fois',
    'id': 'Lalu ucapkan tujuh kali',
    'ms': 'Kemudian ucapkan tujuh kali',
    'zh': '然后念七遍',
    'ru': 'Затем скажите семь раз',
    'sw': 'Kisha sema mara saba',
    'es': 'Después dilo siete veces',
    'de': 'Dann sag es siebenmal',
    'tr': 'Sonra yedi kez söyle',
    'hi': 'फिर सात बार कहें',
    'ur': 'پھر سات بار کہیں',
    'bn': 'তারপর সাতবার বলুন',
    'fa': 'سپس هفت بار بگویید',
  },
  'duaMyselfBismillah': {
    'en': 'In the name of Allah.',
    'ar': 'بسم الله.',
    'fr': 'Au nom d\'Allah.',
    'id': 'Dengan nama Allah.',
    'ms': 'Dengan nama Allah.',
    'zh': '奉真主之名。',
    'ru': 'С именем Аллаха.',
    'sw': 'Kwa jina la Mwenyezi Mungu.',
    'es': 'En el nombre de Allah.',
    'de': 'Im Namen Allahs.',
    'tr': 'Allah\'ın adıyla.',
    'hi': 'अल्लाह के नाम से।',
    'ur': 'اللہ کے نام سے۔',
    'bn': 'আল্লাহর নামে।',
    'fa': 'به نام خداوند.',
  },
  'duaMyselfPainWords': {
    'en':
        'I seek refuge in Allah and in His power from the evil of what I feel and what I fear.',
    'ar': 'أعوذ بالله وقدرته من شر ما أجد وأحاذر.',
    'fr':
        'Je cherche refuge auprès d\'Allah et de Sa puissance contre le mal de ce que je ressens et de ce que je redoute.',
    'id':
        'Aku berlindung kepada Allah dan kekuasaan-Nya dari keburukan apa yang kurasakan dan yang kuwaspadai.',
    'ms':
        'Aku berlindung kepada Allah dan kekuasaan-Nya daripada kejahatan apa yang kurasa dan yang kuwaspadai.',
    'zh': '我求真主及其大能护佑，免受我所感觉和所防范之事的伤害。',
    'ru':
        'Я прибегаю к Аллаху и Его мощи от зла того, что чувствую и чего остерегаюсь.',
    'sw':
        'Najikinga kwa Mwenyezi Mungu na uwezo Wake na uovu wa ninachohisi na ninachojihadhari.',
    'es':
        'Me refugio en Allah y en Su poder del mal de lo que siento y de lo que temo.',
    'de':
        'Ich suche Schutz bei Allah und Seiner Macht vor dem Übel dessen, was ich spüre und wovor ich mich hüte.',
    'tr':
        'Hissettiğim ve sakındığım şeyin şerrinden Allah\'a ve kudretine sığınırım.',
    'hi':
        'जो मैं महसूस करता हूँ और जिससे बचता हूँ, उसकी बुराई से अल्लाह और उसकी क़ुदरत की पनाह चाहता हूँ।',
    'ur':
        'جو میں محسوس کرتا ہوں اور جس سے بچتا ہوں، اس کے شر سے اللہ اور اس کی قدرت کی پناہ چاہتا ہوں۔',
    'bn':
        'আমি যা অনুভব করি ও যা থেকে সতর্ক থাকি, তার অনিষ্ট থেকে আল্লাহ ও তাঁর ক্ষমতার আশ্রয় চাই।',
    'fa':
        'از شر آنچه احساس می‌کنم و از آن می‌پرهیزم، به خداوند و قدرتش پناه می‌برم.',
  },
  'duaMyselfNoteSayyid': {
    'en':
        'The Prophet ﷺ described this as the best way to ask Allah for forgiveness.',
    'ar': 'وصف النبي ﷺ هذا بأنه أفضل ما يُستغفر به الله.',
    'fr':
        'Le Prophète ﷺ a décrit ceci comme la meilleure façon de demander pardon à Allah.',
    'id': 'Nabi ﷺ menyebut ini cara terbaik meminta ampunan kepada Allah.',
    'ms':
        'Nabi ﷺ menyifatkan ini sebagai cara terbaik memohon ampun kepada Allah.',
    'zh': '先知 ﷺ 说，这是向真主求饶恕最好的方式。',
    'ru': 'Пророк ﷺ назвал это лучшим способом просить у Аллаха прощения.',
    'sw':
        'Mtume ﷺ alieleza hii kuwa njia bora ya kumwomba Mwenyezi Mungu msamaha.',
    'es':
        'El Profeta ﷺ describió esto como la mejor forma de pedir perdón a Allah.',
    'de':
        'Der Prophet ﷺ beschrieb dies als die beste Weise, Allah um Vergebung zu bitten.',
    'tr':
        'Peygamber ﷺ bunu Allah\'tan bağışlanma dilemenin en üstün yolu olarak anlattı.',
    'hi': 'नबी ﷺ ने इसे अल्लाह से माफ़ी माँगने का सबसे अच्छा तरीक़ा बताया।',
    'ur': 'نبی ﷺ نے اسے اللہ سے مغفرت مانگنے کا بہترین طریقہ بتایا۔',
    'bn': 'নবী ﷺ এটিকে আল্লাহর কাছে ক্ষমা চাওয়ার সর্বোত্তম উপায় বলেছেন।',
    'fa': 'پیامبر ﷺ این را بهترین راه آمرزش خواستن از خداوند دانست.',
  },
  'duaMyselfNoteSayyidMore': {
    'en':
        'Whoever says it during the day with firm faith in it, and dies that day before evening, will be among the people of Paradise. Whoever says it at night with firm faith in it, and dies before morning, will be among the people of Paradise.',
    'ar':
        'من قالها في النهار موقنًا بها فمات من يومه قبل أن يمسي فهو من أهل الجنة. ومن قالها في الليل موقنًا بها فمات قبل أن يصبح فهو من أهل الجنة.',
    'fr':
        'Quiconque la dit le jour avec une foi ferme, et meurt ce jour-là avant le soir, sera parmi les gens du Paradis. Quiconque la dit la nuit avec une foi ferme, et meurt avant le matin, sera parmi les gens du Paradis.',
    'id':
        'Siapa yang mengucapkannya di siang hari dengan keyakinan, lalu meninggal hari itu sebelum sore, ia termasuk penghuni surga. Siapa yang mengucapkannya di malam hari dengan keyakinan, lalu meninggal sebelum pagi, ia termasuk penghuni surga.',
    'ms':
        'Sesiapa yang membacanya pada siang hari dengan yakin, lalu meninggal hari itu sebelum petang, dia termasuk ahli syurga. Sesiapa yang membacanya pada malam hari dengan yakin, lalu meninggal sebelum pagi, dia termasuk ahli syurga.',
    'zh': '谁在白天确信地念它，并在当晚之前去世，谁就属于天堂的人。谁在夜间确信地念它，并在清晨之前去世，谁就属于天堂的人。',
    'ru':
        'Кто скажет это днём с твёрдой верой и умрёт в тот день до вечера, будет из обитателей Рая. Кто скажет это ночью с твёрдой верой и умрёт до утра, будет из обитателей Рая.',
    'sw':
        'Atakayesema hii mchana akiwa na yakini, kisha akafa siku hiyo kabla ya jioni, atakuwa miongoni mwa watu wa Peponi. Atakayesema hii usiku akiwa na yakini, kisha akafa kabla ya asubuhi, atakuwa miongoni mwa watu wa Peponi.',
    'es':
        'Quien la diga de día con fe firme y muera ese día antes de la tarde estará entre la gente del Paraíso. Quien la diga de noche con fe firme y muera antes de la mañana estará entre la gente del Paraíso.',
    'de':
        'Wer es am Tag mit fester Überzeugung spricht und an diesem Tag vor dem Abend stirbt, gehört zu den Leuten des Paradieses. Wer es nachts mit fester Überzeugung spricht und vor dem Morgen stirbt, gehört zu den Leuten des Paradieses.',
    'tr':
        'Kim onu gündüz, ona kesin inanarak söyler ve o gün akşamdan önce ölürse cennet ehline dahil olur. Kim onu gece, ona kesin inanarak söyler ve sabah olmadan ölürse cennet ehline dahil olur.',
    'hi':
        'जो इसे दिन में पक्के यक़ीन के साथ कहे और उस दिन शाम से पहले मर जाए, वह जन्नत वालों में से होगा। जो इसे रात में पक्के यक़ीन के साथ कहे और सुबह से पहले मर जाए, वह जन्नत वालों में से होगा।',
    'ur':
        'جو اسے دن میں پختہ یقین کے ساتھ کہے اور اسی دن شام سے پہلے مر جائے، وہ جنت والوں میں سے ہوگا۔ جو اسے رات میں پختہ یقین کے ساتھ کہے اور صبح سے پہلے مر جائے، وہ جنت والوں میں سے ہوگا۔',
    'bn':
        'যে এটি দিনে দৃঢ় বিশ্বাস নিয়ে বলে এবং সেই দিন সন্ধ্যার আগে মারা যায়, সে জান্নাতের লোকদের অন্তর্ভুক্ত হবে। যে এটি রাতে দৃঢ় বিশ্বাস নিয়ে বলে এবং সকালের আগে মারা যায়, সে জান্নাতের লোকদের অন্তর্ভুক্ত হবে।',
    'fa':
        'هر کس آن را در روز با یقین بگوید و همان روز پیش از شب بمیرد، از اهل بهشت است. هر کس آن را در شب با یقین بگوید و پیش از صبح بمیرد، از اهل بهشت است.',
  },
  'duaMyselfNoteForgiveness': {
    'en':
        'The Prophet ﷺ said that he sought Allah\'s forgiveness and turned to Him more than seventy times a day.',
    'ar': 'قال النبي ﷺ إنه يستغفر الله ويتوب إليه في اليوم أكثر من سبعين مرة.',
    'fr':
        'Le Prophète ﷺ a dit qu\'il demandait pardon à Allah et revenait à Lui plus de soixante-dix fois par jour.',
    'id':
        'Nabi ﷺ bersabda bahwa beliau memohon ampunan Allah dan bertobat kepada-Nya lebih dari tujuh puluh kali sehari.',
    'ms':
        'Nabi ﷺ bersabda bahawa Baginda memohon ampun kepada Allah dan bertaubat kepada-Nya lebih daripada tujuh puluh kali sehari.',
    'zh': '先知 ﷺ 说，他每天向真主求饶恕并向他忏悔七十多次。',
    'ru':
        'Пророк ﷺ сказал, что просит у Аллаха прощения и обращается к Нему с покаянием более семидесяти раз в день.',
    'sw':
        'Mtume ﷺ alisema kuwa anamwomba Mwenyezi Mungu msamaha na kumtubsia zaidi ya mara sabini kwa siku.',
    'es':
        'El Profeta ﷺ dijo que pedía perdón a Allah y volvía a Él más de setenta veces al día.',
    'de':
        'Der Prophet ﷺ sagte, dass er Allah mehr als siebzigmal am Tag um Vergebung bitte und zu Ihm umkehre.',
    'tr':
        'Peygamber ﷺ günde yetmişten fazla Allah\'tan bağışlanma dilediğini ve O\'na tövbe ettiğini söyledi.',
    'hi':
        'नबी ﷺ ने कहा कि वे दिन में सत्तर से ज़्यादा बार अल्लाह से माफ़ी माँगते और उसकी ओर लौटते हैं।',
    'ur':
        'نبی ﷺ نے فرمایا کہ وہ دن میں ستر سے زیادہ بار اللہ سے مغفرت مانگتے اور اس کی طرف توبہ کرتے ہیں۔',
    'bn':
        'নবী ﷺ বলেছেন, তিনি দিনে সত্তরবারের বেশি আল্লাহর ক্ষমা চান এবং তাঁর কাছে তওবা করেন।',
    'fa':
        'پیامبر ﷺ فرمود که در روز بیش از هفتاد بار از خداوند آمرزش می‌خواهد و به سوی او توبه می‌کند.',
  },
  'duaMyselfNoteDebt': {
    'en':
        'This asks Allah for refuge from the burden of debt, among other hardships. It is not a promise that a debt will be paid.',
    'ar':
        'هذا استعاذة بالله من ضَلَع الدَّين، مع شدائد أخرى. وليس وعدًا بأن الدين سيُقضى.',
    'fr':
        'Ceci demande à Allah protection contre le poids de la dette, parmi d\'autres épreuves. Ce n\'est pas une promesse que la dette sera payée.',
    'id':
        'Ini memohon perlindungan Allah dari beban utang, di antara kesulitan lain. Ini bukan janji bahwa utang akan lunas.',
    'ms':
        'Ini memohon perlindungan Allah daripada beban hutang, antara kesusahan lain. Ini bukan janji bahawa hutang akan selesai.',
    'zh': '这是在其他困苦之中，向真主求护佑免于债务的重压。它不是债务一定还清的许诺。',
    'ru':
        'Это просьба об убежище у Аллаха от бремени долга среди других тягот. Это не обещание, что долг будет выплачен.',
    'sw':
        'Hii ni kuomba hifadhi kwa Mwenyezi Mungu dhidi ya mzigo wa deni, pamoja na matatizo mengine. Si ahadi kwamba deni litalipwa.',
    'es':
        'Esto pide a Allah refugio frente a la carga de la deuda, entre otras dificultades. No es una promesa de que la deuda se pagará.',
    'de':
        'Das bittet Allah um Schutz vor der Last der Schulden, neben anderen Nöten. Es ist kein Versprechen, dass eine Schuld beglichen wird.',
    'tr':
        'Bu, başka sıkıntılarla birlikte borç yükünden Allah\'a sığınmadır. Borcun ödeneceğine dair bir söz değildir.',
    'hi':
        'यह दूसरे कष्टों के साथ क़र्ज़ के बोझ से अल्लाह की पनाह माँगता है। यह वादा नहीं कि क़र्ज़ चुका दिया जाएगा।',
    'ur':
        'یہ دوسری تکلیفوں کے ساتھ قرض کے بوجھ سے اللہ کی پناہ مانگتا ہے۔ یہ وعدہ نہیں کہ قرض ادا ہو جائے گا۔',
    'bn':
        'এটি অন্য কষ্টের সঙ্গে ঋণের বোঝা থেকে আল্লাহর আশ্রয় চায়। এটি প্রতিশ্রুতি নয় যে ঋণ শোধ হয়ে যাবে।',
    'fa':
        'این در کنار سختی‌های دیگر، پناه خواستن از خداوند در برابر بار بدهی است. وعده نیست که بدهی پرداخت شود.',
  },
  'duaMyselfNoteGuidance': {
    'en':
        'The Prophet ﷺ told \'Ali to picture guidance as finding the right road, and steadfastness as an arrow flying straight.',
    'ar':
        'قال النبي ﷺ لعلي أن يتصوّر الهدى كهداية الطريق، والسداد كسداد السهم.',
    'fr':
        'Le Prophète ﷺ dit à Ali de voir la guidance comme trouver le bon chemin, et la justesse comme une flèche qui file droit.',
    'id':
        'Nabi ﷺ menyuruh Ali membayangkan petunjuk seperti menemukan jalan yang benar, dan ketepatan seperti anak panah yang melesat lurus.',
    'ms':
        'Nabi ﷺ menyuruh Ali membayangkan petunjuk seperti menemui jalan yang betul, dan ketepatan seperti anak panah yang terbang lurus.',
    'zh': '先知 ﷺ 告诉阿里：想到引导时，想着找对道路；想到端正时，想着箭笔直飞出。',
    'ru':
        'Пророк ﷺ сказал Али представлять руководство как верную дорогу, а твёрдость — как стрелу, летящую прямо.',
    'sw':
        'Mtume ﷺ alimwambia Ali afikirie uongofu kama kupata njia sahihi, na unyofu kama mshale unaoruka sawa.',
    'es':
        'El Profeta ﷺ le dijo a Ali que imagine la guía como encontrar el camino correcto, y la firmeza como una flecha que vuela recta.',
    'de':
        'Der Prophet ﷺ sagte Ali, er solle Leitung als den richtigen Weg sehen und Geradheit als einen Pfeil, der gerade fliegt.',
    'tr':
        'Peygamber ﷺ Ali\'ye, hidayeti doğru yolu bulmak, istikameti de düz giden bir ok gibi düşünmesini söyledi.',
    'hi':
        'नबी ﷺ ने अली से कहा कि हिदायत को सही रास्ता पाने जैसा समझें, और सीधे रहने को सीधे उड़ते तीर जैसा।',
    'ur':
        'نبی ﷺ نے علی سے کہا کہ ہدایت کو صحیح راستہ پانے جیسا سمجھیں، اور سیدھے رہنے کو سیدھے اڑتے تیر جیسا۔',
    'bn':
        'নবী ﷺ আলিকে বললেন, হিদায়াতকে সঠিক পথ পাওয়ার মতো ভাবতে, আর স্থিরতাকে সোজা উড়ে যাওয়া তীরের মতো।',
    'fa':
        'پیامبر ﷺ به علی گفت هدایت را مانند یافتن راه درست ببیند، و استقامت را مانند تیری که راست می‌رود.',
  },
  'duaMyselfNoteProvision': {
    'en':
        '\'Ali, may Allah be pleased with him, taught this to someone who could not meet a payment he owed.',
    'ar': 'علّمها علي رضي الله عنه لمن لم يستطع وفاء ما عليه.',
    'fr':
        'Ali, qu\'Allah l\'agrée, enseigna ceci à quelqu\'un qui ne pouvait pas payer ce qu\'il devait.',
    'id':
        'Ali, semoga Allah meridainya, mengajarkan ini kepada orang yang tidak mampu membayar kewajibannya.',
    'ms':
        'Ali, semoga Allah meredainya, mengajar ini kepada orang yang tidak mampu menjelaskan bayaran yang terhutang.',
    'zh': '阿里（愿真主喜悦他）把这段教给了一个还不起所欠款项的人。',
    'ru':
        'Али, да будет доволен им Аллах, научил этому того, кто не мог выплатить свой долг.',
    'sw':
        'Ali, Allah amridhie, alimfundisha mtu ambaye hakuweza kulipa deni alilodaiwa.',
    'es':
        'Ali, que Allah esté complacido con él, enseñó esto a alguien que no podía pagar lo que debía.',
    'de':
        'Ali, möge Allah mit ihm zufrieden sein, lehrte dies jemanden, der eine geschuldete Zahlung nicht leisten konnte.',
    'tr':
        'Ali, Allah ondan razı olsun, bunu ödemesi gereken borcu karşılayamayan birine öğretti.',
    'hi':
        'अली, अल्लाह उनसे राज़ी हो, ने यह उसे सिखाया जो अपनी देनी पूरी नहीं कर पा रहा था।',
    'ur':
        'علی رضی اللہ عنہ نے یہ اسے سکھایا جو اپنی ادائیگی پوری نہیں کر پا رہا تھا۔',
    'bn':
        'আলি রাদিয়াল্লাহু আনহু এটি তাকে শেখালেন যে তার পাওনা পরিশোধ করতে পারছিল না।',
    'fa':
        'علی، خداوند از او خشنود باد، این را به کسی آموخت که نمی‌توانست بدهی‌اش را بپردازد.',
  },
  'duaMyselfNoteProtection': {
    'en':
        'The Prophet ﷺ said that whoever says this on arriving somewhere is not harmed until they leave that place.',
    'ar':
        'قال النبي ﷺ إن من قال هذا حين ينزل منزلاً لا يضره شيء حتى يرتحل منه.',
    'fr':
        'Le Prophète ﷺ a dit que celui qui dit ceci en arrivant quelque part n\'est pas atteint par un mal jusqu\'à ce qu\'il reparte.',
    'id':
        'Nabi ﷺ bersabda bahwa siapa yang mengucapkan ini saat tiba di suatu tempat tidak akan ditimpa mudarat sampai ia pergi dari sana.',
    'ms':
        'Nabi ﷺ bersabda bahawa sesiapa yang membaca ini apabila tiba di suatu tempat tidak akan ditimpa mudarat sehingga dia beredar dari situ.',
    'zh': '先知 ﷺ 说，谁到达一处时念这段，直到离开都不会受到伤害。',
    'ru':
        'Пророк ﷺ сказал, что кто скажет это, остановившись где-то, тому ничто не повредит, пока он не покинет это место.',
    'sw':
        'Mtume ﷺ alisema kwamba atakayesema hii anapofika mahali hapati madhara mpaka aondoke hapo.',
    'es':
        'El Profeta ﷺ dijo que quien diga esto al llegar a un lugar no sufrirá daño hasta que se marche.',
    'de':
        'Der Prophet ﷺ sagte, dass dem, der dies beim Ankommen an einem Ort spricht, nichts schadet, bis er wieder aufbricht.',
    'tr':
        'Peygamber ﷺ, bir yere varınca bunu söyleyen kimseye oradan ayrılana kadar bir şeyin zarar vermeyeceğini söyledi.',
    'hi':
        'नबी ﷺ ने कहा कि जो कहीं पहुँचकर यह कहे, वहाँ से जाने तक उसे कोई नुक़सान नहीं पहुँचता।',
    'ur':
        'نبی ﷺ نے فرمایا کہ جو کہیں پہنچ کر یہ کہے، وہاں سے روانہ ہونے تک اسے کوئی نقصان نہیں پہنچتا۔',
    'bn':
        'নবী ﷺ বলেছেন, যে কোথাও পৌঁছে এটি বলে, সেখান থেকে না যাওয়া পর্যন্ত তার কোনো ক্ষতি হয় না।',
    'fa':
        'پیامبر ﷺ فرمود هر کس هنگام رسیدن به جایی این را بگوید، تا از آنجا نرود چیزی به او زیان نمی‌رساند.',
  },
  'duaMyselfNoteHereafter': {
    'en':
        'Anas reported that this was the supplication the Prophet ﷺ made most often.',
    'ar': 'روى أنس أن هذا كان أكثر دعاء النبي ﷺ.',
    'fr':
        'Anas a rapporté que c\'était l\'invocation que le Prophète ﷺ faisait le plus souvent.',
    'id':
        'Anas meriwayatkan bahwa ini adalah doa yang paling sering diucapkan Nabi ﷺ.',
    'ms':
        'Anas meriwayatkan bahawa ini ialah doa yang paling kerap dibaca oleh Nabi ﷺ.',
    'zh': '艾奈斯传述，这是先知 ﷺ 念得最多的祈祷。',
    'ru':
        'Анас передал, что это было дуа, которое Пророк ﷺ произносил чаще всего.',
    'sw': 'Anas alisimulia kwamba hii ndiyo dua ambayo Mtume ﷺ alisema zaidi.',
    'es':
        'Anas transmitió que esta era la súplica que el Profeta ﷺ hacía con más frecuencia.',
    'de':
        'Anas berichtete, dass dies das Bittgebet war, das der Prophet ﷺ am häufigsten sprach.',
    'tr':
        'Enes, bunun Peygamber ﷺ\'in en çok yaptığı dua olduğunu rivayet etti.',
    'hi': 'अनस ने बताया कि यह वह दुआ थी जो नबी ﷺ सबसे ज़्यादा पढ़ते थे।',
    'ur': 'انس نے بتایا کہ یہ وہ دعا تھی جو نبی ﷺ سب سے زیادہ مانگتے تھے۔',
    'bn': 'আনাস বর্ণনা করেছেন, এটি সেই দোয়া যা নবী ﷺ সবচেয়ে বেশি করতেন।',
    'fa': 'انس روایت کرد که این دعایی بود که پیامبر ﷺ بیش از همه می‌گفت.',
  },
  'duaMyselfEverythingHint': {
    'en': 'The 99 names, then each du\'a, on one scrolling page.',
    'ar': 'الأسماء التسعة والتسعون، ثم كل دعاء، في صفحة واحدة تتحرك.',
    'fr': 'Les 99 noms, puis chaque doua, sur une page qui défile.',
    'id': '99 nama, lalu setiap doa, dalam satu halaman yang bergulir.',
    'ms': '99 nama, kemudian setiap doa, pada satu halaman yang bergerak.',
    'zh': '99个尊名，然后每一句祈祷，都在同一页上慢慢往下走。',
    'ru': '99 имён, затем каждая дуа, на одной прокручиваемой странице.',
    'sw': 'Majina 99, kisha kila dua, kwenye ukurasa mmoja unaosogea.',
    'es': 'Los 99 nombres, luego cada dua, en una página que se desplaza.',
    'de':
        'Die 99 Namen, dann jedes Bittgebet, auf einer Seite, die weiterläuft.',
    'tr': '99 isim, sonra her dua, kendi kendine kayan tek sayfada.',
    'hi': '99 नाम, फिर हर दुआ, एक पन्ने पर जो खुद नीचे जाता है।',
    'ur': '99 نام، پھر ہر دعا، ایک صفحے پر جو خود نیچے جاتا ہے۔',
    'bn': '৯৯টি নাম, তারপর প্রতিটি দোয়া, এক পাতায় যা নিজে নিচে নামে।',
    'fa': '۹۹ نام، سپس هر دعا، در یک صفحه که خودش پایین می‌رود.',
  },
  'duaMyselfOAllahYouAre': {
    'en': 'O Allah, You are {name}',
    'ar': 'اللهم أنت {name}',
    'fr': 'Ô Allah, Tu es {name}',
    'id': 'Ya Allah, Engkau {name}',
    'ms': 'Ya Allah, Engkau {name}',
    'zh': '真主啊，你是{name}',
    'ru': 'О Аллах, Ты — {name}',
    'sw': 'Ee Mwenyezi Mungu, Wewe ni {name}',
    'es': 'Oh Allah, Tú eres {name}',
    'de': 'O Allah, Du bist {name}',
    'tr': 'Allah\'ım, Sen {name}',
    'hi': 'हे अल्लाह, तू {name} है',
    'ur': 'اے اللہ، تو {name} ہے',
    'bn': 'হে আল্লাহ, আপনি {name}',
    'fa': 'خدایا، تو {name} هستی',
  },
  'duaMyselfYouAre': {
    'en': 'You are {name}',
    'ar': 'أنت {name}',
    'fr': 'Tu es {name}',
    'id': 'Engkau {name}',
    'ms': 'Engkau {name}',
    'zh': '你是{name}',
    'ru': 'Ты — {name}',
    'sw': 'Wewe ni {name}',
    'es': 'Tú eres {name}',
    'de': 'Du bist {name}',
    'tr': 'Sen {name}',
    'hi': 'तू {name} है',
    'ur': 'تو {name} ہے',
    'bn': 'আপনি {name}',
    'fa': 'تو {name} هستی',
  },
  'duaMyselfShowArabic': {
    'en': 'Arabic',
    'ar': 'العربية',
    'fr': 'Arabe',
    'id': 'Arab',
    'ms': 'Arab',
    'zh': '阿拉伯语',
    'ru': 'Арабский',
    'sw': 'Kiarabu',
    'es': 'Árabe',
    'de': 'Arabisch',
    'tr': 'Arapça',
    'hi': 'अरबी',
    'ur': 'عربی',
    'bn': 'আরবি',
    'fa': 'عربی',
  },
  'duaMyselfShowReading': {
    'en': 'Transliteration',
    'ar': 'النقحرة',
    'fr': 'Translittération',
    'id': 'Transliterasi',
    'ms': 'Transliterasi',
    'zh': '音译',
    'ru': 'Транслитерация',
    'sw': 'Matamshi',
    'es': 'Transliteración',
    'de': 'Umschrift',
    'tr': 'Okunuş',
    'hi': 'उच्चारण',
    'ur': 'تلفظ',
    'bn': 'উচ্চারণ',
    'fa': 'آوانویسی',
  },
  'duaMyselfSettings': {
    'en': 'Settings',
    'ar': 'الإعدادات',
    'fr': 'Réglages',
    'id': 'Pengaturan',
    'ms': 'Tetapan',
    'zh': '设置',
    'ru': 'Настройки',
    'sw': 'Mipangilio',
    'es': 'Ajustes',
    'de': 'Einstellungen',
    'tr': 'Ayarlar',
    'hi': 'सेटिंग्स',
    'ur': 'ترتیبات',
    'bn': 'সেটিংস',
    'fa': 'تنظیمات',
  },
  'duaMyselfReflectBefore': {
    'en': 'Reflect on Allah\'s names',
    'ar': 'تأمل في أسماء الله',
    'fr': 'Méditer les noms d\'Allah',
    'id': 'Renungkan nama-nama Allah',
    'ms': 'Renungkan nama-nama Allah',
    'zh': '思念真主的尊名',
    'ru': 'Размышлять над именами Аллаха',
    'sw': 'Tafakari majina ya Mwenyezi Mungu',
    'es': 'Reflexionar sobre los nombres de Allah',
    'de': 'Über Allahs Namen nachdenken',
    'tr': 'Allah\'ın isimleri üzerine düşün',
    'hi': 'अल्लाह के नामों पर ध्यान',
    'ur': 'اللہ کے ناموں پر غور',
    'bn': 'আল্লাহর নামে চিন্তা',
    'fa': 'در نام‌های خدا بیندیش',
  },
  'duaMyselfReflectBeforeHint': {
    'en':
        'Do this before each du\'a. Turn it off to open the du\'a right away.',
    'ar': 'يظهر قبل كل دعاء. أوقفها لفتح الدعاء مباشرة.',
    'fr': 'Avant chaque doua. Désactivez pour ouvrir la doua tout de suite.',
    'id': 'Sebelum setiap doa. Matikan untuk langsung membuka doa.',
    'ms': 'Sebelum setiap doa. Matikan untuk terus membuka doa.',
    'zh': '在每一句祈祷之前。关掉就直接打开祈祷。',
    'ru': 'Перед каждой дуа. Выключите, чтобы открывать дуа сразу.',
    'sw': 'Kabla ya kila dua. Zima ili kufungua dua moja kwa moja.',
    'es': 'Antes de cada dua. Apágalo para abrir la dua enseguida.',
    'de': 'Vor jedem Bittgebet. Aus, und das Bittgebet öffnet sich sofort.',
    'tr': 'Her duadan önce. Kapatırsan dua hemen açılır.',
    'hi': 'हर दुआ से पहले। बंद करें तो दुआ तुरंत खुले।',
    'ur': 'ہر دعا سے پہلے۔ بند کریں تو دعا فوراً کھلے۔',
    'bn': 'প্রতিটি দোয়ার আগে। বন্ধ করলে দোয়া সরাসরি খুলবে।',
    'fa': 'پیش از هر دعا. خاموش کن تا دعا همان لحظه باز شود.',
  },
  'duaMyselfIndividualArabic': {
    'en': 'Show the Arabic',
    'ar': 'أظهر العربية',
    'fr': 'Afficher l\'arabe',
    'id': 'Tampilkan bahasa Arab',
    'ms': 'Tunjukkan bahasa Arab',
    'zh': '显示阿拉伯语',
    'ru': 'Показывать арабский',
    'sw': 'Onyesha Kiarabu',
    'es': 'Mostrar el árabe',
    'de': 'Arabisch zeigen',
    'tr': 'Arapçayı göster',
    'hi': 'अरबी दिखाएँ',
    'ur': 'عربی دکھائیں',
    'bn': 'আরবি দেখান',
    'fa': 'عربی را نشان بده',
  },
  'duaMyselfGuidedArabicHint': {
    'en': 'On the guided du\'a.',
    'ar': 'في الدعاء الموجَّه.',
    'fr': 'Sur la doua guidée.',
    'id': 'Pada doa terpandu.',
    'ms': 'Pada doa berpandu.',
    'zh': '在引导祈祷上。',
    'ru': 'В дуа с подсказками.',
    'sw': 'Kwenye dua inayoongozwa.',
    'es': 'En la dua guiada.',
    'de': 'Beim geführten Bittgebet.',
    'tr': 'Yönlendirmeli duada.',
    'hi': 'मार्गदर्शित दुआ पर।',
    'ur': 'رہنمائی والی دعا پر۔',
    'bn': 'পরিচালিত দোয়ায়।',
    'fa': 'در دعای راهنما.',
  },
  'duaMyselfIndividualArabicHint': {
    'en': 'On each individual du\'a.',
    'ar': 'في كل دعاء واحد.',
    'fr': 'Sur chaque doua individuelle.',
    'id': 'Pada setiap doa satu per satu.',
    'ms': 'Pada setiap doa satu persatu.',
    'zh': '在每一段单独的祈祷上。',
    'ru': 'В каждом отдельном дуа.',
    'sw': 'Kwenye kila dua moja.',
    'es': 'En cada dua individual.',
    'de': 'Bei jedem einzelnen Bittgebet.',
    'tr': 'Her tek duada.',
    'hi': 'हर अलग दुआ पर।',
    'ur': 'ہر الگ دعا پر۔',
    'bn': 'প্রতিটি আলাদা দোয়ায়।',
    'fa': 'در هر دعای جدا.',
  },
  'duaMyselfShowAmeen': {
    'en': 'Show Ameen',
    'ar': 'أظهِر آمين',
    'fr': 'Afficher Amine',
    'id': 'Tampilkan Amin',
    'ms': 'Tunjukkan Amin',
    'zh': '显示阿敏',
    'ru': 'Показывать аминь',
    'sw': 'Onyesha Amina',
    'es': 'Mostrar Amén',
    'de': 'Amin anzeigen',
    'tr': 'Amin\'i göster',
    'hi': 'आमीन दिखाएँ',
    'ur': 'آمین دکھائیں',
    'bn': 'আমিন দেখান',
    'fa': 'آمین را نشان بده',
  },
  'duaMyselfShowAmeenHint': {
    'en': 'The Ameen button is shown on each du\'a.',
    'ar': 'يظهر زر آمين على كل دعاء.',
    'fr': 'Le bouton Amine est affiché sur chaque invocation.',
    'id': 'Tombol Amin ditampilkan pada setiap doa.',
    'ms': 'Butang Amin dipaparkan pada setiap doa.',
    'zh': '每条祈祷上都会显示阿敏按钮。',
    'ru': 'Кнопка «Аминь» показывается на каждой дуа.',
    'sw': 'Kitufe cha Amina kinaonyeshwa kwenye kila dua.',
    'es': 'El botón Amén se muestra en cada súplica.',
    'de': 'Der Amin-Knopf wird bei jedem Bittgebet angezeigt.',
    'tr': 'Amin düğmesi her duada gösterilir.',
    'hi': 'हर दुआ पर आमीन बटन दिखता है।',
    'ur': 'ہر دعا پر آمین کا بٹن دکھائی دیتا ہے۔',
    'bn': 'প্রতিটি দোয়ায় আমিন বোতাম দেখানো হয়।',
    'fa': 'دکمهٔ آمین در هر دعا نشان داده می‌شود.',
  },
  'duaMyselfLength': {
    'en': 'How long each du\'a stays',
    'ar': 'مدة بقاء كل دعاء',
    'fr': 'Durée de chaque invocation',
    'id': 'Lama setiap doa',
    'ms': 'Tempoh setiap doa',
    'zh': '每条祈祷的时长',
    'ru': 'Длительность каждой дуа',
    'sw': 'Muda wa kila dua',
    'es': 'Duración de cada súplica',
    'de': 'Dauer jedes Bittgebets',
    'tr': 'Her duanın süresi',
    'hi': 'हर दुआ कितनी देर रहे',
    'ur': 'ہر دعا کتنی دیر رہے',
    'bn': 'প্রতিটি দোয়া কতক্ষণ থাকবে',
    'fa': 'مدت هر دعا',
  },
  'duaMyselfLengthHint': {
    'en': 'For a single du\'a. The heart fills over this time.',
    'ar': 'للدعاء المفرد. يمتلئ القلب خلال هذه المدة.',
    'fr': 'Pour une invocation seule. Le cœur se remplit pendant ce temps.',
    'id': 'Untuk satu doa. Hati terisi selama waktu ini.',
    'ms': 'Untuk satu doa. Hati terisi sepanjang masa ini.',
    'zh': '用于单条祈祷。心形会在这段时间内逐渐充满。',
    'ru': 'Для отдельной дуа. За это время сердце наполняется.',
    'sw': 'Kwa dua moja. Moyo hujaa katika muda huu.',
    'es':
        'Para una súplica individual. El corazón se llena durante este tiempo.',
    'de': 'Für ein einzelnes Bittgebet. In dieser Zeit füllt sich das Herz.',
    'tr': 'Tek bir dua için. Kalp bu sürede dolar.',
    'hi': 'एक अकेली दुआ के लिए। इस समय में दिल भरता है।',
    'ur': 'ایک اکیلی دعا کے لیے۔ اس وقت میں دل بھر جاتا ہے۔',
    'bn': 'একক দোয়ার জন্য। এই সময়ে হৃদয় ভরে ওঠে।',
    'fa': 'برای یک دعای تکی. قلب در این مدت پر می‌شود.',
  },
  'duaMyselfSeconds30': {
    'en': '30 seconds',
    'ar': '30 ثانية',
    'fr': '30 secondes',
    'id': '30 detik',
    'ms': '30 saat',
    'zh': '30 秒',
    'ru': '30 секунд',
    'sw': 'Sekunde 30',
    'es': '30 segundos',
    'de': '30 Sekunden',
    'tr': '30 saniye',
    'hi': '30 सेकंड',
    'ur': '30 سیکنڈ',
    'bn': '৩০ সেকেন্ড',
    'fa': '۳۰ ثانیه',
  },
  'duaMyselfMinute1': {
    'en': '1 minute',
    'ar': 'دقيقة واحدة',
    'fr': '1 minute',
    'id': '1 menit',
    'ms': '1 minit',
    'zh': '1 分钟',
    'ru': '1 минута',
    'sw': 'Dakika 1',
    'es': '1 minuto',
    'de': '1 Minute',
    'tr': '1 dakika',
    'hi': '1 मिनट',
    'ur': '1 منٹ',
    'bn': '১ মিনিট',
    'fa': '۱ دقیقه',
  },
  'duaMyselfHideAmeen': {
    'en': 'Hide Ameen',
    'ar': 'أخفِ آمين',
    'fr': 'Masquer Amine',
    'id': 'Sembunyikan Amin',
    'ms': 'Sembunyikan Amin',
    'zh': '隐藏阿敏',
    'ru': 'Скрыть аминь',
    'sw': 'Ficha Amina',
    'es': 'Ocultar Amén',
    'de': 'Amin ausblenden',
    'tr': 'Amin\'i gizle',
    'hi': 'आमीन छिपाएँ',
    'ur': 'آمین چھپائیں',
    'bn': 'আমিন লুকান',
    'fa': 'آمین را پنهان کن',
  },
  'duaMyselfHideAmeenHint': {
    'en': 'The Ameen button is hidden. You can still go back.',
    'ar': 'يُخفى زر آمين. يمكنك الرجوع.',
    'fr': 'Le bouton Amine est masqué. Vous pouvez quand même revenir.',
    'id': 'Tombol Amin disembunyikan. Anda tetap bisa kembali.',
    'ms': 'Butang Amin disembunyikan. Anda masih boleh kembali.',
    'zh': '阿敏按钮会隐藏。你仍然可以返回。',
    'ru': 'Кнопка «Аминь» скрыта. Вернуться всё равно можно.',
    'sw': 'Kitufe cha Amina kinafichwa. Bado unaweza kurudi.',
    'es': 'El botón Amin se oculta. Aun puedes volver.',
    'de': 'Der Amin-Knopf wird ausgeblendet. Zurückgehen geht trotzdem.',
    'tr': 'Amin düğmesi gizlenir. Yine de geri dönebilirsin.',
    'hi': 'आमीन बटन छिप जाता है। आप फिर भी वापस जा सकते हैं।',
    'ur': 'آمین کا بٹن چھپ جاتا ہے۔ آپ پھر بھی واپس جا سکتے ہیں۔',
    'bn': 'আমিন বোতাম লুকানো থাকে। আপনি তবু ফিরে যেতে পারেন।',
    'fa': 'دکمهٔ آمین پنهان می‌شود. باز هم می‌توانید برگردید.',
  },
  'duaMyselfOpeningTitle': {
    'en': 'A recommended way to begin',
    'ar': 'طريقة مستحبة للبداية',
    'fr': 'Une façon recommandée de commencer',
    'id': 'Cara yang dianjurkan untuk memulai',
    'ms': 'Cara yang dianjurkan untuk bermula',
    'zh': '一种建议的开始方式',
    'ru': 'Рекомендуемый способ начать',
    'sw': 'Njia inayopendekezwa kuanza',
    'es': 'Una forma recomendada de empezar',
    'de': 'Ein empfohlener Anfang',
    'tr': 'Başlamak için tavsiye edilen bir yol',
    'hi': 'शुरू करने का एक सुझाया तरीका',
    'ur': 'شروع کرنے کا ایک پسندیدہ طریقہ',
    'bn': 'শুরু করার একটি সুপারিশকৃত উপায়',
    'fa': 'راهی پیشنهادی برای آغاز',
  },
  'duaMyselfOpeningBody': {
    'en':
        'Praise Allah and call upon Him by His names, then send blessings on the Prophet. This is a recommended way to start, not something you must do.',
    'ar':
        'احمد الله وناده بأسمائه، ثم صلّ على النبي. هذه طريقة مستحبة للبداية، وليست صيغة واجبة.',
    'fr':
        'Loue Allah et appelle-Le par Ses noms, puis prie sur le Prophète. C\'est une façon recommandée de commencer, pas une formule obligatoire.',
    'id':
        'Puji Allah dan seru-Nya dengan nama-nama-Nya, lalu berselawat kepada Nabi. Ini cara yang dianjurkan untuk memulai, bukan rumusan yang wajib.',
    'ms':
        'Puji Allah dan seru-Nya dengan nama-nama-Nya, kemudian selawat kepada Nabi. Ini cara yang dianjurkan untuk bermula, bukan formula yang wajib.',
    'zh': '赞美真主，以他的尊名呼唤他，然后祝福先知。这是建议的开始方式，不是必须的格式。',
    'ru':
        'Восхвали Аллаха и воззови к Нему по Его именам, затем попроси благословения Пророку. Так рекомендуют начинать. Это не обязательная формула.',
    'sw':
        'Msifu Mwenyezi Mungu na umwombe kwa majina Yake, kisha swali Nabii. Hii ni njia inayopendekezwa kuanza, si kanuni ya lazima.',
    'es':
        'Alaba a Allah e invócalo por Sus nombres, luego pide bendiciones para el Profeta. Es una forma recomendada de empezar, no una fórmula obligatoria.',
    'de':
        'Lobe Allah und rufe Ihn mit Seinen Namen an, dann bitte um Segen für den Propheten. So beginnt man empfohlen. Es ist keine Pflichtformel.',
    'tr':
        'Allah\'a hamd et ve O\'na isimleriyle dua et, sonra Peygamber\'e salat et. Bu, başlamak için tavsiye edilen bir yoldur, zorunlu bir kalıp değildir.',
    'hi':
        'अल्लाह की प्रशंसा करो और उसके नामों से उसे पुकारो, फिर नबी पर दरूद भेजो। यह शुरू करने का सुझाया तरीका है, कोई ज़रूरी फ़ॉर्मूला नहीं।',
    'ur':
        'اللہ کی حمد کرو اور اس کے ناموں سے اسے پکارو، پھر نبی پر درود بھیجو۔ یہ شروع کرنے کا پسندیدہ طریقہ ہے، کوئی لازمی طریقہ نہیں۔',
    'bn':
        'আল্লাহর প্রশংসা করুন এবং তাঁর নামে তাঁকে ডাকুন, তারপর নবীর উপর দরুদ পাঠান। এটি শুরু করার একটি সুপারিশ, বাধ্যতামূলক কোনো নিয়ম নয়।',
    'fa':
        'خدا را ستایش کن و او را با نام‌هایش بخوان، سپس بر پیامبر درود بفرست. این راهی پیشنهادی برای آغاز است، نه یک قالب واجب.',
  },
  'duaMyselfShortOpening': {
    'en': 'Short opening',
    'ar': 'افتتاح قصير',
    'fr': 'Ouverture courte',
    'id': 'Pembuka singkat',
    'ms': 'Pembuka ringkas',
    'zh': '简短开端',
    'ru': 'Короткое начало',
    'sw': 'Ufunguzi mfupi',
    'es': 'Inicio breve',
    'de': 'Kurzer Anfang',
    'tr': 'Kısa açılış',
    'hi': 'छोटी शुरुआत',
    'ur': 'مختصر آغاز',
    'bn': 'সংক্ষিপ্ত সূচনা',
    'fa': 'آغاز کوتاه',
  },
  'duaMyselfShortOpeningHint': {
    'en': 'A short, sourced supplication that asks Allah by His names.',
    'ar': 'دعاء قصير مُسند، تسأل الله فيه بأسمائه.',
    'fr':
        'Une courte invocation sourcée, où l\'on demande à Allah par Ses noms.',
    'id':
        'Doa singkat yang bersumber, meminta kepada Allah dengan nama-nama-Nya.',
    'ms':
        'Doa ringkas yang bersumber, memohon kepada Allah dengan nama-nama-Nya.',
    'zh': '一句有出处的短祈祷，以真主的尊名向他祈求。',
    'ru': 'Короткая дуа с источником: просьба к Аллаху по Его именам.',
    'sw': 'Dua fupi yenye chanzo, kumwomba Mwenyezi Mungu kwa majina Yake.',
    'es': 'Una súplica breve y con fuente, pidiendo a Allah por Sus nombres.',
    'de': 'Ein kurzes, belegtes Bittgebet, Allah bei Seinen Namen zu bitten.',
    'tr': 'Kaynaklı kısa bir dua. Allah\'tan isimleriyle ister.',
    'hi':
        'एक छोटी, स्रोत वाली दुआ, जिसमें अल्लाह से उसके नामों के साथ माँगा जाता है।',
    'ur':
        'ایک مختصر، ماخذ والی دعا، جس میں اللہ سے اس کے ناموں کے ساتھ مانگا جاتا ہے۔',
    'bn': 'একটি সংক্ষিপ্ত, উৎসসহ দোয়া, যেখানে আল্লাহকে তাঁর নামে চাওয়া হয়।',
    'fa': 'دعایی کوتاه و منبع‌دار، که در آن خدا را با نام‌هایش می‌خوانی.',
  },
  'duaMyselfNamesOpening': {
    'en': 'Reflect on Allah\'s Names',
    'ar': 'تأمل في أسماء الله',
    'fr': 'Méditer les noms d\'Allah',
    'id': 'Renungkan nama-nama Allah',
    'ms': 'Renungkan nama-nama Allah',
    'zh': '思念真主的尊名',
    'ru': 'Поразмышлять над именами Аллаха',
    'sw': 'Tafakari majina ya Mwenyezi Mungu',
    'es': 'Reflexionar sobre los nombres de Allah',
    'de': 'Über Allahs Namen nachdenken',
    'tr': 'Allah\'ın isimleri üzerine düşün',
    'hi': 'अल्लाह के नामों पर ध्यान',
    'ur': 'اللہ کے ناموں پر غور',
    'bn': 'আল্লাহর নামসমূহে চিন্তা',
    'fa': 'در نام‌های خدا بیندیش',
  },
  'duaMyselfNamesOpeningHint': {
    'en': '33 names, one at a time, for about a minute and a half.',
    'ar': '٣٣ اسمًا، واحدًا واحدًا، في نحو دقيقة ونصف.',
    'fr': '33 noms, un par un, pendant environ une minute et demie.',
    'id': '33 nama, satu per satu, sekitar satu setengah menit.',
    'ms': '33 nama, satu persatu, kira-kira seminit setengah.',
    'zh': '33个尊名，一次一个，大约一分半钟。',
    'ru': '33 имени, по одному, около полутора минут.',
    'sw': 'Majina 33, moja baada ya lingine, kwa takriban dakika moja na nusu.',
    'es': '33 nombres, uno por uno, durante cerca de un minuto y medio.',
    'de': '33 Namen, einer nach dem anderen, etwa anderthalb Minuten.',
    'tr': '33 isim, teker teker, yaklaşık bir buçuk dakika.',
    'hi': '33 नाम, एक-एक करके, लगभग डेढ़ मिनट।',
    'ur': '33 نام، ایک ایک کر کے، تقریباً ڈیڑھ منٹ۔',
    'bn': '৩৩টি নাম, একটি একটি করে, প্রায় দেড় মিনিট।',
    'fa': '۳۳ نام، یکی‌یکی، حدود یک و نیم دقیقه.',
  },
  'duaMyselfBegin': {
    'en': 'Begin',
    'ar': 'ابدأ',
    'fr': 'Commencer',
    'id': 'Mulai',
    'ms': 'Mula',
    'zh': '开始',
    'ru': 'Начать',
    'sw': 'Anza',
    'es': 'Empezar',
    'de': 'Beginnen',
    'tr': 'Başla',
    'hi': 'शुरू करें',
    'ur': 'شروع کریں',
    'bn': 'শুরু করুন',
    'fa': 'شروع کن',
  },
  'duaMyselfSkipOpening': {
    'en': 'Skip opening',
    'ar': 'تخطَّ الافتتاح',
    'fr': 'Passer l\'ouverture',
    'id': 'Lewati pembuka',
    'ms': 'Langkau pembuka',
    'zh': '跳过开端',
    'ru': 'Пропустить начало',
    'sw': 'Ruka ufunguzi',
    'es': 'Saltar el inicio',
    'de': 'Anfang überspringen',
    'tr': 'Açılışı geç',
    'hi': 'शुरुआत छोड़ें',
    'ur': 'آغاز چھوڑیں',
    'bn': 'সূচনা এড়িয়ে যান',
    'fa': 'رد کردن آغاز',
  },
  'duaMyselfSkipToDua': {
    'en': 'Skip to the du\'a',
    'ar': 'انتقل إلى الدعاء',
    'fr': 'Aller à la doua',
    'id': 'Langsung ke doa',
    'ms': 'Terus ke doa',
    'zh': '直接到祈祷',
    'ru': 'Сразу к дуа',
    'sw': 'Nenda moja kwa moja kwenye dua',
    'es': 'Ir a la dua',
    'de': 'Gleich zum Bittgebet',
    'tr': 'Duaya geç',
    'hi': 'सीधे दुआ पर जाएँ',
    'ur': 'سیدھے دعا پر جائیں',
    'bn': 'সরাসরি দোয়ায় যান',
    'fa': 'برو به دعا',
  },
  'duaMyselfContinue': {
    'en': 'Continue',
    'ar': 'تابع',
    'fr': 'Continuer',
    'id': 'Lanjut',
    'ms': 'Teruskan',
    'zh': '继续',
    'ru': 'Дальше',
    'sw': 'Endelea',
    'es': 'Continuar',
    'de': 'Weiter',
    'tr': 'Devam',
    'hi': 'आगे',
    'ur': 'آگے',
    'bn': 'এগিয়ে যান',
    'fa': 'ادامه',
  },
  'duaMyselfSkip': {
    'en': 'Skip',
    'ar': 'تخطَّ',
    'fr': 'Passer',
    'id': 'Lewati',
    'ms': 'Langkau',
    'zh': '跳过',
    'ru': 'Пропустить',
    'sw': 'Ruka',
    'es': 'Saltar',
    'de': 'Überspringen',
    'tr': 'Geç',
    'hi': 'छोड़ें',
    'ur': 'چھوڑیں',
    'bn': 'এড়িয়ে যান',
    'fa': 'رد کن',
  },
  'duaMyselfNext': {
    'en': 'Next',
    'ar': 'التالي',
    'fr': 'Suivant',
    'id': 'Berikutnya',
    'ms': 'Seterusnya',
    'zh': '下一个',
    'ru': 'Дальше',
    'sw': 'Ifuatayo',
    'es': 'Siguiente',
    'de': 'Weiter',
    'tr': 'Sonraki',
    'hi': 'अगला',
    'ur': 'اگلا',
    'bn': 'পরেরটি',
    'fa': 'بعدی',
  },
  'duaMyselfDone': {
    'en': 'Done',
    'ar': 'تم',
    'fr': 'Terminé',
    'id': 'Selesai',
    'ms': 'Selesai',
    'zh': '完成',
    'ru': 'Готово',
    'sw': 'Imekamilika',
    'es': 'Listo',
    'de': 'Fertig',
    'tr': 'Bitti',
    'hi': 'हो गया',
    'ur': 'ہو گیا',
    'bn': 'শেষ',
    'fa': 'تمام',
  },
  'duaMyselfPause': {
    'en': 'Pause',
    'ar': 'إيقاف',
    'fr': 'Pause',
    'id': 'Jeda',
    'ms': 'Jeda',
    'zh': '暂停',
    'ru': 'Пауза',
    'sw': 'Simamisha',
    'es': 'Pausa',
    'de': 'Pause',
    'tr': 'Duraklat',
    'hi': 'रोकें',
    'ur': 'روکیں',
    'bn': 'বিরতি',
    'fa': 'مکث',
  },
  'duaMyselfResume': {
    'en': 'Resume',
    'ar': 'متابعة',
    'fr': 'Reprendre',
    'id': 'Lanjutkan',
    'ms': 'Sambung',
    'zh': '继续',
    'ru': 'Продолжить',
    'sw': 'Endelea',
    'es': 'Reanudar',
    'de': 'Weiter',
    'tr': 'Sürdür',
    'hi': 'फिर चलाएँ',
    'ur': 'جاری رکھیں',
    'bn': 'চালিয়ে যান',
    'fa': 'ادامه بده',
  },
  'duaMyselfSalawatTitle': {
    'en': 'Blessings on the Prophet',
    'ar': 'الصلاة على النبي',
    'fr': 'Bénédictions sur le Prophète',
    'id': 'Selawat kepada Nabi',
    'ms': 'Selawat ke atas Nabi',
    'zh': '祝福先知',
    'ru': 'Благословение Пророку',
    'sw': 'Swala kwa Nabii',
    'es': 'Bendiciones al Profeta',
    'de': 'Segen für den Propheten',
    'tr': 'Peygamber\'e salat',
    'hi': 'नबी पर दरूद',
    'ur': 'نبی پر درود',
    'bn': 'নবীর উপর দরুদ',
    'fa': 'درود بر پیامبر',
  },
  'duaMyselfCount': {
    'en': '{n} of {total}',
    'ar': '{n} من {total}',
    'fr': '{n} sur {total}',
    'id': '{n} dari {total}',
    'ms': '{n} daripada {total}',
    'zh': '{n} / {total}',
    'ru': '{n} из {total}',
    'sw': '{n} kati ya {total}',
    'es': '{n} de {total}',
    'de': '{n} von {total}',
    'tr': '{n} / {total}',
    'hi': '{total} में से {n}',
    'ur': '{total} میں سے {n}',
    'bn': '{total}-এর মধ্যে {n}',
    'fa': '{n} از {total}',
  },
  'duaMyselfNamesNote': {
    'en':
        'These names are from the report in Jami\' at-Tirmidhi 3507. This is not every name of Allah.',
    'ar': 'هذه الأسماء من الرواية في جامع الترمذي ٣٥٠٧. وليست كل أسماء الله.',
    'fr':
        'Ces noms viennent du récit dans Jami\' at-Tirmidhi 3507. Ce ne sont pas tous les noms d\'Allah.',
    'id':
        'Nama-nama ini dari riwayat dalam Jami\' at-Tirmidzi 3507. Ini bukan seluruh nama Allah.',
    'ms':
        'Nama-nama ini daripada riwayat dalam Jami\' at-Tirmidzi 3507. Ini bukan semua nama Allah.',
    'zh': '这些尊名来自提尔密济圣训集 3507。这并不是真主的全部尊名。',
    'ru':
        'Эти имена из сообщения в Джами\' ат-Тирмизи 3507. Это не все имена Аллаха.',
    'sw':
        'Majina haya yatoka katika ripoti ya Jami\' at-Tirmidhi 3507. Hayo si majina yote ya Mwenyezi Mungu.',
    'es':
        'Estos nombres vienen del relato en Jami\' at-Tirmidhi 3507. No son todos los nombres de Allah.',
    'de':
        'Diese Namen stehen im Bericht bei Jami\' at-Tirmidhi 3507. Das sind nicht alle Namen Allahs.',
    'tr':
        'Bu isimler Tirmizi 3507 rivayetindendir. Allah\'ın bütün isimleri değildir.',
    'hi':
        'ये नाम जामिअ अत-तिर्मिज़ी 3507 की रिवायत से हैं। ये अल्लाह के सारे नाम नहीं हैं।',
    'ur':
        'یہ نام جامع الترمذی 3507 کی روایت سے ہیں۔ یہ اللہ کے سارے نام نہیں ہیں۔',
    'bn':
        'এই নামগুলো জামি আত-তিরমিযী ৩৫০৭-এর বর্ণনা থেকে। এগুলো আল্লাহর সব নাম নয়।',
    'fa': 'این نام‌ها از روایت جامع ترمذی ۳۵۰۷ است. این همه نام‌های خدا نیست.',
  },
  'duaMyselfChooseFeeling': {
    'en': 'Choose a feeling',
    'ar': 'اختر شعورًا',
    'fr': 'Choisis un ressenti',
    'id': 'Pilih perasaan',
    'ms': 'Pilih perasaan',
    'zh': '选择一种感受',
    'ru': 'Выберите чувство',
    'sw': 'Chagua hisia',
    'es': 'Elige un sentimiento',
    'de': 'Wähle ein Gefühl',
    'tr': 'Bir duygu seç',
    'hi': 'एक एहसास चुनें',
    'ur': 'ایک احساس چنیں',
    'bn': 'একটি অনুভূতি বেছে নিন',
    'fa': 'یک احساس انتخاب کن',
  },
  'duaMyselfSuggested': {
    'en': 'A suggested du\'a',
    'ar': 'دعاء مقترح',
    'fr': 'Une doua proposée',
    'id': 'Doa yang disarankan',
    'ms': 'Doa yang dicadangkan',
    'zh': '一句建议的祈祷',
    'ru': 'Предложенная дуа',
    'sw': 'Dua inayopendekezwa',
    'es': 'Una dua sugerida',
    'de': 'Ein vorgeschlagenes Bittgebet',
    'tr': 'Önerilen bir dua',
    'hi': 'एक सुझाई हुई दुआ',
    'ur': 'ایک تجویز کردہ دعا',
    'bn': 'একটি প্রস্তাবিত দোয়া',
    'fa': 'یک دعای پیشنهادی',
  },
  'duaMyselfSit': {
    'en': 'Sit quietly with this du\'a',
    'ar': 'اجلس بهدوء مع هذا الدعاء',
    'fr': 'Rester un moment avec cette doua',
    'id': 'Duduk tenang dengan doa ini',
    'ms': 'Duduk tenang dengan doa ini',
    'zh': '安静地坐一会儿，读这句祈祷',
    'ru': 'Побыть тихо с этой дуа',
    'sw': 'Kaa kimya na dua hii',
    'es': 'Quedarte en calma con esta dua',
    'de': 'Still mit diesem Bittgebet sitzen',
    'tr': 'Bu duayla sessizce otur',
    'hi': 'इस दुआ के साथ चुपचाप बैठें',
    'ur': 'اس دعا کے ساتھ خاموشی سے بیٹھیں',
    'bn': 'এই দোয়ার সাথে শান্ত হয়ে বসুন',
    'fa': 'با این دعا آرام بنشین',
  },
  'duaMyselfNeedsReview': {
    'en':
        'This wording is not ready to show. It needs review before it can be read here.',
    'ar': 'هذا النص غير جاهز للعرض. يحتاج إلى مراجعة قبل أن يُقرأ هنا.',
    'fr':
        'Ce texte n\'est pas prêt à être montré. Il doit être relu avant d\'être lu ici.',
    'id':
        'Redaksi ini belum siap ditampilkan. Perlu ditinjau sebelum dibaca di sini.',
    'ms':
        'Lafaz ini belum sedia dipaparkan. Ia perlu disemak sebelum dibaca di sini.',
    'zh': '这段文字还不能显示。需要核对后才能在这里诵读。',
    'ru':
        'Этот текст пока нельзя показать. Его нужно проверить, прежде чем читать здесь.',
    'sw':
        'Maneno haya hayako tayari kuonyeshwa. Yanahitaji ukaguzi kabla ya kusomwa hapa.',
    'es':
        'Este texto no está listo para mostrarse. Necesita revisión antes de leerse aquí.',
    'de':
        'Dieser Wortlaut ist noch nicht bereit. Er muss geprüft werden, bevor er hier gelesen wird.',
    'tr':
        'Bu metin göstermeye hazır değil. Burada okunmadan önce gözden geçirilmeli.',
    'hi':
        'यह शब्द अभी दिखाने के लिए तैयार नहीं। यहाँ पढ़ने से पहले समीक्षा चाहिए।',
    'ur':
        'یہ الفاظ ابھی دکھانے کے لیے تیار نہیں۔ یہاں پڑھنے سے پہلے جائزہ چاہیے۔',
    'bn':
        'এই শব্দ এখনো দেখানোর জন্য প্রস্তুত নয়। এখানে পড়ার আগে পর্যালোচনা দরকার।',
    'fa':
        'این عبارت هنوز آماده نمایش نیست. پیش از خوانده شدن اینجا باید بررسی شود.',
  },
  'forLovedOnes': {
    'en': 'For Loved Ones',
    'ar': 'لأحبائك',
    'fr': 'Pour les proches',
    'id': 'Untuk Orang Tercinta',
    'ms': 'Untuk Orang Tersayang',
    'zh': '为所爱之人',
    'ru': 'Для близких',
    'sw': 'Kwa Wapendwa',
    'es': 'Para los Seres Queridos',
    'de': 'Für geliebte Menschen',
    'tr': 'Sevdikleriniz İçin',
    'hi': 'प्रियजनों के लिए',
    'ur': 'عزیزوں کے لیے',
    'bn': 'প্রিয়জনদের জন্য',
    'fa': 'برای عزیزان',
  },
  'forLovedOnesSubtitle': {
    'en': 'Make dua for the people you love.',
    'ar': 'ادعُ لمن تحب.',
    'fr': 'Faites des invocations pour ceux que vous aimez.',
    'id': 'Berdoalah untuk orang yang Anda cintai.',
    'ms': 'Berdoalah untuk orang yang anda sayangi.',
    'zh': '为你所爱的人祈祷。',
    'ru': 'Делайте дуа за тех, кого любите.',
    'sw': 'Ombea dua watu unaowapenda.',
    'es': 'Haz dua por las personas que amas.',
    'de': 'Bete für die Menschen, die du liebst.',
    'tr': 'Sevdikleriniz için dua edin.',
    'hi': 'जिनसे आप प्यार करते हैं उनके लिए दुआ करें।',
    'ur': 'جن سے آپ محبت کرتے ہیں ان کے لیے دعا کریں۔',
    'bn': 'যাদের আপনি ভালোবাসেন তাদের জন্য দোয়া করুন।',
    'fa': 'برای کسانی که دوستشان دارید دعا کنید.',
  },
  'duasAndDhikr': {
    'en': 'Duas & Dhikr',
    'ar': 'الأدعية والأذكار',
    'fr': 'Invocations et Dhikr',
    'id': 'Doa & Zikir',
    'ms': 'Doa & Zikir',
    'zh': '祈祷词与记念',
    'ru': 'Дуа и зикр',
    'sw': 'Dua na Dhikri',
    'es': 'Súplicas y Dhikr',
    'de': 'Bittgebete & Dhikr',
    'tr': 'Dualar ve Zikirler',
    'hi': 'दुआएं और ज़िक्र',
    'ur': 'دعائیں اور اذکار',
    'bn': 'দোয়া ও জিকির',
    'fa': 'دعاها و اذکار',
  },
  'duasAndDhikrSubtitle': {
    'en': 'Browse by situation \u2014 daily life, prayer, and more',
    'ar': 'استعرض حسب الموقف \u2014 الحياة اليومية والصلاة وأكثر',
    'fr': 'Parcourir par situation \u2014 vie quotidienne, prière, et plus',
    'id':
        'Jelajahi berdasarkan situasi \u2014 kehidupan sehari-hari, salat, dan lainnya',
    'ms':
        'Jelajah mengikut situasi \u2014 kehidupan seharian, solat, dan lain-lain',
    'zh': '按情境浏览 \u2014 日常生活、礼拜等',
    'ru': 'Просмотр по ситуации \u2014 повседневная жизнь, молитва и другое',
    'sw': 'Vinjari kwa Hali \u2014 maisha ya kila siku, swala, na zaidi',
    'es': 'Explorar por situación \u2014 vida diaria, oración, y más',
    'de': 'Nach Situation durchsuchen \u2014 Alltag, Gebet und mehr',
    'tr': 'Duruma göre gözat \u2014 günlük hayat, namaz ve daha fazlası',
    'hi': 'स्थिति के अनुसार ब्राउज़ करें \u2014 दैनिक जीवन, नमाज़, और अधिक',
    'ur': 'صورتحال کے مطابق براؤز کریں \u2014 روزمرہ زندگی، نماز، اور مزید',
    'bn': 'পরিস্থিতি অনুযায়ী ব্রাউজ করুন \u2014 দৈনন্দিন জীবন, নামাজ, ও আরও',
    'fa': 'مرور بر اساس موقعیت \u2014 زندگی روزمره، نماز و موارد دیگر',
  },
  'nCategories': {
    'en': '{n} categories',
    'ar': '{n} فئات',
    'fr': '{n} catégories',
    'id': '{n} kategori',
    'ms': '{n} kategori',
    'zh': '{n} 个类别',
    'ru': '{n} категорий',
    'sw': 'Kategoria {n}',
    'es': '{n} categorías',
    'de': '{n} Kategorien',
    'tr': '{n} kategori',
    'hi': '{n} श्रेणियां',
    'ur': '{n} زمرے',
    'bn': '{n} বিভাগ',
    'fa': '{n} دسته',
  },
  'nTopics': {
    'en': '{n} topics',
    'ar': '{n} مواضيع',
    'fr': '{n} sujets',
    'id': '{n} topik',
    'ms': '{n} topik',
    'zh': '{n} 个主题',
    'ru': '{n} тем',
    'sw': 'Mada {n}',
    'es': '{n} temas',
    'de': '{n} Themen',
    'tr': '{n} konu',
    'hi': '{n} विषय',
    'ur': '{n} موضوعات',
    'bn': '{n} বিষয়',
    'fa': '{n} موضوع',
  },
  'duaComingSoon': {
    'en':
        'Content for this is coming soon \u2014 we\u2019re working through '
        'the full collection category by category, verifying each '
        'du\u2019a\u2019s wording and source first.',
    'ar':
        'المحتوى الخاص بهذا قادم قريبًا \u2014 نعمل على إتمام المجموعة الكاملة فئة '
        'تلو الأخرى، مع التحقق من صياغة كل دعاء ومصدره أولًا.',
    'fr':
        'Le contenu pour cela arrive bientôt \u2014 nous parcourons la '
        'collection complète catégorie par catégorie, en vérifiant d\u2019abord '
        'le texte et la source de chaque invocation.',
    'id':
        'Konten untuk ini akan segera tersedia \u2014 kami sedang menyelesaikan '
        'koleksi lengkap kategori demi kategori, memverifikasi kata-kata dan '
        'sumber setiap doa terlebih dahulu.',
    'ms':
        'Kandungan untuk ini akan tersedia tidak lama lagi \u2014 kami sedang '
        'menyiapkan koleksi lengkap kategori demi kategori, mengesahkan kata-kata '
        'dan sumber setiap doa dahulu.',
    'zh': '此处内容即将上线 \u2014 我们正逐类完善完整的祈祷词合集，并先核实每条祈祷词的措辞与出处。',
    'ru':
        'Контент для этого скоро появится \u2014 мы проходим всю коллекцию '
        'категория за категорией, предварительно проверяя формулировку и '
        'источник каждой дуа.',
    'sw':
        'Maudhui ya hii yanakuja hivi karibuni \u2014 tunapitia mkusanyiko '
        'mzima kategoria kwa kategoria, tukithibitisha maneno na chanzo cha '
        'kila dua kwanza.',
    'es':
        'El contenido para esto llegará pronto \u2014 estamos completando la '
        'colección completa categoría por categoría, verificando primero la '
        'redacción y la fuente de cada súplica.',
    'de':
        'Inhalte dafür folgen in Kürze \u2014 wir arbeiten die gesamte '
        'Sammlung Kategorie für Kategorie durch und prüfen zuerst Wortlaut '
        'und Quelle jedes Bittgebets.',
    'tr':
        'Bunun içeriği yakında geliyor \u2014 tüm koleksiyonu kategori kategori '
        'tamamlıyoruz ve önce her duanın ifadesini ve kaynağını doğruluyoruz.',
    'hi':
        'इसके लिए सामग्री जल्द आ रही है \u2014 हम पूरे संग्रह को श्रेणी दर श्रेणी '
        'पूरा कर रहे हैं, पहले प्रत्येक दुआ के शब्दों और स्रोत को सत्यापित कर रहे हैं।',
    'ur':
        'اس کے لیے مواد جلد آ رہا ہے \u2014 ہم پوری مجموعے کو زمرہ بہ زمرہ '
        'مکمل کر رہے ہیں، پہلے ہر دعا کے الفاظ اور ماخذ کی تصدیق کر رہے ہیں۔',
    'bn':
        'এর জন্য বিষয়বস্তু শীঘ্রই আসছে \u2014 আমরা পুরো সংকলনটি বিভাগ ধরে '
        'বিভাগ সম্পন্ন করছি, প্রথমে প্রতিটি দোয়ার শব্দ ও উৎস যাচাই করছি।',
    'fa':
        'محتوای این بخش به\u200cزودی اضافه می\u200cشود \u2014 ما کل مجموعه را دسته '
        'به دسته تکمیل می\u200cکنیم و ابتدا الفاظ و منبع هر دعا را تأیید می\u200cکنیم.',
  },
  'duaTranslationPending': {
    'en':
        'Showing English \u2014 this translation hasn\u2019t been through '
        'our verified-source pipeline yet for your language.',
    'ar':
        'يتم عرض الإنجليزية \u2014 لم تخضع هذه الترجمة بعد لعملية التحقق من '
        'المصدر لغتك.',
    'fr':
        'Affichage en anglais \u2014 cette traduction n\u2019est pas encore '
        'passée par notre processus de vérification des sources pour votre '
        'langue.',
    'id':
        'Menampilkan Bahasa Inggris \u2014 terjemahan ini belum melalui '
        'proses verifikasi sumber kami untuk bahasa Anda.',
    'ms':
        'Memaparkan Bahasa Inggeris \u2014 terjemahan ini belum melalui '
        'proses pengesahan sumber kami untuk bahasa anda.',
    'zh': '目前显示英文 \u2014 该翻译尚未针对您的语言通过我们的来源核实流程。',
    'ru':
        'Отображается на английском \u2014 этот перевод ещё не прошёл нашу '
        'проверку источников для вашего языка.',
    'sw':
        'Inaonyesha Kiingereza \u2014 tafsiri hii bado haijapitia mchakato '
        'wetu wa kuthibitisha chanzo kwa lugha yako.',
    'es':
        'Mostrando inglés \u2014 esta traducción aún no ha pasado por '
        'nuestro proceso de verificación de fuentes para tu idioma.',
    'de':
        'Englisch wird angezeigt \u2014 diese Übersetzung hat unseren '
        'Quellenprüfungsprozess für deine Sprache noch nicht durchlaufen.',
    'tr':
        'İngilizce gösteriliyor \u2014 bu çeviri, diliniz için henüz '
        'kaynak doğrulama sürecimizden geçmedi.',
    'hi':
        'अंग्रेज़ी दिखाई जा रही है \u2014 यह अनुवाद आपकी भाषा के लिए हमारी '
        'सत्यापित-स्रोत प्रक्रिया से अभी नहीं गुज़रा है।',
    'ur':
        'انگریزی دکھائی جا رہی ہے \u2014 یہ ترجمہ آپ کی زبان کے لیے ابھی '
        'ہمارے مصدقہ ذرائع کے عمل سے نہیں گزرا۔',
    'bn':
        'ইংরেজি দেখানো হচ্ছে \u2014 আপনার ভাষার জন্য এই অনুবাদটি এখনও আমাদের '
        'যাচাইকৃত-উৎস প্রক্রিয়ার মধ্য দিয়ে যায়নি।',
    'fa':
        'نسخه انگلیسی نمایش داده می\u200cشود \u2014 این ترجمه هنوز برای '
        'زبان شما از فرآیند تأیید منبع ما عبور نکرده است.',
  },
  'markAsRead': {
    'en': 'Mark as read',
    'ar': 'تعليم كمقروء',
    'fr': 'Marquer comme lu',
    'id': 'Tandai sudah dibaca',
    'ms': 'Tanda sebagai dibaca',
    'zh': '标为已读',
    'ru': 'Отметить прочитанным',
    'sw': 'Weka kama imesomwa',
    'es': 'Marcar como leído',
    'de': 'Als gelesen markieren',
    'tr': 'Okundu olarak işaretle',
    'hi': 'पढ़ा हुआ चिह्नित करें',
    'ur': 'پڑھا ہوا نشان زد کریں',
    'bn': 'পড়া হয়েছে চিহ্নিত করুন',
    'fa': 'علامت‌گذاری به‌عنوان خوانده‌شده',
  },
  'tapToCount': {
    'en': 'Tap to count',
    'ar': 'اضغط للعد',
    'fr': 'Appuyer pour compter',
    'id': 'Ketuk untuk menghitung',
    'ms': 'Ketik untuk mengira',
    'zh': '点按计数',
    'ru': 'Нажмите, чтобы считать',
    'sw': 'Gusa kuhesabu',
    'es': 'Toca para contar',
    'de': 'Tippen zum Zählen',
    'tr': 'Saymak için dokun',
    'hi': 'गिनने के लिए टैप करें',
    'ur': 'گننے کے لیے ٹیپ کریں',
    'bn': 'গুনতে ট্যাপ করুন',
    'fa': 'برای شمردن ضربه بزنید',
  },

  // ── Names of Allah and the Islamic calendar ─────────────────────
  'namesOfAllah': {
    'en': 'Names of Allah',
    'ar': 'أسماء الله',
    'fr': "Noms d'Allah",
    'id': 'Nama-nama Allah',
    'ms': 'Nama-nama Allah',
    'zh': '真主的尊名',
    'ru': 'Имена Аллаха',
    'sw': 'Majina ya Allah',
    'es': 'Los nombres de Allah',
    'de': 'Die Namen Allahs',
    'tr': "Allah'ın isimleri",
    'hi': 'अल्लाह के नाम',
    'ur': 'اللہ کے نام',
    'bn': 'আল্লাহর নামসমূহ',
    'fa': 'نام‌های الله',
  },
  'namesOfAllahSubtitle': {
    'en': 'The ninety-nine names, and what each one means.',
    'ar': 'الأسماء التسعة والتسعون، ومعنى كل اسم.',
    'fr': 'Les quatre-vingt-dix-neuf noms, et le sens de chacun.',
    'id': 'Sembilan puluh sembilan nama, dan arti masing-masing.',
    'ms': 'Sembilan puluh sembilan nama, dan makna setiap satu.',
    'zh': '九十九个尊名，以及每个名字的含义。',
    'ru': 'Девяносто девять имён и значение каждого.',
    'sw': 'Majina tisini na tisa, na maana ya kila moja.',
    'es': 'Los noventa y nueve nombres, y lo que significa cada uno.',
    'de': 'Die neunundneunzig Namen und was jeder bedeutet.',
    'tr': 'Doksan dokuz isim ve her birinin anlamı.',
    'hi': 'निन्यानवे नाम, और हर नाम का अर्थ।',
    'ur': 'ننانوے نام، اور ہر نام کا مطلب۔',
    'bn': 'নিরানব্বইটি নাম, আর প্রতিটির অর্থ।',
    'fa': 'نود و نه نام، و معنی هر یک.',
  },
  'namesSearch': {
    'en': 'Search the names',
    'ar': 'ابحث في الأسماء',
    'fr': 'Chercher un nom',
    'id': 'Cari nama',
    'ms': 'Cari nama',
    'zh': '搜索尊名',
    'ru': 'Найти имя',
    'sw': 'Tafuta jina',
    'es': 'Buscar un nombre',
    'de': 'Einen Namen suchen',
    'tr': 'İsim ara',
    'hi': 'नाम खोजें',
    'ur': 'نام تلاش کریں',
    'bn': 'নাম খুঁজুন',
    'fa': 'جستجوی نام',
  },
  'namesListed': {
    'en': "Listed in Jami' at-Tirmidhi 3507.",
    'ar': 'وردت في جامع الترمذي 3507.',
    'fr': "Citées dans Jami' at-Tirmidhi 3507.",
    'id': "Tercantum dalam Jami' at-Tirmidzi 3507.",
    'ms': "Tercatat dalam Jami' at-Tirmidzi 3507.",
    'zh': '记载于《提尔密济圣训集》3507。',
    'ru': "Приведены в Джами' ат-Тирмизи 3507.",
    'sw': "Zimeandikwa katika Jami' at-Tirmidhi 3507.",
    'es': "Citados en Jami' at-Tirmidhi 3507.",
    'de': "Aufgeführt in Dschami' at-Tirmidhi 3507.",
    'tr': "Cami' et-Tirmizi 3507'de geçer.",
    'hi': "जामि' अत-तिर्मिज़ी 3507 में आए हैं।",
    'ur': 'جامع الترمذی 3507 میں آئے ہیں۔',
    'bn': "জামি' আত-তিরমিযী ৩৫০৭-এ এসেছে।",
    'fa': 'در جامع ترمذی ۳۵۰۷ آمده است.',
  },
  'namesAlsoIn': {
    'en': "Also in the Qur'an, {ref}.",
    'ar': 'وورد في القرآن، {ref}.',
    'fr': 'Aussi dans le Coran, {ref}.',
    'id': "Juga dalam Al-Qur'an, {ref}.",
    'ms': 'Juga dalam Al-Quran, {ref}.',
    'zh': '亦见于《古兰经》{ref}。',
    'ru': 'Также в Коране, {ref}.',
    'sw': "Pia katika Qur'ani, {ref}.",
    'es': 'También en el Corán, {ref}.',
    'de': 'Auch im Koran, {ref}.',
    'tr': "Kur'an'da da geçer, {ref}.",
    'hi': 'क़ुरआन में भी है, {ref}।',
    'ur': 'قرآن میں بھی ہے، {ref}۔',
    'bn': 'কুরআনেও আছে, {ref}।',
    'fa': 'در قرآن هم آمده است، {ref}.',
  },
  'namesInThisDua': {
    'en': "Names in this du'a",
    'ar': 'أسماء في هذا الدعاء',
    'fr': 'Noms dans cette invocation',
    'id': 'Nama dalam doa ini',
    'ms': 'Nama dalam doa ini',
    'zh': '这段祈祷中的尊名',
    'ru': 'Имена в этом дуа',
    'sw': 'Majina katika dua hii',
    'es': 'Nombres en esta dua',
    'de': 'Namen in diesem Dua',
    'tr': 'Bu duadaki isimler',
    'hi': 'इस दुआ में नाम',
    'ur': 'اس دعا میں نام',
    'bn': 'এই দোয়ায় নাম',
    'fa': 'نام‌ها در این دعا',
  },
  'namesUsedIn': {
    'en': "Du'as that say this name",
    'ar': 'أدعية ورد فيها هذا الاسم',
    'fr': 'Invocations qui disent ce nom',
    'id': 'Doa yang menyebut nama ini',
    'ms': 'Doa yang menyebut nama ini',
    'zh': '提到这个尊名的祈祷',
    'ru': 'Дуа, в которых есть это имя',
    'sw': 'Dua zinazotaja jina hili',
    'es': 'Duas que dicen este nombre',
    'de': "Du'as, die diesen Namen nennen",
    'tr': 'Bu ismi söyleyen dualar',
    'hi': 'दुआएँ जिनमें यह नाम है',
    'ur': 'دعائیں جن میں یہ نام ہے',
    'bn': 'দোয়া যেখানে এই নাম আছে',
    'fa': 'دعاهایی که این نام در آن‌هاست',
  },
  'namesNone': {
    'en': "None of the saved du'as use this name.",
    'ar': 'لا يستخدم أي دعاء محفوظ هذا الاسم.',
    'fr': "Aucune invocation enregistrée n'utilise ce nom.",
    'id': 'Tidak ada doa tersimpan yang memakai nama ini.',
    'ms': 'Tiada doa tersimpan yang menggunakan nama ini.',
    'zh': '已保存的祈祷中没有用到这个尊名。',
    'ru': 'Ни одно сохранённое дуа не использует это имя.',
    'sw': 'Hakuna dua iliyohifadhiwa inayotumia jina hili.',
    'es': 'Ninguna dua guardada usa este nombre.',
    'de': 'Keines der gespeicherten Duas verwendet diesen Namen.',
    'tr': 'Kayıtlı duaların hiçbiri bu ismi kullanmıyor.',
    'hi': 'सहेजी हुई किसी दुआ में यह नाम नहीं है।',
    'ur': 'محفوظ دعاؤں میں سے کوئی یہ نام استعمال نہیں کرتی۔',
    'bn': 'সংরক্ষিত কোনো দোয়ায় এই নাম নেই।',
    'fa': 'هیچ‌کدام از دعاهای ذخیره‌شده این نام را ندارد.',
  },
  'hijriCalendarTitle': {
    'en': 'Islamic calendar',
    'ar': 'التقويم الهجري',
    'fr': 'Calendrier islamique',
    'id': 'Kalender Islam',
    'ms': 'Kalendar Islam',
    'zh': '伊斯兰历',
    'ru': 'Исламский календарь',
    'sw': 'Kalenda ya Kiislamu',
    'es': 'Calendario islámico',
    'de': 'Islamischer Kalender',
    'tr': 'İslami takvim',
    'hi': 'इस्लामी कैलेंडर',
    'ur': 'اسلامی کیلنڈر',
    'bn': 'ইসলামি বর্ষপঞ্জি',
    'fa': 'تقویم اسلامی',
  },
  'hijriUpcoming': {
    'en': 'Coming dates',
    'ar': 'تواريخ قادمة',
    'fr': 'Dates à venir',
    'id': 'Tanggal yang akan datang',
    'ms': 'Tarikh akan datang',
    'zh': '即将到来的日子',
    'ru': 'Ближайшие даты',
    'sw': 'Tarehe zijazo',
    'es': 'Fechas próximas',
    'de': 'Kommende Daten',
    'tr': 'Yaklaşan tarihler',
    'hi': 'आने वाली तारीखें',
    'ur': 'آنے والی تاریخیں',
    'bn': 'আসন্ন তারিখ',
    'fa': 'تاریخ‌های پیش رو',
  },
  'hijriComingDays': {
    'en': 'The next days',
    'ar': 'الأيام التالية',
    'fr': 'Les jours suivants',
    'id': 'Hari-hari berikutnya',
    'ms': 'Hari-hari seterusnya',
    'zh': '接下来的日子',
    'ru': 'Ближайшие дни',
    'sw': 'Siku zijazo',
    'es': 'Los próximos días',
    'de': 'Die nächsten Tage',
    'tr': 'Sonraki günler',
    'hi': 'आने वाले दिन',
    'ur': 'اگلے دن',
    'bn': 'পরের দিনগুলো',
    'fa': 'روزهای بعد',
  },
  'hijriAdjust': {
    'en': 'Local moon sighting',
    'ar': 'رؤية الهلال المحلية',
    'fr': 'Observation locale du croissant',
    'id': 'Rukyat setempat',
    'ms': 'Rukyah tempatan',
    'zh': '当地观月',
    'ru': 'Местное наблюдение луны',
    'sw': 'Kuona mwezi hapa kwenu',
    'es': 'Avistamiento local de la luna',
    'de': 'Örtliche Mondsichtung',
    'tr': 'Yerel hilal gözlemi',
    'hi': 'स्थानीय चाँद की رؤية',
    'ur': 'مقامی چاند کی رؤیت',
    'bn': 'স্থানীয় চাঁদ দেখা',
    'fa': 'رؤیت محلی هلال',
  },
  'hijriNewYear': {
    'en': 'Islamic new year',
    'ar': 'رأس السنة الهجرية',
    'fr': "Nouvel an de l'Hégire",
    'id': 'Tahun baru Hijriah',
    'ms': 'Tahun baharu Hijrah',
    'zh': '伊斯兰新年',
    'ru': 'Исламский новый год',
    'sw': 'Mwaka mpya wa Kiislamu',
    'es': 'Año nuevo islámico',
    'de': 'Islamisches Neujahr',
    'tr': 'Hicri yılbaşı',
    'hi': 'इस्लामी नया साल',
    'ur': 'اسلامی نیا سال',
    'bn': 'ইসলামি নববর্ষ',
    'fa': 'سال نو هجری',
  },
  'hijriAshura': {
    'en': 'Ashura',
    'ar': 'عاشوراء',
    'fr': 'Achoura',
    'id': 'Asyura',
    'ms': 'Asyura',
    'zh': '阿舒拉日',
    'ru': 'Ашура',
    'sw': 'Ashura',
    'es': 'Ashura',
    'de': 'Aschura',
    'tr': 'Aşure',
    'hi': 'आशूरा',
    'ur': 'عاشورہ',
    'bn': 'আশুরা',
    'fa': 'عاشورا',
  },
  'hijriRamadan': {
    'en': 'Ramadan begins',
    'ar': 'بداية رمضان',
    'fr': 'Début du Ramadan',
    'id': 'Ramadan dimulai',
    'ms': 'Ramadan bermula',
    'zh': '斋月开始',
    'ru': 'Начало Рамадана',
    'sw': 'Ramadhani inaanza',
    'es': 'Comienza el Ramadán',
    'de': 'Ramadan beginnt',
    'tr': 'Ramazan başlar',
    'hi': 'रमज़ान शुरू',
    'ur': 'رمضان کا آغاز',
    'bn': 'রমজান শুরু',
    'fa': 'آغاز رمضان',
  },
  'hijriLastTen': {
    'en': 'The last ten nights of Ramadan',
    'ar': 'العشر الأواخر من رمضان',
    'fr': 'Les dix dernières nuits du Ramadan',
    'id': 'Sepuluh malam terakhir Ramadan',
    'ms': 'Sepuluh malam terakhir Ramadan',
    'zh': '斋月的后十夜',
    'ru': 'Последние десять ночей Рамадана',
    'sw': 'Usiku kumi wa mwisho wa Ramadhani',
    'es': 'Las últimas diez noches de Ramadán',
    'de': 'Die letzten zehn Nächte des Ramadan',
    'tr': "Ramazan'ın son on gecesi",
    'hi': 'रमज़ान की आखिरी दस रातें',
    'ur': 'رمضان کی آخری دس راتیں',
    'bn': 'রমজানের শেষ দশ রাত',
    'fa': 'ده شب آخر رمضان',
  },
  'hijriEidFitr': {
    'en': 'Eid al-Fitr',
    'ar': 'عيد الفطر',
    'fr': 'Aïd al-Fitr',
    'id': 'Idul Fitri',
    'ms': 'Aidilfitri',
    'zh': '开斋节',
    'ru': 'Ид аль-Фитр',
    'sw': 'Idd al-Fitr',
    'es': 'Eid al-Fitr',
    'de': 'Eid al-Fitr',
    'tr': 'Ramazan Bayramı',
    'hi': 'ईद अल-फ़ित्र',
    'ur': 'عید الفطر',
    'bn': 'ঈদুল ফিতর',
    'fa': 'عید فطر',
  },
  'hijriArafah': {
    'en': 'The Day of Arafah',
    'ar': 'يوم عرفة',
    'fr': "Le jour d'Arafa",
    'id': 'Hari Arafah',
    'ms': 'Hari Arafah',
    'zh': '阿拉法特日',
    'ru': 'День Арафа',
    'sw': 'Siku ya Arafa',
    'es': 'El día de Arafah',
    'de': 'Der Tag von Arafa',
    'tr': 'Arefe günü',
    'hi': 'अरफ़ा का दिन',
    'ur': 'یوم عرفہ',
    'bn': 'আরাফার দিন',
    'fa': 'روز عرفه',
  },
  'hijriEidAdha': {
    'en': 'Eid al-Adha',
    'ar': 'عيد الأضحى',
    'fr': 'Aïd al-Adha',
    'id': 'Idul Adha',
    'ms': 'Aidiladha',
    'zh': '宰牲节',
    'ru': 'Ид аль-Адха',
    'sw': 'Idd al-Adha',
    'es': 'Eid al-Adha',
    'de': 'Eid al-Adha',
    'tr': 'Kurban Bayramı',
    'hi': 'ईद अल-अज़हा',
    'ur': 'عید الاضحی',
    'bn': 'ঈদুল আযহা',
    'fa': 'عید قربان',
  },
  'hijriMonth1': {
    'en': 'Muharram',
    'ar': 'محرم',
    'fr': 'Mouharram',
    'id': 'Muharam',
    'ms': 'Muharam',
    'zh': '穆哈兰月',
    'ru': 'Мухаррам',
    'sw': 'Muharram',
    'es': 'Muharram',
    'de': 'Muharram',
    'tr': 'Muharrem',
    'hi': 'मुहर्रम',
    'ur': 'محرم',
    'bn': 'মুহাররম',
    'fa': 'محرم',
  },
  'hijriMonth2': {
    'en': 'Safar',
    'ar': 'صفر',
    'fr': 'Safar',
    'id': 'Safar',
    'ms': 'Safar',
    'zh': '色法尔月',
    'ru': 'Сафар',
    'sw': 'Safar',
    'es': 'Safar',
    'de': 'Safar',
    'tr': 'Safer',
    'hi': 'सफ़र',
    'ur': 'صفر',
    'bn': 'সফর',
    'fa': 'صفر',
  },
  'hijriMonth3': {
    'en': "Rabi' Al-Awwal",
    'ar': 'ربيع الأول',
    'fr': 'Rabi al-Awwal',
    'id': 'Rabiul Awal',
    'ms': 'Rabiulawal',
    'zh': '赖比尔·奥沃鲁月',
    'ru': 'Раби аль-Авваль',
    'sw': "Rabi' al-Awwal",
    'es': "Rabi' al-Awwal",
    'de': "Rabi' al-Awwal",
    'tr': 'Rebiülevvel',
    'hi': 'रबी उल-अव्वल',
    'ur': 'ربیع الاول',
    'bn': 'রবিউল আউয়াল',
    'fa': 'ربیع‌الاول',
  },
  'hijriMonth4': {
    'en': "Rabi' Al-Thani",
    'ar': 'ربيع الآخر',
    'fr': 'Rabi ath-Thani',
    'id': 'Rabiul Akhir',
    'ms': 'Rabiulakhir',
    'zh': '赖比尔·阿黑尔月',
    'ru': 'Раби ас-Сани',
    'sw': "Rabi' ath-Thani",
    'es': "Rabi' al-Thani",
    'de': "Rabi' ath-Thani",
    'tr': 'Rebiülahir',
    'hi': 'रबी उस-सानी',
    'ur': 'ربیع الثانی',
    'bn': 'রবিউস সানি',
    'fa': 'ربیع‌الثانی',
  },
  'hijriMonth5': {
    'en': 'Jumada Al-Awwal',
    'ar': 'جمادى الأولى',
    'fr': 'Joumada al-Oula',
    'id': 'Jumadil Awal',
    'ms': 'Jamadilawal',
    'zh': '主马达·乌拉月',
    'ru': 'Джумада аль-Уля',
    'sw': 'Jumada al-Ula',
    'es': 'Yumada al-Awwal',
    'de': 'Dschumada al-Ula',
    'tr': 'Cemaziyelevvel',
    'hi': 'जुमादा अल-अव्वल',
    'ur': 'جمادی الاول',
    'bn': 'জমাদিউল আউয়াল',
    'fa': 'جمادی‌الاول',
  },
  'hijriMonth6': {
    'en': 'Jumada Al-Thani',
    'ar': 'جمادى الآخرة',
    'fr': 'Joumada ath-Thania',
    'id': 'Jumadil Akhir',
    'ms': 'Jamadilakhir',
    'zh': '主马达·阿黑赖月',
    'ru': 'Джумада ас-Сани',
    'sw': 'Jumada ath-Thani',
    'es': 'Yumada al-Thani',
    'de': 'Dschumada ath-Thaniya',
    'tr': 'Cemaziyelahir',
    'hi': 'जुमादा अस-सानी',
    'ur': 'جمادی الثانی',
    'bn': 'জমাদিউস সানি',
    'fa': 'جمادی‌الثانی',
  },
  'hijriMonth7': {
    'en': 'Rajab',
    'ar': 'رجب',
    'fr': 'Rajab',
    'id': 'Rajab',
    'ms': 'Rejab',
    'zh': '莱哲卜月',
    'ru': 'Раджаб',
    'sw': 'Rajab',
    'es': 'Rayab',
    'de': 'Radschab',
    'tr': 'Recep',
    'hi': 'रजब',
    'ur': 'رجب',
    'bn': 'রজব',
    'fa': 'رجب',
  },
  'hijriMonth8': {
    'en': "Sha'aban",
    'ar': 'شعبان',
    'fr': 'Chaabane',
    'id': "Sya'ban",
    'ms': 'Syaaban',
    'zh': '舍尔邦月',
    'ru': 'Шабан',
    'sw': "Sha'ban",
    'es': "Sha'ban",
    'de': "Scha'ban",
    'tr': 'Şaban',
    'hi': 'शाबान',
    'ur': 'شعبان',
    'bn': 'শাবান',
    'fa': 'شعبان',
  },
  'hijriMonth9': {
    'en': 'Ramadan',
    'ar': 'رمضان',
    'fr': 'Ramadan',
    'id': 'Ramadan',
    'ms': 'Ramadan',
    'zh': '斋月',
    'ru': 'Рамадан',
    'sw': 'Ramadhani',
    'es': 'Ramadán',
    'de': 'Ramadan',
    'tr': 'Ramazan',
    'hi': 'रमज़ान',
    'ur': 'رمضان',
    'bn': 'রমজান',
    'fa': 'رمضان',
  },
  'hijriMonth10': {
    'en': 'Shawwal',
    'ar': 'شوال',
    'fr': 'Chawwal',
    'id': 'Syawal',
    'ms': 'Syawal',
    'zh': '闪瓦鲁月',
    'ru': 'Шавваль',
    'sw': 'Shawwal',
    'es': 'Shawwal',
    'de': 'Schawwal',
    'tr': 'Şevval',
    'hi': 'शव्वाल',
    'ur': 'شوال',
    'bn': 'শাওয়াল',
    'fa': 'شوال',
  },
  'hijriMonth11': {
    'en': "Dhu Al-Qi'dah",
    'ar': 'ذو القعدة',
    'fr': "Dhou al-Qi'da",
    'id': 'Dzulqadah',
    'ms': 'Zulkaedah',
    'zh': '都尔喀尔德月',
    'ru': 'Зу-ль-Када',
    'sw': "Dhul-Qa'dah",
    'es': "Dhu al-Qi'dah",
    'de': "Dhu l-Qa'da",
    'tr': 'Zilkade',
    'hi': 'ज़ुल-क़ादा',
    'ur': 'ذوالقعدہ',
    'bn': 'জিলকদ',
    'fa': 'ذی‌القعده',
  },
  'hijriMonth12': {
    'en': 'Dhu Al-Hijjah',
    'ar': 'ذو الحجة',
    'fr': 'Dhou al-Hijja',
    'id': 'Dzulhijjah',
    'ms': 'Zulhijjah',
    'zh': '都尔黑哲月',
    'ru': 'Зу-ль-Хиджа',
    'sw': 'Dhul-Hijjah',
    'es': 'Dhu al-Hiyyah',
    'de': 'Dhu l-Hiddscha',
    'tr': 'Zilhicce',
    'hi': 'ज़ुल-हिज्जा',
    'ur': 'ذوالحجہ',
    'bn': 'জিলহজ',
    'fa': 'ذی‌الحجه',
  },

  // ── Iman heart ──────────────────────────────────────────────────────
  'imanHeartTitle': {
    'en': "Today's heart",
    'ar': 'قلب اليوم',
    'fr': 'Le cœur du jour',
    'id': 'Hati hari ini',
    'ms': 'Hati hari ini',
    'zh': '今日之心',
    'ru': 'Сердце сегодня',
    'sw': 'Moyo wa leo',
    'es': 'El corazón de hoy',
    'de': 'Das Herz von heute',
    'tr': 'Bugünün kalbi',
    'hi': 'आज का दिल',
    'ur': 'آج کا دل',
    'bn': 'আজকের হৃদয়',
    'fa': 'قلب امروز',
  },
  'imanHeartSubtitle': {
    'en': 'It fills as you worship today, and starts fresh every morning.',
    'ar': 'يمتلئ كلما عبدت الله اليوم، ويبدأ من جديد كل صباح.',
    'fr':
        "Il se remplit à mesure que vous adorez Allah aujourd'hui, et repart à neuf chaque matin.",
    'id':
        'Hati ini terisi seiring ibadah Anda hari ini, dan mulai baru setiap pagi.',
    'ms':
        'Hati ini terisi seiring ibadah anda hari ini, dan bermula baharu setiap pagi.',
    'zh': '今天每做一份功修，它就充盈一分；每天清晨重新开始。',
    'ru':
        'Оно наполняется с каждым вашим поклонением сегодня и начинается заново каждое утро.',
    'sw': 'Hujaa kadiri unavyofanya ibada leo, na huanza upya kila asubuhi.',
    'es':
        'Se llena a medida que adoras a Allah hoy, y empieza de nuevo cada mañana.',
    'de':
        'Es füllt sich mit deinem Gottesdienst heute und beginnt jeden Morgen neu.',
    'tr': 'Bugün ibadet ettikçe dolar, her sabah yeniden başlar.',
    'hi':
        'आज आप जितनी इबादत करते हैं, यह उतना भरता है, और हर सुबह नए सिरे से शुरू होता है।',
    'ur':
        'آج آپ جتنی عبادت کرتے ہیں یہ اتنا بھرتا ہے، اور ہر صبح نئے سرے سے شروع ہوتا ہے۔',
    'bn':
        'আজ আপনি যত ইবাদত করেন, এটি তত ভরে ওঠে, আর প্রতিদিন সকালে নতুন করে শুরু হয়।',
    'fa': 'امروز با هر عبادت شما پر می‌شود و هر صبح از نو آغاز می‌شود.',
  },
  'imanHeartFull': {
    'en': 'Your heart is full today. Alhamdulillah.',
    'ar': 'قلبك ممتلئ اليوم. الحمد لله.',
    'fr': "Votre cœur est plein aujourd'hui. Alhamdulillah.",
    'id': 'Hati Anda penuh hari ini. Alhamdulillah.',
    'ms': 'Hati anda penuh hari ini. Alhamdulillah.',
    'zh': '今天您的心已充盈。一切赞颂全归真主。',
    'ru': 'Сегодня ваше сердце наполнено. Альхамдулиллях.',
    'sw': 'Moyo wako umejaa leo. Alhamdulillah.',
    'es': 'Tu corazón está lleno hoy. Alhamdulillah.',
    'de': 'Dein Herz ist heute voll. Alhamdulillah.',
    'tr': 'Kalbiniz bugün dolu. Elhamdülillah.',
    'hi': 'आज आपका दिल भरा हुआ है। अल्हम्दुलिल्लाह।',
    'ur': 'آج آپ کا دل بھرا ہوا ہے۔ الحمد للہ۔',
    'bn': 'আজ আপনার হৃদয় পূর্ণ। আলহামদুলিল্লাহ।',
    'fa': 'امروز قلب شما پر است. الحمدلله.',
  },
  'imanHeartPreview': {
    'en': 'Preview the full heart',
    'ar': 'معاينة القلب الممتلئ',
    'fr': 'Aperçu du cœur plein',
    'id': 'Pratinjau hati yang penuh',
    'ms': 'Pratonton hati yang penuh',
    'zh': '预览充盈之心',
    'ru': 'Показать полное сердце',
    'sw': 'Ona moyo uliojaa',
    'es': 'Ver el corazón lleno',
    'de': 'Das volle Herz ansehen',
    'tr': 'Dolu kalbi önizle',
    'hi': 'भरे दिल का पूर्वावलोकन',
    'ur': 'بھرے دل کا پیش منظر',
    'bn': 'পূর্ণ হৃদয়ের প্রিভিউ',
    'fa': 'پیش‌نمایش قلب پر',
  },
  'imanHeartPreviewHint': {
    'en': 'See what plays when today\'s heart fills.',
    'ar': 'شاهد ما يظهر عندما يمتلئ قلب اليوم.',
    'fr': 'Voyez ce qui s\'affiche quand le cœur du jour est plein.',
    'id': 'Lihat yang muncul saat hati hari ini penuh.',
    'ms': 'Lihat apa yang muncul apabila hati hari ini penuh.',
    'zh': '看看今天的心充满时会出现什么。',
    'ru': 'Посмотрите, что появляется, когда сердце дня наполнено.',
    'sw': 'Tazama kinachoonekana moyo wa leo unapojaa.',
    'es': 'Mira lo que aparece cuando el corazón de hoy se llena.',
    'de': 'Sieh, was erscheint, wenn das Herz von heute voll ist.',
    'tr': 'Bugünün kalbi dolunca ne çıktığını görün.',
    'hi': 'देखें कि आज का दिल भरने पर क्या दिखता है।',
    'ur': 'دیکھیں کہ آج کا دل بھرنے پر کیا ظاہر ہوتا ہے۔',
    'bn': 'দেখুন আজকের হৃদয় পূর্ণ হলে কী আসে।',
    'fa': 'ببینید وقتی قلب امروز پر شود چه نمایان می‌شود.',
  },
  'imanHeartPrayed': {
    'en': 'Tap a prayer once you have prayed it.',
    'ar': 'اضغط على الصلاة بعد أن تصليها.',
    'fr': "Appuyez sur une prière une fois que vous l'avez accomplie.",
    'id': 'Ketuk salat setelah Anda menunaikannya.',
    'ms': 'Ketik solat selepas anda menunaikannya.',
    'zh': '礼完拜后，点按该次礼拜。',
    'ru': 'Нажмите на намаз, когда совершите его.',
    'sw': 'Gusa sala baada ya kuiswali.',
    'es': 'Toca una oración cuando la hayas rezado.',
    'de': 'Tippe auf ein Gebet, sobald du es verrichtet hast.',
    'tr': 'Namazı kıldıktan sonra üzerine dokunun.',
    'hi': 'नमाज़ पढ़ने के बाद उस पर टैप करें।',
    'ur': 'نماز پڑھنے کے بعد اس پر ٹیپ کریں۔',
    'bn': 'নামাজ পড়ার পর সেটিতে ট্যাপ করুন।',
    'fa': 'پس از خواندن هر نماز، روی آن ضربه بزنید.',
  },
  'imanHeartQuran': {
    'en': "Read Qur'an",
    'ar': 'اقرأ القرآن',
    'fr': 'Lire le Coran',
    'id': "Baca Al-Qur'an",
    'ms': 'Membaca Al-Quran',
    'zh': '诵读《古兰经》',
    'ru': 'Читать Коран',
    'sw': "Soma Qur'ani",
    'es': 'Leer el Corán',
    'de': 'Koran lesen',
    'tr': "Kur'an oku",
    'hi': 'क़ुरआन पढ़ें',
    'ur': 'قرآن پڑھیں',
    'bn': 'কুরআন পড়ুন',
    'fa': 'قرآن بخوانید',
  },
  'imanHeartTasbeeh': {
    'en': 'Finish a round of tasbeeh',
    'ar': 'أتمم جولة من التسبيح',
    'fr': 'Terminer une série de tasbih',
    'id': 'Selesaikan satu putaran tasbih',
    'ms': 'Selesaikan satu pusingan tasbih',
    'zh': '完成一轮赞念',
    'ru': 'Завершить один круг тасбиха',
    'sw': 'Maliza duru moja ya tasbihi',
    'es': 'Completar una ronda de tasbih',
    'de': 'Eine Runde Tasbih abschließen',
    'tr': 'Bir tur tesbih tamamla',
    'hi': 'तस्बीह का एक दौर पूरा करें',
    'ur': 'تسبیح کا ایک دور مکمل کریں',
    'bn': 'তাসবিহের এক রাউন্ড শেষ করুন',
    'fa': 'یک دور تسبیح را کامل کنید',
  },
  'imanHeartSeerah': {
    'en': 'Finish a Seerah lesson',
    'ar': 'أتمم درسًا من السيرة',
    'fr': 'Terminer une leçon de Sîra',
    'id': 'Selesaikan satu pelajaran Seerah',
    'ms': 'Selesaikan satu pelajaran Sirah',
    'zh': '完成一课先知传记',
    'ru': 'Завершить один урок Сиры',
    'sw': 'Maliza somo moja la Sira',
    'es': 'Completar una lección de la Sira',
    'de': 'Eine Sira-Lektion abschließen',
    'tr': 'Bir Siyer dersi tamamla',
    'hi': 'सीरह का एक पाठ पूरा करें',
    'ur': 'سیرت کا ایک سبق مکمل کریں',
    'bn': 'সীরাহর একটি পাঠ শেষ করুন',
    'fa': 'یک درس سیره را کامل کنید',
  },
  'imanHeartDua': {
    'en': "Make du'a for your loved ones",
    'ar': 'ادعُ لأحبابك',
    'fr': 'Faire des invocations pour vos proches',
    'id': 'Berdoa untuk orang-orang tercinta',
    'ms': 'Berdoa untuk insan tersayang',
    'zh': '为您所爱的人祈祷',
    'ru': 'Сделать дуа за своих близких',
    'sw': 'Waombee dua wapendwa wako',
    'es': 'Hacer dua por tus seres queridos',
    'de': 'Dua für deine Liebsten sprechen',
    'tr': 'Sevdiklerin için dua et',
    'hi': 'अपने प्रियजनों के लिए दुआ करें',
    'ur': 'اپنے پیاروں کے لیے دعا کریں',
    'bn': 'প্রিয়জনদের জন্য দোয়া করুন',
    'fa': 'برای عزیزانتان دعا کنید',
  },

  // ── Tasbeeh counter ─────────────────────────────────────────────────
  'tasbeehTitle': {
    'en': 'Tasbeeh',
    'ar': 'التسبيح',
    'fr': 'Tasbih',
    'id': 'Tasbih',
    'ms': 'Tasbih',
    'zh': '赞珠计数',
    'ru': 'Тасбих',
    'sw': 'Tasbihi',
    'es': 'Tasbih',
    'de': 'Tasbih',
    'tr': 'Tesbih',
    'hi': 'तस्बीह',
    'ur': 'تسبیح',
    'bn': 'তাসবিহ',
    'fa': 'تسبیح',
  },
  'tasbeehSubtitle': {
    'en': 'Count your dhikr, one bead at a time.',
    'ar': 'عُدَّ أذكارك، خرزة بعد خرزة.',
    'fr': 'Comptez votre dhikr, une perle à la fois.',
    'id': 'Hitung zikir Anda, satu butir demi satu butir.',
    'ms': 'Kira zikir anda, sebiji demi sebiji.',
    'zh': '一颗一颗地数你的记念词。',
    'ru': 'Считайте зикр, бусина за бусиной.',
    'sw': 'Hesabu dhikri yako, shanga moja baada ya nyingine.',
    'es': 'Cuenta tu dhikr, una cuenta a la vez.',
    'de': 'Zähle deinen Dhikr, Perle für Perle.',
    'tr': 'Zikrinizi tane tane sayın.',
    'hi': 'अपना ज़िक्र गिनें, एक-एक दाना करके।',
    'ur': 'اپنا ذکر گنیں، ایک ایک دانہ کر کے۔',
    'bn': 'আপনার জিকির গুনুন, একটি একটি দানা করে।',
    'fa': 'ذکر خود را بشمارید، دانه به دانه.',
  },
  'tasbeehChooseDhikr': {
    'en': 'Choose a dhikr',
    'ar': 'اختر ذكرًا',
    'fr': 'Choisir un dhikr',
    'id': 'Pilih zikir',
    'ms': 'Pilih zikir',
    'zh': '选择记念词',
    'ru': 'Выбрать зикр',
    'sw': 'Chagua dhikri',
    'es': 'Elegir un dhikr',
    'de': 'Dhikr auswählen',
    'tr': 'Zikir seç',
    'hi': 'ज़िक्र चुनें',
    'ur': 'ذکر منتخب کریں',
    'bn': 'জিকির বেছে নিন',
    'fa': 'انتخاب ذکر',
  },
  'tasbeehGoal': {
    'en': 'Goal: {n}',
    'ar': 'الهدف: {n}',
    'fr': 'Objectif : {n}',
    'id': 'Target: {n}',
    'ms': 'Sasaran: {n}',
    'zh': '目标：{n}',
    'ru': 'Цель: {n}',
    'sw': 'Lengo: {n}',
    'es': 'Meta: {n}',
    'de': 'Ziel: {n}',
    'tr': 'Hedef: {n}',
    'hi': 'लक्ष्य: {n}',
    'ur': 'ہدف: {n}',
    'bn': 'লক্ষ্য: {n}',
    'fa': 'هدف: {n}',
  },
  'tasbeehHowMany': {
    'en': 'How many times?',
    'ar': 'كم مرة؟',
    'fr': 'Combien de fois ?',
    'id': 'Berapa kali?',
    'ms': 'Berapa kali?',
    'zh': '念多少遍？',
    'ru': 'Сколько раз?',
    'sw': 'Mara ngapi?',
    'es': '¿Cuántas veces?',
    'de': 'Wie oft?',
    'tr': 'Kaç kez?',
    'hi': 'कितनी बार?',
    'ur': 'کتنی بار؟',
    'bn': 'কতবার?',
    'fa': 'چند بار؟',
  },
  'tasbeehCustom': {
    'en': 'Custom',
    'ar': 'عدد آخر',
    'fr': 'Autre nombre',
    'id': 'Angka lain',
    'ms': 'Nombor lain',
    'zh': '自定义',
    'ru': 'Своё число',
    'sw': 'Idadi nyingine',
    'es': 'Otro número',
    'de': 'Eigene Zahl',
    'tr': 'Başka sayı',
    'hi': 'अपनी संख्या',
    'ur': 'اپنی تعداد',
    'bn': 'নিজের সংখ্যা',
    'fa': 'عدد دلخواه',
  },
  'tasbeehNoLimit': {
    'en': 'No limit',
    'ar': 'بلا حد',
    'fr': 'Sans limite',
    'id': 'Tanpa batas',
    'ms': 'Tanpa had',
    'zh': '不限',
    'ru': 'Без ограничения',
    'sw': 'Bila kikomo',
    'es': 'Sin límite',
    'de': 'Ohne Limit',
    'tr': 'Sınırsız',
    'hi': 'कोई सीमा नहीं',
    'ur': 'کوئی حد نہیں',
    'bn': 'সীমা ছাড়া',
    'fa': 'بدون حد',
  },
  'tasbeehReset': {
    'en': 'Reset',
    'ar': 'إعادة',
    'fr': 'Remise à zéro',
    'id': 'Ulang',
    'ms': 'Set semula',
    'zh': '重置',
    'ru': 'Сбросить',
    'sw': 'Anza upya',
    'es': 'Reiniciar',
    'de': 'Zurücksetzen',
    'tr': 'Sıfırla',
    'hi': 'रीसेट',
    'ur': 'ری سیٹ',
    'bn': 'রিসেট',
    'fa': 'بازنشانی',
  },
  'tasbeehUndo': {
    'en': 'Undo',
    'ar': 'تراجع',
    'fr': 'Défaire',
    'id': 'Urungkan',
    'ms': 'Buat asal',
    'zh': '撤销',
    'ru': 'Отменить',
    'sw': 'Tendua',
    'es': 'Deshacer',
    'de': 'Rückgängig',
    'tr': 'Geri al',
    'hi': 'पूर्ववत',
    'ur': 'واپس',
    'bn': 'পূর্বাবস্থা',
    'fa': 'واگرد',
  },
  'tasbeehResetQuestion': {
    'en': 'Start this count again from zero?',
    'ar': 'هل تبدأ هذا العد من الصفر؟',
    'fr': 'Recommencer ce compte à zéro ?',
    'id': 'Mulai hitungan ini dari nol lagi?',
    'ms': 'Mulakan kiraan ini dari sifar semula?',
    'zh': '要把这次计数从零重新开始吗？',
    'ru': 'Начать этот счёт с нуля?',
    'sw': 'Uanze hesabu hii kutoka sifuri?',
    'es': '¿Empezar esta cuenta desde cero?',
    'de': 'Diese Zählung wieder bei null beginnen?',
    'tr': 'Bu sayım sıfırdan başlasın mı?',
    'hi': 'क्या यह गिनती शून्य से फिर शुरू करें?',
    'ur': 'کیا یہ گنتی صفر سے دوبارہ شروع کریں؟',
    'bn': 'এই গণনা কি শূন্য থেকে আবার শুরু করবেন?',
    'fa': 'این شمارش از صفر دوباره آغاز شود؟',
  },
  'tasbeehCancel': {
    'en': 'Cancel',
    'ar': 'إلغاء',
    'fr': 'Annuler',
    'id': 'Batal',
    'ms': 'Batal',
    'zh': '取消',
    'ru': 'Отмена',
    'sw': 'Ghairi',
    'es': 'Cancelar',
    'de': 'Abbrechen',
    'tr': 'İptal',
    'hi': 'रद्द करें',
    'ur': 'منسوخ',
    'bn': 'বাতিল',
    'fa': 'لغو',
  },
  'tasbeehSet': {
    'en': 'Set',
    'ar': 'تعيين',
    'fr': 'Valider',
    'id': 'Atur',
    'ms': 'Tetapkan',
    'zh': '确定',
    'ru': 'Готово',
    'sw': 'Weka',
    'es': 'Aceptar',
    'de': 'Festlegen',
    'tr': 'Ayarla',
    'hi': 'सेट करें',
    'ur': 'مقرر کریں',
    'bn': 'ঠিক করুন',
    'fa': 'تنظیم',
  },
  'tasbeehCompleted': {
    'en': 'Completed. May Allah accept it.',
    'ar': 'اكتمل. تقبّل الله منك.',
    'fr': 'Terminé. Qu\u2019Allah l\u2019accepte.',
    'id': 'Selesai. Semoga Allah menerimanya.',
    'ms': 'Selesai. Semoga Allah menerimanya.',
    'zh': '已完成。愿真主接受。',
    'ru': 'Завершено. Да примет Аллах.',
    'sw': 'Imekamilika. Mwenyezi Mungu aikubali.',
    'es': 'Completado. Que Allah lo acepte.',
    'de': 'Geschafft. Möge Allah es annehmen.',
    'tr': 'Tamamlandı. Allah kabul etsin.',
    'hi': 'पूरा हुआ। अल्लाह क़बूल करे।',
    'ur': 'مکمل ہوا۔ اللہ قبول فرمائے۔',
    'bn': 'সম্পন্ন হয়েছে। আল্লাহ কবুল করুন।',
    'fa': 'کامل شد. خداوند بپذیرد.',
  },
  'tasbeehNextRound': {
    'en': 'Tap to begin another round',
    'ar': 'اضغط لبدء جولة أخرى',
    'fr': 'Appuyez pour une nouvelle série',
    'id': 'Ketuk untuk memulai putaran lagi',
    'ms': 'Ketik untuk mulakan pusingan lagi',
    'zh': '点按开始下一轮',
    'ru': 'Нажмите, чтобы начать новый круг',
    'sw': 'Gusa kuanza mzunguko mwingine',
    'es': 'Toca para empezar otra ronda',
    'de': 'Tippen für eine weitere Runde',
    'tr': 'Yeni tur için dokun',
    'hi': 'एक और दौर शुरू करने के लिए टैप करें',
    'ur': 'ایک اور دور شروع کرنے کے لیے ٹیپ کریں',
    'bn': 'আরেক দফা শুরু করতে ট্যাপ করুন',
    'fa': 'برای دور بعدی ضربه بزنید',
  },
  'tasbeehRounds': {
    'en': 'Rounds completed: {n}',
    'ar': 'الجولات المكتملة: {n}',
    'fr': 'Séries terminées : {n}',
    'id': 'Putaran selesai: {n}',
    'ms': 'Pusingan selesai: {n}',
    'zh': '已完成轮数：{n}',
    'ru': 'Завершено кругов: {n}',
    'sw': 'Mizunguko iliyokamilika: {n}',
    'es': 'Rondas completadas: {n}',
    'de': 'Abgeschlossene Runden: {n}',
    'tr': 'Tamamlanan tur: {n}',
    'hi': 'पूरे हुए दौर: {n}',
    'ur': 'مکمل دور: {n}',
    'bn': 'সম্পন্ন দফা: {n}',
    'fa': 'دورهای کامل‌شده: {n}',
  },
  'tasbeehNumberHint': {
    'en': 'Enter a number from 1 to 9999',
    'ar': 'أدخل رقمًا من 1 إلى 9999',
    'fr': 'Entrez un nombre de 1 à 9999',
    'id': 'Masukkan angka 1 sampai 9999',
    'ms': 'Masukkan nombor 1 hingga 9999',
    'zh': '请输入 1 到 9999 之间的数字',
    'ru': 'Введите число от 1 до 9999',
    'sw': 'Weka namba kuanzia 1 hadi 9999',
    'es': 'Escribe un número del 1 al 9999',
    'de': 'Zahl von 1 bis 9999 eingeben',
    'tr': '1 ile 9999 arasında bir sayı girin',
    'hi': '1 से 9999 तक कोई संख्या लिखें',
    'ur': '1 سے 9999 تک کوئی عدد لکھیں',
    'bn': '1 থেকে 9999 পর্যন্ত একটি সংখ্যা লিখুন',
    'fa': 'عددی از 1 تا 9999 وارد کنید',
  },
  'duaCardOf': {
    'en': '{n} of {m}',
    'ar': '{n} من {m}',
    'fr': '{n} sur {m}',
    'id': '{n} dari {m}',
    'ms': '{n} daripada {m}',
    'zh': '{n} / {m}',
    'ru': '{n} из {m}',
    'sw': '{n} kati ya {m}',
    'es': '{n} de {m}',
    'de': '{n} von {m}',
    'tr': '{n} / {m}',
    'hi': '{m} में से {n}',
    'ur': '{m} میں سے {n}',
    'bn': '{m} এর মধ্যে {n}',
    'fa': '{n} از {m}',
  },
  'addToFavorites': {
    'en': 'Add to favorites',
    'ar': 'إضافة إلى المفضلة',
    'fr': 'Ajouter aux favoris',
    'id': 'Tambahkan ke favorit',
    'ms': 'Tambah ke kegemaran',
    'zh': '加入收藏',
    'ru': 'Добавить в избранное',
    'sw': 'Ongeza kwenye vipendwa',
    'es': 'Añadir a favoritos',
    'de': 'Zu Favoriten hinzufügen',
    'tr': 'Favorilere ekle',
    'hi': 'पसंदीदा में जोड़ें',
    'ur': 'پسندیدہ میں شامل کریں',
    'bn': 'প্রিয়তে যোগ করুন',
    'fa': 'افزودن به علاقه‌مندی‌ها',
  },
  'removeFromFavorites': {
    'en': 'Remove from favorites',
    'ar': 'إزالة من المفضلة',
    'fr': 'Retirer des favoris',
    'id': 'Hapus dari favorit',
    'ms': 'Buang daripada kegemaran',
    'zh': '从收藏中移除',
    'ru': 'Удалить из избранного',
    'sw': 'Ondoa kwenye vipendwa',
    'es': 'Quitar de favoritos',
    'de': 'Aus Favoriten entfernen',
    'tr': 'Favorilerden çıkar',
    'hi': 'पसंदीदा से हटाएँ',
    'ur': 'پسندیدہ سے ہٹائیں',
    'bn': 'প্রিয় থেকে সরান',
    'fa': 'حذف از علاقه‌مندی‌ها',
  },
  'duaRepeatTimes': {
    'en': 'Repeat {n}\u00d7',
    'ar': 'يُكرَّر {n} مرات',
    'fr': 'Répéter {n} fois',
    'id': 'Ulangi {n}×',
    'ms': 'Ulang {n}×',
    'zh': '重复 {n} 次',
    'ru': 'Повторить {n}×',
    'sw': 'Rudia {n}×',
    'es': 'Repetir {n}×',
    'de': '{n}× wiederholen',
    'tr': '{n} kez tekrarla',
    'hi': '{n} बार दोहराएं',
    'ur': '{n} بار دہرائیں',
    'bn': '{n} বার পুনরাবৃত্তি করুন',
    'fa': '{n} بار تکرار کنید',
  },
  'duaSourceQuran': {
    'en': 'Qur\u2019an',
    'ar': 'القرآن',
    'fr': 'Coran',
    'id': 'Al-Qur\u2019an',
    'ms': 'Al-Quran',
    'zh': '古兰经',
    'ru': 'Коран',
    'sw': 'Qur\u2019an',
    'es': 'Corán',
    'de': 'Koran',
    'tr': 'Kur\u2019an',
    'hi': 'क़ुरआन',
    'ur': 'قرآن',
    'bn': 'কুরআন',
    'fa': 'قرآن',
  },
  'duaSourceAuthenticHadith': {
    'en': 'Authentic hadith',
    'ar': 'حديث صحيح',
    'fr': 'Hadith authentique',
    'id': 'Hadis sahih',
    'ms': 'Hadis sahih',
    'zh': '可靠的圣训',
    'ru': 'Достоверный хадис',
    'sw': 'Hadithi Sahihi',
    'es': 'Hadiz auténtico',
    'de': 'Authentischer Hadith',
    'tr': 'Sahih hadis',
    'hi': 'प्रमाणिक हदीस',
    'ur': 'صحیح حدیث',
    'bn': 'সহীহ হাদীস',
    'fa': 'حدیث معتبر',
  },
  'duaSourceGeneralSuggested': {
    'en': 'General / suggested wording',
    'ar': 'صياغة عامة / مقترحة',
    'fr': 'Formulation générale / suggérée',
    'id': 'Kata-kata umum / usulan',
    'ms': 'Kata-kata umum / cadangan',
    'zh': '一般/建议措辞',
    'ru': 'Общая / предлагаемая формулировка',
    'sw': 'Maneno ya Jumla / Yaliyopendekezwa',
    'es': 'Redacción general / sugerida',
    'de': 'Allgemeiner / vorgeschlagener Wortlaut',
    'tr': 'Genel / önerilen ifade',
    'hi': 'सामान्य / सुझाए गए शब्द',
    'ur': 'عمومی / تجویز کردہ الفاظ',
    'bn': 'সাধারণ / প্রস্তাবিত শব্দ',
    'fa': 'عبارت کلی / پیشنهادی',
  },
};

/// Looks up [key] for [lang], falling back to English (or the raw key if even
/// that's missing) so a typo never crashes the UI. English, Arabic, and the
/// hand-written French strings live in [_kStrings]. Every other course
/// language, and French strings that were still English, come from the
/// bundled pack loaded by [CoursePacks].
String t(String lang, String key) {
  final entry = _kStrings[key];
  final en = entry?['en'];
  if (lang != 'en' && lang != 'ar') {
    final hand = entry?[lang];
    final handIsTranslated = hand != null && hand.isNotEmpty && hand != en;
    if (!handIsTranslated) {
      final fromUi = CoursePacks.uiString(lang, key);
      if (fromUi != null) return localizeNumerals(lang, fromUi);
      if (en != null) {
        final fromPhrase = CoursePacks.phrase(lang, en);
        if (fromPhrase != en) return fromPhrase;
      }
    }
  }
  if (entry == null) return key;
  return localizeNumerals(lang, entry[lang] ?? en ?? key);
}

/// Inserts a store-formatted price. Apple and Google already localize the
/// amount and currency for the user's country, so the digits are left as-is.
String tWithStorePrice(String lang, String key, String price) {
  return t(
    lang,
    key,
  ).replaceAll('{only}', t(lang, 'only')).replaceAll('{price}', '\u200E$price');
}

/// Same as [t] but substitutes `{name}`-style placeholders from [vars].
/// Numbers are written in the course language's numerals.
String tv(String lang, String key, Map<String, Object?> vars) {
  final entry = _kStrings[key];
  var result = entry == null
      ? key
      : (lang == 'en' || lang == 'ar'
            ? (entry[lang] ?? entry['en'] ?? key)
            : _template(lang, key, entry));
  for (final item in vars.entries) {
    final value = item.value;
    final rendered = value is num
        ? formatCourseNumber(lang, value.toInt())
        : localizeNumerals(lang, '${value ?? ''}');
    result = result.replaceAll('{${item.key}}', rendered);
  }
  return localizeNumerals(lang, result);
}

String _template(String lang, String key, Map<String, String> entry) {
  final en = entry['en'];
  final hand = entry[lang];
  final handIsTranslated = hand != null && hand.isNotEmpty && hand != en;
  if (!handIsTranslated) {
    final fromUi = CoursePacks.uiString(lang, key);
    if (fromUi != null) return fromUi;
  }
  return hand ?? en ?? key;
}

"""Adds the Morning adhkar strings (15 languages) to lib/l10n/app_strings.dart.

Idempotent: keys that already exist are left alone. Run from the app root:
  python tool/adhkar/add_morning_adhkar_i18n.py
"""
import os

APP = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
TARGET = os.path.join(APP, 'lib', 'l10n', 'app_strings.dart')

LANGS = ['en', 'ar', 'fr', 'id', 'ms', 'zh', 'ru', 'sw',
         'es', 'de', 'tr', 'hi', 'ur', 'bn', 'fa']

S = {}


def add(key, *values):
    assert len(values) == len(LANGS), (key, len(values))
    S[key] = dict(zip(LANGS, values))


# ---- Screen and button ----------------------------------------------------
add('morningAdhkar',
    'Morning adhkar', 'أذكار الصباح', 'Invocations du matin', 'Zikir pagi',
    'Zikir pagi', '早晨的赞念', 'Утренние азкары', 'Adhkari za asubuhi',
    'Adhkar de la mañana', 'Morgen-Adhkar', 'Sabah zikirleri',
    'सुबह के अज़कार', 'صبح کے اذکار', 'সকালের জিকির', 'اذکار صبحگاهی')
add('morningAdhkarSubtitle',
    '18 du\u2019as and dhikr, with Arabic audio',
    '18 دعاءً وذكرًا، مع صوت بالعربية',
    '18 invocations et dhikr, avec audio en arabe',
    '18 doa dan zikir, dengan audio berbahasa Arab',
    '18 doa dan zikir, dengan audio dalam bahasa Arab',
    '18 条祈祷词和赞念，附阿拉伯语音频',
    '18 дуа и зикров с аудио на арабском',
    'Dua na dhikri 18, zenye sauti ya Kiarabu',
    '18 súplicas y dhikr, con audio en árabe',
    '18 Bittgebete und Dhikr, mit arabischem Audio',
    '18 dua ve zikir, Arapça sesle',
    '18 दुआएँ और ज़िक्र, अरबी ऑडियो के साथ',
    '18 دعائیں اور اذکار، عربی آڈیو کے ساتھ',
    '18টি দোয়া ও জিকির, আরবি অডিওসহ',
    '18 دعا و ذکر، همراه با صوت عربی')
add('adhkarIntro',
    'Read each one, or tap Listen to hear it in Arabic. It plays as many times as shown.',
    'اقرأ كل ذكر، أو اضغط «استماع» لتسمعه بالعربية. يُشغَّل بعدد المرات الموضّح.',
    'Lisez chacun, ou touchez Écouter pour l\u2019entendre en arabe. Il est joué autant de fois qu\u2019indiqué.',
    'Baca satu per satu, atau ketuk Dengarkan untuk mendengarnya dalam bahasa Arab. Audio diputar sebanyak yang tertera.',
    'Baca satu demi satu, atau ketik Dengar untuk mendengarnya dalam bahasa Arab. Ia dimainkan sebanyak kali yang ditunjukkan.',
    '逐条诵读，或点按“收听”聆听阿拉伯语朗读，并按所示次数重复播放。',
    'Читайте каждое или нажмите «Слушать», чтобы услышать его по-арабски. Оно воспроизводится столько раз, сколько указано.',
    'Soma kila moja, au gusa Sikiliza ili kulisikia kwa Kiarabu. Linachezwa mara nyingi kama ilivyoonyeshwa.',
    'Lee cada uno, o toca Escuchar para oírlo en árabe. Se reproduce tantas veces como se indica.',
    'Lies jeden Eintrag oder tippe auf Anhören, um ihn auf Arabisch zu hören. Er wird so oft abgespielt, wie angegeben.',
    'Her birini okuyun ya da Arapça dinlemek için Dinle\u2019ye dokunun. Gösterilen sayı kadar çalınır.',
    'हर एक को पढ़ें, या अरबी में सुनने के लिए सुनें दबाएँ। यह दिखाई गई संख्या के अनुसार उतनी बार चलता है।',
    'ہر ایک کو پڑھیں، یا عربی میں سننے کے لیے سنیں پر ٹیپ کریں۔ یہ دکھائی گئی تعداد کے مطابق اتنی بار چلتا ہے۔',
    'প্রতিটি পড়ুন, অথবা আরবিতে শুনতে শুনুন চাপুন। দেখানো সংখ্যক বার এটি বাজবে।',
    'هر کدام را بخوانید یا برای شنیدن به عربی روی شنیدن بزنید. به تعداد نشان‌داده‌شده پخش می‌شود.')
add('adhkarListen',
    'Listen', 'استماع', 'Écouter', 'Dengarkan', 'Dengar', '收听', 'Слушать',
    'Sikiliza', 'Escuchar', 'Anhören', 'Dinle', 'सुनें', 'سنیں', 'শুনুন',
    'شنیدن')
add('adhkarStop',
    'Stop', 'إيقاف', 'Arrêter', 'Berhenti', 'Henti', '停止', 'Стоп',
    'Simamisha', 'Detener', 'Stopp', 'Durdur', 'रोकें', 'روکیں', 'থামান',
    'توقف')
add('adhkarProgress', *(['{n} / {total}'] * 15))
add('adhkarAudioError',
    'The audio could not be played.', 'تعذّر تشغيل الصوت.',
    'Impossible de lire l\u2019audio.', 'Audio tidak dapat diputar.',
    'Audio tidak dapat dimainkan.', '无法播放音频。',
    'Не удалось воспроизвести аудио.', 'Sauti haikuweza kuchezwa.',
    'No se pudo reproducir el audio.',
    'Das Audio konnte nicht abgespielt werden.', 'Ses oynatılamadı.',
    'ऑडियो नहीं चलाया जा सका।', 'آڈیو نہیں چلایا جا سکا۔',
    'অডিও চালানো যায়নি।', 'پخش صدا ممکن نشد.')

# ---- Headings above a text when an item has two or more -------------------
add('adhkarSurahIkhlas',
    'Al-Ikhlas', 'الإخلاص', 'Al-Ikhlas', 'Al-Ikhlas', 'Al-Ikhlas', '忠诚章',
    'Аль-Ихлас', 'Al-Ikhlas', 'Al-Ikhlas', 'Al-Ikhlas', 'İhlâs',
    'अल-इख़लास', 'الاخلاص', 'আল-ইখলাস', 'اخلاص')
add('adhkarSurahFalaq',
    'Al-Falaq', 'الفلق', 'Al-Falaq', 'Al-Falaq', 'Al-Falaq', '曙光章',
    'Аль-Фалак', 'Al-Falaq', 'Al-Falaq', 'Al-Falaq', 'Felak',
    'अल-फ़लक़', 'الفلق', 'আল-ফালাক', 'فلق')
add('adhkarSurahNas',
    'An-Nas', 'الناس', 'An-Nas', 'An-Nas', 'An-Nas', '世人章', 'Ан-Нас',
    'An-Nas', 'An-Nas', 'An-Nas', 'Nâs', 'अन-नास', 'الناس', 'আন-নাস', 'ناس')
add('adhkarAnotherWording',
    'Another narrated wording', 'صيغة أخرى واردة',
    'Autre formulation rapportée', 'Redaksi lain yang diriwayatkan',
    'Lafaz lain yang diriwayatkan', '另一种传述的措辞',
    'Другая переданная формулировка', 'Tamko jingine lililosimuliwa',
    'Otra formulación transmitida', 'Andere überlieferte Fassung',
    'Rivayet edilen başka bir söyleyiş',
    'रिवायत में आया दूसरा शब्द-रूप', 'روایت کردہ دوسرے الفاظ',
    'বর্ণিত আরেকটি শব্দরূপ', 'عبارت دیگرِ روایت‌شده')
add('adhkarAnotherWordingTen',
    'Another wording narrated for 10 repetitions',
    'صيغة أخرى وردت بعشر مرات',
    'Autre formulation rapportée avec 10 répétitions',
    'Redaksi lain yang diriwayatkan dengan 10 kali ulangan',
    'Lafaz lain yang diriwayatkan dengan 10 kali ulangan',
    '另一种传述为重复十次的措辞',
    'Другая формулировка, переданная с 10 повторениями',
    'Tamko jingine lililosimuliwa kwa marudio 10',
    'Otra formulación transmitida con 10 repeticiones',
    'Andere Fassung, überliefert mit 10 Wiederholungen',
    'On tekrarla rivayet edilen başka bir söyleyiş',
    'दस बार दोहराने के साथ रिवायत किया गया दूसरा शब्द-रूप',
    'دس بار دہرانے کے ساتھ روایت شدہ دوسرے الفاظ',
    'দশবার পুনরাবৃত্তির সঙ্গে বর্ণিত আরেকটি শব্দরূপ',
    'عبارت دیگر که با ده بار تکرار روایت شده')

# ---- The 18 titles --------------------------------------------------------
add('adhkarTitle_kursi',
    'Ayat al-Kursi', 'آية الكرسي', 'Ayat al-Kursi (le verset du Trône)',
    'Ayat Kursi', 'Ayat Kursi', '宝座节', 'Аят аль-Курси', 'Ayatul Kursi',
    'Ayat al-Kursi (el versículo del Trono)',
    'Ayat al-Kursi (der Thronvers)', 'Âyetü\u2019l-Kürsî', 'आयतुल कुर्सी',
    'آیت الکرسی', 'আয়াতুল কুরসি', 'آیت‌الکرسی')
add('adhkarTitle_quls',
    'Al-Ikhlas, al-Falaq, and an-Nas', 'الإخلاص والفلق والناس',
    'Al-Ikhlas, Al-Falaq et An-Nas', 'Al-Ikhlas, Al-Falaq, dan An-Nas',
    'Al-Ikhlas, Al-Falaq dan An-Nas', '忠诚章、曙光章、世人章',
    'Аль-Ихлас, Аль-Фалак и Ан-Нас', 'Al-Ikhlas, Al-Falaq na An-Nas',
    'Al-Ikhlas, Al-Falaq y An-Nas', 'Al-Ikhlas, Al-Falaq und An-Nas',
    'İhlâs, Felak ve Nâs', 'अल-इख़लास, अल-फ़लक़ और अन-नास',
    'الاخلاص، الفلق اور الناس', 'আল-ইখলাস, আল-ফালাক ও আন-নাস',
    'اخلاص، فلق و ناس')
add('adhkarTitle_bika_asbahna',
    'By You we enter the morning', 'اللهم بك أصبحنا',
    'Par Toi nous entrons dans le matin', 'Dengan-Mu kami memasuki pagi',
    'Dengan-Mu kami memasuki pagi', '因你，我们迎来早晨',
    'Тобой мы встречаем утро', 'Kwako tumefikia asubuhi',
    'Contigo entramos en la mañana', 'Durch Dich erreichen wir den Morgen',
    'Seninle sabaha erdik', 'तेरे ही सहारे हमने सुबह की',
    'تیرے ہی سہارے ہم نے صبح کی', 'তোমার দয়ায় আমরা সকালে উপনীত হই',
    'به یاری تو به صبح رسیدیم')
add('adhkarTitle_asbahna_mulk',
    'We have entered the morning', 'أصبحنا وأصبح الملك لله',
    'Nous voici au matin', 'Kami telah memasuki pagi',
    'Kami telah memasuki pagi', '我们已迎来早晨', 'Мы встретили утро',
    'Tumefikia asubuhi', 'Hemos entrado en la mañana',
    'Wir haben den Morgen erreicht', 'Sabaha erdik', 'हमने सुबह कर ली',
    'ہم نے صبح کی', 'আমরা সকালে উপনীত হয়েছি', 'به صبح رسیدیم')
add('adhkarTitle_fitrah',
    'Upon the fitrah of Islam', 'على فطرة الإسلام',
    'Sur la fitra de l\u2019Islam', 'Di atas fitrah Islam',
    'Di atas fitrah Islam', '在伊斯兰的天性之上',
    'На природе ислама (фитра)', 'Juu ya fitra ya Uislamu',
    'Sobre la fitra del Islam', 'Auf der Fitra des Islam',
    'İslam fıtratı üzere', 'इस्लाम की फ़ितरत पर', 'اسلام کی فطرت پر',
    'ইসলামের ফিতরাতের উপর', 'بر فطرت اسلام')
add('adhkarTitle_sayyid_istighfar',
    'Sayyid al-Istighfar', 'سيد الاستغفار',
    'Sayyid al-Istighfar (le maître de la demande de pardon)',
    'Sayyidul Istighfar', 'Sayyidul Istighfar', '求恕词之首',
    'Саййид аль-истигфар', 'Sayyidul Istighfar', 'Sayyid al-Istighfar',
    'Sayyid al-Istighfar', 'Seyyidü\u2019l-İstiğfar', 'सैयिदुल इस्तिग़फ़ार',
    'سید الاستغفار', 'সাইয়িদুল ইস্তিগফার', 'سیدالاستغفار')
add('adhkarTitle_pardon_wellbeing',
    'Asking for pardon and well-being', 'سؤال العفو والعافية',
    'Demander le pardon et le bien-être',
    'Memohon ampunan dan keselamatan',
    'Memohon kemaafan dan kesejahteraan', '祈求宽恕与平安',
    'Просьба о прощении и благополучии',
    'Kuomba msamaha na afya njema', 'Pedir perdón y bienestar',
    'Bitte um Vergebung und Wohlergehen', 'Af ve afiyet dilemek',
    'क्षमा और भलाई की प्रार्थना', 'معافی اور عافیت کی دعا',
    'ক্ষমা ও নিরাপত্তা চাওয়া', 'طلب عفو و عافیت')
add('adhkarTitle_abu_bakr',
    'The du\u2019a taught to Abu Bakr', 'الدعاء الذي عُلِّمه أبو بكر',
    'L\u2019invocation enseignée à Abou Bakr',
    'Doa yang diajarkan kepada Abu Bakar',
    'Doa yang diajarkan kepada Abu Bakar',
    '传授给艾布·伯克尔的祈祷词',
    'Дуа, которому научили Абу Бакра', 'Dua aliyofundishwa Abu Bakr',
    'La súplica enseñada a Abu Bakr',
    'Das Bittgebet, das Abu Bakr gelehrt wurde',
    'Hz. Ebû Bekir\u2019e öğretilen dua', 'अबू बक्र को सिखाई गई दुआ',
    'وہ دعا جو ابوبکر کو سکھائی گئی', 'আবু বকরকে শেখানো দোয়া',
    'دعایی که به ابوبکر آموخته شد')
add('adhkarTitle_ya_hayyu',
    'Seeking help through Allah\u2019s mercy', 'الاستغاثة برحمة الله',
    'Demander secours par la miséricorde d\u2019Allah',
    'Memohon pertolongan dengan rahmat Allah',
    'Memohon pertolongan dengan rahmat Allah', '借真主的慈悯求助',
    'Мольба о помощи через милость Аллаха',
    'Kuomba msaada kwa rehema za Allah',
    'Pedir auxilio por la misericordia de Allah',
    'Um Hilfe bitten durch Allahs Barmherzigkeit',
    'Allah\u2019ın rahmetiyle yardım dilemek',
    'अल्लाह की दया के वसीले से मदद माँगना',
    'اللہ کی رحمت کے وسیلے سے مدد مانگنا',
    'আল্লাহর রহমতের উসিলায় সাহায্য চাওয়া', 'یاری‌خواهی به رحمت الله')
add('adhkarTitle_bismillah_protection',
    'Protection in Allah\u2019s name', 'الحفظ باسم الله',
    'La protection par le nom d\u2019Allah',
    'Perlindungan dengan nama Allah', 'Perlindungan dengan nama Allah',
    '借真主之名得到保护', 'Защита во имя Аллаха',
    'Ulinzi kwa jina la Allah', 'Protección en el nombre de Allah',
    'Schutz im Namen Allahs', 'Allah\u2019ın adıyla korunma',
    'अल्लाह के नाम से सुरक्षा', 'اللہ کے نام سے حفاظت',
    'আল্লাহর নামে সুরক্ষা', 'حفاظت به نام الله')
add('adhkarTitle_radhitu',
    'Content with Allah as Lord', 'الرضا بالله رباً',
    'Satisfait d\u2019Allah comme Seigneur', 'Ridha Allah sebagai Rabb',
    'Reda Allah sebagai Tuhan', '以真主为主而满意',
    'Довольство Аллахом как Господом', 'Kuridhika na Allah kuwa Mola',
    'Conforme con Allah como Señor', 'Zufrieden mit Allah als Herrn',
    'Rab olarak Allah\u2019tan razı olmak',
    'अल्लाह को रब मानकर राज़ी होना', 'اللہ کو رب مان کر راضی ہونا',
    'আল্লাহকে রব হিসেবে মেনে সন্তুষ্ট থাকা',
    'خشنودی از الله به عنوان پروردگار')
add('adhkarTitle_afini',
    'Well-being in body, hearing, and sight',
    'العافية في البدن والسمع والبصر',
    'Le bien-être du corps, de l\u2019ouïe et de la vue',
    'Keselamatan pada badan, pendengaran, dan penglihatan',
    'Kesejahteraan pada badan, pendengaran dan penglihatan',
    '身体、听觉与视觉的安康',
    'Благополучие в теле, слухе и зрении',
    'Afya katika mwili, kusikia na kuona',
    'Bienestar en el cuerpo, el oído y la vista',
    'Wohlergehen an Körper, Gehör und Augenlicht',
    'Beden, kulak ve gözde afiyet',
    'शरीर, सुनने और देखने में आफ़ियत',
    'بدن، سماعت اور بصارت میں عافیت',
    'দেহ, শ্রবণ ও দৃষ্টিতে নিরাপত্তা',
    'عافیت در بدن، شنوایی و بینایی')
add('adhkarTitle_kufr_faqr',
    'Protection from disbelief, poverty, and punishment in the grave',
    'الاستعاذة من الكفر والفقر وعذاب القبر',
    'Se réfugier contre l\u2019incroyance, la pauvreté et le châtiment de la tombe',
    'Berlindung dari kekufuran, kefakiran, dan azab kubur',
    'Perlindungan daripada kekufuran, kefakiran dan azab kubur',
    '求庇护免于不信、贫穷和坟墓的刑罚',
    'Защита от неверия, нищеты и мучений в могиле',
    'Kujilinda dhidi ya ukafiri, umaskini na adhabu ya kaburi',
    'Refugio contra la incredulidad, la pobreza y el castigo de la tumba',
    'Zuflucht vor Unglauben, Armut und der Strafe im Grab',
    'Küfürden, fakirlikten ve kabir azabından sığınmak',
    'कुफ़्र, ग़रीबी और क़ब्र के अज़ाब से पनाह',
    'کفر، فقر اور عذابِ قبر سے پناہ',
    'কুফর, দারিদ্র্য ও কবরের আজাব থেকে আশ্রয়',
    'پناه بردن از کفر، فقر و عذاب قبر')
add('adhkarTitle_asbahtu_uthni',
    'Morning praise and testimony', 'الثناء والشهادة في الصباح',
    'Louange et témoignage du matin',
    'Pujian dan kesaksian di pagi hari',
    'Pujian dan penyaksian pada waktu pagi', '清晨的赞颂与见证',
    'Утренняя хвала и свидетельство', 'Sifa na ushuhuda wa asubuhi',
    'Alabanza y testimonio de la mañana', 'Morgenlob und Bezeugung',
    'Sabah övgüsü ve şahitlik', 'सुबह की प्रशंसा और गवाही',
    'صبح کی حمد اور گواہی', 'সকালের প্রশংসা ও সাক্ষ্য',
    'ستایش و گواهی صبحگاهی')
add('adhkarTitle_juwayriyah',
    'Tasbih taught to Juwayriyah', 'التسبيح الذي عُلِّمته جويرية',
    'Le tasbih enseigné à Juwayriya',
    'Tasbih yang diajarkan kepada Juwairiyah',
    'Tasbih yang diajarkan kepada Juwairiyah',
    '传授给朱韦里娅的赞颂词', 'Тасбих, которому научили Джувайрию',
    'Tasbihi aliyofundishwa Juwayriyah',
    'El tasbih enseñado a Juwayriyya',
    'Das Tasbih, das Juwayriyya gelehrt wurde',
    'Hz. Cüveyriye\u2019ye öğretilen tesbih',
    'जुवैरिया को सिखाया गया तस्बीह', 'وہ تسبیح جو جویریہ کو سکھائی گئی',
    'জুওয়াইরিয়াকে শেখানো তাসবিহ', 'تسبیحی که به جویریه آموخته شد')
add('adhkarTitle_tahlil',
    'Tahlil', 'التهليل', 'Tahlil', 'Tahlil', 'Tahlil', '念诵清真言',
    'Тахлиль', 'Tahlili', 'Tahlil', 'Tahlil', 'Tehlil', 'तहलील', 'تہلیل',
    'তাহলিল', 'تهلیل')
add('adhkarTitle_tasbih_hamd',
    'Tasbih and praise', 'التسبيح والحمد', 'Tasbih et louange',
    'Tasbih dan pujian', 'Tasbih dan pujian', '赞颂与赞美',
    'Тасбих и хвала', 'Tasbihi na sifa', 'Tasbih y alabanza',
    'Tasbih und Lobpreis', 'Tesbih ve hamd', 'तस्बीह और हम्द',
    'تسبیح اور حمد', 'তাসবিহ ও প্রশংসা', 'تسبیح و حمد')
add('adhkarTitle_before_sunrise',
    'Four forms of dhikr before sunrise', 'أربعة أذكار قبل طلوع الشمس',
    'Quatre formes de dhikr avant le lever du soleil',
    'Empat bentuk zikir sebelum matahari terbit',
    'Empat bentuk zikir sebelum matahari terbit',
    '日出前的四种赞念', 'Четыре формы зикра до восхода солнца',
    'Aina nne za dhikri kabla ya jua kuchomoza',
    'Cuatro formas de dhikr antes de la salida del sol',
    'Vier Formen des Dhikr vor Sonnenaufgang',
    'Gün doğmadan önce dört zikir',
    'सूर्योदय से पहले ज़िक्र के चार रूप',
    'طلوعِ آفتاب سے پہلے ذکر کی چار صورتیں',
    'সূর্যোদয়ের আগে জিকিরের চার রূপ', 'چهار ذکر پیش از طلوع آفتاب')


# ---- Settings page (four toggles) -----------------------------------------
add('adhkarSettings',
    'Morning adhkar settings', 'إعدادات أذكار الصباح',
    'Réglages des invocations du matin', 'Pengaturan zikir pagi',
    'Tetapan zikir pagi', '早晨赞念设置', 'Настройки утренних азкаров',
    'Mipangilio ya adhkari za asubuhi', 'Ajustes de adhkar de la mañana',
    'Einstellungen für Morgen-Adhkar', 'Sabah zikirleri ayarları',
    'सुबह के अज़कार की सेटिंग', 'صبح کے اذکار کی ترتیبات',
    'সকালের জিকিরের সেটিংস', 'تنظیمات اذکار صبحگاهی')
add('adhkarOptPlayArabic',
    'Play dhikr audio in Arabic', 'تشغيل صوت الذكر بالعربية',
    'Lire l\u2019audio du dhikr en arabe',
    'Putar audio zikir dalam bahasa Arab',
    'Mainkan audio zikir dalam bahasa Arab', '播放阿拉伯语赞念音频',
    'Воспроизводить аудио зикра на арабском',
    'Cheza sauti ya dhikri kwa Kiarabu',
    'Reproducir el audio del dhikr en árabe',
    'Dhikr-Audio auf Arabisch abspielen', 'Zikir sesini Arapça çal',
    'ज़िक्र का ऑडियो अरबी में चलाएँ', 'ذکر کی آڈیو عربی میں چلائیں',
    'জিকিরের অডিও আরবিতে চালান', 'پخش صوت ذکر به عربی')
# The next two name the app's own language, so each is written out in full.
# (Arabic is the original text, so it has no separate toggles.)
add('adhkarOptShowOwn',
    'Display dhikr in English', 'عرض الذكر بالعربية',
    'Afficher le dhikr en français', 'Tampilkan zikir dalam bahasa Indonesia',
    'Papar zikir dalam bahasa Melayu', '显示中文赞念',
    'Показывать зикр на русском', 'Onyesha dhikri kwa Kiswahili',
    'Mostrar el dhikr en español', 'Dhikr auf Deutsch anzeigen',
    'Zikri Türkçe göster', 'ज़िक्र हिन्दी में दिखाएँ',
    'ذکر اردو میں دکھائیں', 'জিকির বাংলায় দেখান', 'نمایش ذکر به فارسی')
add('adhkarOptPlayOwn',
    'Play dhikr audio in English', 'تشغيل صوت الذكر بالعربية',
    'Lire l\u2019audio du dhikr en français',
    'Putar audio zikir dalam bahasa Indonesia',
    'Mainkan audio zikir dalam bahasa Melayu', '播放中文赞念音频',
    'Воспроизводить аудио зикра на русском',
    'Cheza sauti ya dhikri kwa Kiswahili',
    'Reproducir el audio del dhikr en español',
    'Dhikr-Audio auf Deutsch abspielen', 'Zikir sesini Türkçe çal',
    'ज़िक्र का ऑडियो हिन्दी में चलाएँ', 'ذکر کی آڈیو اردو میں چلائیں',
    'জিকিরের অডিও বাংলায় চালান', 'پخش صوت ذکر به فارسی')
add('adhkarNoAudioChosen',
    'Turn on audio in the settings to listen.',
    'فعّل الصوت من الإعدادات للاستماع.',
    'Activez l\u2019audio dans les réglages pour écouter.',
    'Aktifkan audio di pengaturan untuk mendengarkan.',
    'Hidupkan audio dalam tetapan untuk mendengar.',
    '请在设置中开启音频后再收听。',
    'Включите звук в настройках, чтобы слушать.',
    'Washa sauti kwenye mipangilio ili kusikiliza.',
    'Activa el audio en los ajustes para escuchar.',
    'Aktiviere den Ton in den Einstellungen, um zuzuhören.',
    'Dinlemek için ayarlarda sesi açın.',
    'सुनने के लिए सेटिंग में ऑडियो चालू करें।',
    'سننے کے لیے ترتیبات میں آڈیو آن کریں۔',
    'শুনতে সেটিংসে অডিও চালু করুন।',
    'برای شنیدن، صدا را در تنظیمات روشن کنید.')


def dart(s):
    return ("'" + s.replace('\\', '\\\\').replace("'", "\\'")
            .replace('$', '\\$') + "'")


def block(key, by_lang):
    lines = ["  '%s': {" % key]
    for lang in LANGS:
        lines.append('    %s: %s,' % (dart(lang), dart(by_lang[lang])))
    lines.append('  },')
    return lines


def main():
    with open(TARGET, 'rb') as f:
        raw = f.read()
    crlf = b'\r\n' in raw
    text = raw.decode('utf8').replace('\r\n', '\n')
    anchor = "  'duaRepeatTimes': {\n"
    start = text.index(anchor)
    end = text.index('\n  },\n', start) + len('\n  },\n')
    new = []
    for key, by_lang in S.items():
        if ("  '%s': {" % key) in text:
            continue
        new.extend(block(key, by_lang))
    if not new:
        print('nothing to add')
        return
    text = text[:end] + '\n'.join(new) + '\n' + text[end:]
    if crlf:
        text = text.replace('\n', '\r\n')
    with open(TARGET, 'wb') as f:
        f.write(text.encode('utf8'))
    print('added', len([n for n in new if n.startswith("  '")]), 'keys',
          '(CRLF)' if crlf else '(LF)')


if __name__ == '__main__':
    main()

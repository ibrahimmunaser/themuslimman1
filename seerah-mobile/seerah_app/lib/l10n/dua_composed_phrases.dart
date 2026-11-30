// The du'a card's own wording for a living loved one, in every app language.
//
// This is the app's composed, personal du'a (dua.dart `_composedLivingDua`):
// it is not a narration and carries no source, in English or here. These are
// translations of that English wording, nothing more — the cited du'as from
// the Qur'an and hadith live in dua.dart with their Arabic and references,
// and their translations in salah_phrases_extra.dart.
//
// Order everywhere: ar fr es de tr ur id ms hi bn fa ru zh sw
// (same as salah_phrases.dart).
const _langs = [
  'ar',
  'fr',
  'es',
  'de',
  'tr',
  'ur',
  'id',
  'ms',
  'hi',
  'bn',
  'fa',
  'ru',
  'zh',
  'sw',
];

/// One language's wording, as the sentences the two card lengths are built
/// from (see [translateComposedDua]).
///
/// Placeholders:
///  - `{R}`: "my mother", "my uncle", ... from [_relation], already in the
///    grammatical form this language's [bless] sentence needs.
///  - `{x|y}`: `x` when the person is female, `y` when male.
///  - `[x|y]`: `x` for someone addressed with respect (parents, elders,
///    spouse), `y` for a child or a peer — for the languages whose
///    pronouns make that distinction.
class _Wording {
  const _Wording({
    required this.bless,
    required this.blessMore,
    required this.protect,
    required this.protectMore,
    required this.accept,
    required this.helpShort,
    required this.helpLong,
  });

  /// "O Allah, bless my ___ with good health ... every sacrifice she has
  /// made for me."
  final String bless;

  /// "Grant her comfort in every stage of life ..." (60-second card only).
  final String blessMore;

  /// "O Allah, protect her from illness ... in this life and the next."
  final String protect;

  /// "Keep her safe from every harm ..." (60-second card only).
  final String protectMore;

  /// "O Allah, accept every good deed I do as a gift to her ..."
  /// (60-second card only).
  final String accept;

  /// "Help me always be patient, kind, and grateful to her ... Ameen."
  final String helpShort;

  /// The fuller closing of the 60-second card.
  final String helpLong;
}

const _wording = <_Wording>[
  // Arabic.
  _Wording(
    bless:
        'اللهم بارك في {R}، وارزق{ها|ه} الصحة والعافية وعمرًا طويلًا عامرًا بالخير وطمأنينة القلب. اغفر {لها|له} ذنوب{ها|ه}، وفرّج هموم{ها|ه}، واجز{ها|ه} خيرًا عن كل تضحية {قدّمتها|قدّمها} من أجلي.',
    blessMore:
        'وهب {لها|له} الراحة في كل مرحلة من حيات{ها|ه}، واليسر في كل شدة {تواجهها|يواجهها}.',
    protect:
        'اللهم احفظ{ها|ه} من المرض والحزن والمشقة. واملأ أيام{ها|ه} سعادة، وقوِّ إيمان{ها|ه}، وارزق{ها|ه} كل ما هو خير {لها|له} في الدنيا والآخرة.',
    protectMore:
        'واحفظ{ها|ه} من كل سوء، وأحط{ها|ه} بالمحبة الصادقة، واجعل قلب{ها|ه} مطمئنًا دائمًا.',
    accept:
        'اللهم تقبّل كل عمل صالح أعمله واجعله هدية {لها|له}، وخفّف عن{ها|ه} أثقال{ها|ه}، وارفع درجت{ها|ه}، واستجب دعاء{ها|ه} لي.',
    helpShort:
        'وأعنّي على الصبر والإحسان {إليها|إليه} وشكر{ها|ه} دائمًا. ووفّقني لإدخال السرور على قلب{ها|ه}، وارزقنا معًا أعلى درجات الجنة. آمين. 🤍',
    helpLong:
        'وأعنّي على الصبر والإحسان {إليها|إليه} وشكر{ها|ه} دائمًا، حتى حين أقصّر. ووفّقني لإدخال السرور على قلب{ها|ه}، واجعلني قرة عين {لها|له}، ولا تجعلني سببًا في حزن{ها|ه} أبدًا. وارزقنا معًا أعلى درجات الجنة. آمين. 🤍',
  ),
  // French.
  _Wording(
    bless:
        "Ô Allah, accorde à {R} une bonne santé, une longue vie remplie de bien et la paix du cœur. Pardonne ses péchés, apaise ses soucis et récompense-l{a|e} pour chaque sacrifice qu'{elle|il} a fait pour moi.",
    blessMore:
        "Accorde-lui le réconfort à chaque étape de la vie et la facilité dans chaque difficulté qu'{elle|il} rencontre.",
    protect:
        "Ô Allah, protège-l{a|e} de la maladie, de la tristesse et des épreuves. Remplis ses jours de bonheur, raffermis sa foi et accorde-lui tout ce qui est bon pour {elle|lui} dans cette vie et dans l'au-delà.",
    protectMore:
        "Préserve-l{a|e} de tout mal, entoure-l{a|e} d'un amour sincère et fais que son cœur soit toujours en paix.",
    accept:
        "Ô Allah, accepte chaque bonne action que j'accomplis comme un cadeau pour {elle|lui}, allège ses fardeaux, élève son rang et exauce les invocations qu'{elle|il} a faites pour moi.",
    helpShort:
        "Aide-moi à toujours faire preuve de patience, de bonté et de gratitude envers {elle|lui}. Permets-moi d'apporter de la joie à son cœur, et accorde-nous à tous les deux le plus haut degré du Paradis. Amine. 🤍",
    helpLong:
        "Aide-moi à toujours faire preuve de patience, de bonté et de gratitude envers {elle|lui}, même lorsque je ne suis pas à la hauteur. Permets-moi d'apporter de la joie à son cœur, d'être la fraîcheur de ses yeux et de ne jamais être la cause de sa tristesse. Accorde-nous à tous les deux, ensemble, le plus haut degré du Paradis. Amine. 🤍",
  ),
  // Spanish.
  _Wording(
    bless:
        'Oh Allah, bendice a {R} con buena salud, una vida larga y llena de bien, y paz en su corazón. Perdona sus pecados, alivia sus preocupaciones y recompénsal{a|o} por cada sacrificio que ha hecho por mí.',
    blessMore:
        'Concédele consuelo en cada etapa de la vida y facilidad en cada dificultad que enfrente.',
    protect:
        'Oh Allah, protégel{a|o} de la enfermedad, la tristeza y las dificultades. Llena sus días de felicidad, fortalece su fe y concédele todo lo que sea bueno para {ella|él} en esta vida y en la otra.',
    protectMore:
        'Guárdal{a|o} de todo mal, rodéal{a|o} de amor sincero y haz que su corazón esté siempre en paz.',
    accept:
        'Oh Allah, acepta cada buena obra que hago como un regalo para {ella|él}, aligera sus cargas, eleva su rango y responde a las súplicas que ha hecho por mí.',
    helpShort:
        'Ayúdame a tener siempre paciencia, bondad y gratitud con {ella|él}. Permíteme llevar alegría a su corazón, y concédenos a ambos el nivel más alto del Paraíso. Amín. 🤍',
    helpLong:
        'Ayúdame a tener siempre paciencia, bondad y gratitud con {ella|él}, incluso cuando no esté a la altura. Permíteme llevar alegría a su corazón, ser un consuelo para sus ojos y nunca ser causa de su tristeza. Concédenos a ambos, juntos, el nivel más alto del Paraíso. Amín. 🤍',
  ),
  // German.
  _Wording(
    bless:
        'O Allah, segne {R} mit guter Gesundheit, einem langen Leben voller Gutem und Frieden im Herzen. Vergib {ihr|ihm} {ihre|seine} Sünden, nimm {ihr|ihm} {ihre|seine} Sorgen und belohne {sie|ihn} für jedes Opfer, das {sie|er} für mich gebracht hat.',
    blessMore:
        'Schenke {ihr|ihm} Geborgenheit in jeder Lebensphase und Erleichterung in jeder Schwierigkeit, der {sie|er} begegnet.',
    protect:
        'O Allah, beschütze {sie|ihn} vor Krankheit, Traurigkeit und Not. Erfülle {ihre|seine} Tage mit Freude, stärke {ihren|seinen} Glauben und gewähre {ihr|ihm} alles, was in diesem Leben und im Jenseits gut für {sie|ihn} ist.',
    protectMore:
        'Bewahre {sie|ihn} vor allem Übel, umgib {sie|ihn} mit aufrichtiger Liebe und lass {ihr|sein} Herz stets zur Ruhe finden.',
    accept:
        'O Allah, nimm jede gute Tat, die ich verrichte, als Geschenk für {sie|ihn} an, erleichtere {ihre|seine} Lasten, erhöhe {ihren|seinen} Rang und erhöre die Bittgebete, die {sie|er} für mich gesprochen hat.',
    helpShort:
        'Hilf mir, {ihr|ihm} gegenüber immer geduldig, gütig und dankbar zu sein. Lass mich {ihrem|seinem} Herzen Freude bringen und gewähre uns beiden die höchste Stufe des Paradieses. Amin. 🤍',
    helpLong:
        'Hilf mir, {ihr|ihm} gegenüber immer geduldig, gütig und dankbar zu sein, auch wenn ich es nicht immer schaffe. Lass mich {ihrem|seinem} Herzen Freude bringen, ein Trost für {ihre|seine} Augen sein und niemals ein Grund für {ihren|seinen} Kummer. Gewähre uns beiden gemeinsam die höchste Stufe des Paradieses. Amin. 🤍',
  ),
  // Turkish.
  _Wording(
    bless:
        "Allah'ım, {R} sağlık, hayırla dolu uzun bir ömür ve gönül huzuru ver. Günahlarını bağışla, dertlerini hafiflet ve benim için yaptığı her fedakârlığın karşılığını ona ver.",
    blessMore:
        'Hayatının her döneminde ona huzur, karşılaştığı her zorlukta kolaylık ver.',
    protect:
        "Allah'ım, onu hastalıktan, üzüntüden ve sıkıntıdan koru. Günlerini mutlulukla doldur, imanını güçlendir ve dünyada da ahirette de onun için hayırlı olan her şeyi ona nasip et.",
    protectMore:
        'Onu her türlü kötülükten koru, etrafını samimi sevgiyle kuşat ve kalbini daima huzurlu kıl.',
    accept:
        "Allah'ım, yaptığım her iyiliği onun için bir hediye olarak kabul et, yüklerini hafiflet, derecesini yükselt ve benim için ettiği duaları kabul eyle.",
    helpShort:
        'Ona karşı her zaman sabırlı, şefkatli ve minnettar olmama yardım et. Onun gönlünü sevindirmeyi bana nasip et ve ikimize de cennetin en yüce makamını ver. Âmin. 🤍',
    helpLong:
        'Kusur ettiğim zamanlarda bile ona karşı her zaman sabırlı, şefkatli ve minnettar olmama yardım et. Onun gönlünü sevindirmeyi, göz aydınlığı olmayı ve asla üzüntüsüne sebep olmamayı bana nasip et. İkimize de cennetin en yüce makamını birlikte nasip et. Âmin. 🤍',
  ),
  // Urdu.
  _Wording(
    bless:
        'اے اللہ، {R} کو اچھی صحت، خیر سے بھری لمبی عمر اور دل کا سکون عطا فرما۔ [ان|اس] کے گناہ معاف فرما، [ان|اس] کی پریشانیاں دور فرما، اور [انہوں|اس] نے میرے لیے جو بھی قربانی دی ہے اس کا [انہیں|اسے] بہترین بدلہ عطا فرما۔',
    blessMore:
        '[انہیں|اسے] زندگی کے ہر مرحلے میں راحت اور ہر مشکل میں آسانی عطا فرما۔',
    protect:
        'اے اللہ، [انہیں|اسے] بیماری، غم اور تنگی سے محفوظ رکھ۔ [ان|اس] کے دنوں کو خوشیوں سے بھر دے، [ان|اس] کے ایمان کو مضبوط فرما، اور [انہیں|اسے] دنیا اور آخرت کی ہر وہ چیز عطا فرما جو [ان|اس] کے لیے بہتر ہے۔',
    protectMore:
        '[انہیں|اسے] ہر نقصان سے محفوظ رکھ، [انہیں|اسے] سچی محبت سے گھیر لے، اور [ان|اس] کے دل کو ہمیشہ سکون نصیب فرما۔',
    accept:
        'اے اللہ، میرے ہر نیک عمل کو [ان|اس] کے لیے تحفہ بنا کر قبول فرما، [ان|اس] کے بوجھ ہلکے فرما، [ان|اس] کے درجات بلند فرما، اور [انہوں|اس] نے میرے لیے جو دعائیں کی ہیں وہ قبول فرما۔',
    helpShort:
        'مجھے توفیق دے کہ میں ہمیشہ [ان|اس] کے ساتھ صبر، نرمی اور شکر گزاری سے پیش آؤں۔ مجھے [ان|اس] کے دل کی خوشی کا سبب بنا، اور ہم دونوں کو جنت کا سب سے اونچا درجہ عطا فرما۔ آمین۔ 🤍',
    helpLong:
        'مجھے توفیق دے کہ میں ہمیشہ [ان|اس] کے ساتھ صبر، نرمی اور شکر گزاری سے پیش آؤں، تب بھی جب مجھ سے کوتاہی ہو جائے۔ مجھے [ان|اس] کے دل کی خوشی اور [ان|اس] کی آنکھوں کی ٹھنڈک بنا، اور کبھی [ان|اس] کے دکھ کا سبب نہ بنا۔ ہم دونوں کو ایک ساتھ جنت کا سب سے اونچا درجہ عطا فرما۔ آمین۔ 🤍',
  ),
  // Indonesian.
  _Wording(
    bless:
        'Ya Allah, berkahilah {R} dengan kesehatan yang baik, umur panjang yang penuh kebaikan, dan ketenangan di hatinya. Ampunilah dosa-dosanya, ringankanlah kegelisahannya, dan balaslah setiap pengorbanan yang telah ia lakukan untukku.',
    blessMore:
        'Berilah ia kenyamanan di setiap tahap kehidupan dan kemudahan dalam setiap kesulitan yang ia hadapi.',
    protect:
        'Ya Allah, lindungilah ia dari penyakit, kesedihan, dan kesusahan. Penuhilah hari-harinya dengan kebahagiaan, kuatkanlah imannya, dan karuniakanlah kepadanya segala yang baik baginya di dunia dan di akhirat.',
    protectMore:
        'Jagalah ia dari segala keburukan, kelilingilah ia dengan cinta yang tulus, dan jadikanlah hatinya selalu tenteram.',
    accept:
        'Ya Allah, terimalah setiap amal baik yang kulakukan sebagai hadiah untuknya, ringankanlah bebannya, tinggikanlah derajatnya, dan kabulkanlah doa-doa yang telah ia panjatkan untukku.',
    helpShort:
        'Bantulah aku untuk selalu sabar, lembut, dan berterima kasih kepadanya. Izinkanlah aku membahagiakan hatinya, dan karuniakanlah kepada kami berdua surga yang tertinggi. Aamiin. 🤍',
    helpLong:
        'Bantulah aku untuk selalu sabar, lembut, dan berterima kasih kepadanya, bahkan ketika aku banyak kekurangan. Izinkanlah aku membahagiakan hatinya, menjadi penyejuk matanya, dan jangan pernah menjadi sebab kesedihannya. Karuniakanlah kepada kami berdua surga yang tertinggi, bersama-sama. Aamiin. 🤍',
  ),
  // Malay.
  _Wording(
    bless:
        'Ya Allah, berkatilah {R} dengan kesihatan yang baik, umur panjang yang penuh kebaikan, dan ketenangan di hatinya. Ampunilah dosa-dosanya, ringankanlah kerisauannya, dan balaslah setiap pengorbanan yang telah dia lakukan untuk saya.',
    blessMore:
        'Kurniakanlah dia keselesaan pada setiap peringkat kehidupan dan kemudahan dalam setiap kesukaran yang dia hadapi.',
    protect:
        'Ya Allah, lindungilah dia daripada penyakit, kesedihan, dan kesusahan. Penuhilah hari-harinya dengan kebahagiaan, kuatkanlah imannya, dan kurniakanlah kepadanya segala yang baik baginya di dunia dan di akhirat.',
    protectMore:
        'Peliharalah dia daripada segala keburukan, kelilingilah dia dengan kasih sayang yang tulus, dan jadikanlah hatinya sentiasa tenang.',
    accept:
        'Ya Allah, terimalah setiap amal baik yang saya lakukan sebagai hadiah untuknya, ringankanlah bebannya, tinggikanlah darjatnya, dan makbulkanlah doa-doa yang telah dia panjatkan untuk saya.',
    helpShort:
        'Bantulah saya untuk sentiasa sabar, baik hati, dan berterima kasih kepadanya. Izinkanlah saya menggembirakan hatinya, dan kurniakanlah kepada kami berdua syurga yang tertinggi. Aamiin. 🤍',
    helpLong:
        'Bantulah saya untuk sentiasa sabar, baik hati, dan berterima kasih kepadanya, walaupun ketika saya banyak kekurangan. Izinkanlah saya menggembirakan hatinya, menjadi penyejuk matanya, dan jangan sesekali menjadi sebab kesedihannya. Kurniakanlah kepada kami berdua syurga yang tertinggi, bersama-sama. Aamiin. 🤍',
  ),
  // Hindi.
  _Wording(
    bless:
        'हे अल्लाह, {R} को अच्छी सेहत, भलाई से भरी लंबी उम्र और दिल का सुकून अता फ़रमा। [उनके|उसके] गुनाह माफ़ फ़रमा, [उनकी|उसकी] परेशानियाँ दूर फ़रमा, और [उन्होंने|उसने] मेरे लिए जो भी क़ुर्बानी दी है उसका [उन्हें|उसे] बेहतरीन बदला अता फ़रमा।',
    blessMore:
        '[उन्हें|उसे] ज़िंदगी के हर मरहले में राहत और हर मुश्किल में आसानी अता फ़रमा।',
    protect:
        'हे अल्लाह, [उन्हें|उसे] बीमारी, ग़म और तंगी से महफ़ूज़ रख। [उनके|उसके] दिनों को ख़ुशियों से भर दे, [उनके|उसके] ईमान को मज़बूत फ़रमा, और [उन्हें|उसे] दुनिया और आख़िरत की हर वह चीज़ अता फ़रमा जो [उनके|उसके] लिए बेहतर है।',
    protectMore:
        '[उन्हें|उसे] हर नुक़सान से महफ़ूज़ रख, [उन्हें|उसे] सच्ची मुहब्बत से घेर ले, और [उनके|उसके] दिल को हमेशा सुकून नसीब फ़रमा।',
    accept:
        'हे अल्लाह, मेरे हर नेक अमल को [उनके|उसके] लिए तोहफ़ा बनाकर क़ुबूल फ़रमा, [उनके|उसके] बोझ हल्के फ़रमा, [उनके|उसके] दर्जे बुलंद फ़रमा, और [उन्होंने|उसने] मेरे लिए जो दुआएँ की हैं वे क़ुबूल फ़रमा।',
    helpShort:
        'मुझे तौफ़ीक़ दे कि मैं हमेशा [उनके|उसके] साथ सब्र, नरमी और शुक्रगुज़ारी से पेश आऊँ। मुझे [उनके|उसके] दिल की ख़ुशी का सबब बना, और हम दोनों को जन्नत का सबसे ऊँचा दर्जा अता फ़रमा। आमीन। 🤍',
    helpLong:
        'मुझे तौफ़ीक़ दे कि मैं हमेशा [उनके|उसके] साथ सब्र, नरमी और शुक्रगुज़ारी से पेश आऊँ, तब भी जब मुझसे कोताही हो जाए। मुझे [उनके|उसके] दिल की ख़ुशी और [उनकी|उसकी] आँखों की ठंडक बना, और कभी [उनके|उसके] दुख का सबब न बना। हम दोनों को एक साथ जन्नत का सबसे ऊँचा दर्जा अता फ़रमा। आमीन। 🤍',
  ),
  // Bengali.
  _Wording(
    bless:
        'হে আল্লাহ, {R} সুস্বাস্থ্য, কল্যাণে ভরা দীর্ঘ জীবন এবং অন্তরের প্রশান্তি দান করো। [তাঁর|তার] গুনাহ ক্ষমা করো, [তাঁর|তার] দুশ্চিন্তা দূর করো, এবং [তিনি|সে] আমার জন্য যত ত্যাগ স্বীকার করে[ছেন|ছে] তার প্রতিটির উত্তম প্রতিদান [তাঁকে|তাকে] দাও।',
    blessMore:
        'জীবনের প্রতিটি ধাপে [তাঁকে|তাকে] স্বস্তি দাও এবং [তাঁর|তার] প্রতিটি কষ্টে সহজতা দান করো।',
    protect:
        'হে আল্লাহ, [তাঁকে|তাকে] অসুস্থতা, দুঃখ ও কষ্ট থেকে রক্ষা করো। [তাঁর|তার] দিনগুলো আনন্দে ভরে দাও, [তাঁর|তার] ঈমান মজবুত করো, এবং দুনিয়া ও আখিরাতে [তাঁর|তার] জন্য যা কিছু কল্যাণকর তা [তাঁকে|তাকে] দান করো।',
    protectMore:
        '[তাঁকে|তাকে] সব অনিষ্ট থেকে নিরাপদ রাখো, আন্তরিক ভালোবাসায় [তাঁকে|তাকে] ঘিরে রাখো, এবং [তাঁর|তার] অন্তরকে সর্বদা প্রশান্ত রাখো।',
    accept:
        'হে আল্লাহ, আমার প্রতিটি নেক আমল [তাঁর|তার] জন্য উপহার হিসেবে কবুল করো, [তাঁর|তার] বোঝা হালকা করো, [তাঁর|তার] মর্যাদা উঁচু করো, এবং [তিনি|সে] আমার জন্য যে দোয়াগুলো করে[ছেন|ছে] তা কবুল করো।',
    helpShort:
        'আমাকে তাওফিক দাও যেন আমি সবসময় [তাঁর|তার] প্রতি ধৈর্যশীল, সদয় ও কৃতজ্ঞ থাকি। আমাকে [তাঁর|তার] অন্তরের আনন্দের কারণ বানাও, এবং আমাদের দুজনকে জান্নাতের সর্বোচ্চ স্তর দান করো। আমিন। 🤍',
    helpLong:
        'আমাকে তাওফিক দাও যেন আমি সবসময় [তাঁর|তার] প্রতি ধৈর্যশীল, সদয় ও কৃতজ্ঞ থাকি, এমনকি যখন আমার ত্রুটি হয়ে যায় তখনও। আমাকে [তাঁর|তার] অন্তরের আনন্দ ও চোখের শীতলতা বানাও, আর কখনো [তাঁর|তার] দুঃখের কারণ বানিও না। আমাদের দুজনকে একসাথে জান্নাতের সর্বোচ্চ স্তর দান করো। আমিন। 🤍',
  ),
  // Persian.
  _Wording(
    bless:
        'خدایا، به {R} سلامتی، عمری طولانی و پر از خیر و آرامش دل عطا کن. گناهانش را ببخش، نگرانی‌هایش را برطرف کن و برای هر فداکاری که برای من کرده است به او پاداش نیک بده.',
    blessMore:
        'در هر مرحله از زندگی به او آسایش و در هر سختی که با آن روبه‌رو می‌شود گشایش عطا کن.',
    protect:
        'خدایا، او را از بیماری، اندوه و سختی حفظ کن. روزهایش را از شادی پر کن، ایمانش را استوار گردان و هر آنچه در دنیا و آخرت برایش خیر است به او عطا کن.',
    protectMore:
        'او را از هر گزندی در امان بدار، با محبتی خالصانه در برش بگیر و دلش را همیشه آرام بدار.',
    accept:
        'خدایا، هر کار نیکی را که انجام می‌دهم به‌عنوان هدیه‌ای برای او بپذیر، بارهایش را سبک کن، مقامش را بالا ببر و دعاهایی را که برای من کرده است مستجاب کن.',
    helpShort:
        'یاری‌ام کن که همیشه با او صبور، مهربان و قدرشناس باشم. توفیقم ده که دلش را شاد کنم و بالاترین درجهٔ بهشت را به هر دوی ما عطا کن. آمین. 🤍',
    helpLong:
        'یاری‌ام کن که همیشه با او صبور، مهربان و قدرشناس باشم، حتی آنگاه که کوتاهی می‌کنم. توفیقم ده که دلش را شاد کنم، نور چشمش باشم و هرگز مایهٔ اندوهش نشوم. بالاترین درجهٔ بهشت را به هر دوی ما، در کنار هم، عطا کن. آمین. 🤍',
  ),
  // Russian.
  _Wording(
    bless:
        'О Аллах, даруй {R} крепкое здоровье, долгую жизнь, наполненную благом, и покой в сердце. Прости {её|его} грехи, облегчи {её|его} тревоги и вознагради {её|его} за каждую жертву, которую {она принесла|он принёс} ради меня.',
    blessMore:
        'Даруй {ей|ему} утешение на каждом этапе жизни и облегчение в каждой трудности, с которой {она|он} сталкивается.',
    protect:
        'О Аллах, защити {её|его} от болезней, печали и тягот. Наполни {её|его} дни счастьем, укрепи {её|его} веру и даруй {ей|ему} всё, что для {неё|него} благо в этой жизни и в следующей.',
    protectMore:
        'Убереги {её|его} от всякого зла, окружи {её|его} искренней любовью, и пусть {её|его} сердце всегда пребывает в покое.',
    accept:
        'О Аллах, прими каждое моё доброе дело как дар для {неё|него}, облегчи {её|его} бремя, возвысь {её|его} степень и ответь на мольбы, которые {она возносила|он возносил} за меня.',
    helpShort:
        'Помоги мне всегда проявлять к {ней|нему} терпение, доброту и благодарность. Позволь мне приносить радость {её|его} сердцу и даруй нам обоим высшую ступень Рая. Амин. 🤍',
    helpLong:
        'Помоги мне всегда проявлять к {ней|нему} терпение, доброту и благодарность, даже когда у меня не всё получается. Позволь мне приносить радость {её|его} сердцу, быть отрадой {её|его} глаз и никогда не становиться причиной {её|его} печали. Даруй нам обоим высшую ступень Рая — вместе. Амин. 🤍',
  ),
  // Chinese.
  _Wording(
    bless:
        '真主啊，求你赐予{R}健康的身体、充满美好的长寿和内心的安宁。求你饶恕{她|他}的罪过，减轻{她|他}的忧虑，并回赐{她|他}为我所做的每一份牺牲。',
    blessMore: '求你在人生的每个阶段都赐{她|他}安适，在{她|他}面对的每一个困难中赐予容易。',
    protect:
        '真主啊，求你保护{她|他}免遭疾病、忧伤和艰难。求你使{她|他}的日子充满幸福，坚定{她|他}的信仰，并赐予{她|他}今世和后世一切对{她|他}有益的事物。',
    protectMore: '求你保护{她|他}免遭一切伤害，让真诚的爱环绕着{她|他}，使{她|他}的心永远安宁。',
    accept:
        '真主啊，求你接受我所做的每一件善功，作为给{她|他}的礼物；求你减轻{她|他}的负担，提升{她|他}的品级，并应答{她|他}为我所做的祈祷。',
    helpShort: '求你帮助我始终对{她|他}耐心、和善、感恩。求你让我为{她|他}的心带来喜悦，并赐予我们两人天堂的最高品级。阿敏。🤍',
    helpLong:
        '求你帮助我始终对{她|他}耐心、和善、感恩，即使在我做得不够的时候。求你让我为{她|他}的心带来喜悦，成为{她|他}眼中的慰藉，永不成为{她|他}忧伤的缘由。求你赐予我们两人一同进入天堂的最高品级。阿敏。🤍',
  ),
  // Swahili.
  _Wording(
    bless:
        'Ee Mwenyezi Mungu, mbariki {R} kwa afya njema, maisha marefu yaliyojaa kheri, na amani moyoni mwake. Msamehe dhambi zake, mwondolee wasiwasi wake, na umlipe kwa kila kujitolea alikofanya kwa ajili yangu.',
    blessMore:
        'Mpe faraja katika kila hatua ya maisha na wepesi katika kila ugumu anaokutana nao.',
    protect:
        'Ee Mwenyezi Mungu, mlinde na maradhi, huzuni na dhiki. Zijaze siku zake furaha, imarisha imani yake, na umpe kila lililo jema kwake katika maisha haya na ya Akhera.',
    protectMore:
        'Mhifadhi na kila shari, mzungushe kwa upendo wa dhati, na uujaalie moyo wake utulivu daima.',
    accept:
        'Ee Mwenyezi Mungu, likubali kila jema ninalofanya liwe zawadi kwake, mpunguzie mizigo yake, inyanyue daraja yake, na uzijibu dua alizoniombea.',
    helpShort:
        'Nisaidie daima niwe mvumilivu, mpole na mwenye shukrani kwake. Niwezeshe kuufurahisha moyo wake, na utujaalie sote wawili daraja ya juu kabisa ya Pepo. Amina. 🤍',
    helpLong:
        'Nisaidie daima niwe mvumilivu, mpole na mwenye shukrani kwake, hata ninapopungukiwa. Niwezeshe kuufurahisha moyo wake, niwe kitulizo cha macho yake, na nisiwe kamwe sababu ya huzuni yake. Utujaalie sote wawili daraja ya juu kabisa ya Pepo, pamoja. Amina. 🤍',
  ),
];

/// "my mother", "my uncle", ... for each [DuaRelation] the composed du'a is written for
/// (keyed by its lower-cased English label), in the form each language's
/// opening sentence takes it — e.g. dative in Russian and Turkish,
/// accusative in German.
///
/// Where a language has no single word for the English one (a paternal vs.
/// maternal aunt, say) and the app cannot know which is meant, both are
/// given rather than guessing.
const _relation = <String, List<String>>{
  'mother': [
    'أمي',
    'ma mère',
    'mi madre',
    'meine Mutter',
    'anneme',
    'میری والدہ',
    'ibuku',
    'ibu saya',
    'मेरी माँ',
    'আমার মাকে',
    'مادرم',
    'моей матери',
    '我的母亲',
    'mama yangu',
  ],
  'father': [
    'أبي',
    'mon père',
    'mi padre',
    'meinen Vater',
    'babama',
    'میرے والد',
    'ayahku',
    'bapa saya',
    'मेरे पिता',
    'আমার বাবাকে',
    'پدرم',
    'моему отцу',
    '我的父亲',
    'baba yangu',
  ],
  'grandmother': [
    'جدتي',
    'ma grand-mère',
    'mi abuela',
    'meine Großmutter',
    'büyükanneme',
    'میری دادی/نانی',
    'nenekku',
    'nenek saya',
    'मेरी दादी/नानी',
    'আমার দাদি/নানিকে',
    'مادربزرگم',
    'моей бабушке',
    '我的祖母',
    'bibi yangu',
  ],
  'grandfather': [
    'جدي',
    'mon grand-père',
    'mi abuelo',
    'meinen Großvater',
    'büyükbabama',
    'میرے دادا/نانا',
    'kakekku',
    'datuk saya',
    'मेरे दादा/नाना',
    'আমার দাদা/নানাকে',
    'پدربزرگم',
    'моему дедушке',
    '我的祖父',
    'babu yangu',
  ],
  'sister': [
    'أختي',
    'ma sœur',
    'mi hermana',
    'meine Schwester',
    'kız kardeşime',
    'میری بہن',
    'saudariku',
    'saudara perempuan saya',
    'मेरी बहन',
    'আমার বোনকে',
    'خواهرم',
    'моей сестре',
    '我的姐妹',
    'dada yangu',
  ],
  'brother': [
    'أخي',
    'mon frère',
    'mi hermano',
    'meinen Bruder',
    'erkek kardeşime',
    'میرے بھائی',
    'saudaraku',
    'saudara lelaki saya',
    'मेरे भाई',
    'আমার ভাইকে',
    'برادرم',
    'моему брату',
    '我的兄弟',
    'kaka yangu',
  ],
  'wife': [
    'زوجتي',
    'mon épouse',
    'mi esposa',
    'meine Ehefrau',
    'eşime',
    'میری بیوی',
    'istriku',
    'isteri saya',
    'मेरी पत्नी',
    'আমার স্ত্রীকে',
    'همسرم',
    'моей жене',
    '我的妻子',
    'mke wangu',
  ],
  'husband': [
    'زوجي',
    'mon époux',
    'mi esposo',
    'meinen Ehemann',
    'eşime',
    'میرے شوہر',
    'suamiku',
    'suami saya',
    'मेरे पति',
    'আমার স্বামীকে',
    'همسرم',
    'моему мужу',
    '我的丈夫',
    'mume wangu',
  ],
  'daughter': [
    'ابنتي',
    'ma fille',
    'mi hija',
    'meine Tochter',
    'kızıma',
    'میری بیٹی',
    'putriku',
    'anak perempuan saya',
    'मेरी बेटी',
    'আমার মেয়েকে',
    'دخترم',
    'моей дочери',
    '我的女儿',
    'binti yangu',
  ],
  'son': [
    'ابني',
    'mon fils',
    'mi hijo',
    'meinen Sohn',
    'oğluma',
    'میرے بیٹے',
    'putraku',
    'anak lelaki saya',
    'मेरे बेटे',
    'আমার ছেলেকে',
    'پسرم',
    'моему сыну',
    '我的儿子',
    'mwanangu wa kiume',
  ],
  'aunt': [
    'عمتي/خالتي',
    'ma tante',
    'mi tía',
    'meine Tante',
    'halama/teyzeme',
    'میری پھوپھی/خالہ',
    'bibiku',
    'ibu saudara saya',
    'मेरी फूफी/ख़ाला',
    'আমার ফুফু/খালাকে',
    'عمه/خاله‌ام',
    'моей тёте',
    '我的姑姑/姨妈',
    'shangazi yangu',
  ],
  'uncle': [
    'عمي/خالي',
    'mon oncle',
    'mi tío',
    'meinen Onkel',
    'amcama/dayıma',
    'میرے چچا/ماموں',
    'pamanku',
    'bapa saudara saya',
    'मेरे चाचा/मामा',
    'আমার চাচা/মামাকে',
    'عمو/دایی‌ام',
    'моему дяде',
    '我的叔叔/舅舅',
    'mjomba wangu',
  ],
  'niece': [
    'ابنة أخي/أختي',
    'ma nièce',
    'mi sobrina',
    'meine Nichte',
    'yeğenime',
    'میری بھتیجی/بھانجی',
    'keponakanku',
    'anak saudara saya',
    'मेरी भतीजी/भांजी',
    'আমার ভাতিজি/ভাগ্নিকে',
    'برادرزاده/خواهرزاده‌ام',
    'моей племяннице',
    '我的侄女/外甥女',
    'mpwa wangu',
  ],
  'nephew': [
    'ابن أخي/أختي',
    'mon neveu',
    'mi sobrino',
    'meinen Neffen',
    'yeğenime',
    'میرے بھتیجے/بھانجے',
    'keponakanku',
    'anak saudara saya',
    'मेरे भतीजे/भांजे',
    'আমার ভাতিজা/ভাগ্নেকে',
    'برادرزاده/خواهرزاده‌ام',
    'моему племяннику',
    '我的侄子/外甥',
    'mpwa wangu',
  ],
  'cousin': [
    '{ابنة عمي|ابن عمي}',
    '{ma cousine|mon cousin}',
    'mi prim{a|o}',
    '{meine Cousine|meinen Cousin}',
    'kuzenime',
    '{میری|میرے} کزن',
    'sepupuku',
    'sepupu saya',
    '{मेरी|मेरे} कज़िन',
    'আমার কাজিনকে',
    '{دخترعمویم|پسرعمویم}',
    '{моей двоюродной сестре|моему двоюродному брату}',
    '我的表亲',
    'binamu yangu',
  ],
  'friend': [
    '{صديقتي|صديقي}',
    '{mon amie|mon ami}',
    'mi amig{a|o}',
    '{meine Freundin|meinen Freund}',
    'arkadaşıma',
    '{میری|میرے} دوست',
    'temanku',
    'kawan saya',
    '{मेरी|मेरे} दोस्त',
    'আমার বন্ধুকে',
    'دوستم',
    '{моей подруге|моему другу}',
    '我的朋友',
    'rafiki yangu',
  ],
};

/// Relations spoken of with the respectful pronoun in the languages that
/// have one (the `[x|y]` placeholder).
const _respected = {
  'mother',
  'father',
  'grandmother',
  'grandfather',
  'sister',
  'brother',
  'wife',
  'husband',
  'aunt',
  'uncle',
};

// The opening of dua.dart's `_composedLivingDua`: which relation it names
// and whether it speaks of "her" or "him".
final _opening = RegExp(
  r'^O Allah, bless my ([a-z]+) with good health, a long life filled with '
  r'goodness, and peace in (her|his) heart\.',
);

// Only the 60-second wording closes this way.
const _longOnly = 'together. Ameen.';

final _byGender = RegExp(r'\{([^{}|]*)\|([^{}|]*)\}');
final _byRespect = RegExp(r'\[([^\[\]|]*)\|([^\[\]|]*)\]');

/// Translates the composed living-relation du'a from dua.dart into [lang],
/// or returns null if [text] isn't that du'a (or [lang] isn't translated).
///
/// Recognises the English wording rather than taking the person, so the
/// card can stay a plain "show this text" screen like every other
/// translated string in the Salah section.
String? translateComposedDua(String lang, String text) {
  final i = _langs.indexOf(lang);
  if (i < 0) return null;
  final opening = _opening.firstMatch(text);
  if (opening == null) return null;
  final relationKey = opening.group(1)!;
  final relation = _relation[relationKey];
  if (relation == null) return null;
  final she = opening.group(2) == 'her';
  final respected = _respected.contains(relationKey);

  final w = _wording[i];
  // Chinese runs sentences together without a space.
  final gap = lang == 'zh' ? '' : ' ';
  final paragraphs = text.contains(_longOnly)
      ? [
          '${w.bless}$gap${w.blessMore}',
          '${w.protect}$gap${w.protectMore}',
          w.accept,
          w.helpLong,
        ]
      : [w.bless, w.protect, w.helpShort];

  return paragraphs
      .join('\n\n')
      .replaceAll('{R}', relation[i])
      .replaceAllMapped(_byGender, (m) => (she ? m.group(1) : m.group(2))!)
      .replaceAllMapped(
        _byRespect,
        (m) => (respected ? m.group(1) : m.group(2))!,
      );
}

// "Friend" and "Cousin" for a woman and for a man (in that order), in the
// languages where the word changes. The relation picker lists them once
// ("Ami(e)", "Freund(in)"), but next to a person's name the card knows who
// it is talking about. Languages not listed use one word for both.
const _genderedRelation = <String, Map<String, (String, String)>>{
  'friend': {
    'ar': ('صديقة', 'صديق'),
    'fr': ('Amie', 'Ami'),
    'es': ('Amiga', 'Amigo'),
    'de': ('Freundin', 'Freund'),
    'bn': ('বান্ধবী', 'বন্ধু'),
    'ru': ('Подруга', 'Друг'),
  },
  'cousin': {
    'ar': ('ابنة العم/الخال', 'ابن العم/الخال'),
    'fr': ('Cousine', 'Cousin'),
    'es': ('Prima', 'Primo'),
    'de': ('Cousine', 'Cousin'),
    'fa': ('دخترعمو', 'پسرعمو'),
    'ru': ('Двоюродная сестра', 'Двоюродный брат'),
    'zh': ('堂/表姐妹', '堂/表兄弟'),
  },
};

/// The word for the relation [label] ("Friend", "Cousin") that fits a
/// woman or a man in [lang], or null when [lang] uses the same word for
/// both — the caller then falls back to the ordinary translation.
String? genderedRelationLabel(
  String lang,
  String label, {
  required bool isFemale,
}) {
  final forms = _genderedRelation[label.toLowerCase()]?[lang];
  if (forms == null) return null;
  return isFemale ? forms.$1 : forms.$2;
}

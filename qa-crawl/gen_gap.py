import json, re, io

LANGS = ['fr', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr', 'hi', 'ur', 'bn', 'fa']

def L(*vals):
    assert len(vals) == 12, len(vals)
    return dict(zip(LANGS, vals))

T = {}

T['after_salah_istighfar'] = L(
    "Je demande pardon à Allah (trois fois). Ô Allah, Tu es la Paix, et de Toi vient la paix. Béni sois-Tu, ô Détenteur de la majesté et de la noblesse.",
    "Aku memohon ampun kepada Allah (tiga kali). Ya Allah, Engkaulah Yang Maha Sejahtera dan daripada-Mu datangnya kesejahteraan. Maha Berkat Engkau, wahai Tuhan Yang Memiliki Keagungan dan Kemuliaan.",
    "我向真主求饶（三次）。主啊！你是平安之源，平安来自你。拥有尊严与荣耀的主啊！你真吉庆。",
    "Прошу прощения у Аллаха (трижды). О Аллах, Ты — Мир, и от Тебя исходит мир. Благословен Ты, о Обладатель величия и великодушия.",
    "Namwomba Mwenyezi Mungu msamaha (mara tatu). Ewe Mwenyezi Mungu, Wewe ni Amani na amani inatoka kwako. Umebarikiwa, ewe Mwenye Utukufu na Ukarimu.",
    "Pido perdón a Allah (tres veces). Oh Allah, Tú eres la Paz y de Ti proviene la paz. Bendito seas, oh Dueño de la majestad y la generosidad.",
    "Ich bitte Allah um Vergebung (dreimal). O Allah, Du bist der Frieden, und von Dir kommt der Frieden. Gesegnet bist Du, o Herr der Majestät und Großzügigkeit.",
    "Allah'tan bağışlanma dilerim (üç kez). Allah'ım, sen selamsın, selam da sendendir. Ey celal ve ikram sahibi, sen ne yücesin.",
    "मैं अल्लाह से क्षमा माँगता हूँ (तीन बार)। ऐ अल्लाह! तू सलाम (शांति) है और तुझ ही से शांति है। ऐ महिमा और सम्मान के स्वामी! तू बरकत वाला है।",
    "میں اللہ سے معافی مانگتا ہوں (تین بار)۔ اے اللہ! تو سلامتی ہے اور تجھ ہی سے سلامتی ہے۔ اے جلال اور اکرام والے! تو بڑی برکت والا ہے۔",
    "আমি আল্লাহর কাছে ক্ষমা চাই (তিনবার)। হে আল্লাহ! আপনি শান্তি এবং আপনার কাছ থেকেই শান্তি আসে। হে মহিমা ও সম্মানের অধিকারী! আপনি বরকতময়।",
    "از خداوند آمرزش می‌خواهم (سه بار). خدایا، تو سلام (آرامش‌بخش) هستی و سلامتی از توست. بزرگوار و پربرکتی، ای صاحب شکوه و بزرگواری.",
)

T['after_salah_tahlil'] = L(
    "Il n'y a de divinité qu'Allah, Seul, sans associé. À Lui la royauté et à Lui la louange, et Il est capable de toute chose. Ô Allah, nul ne peut empêcher ce que Tu donnes, nul ne peut donner ce que Tu retiens, et la richesse ou la puissance ne profite à nul auprès de Toi.",
    "Tiada Tuhan selain Allah Yang Maha Esa, tiada sekutu bagi-Nya. Bagi-Nya kerajaan dan bagi-Nya segala puji, dan Dia Maha Berkuasa atas segala sesuatu. Ya Allah, tiada siapa yang dapat menahan apa yang Engkau berikan, tiada siapa yang dapat memberi apa yang Engkau tahan, dan kekayaan atau kedudukan tidak memberi manfaat kepada pemiliknya di sisi-Mu.",
    "除真主外绝无应受崇拜的，他是独一的，没有伙伴。主权属于他，赞颂也属于他，他对万物全能。主啊！你所赐予的，无人能阻止；你所阻止的，无人能赐予；富贵者的富贵在你面前对他毫无裨益。",
    "Нет божества, кроме Аллаха Единого, у Которого нет сотоварища. Ему принадлежит власть, Ему хвала, и Он властен над всем сущим. О Аллах, никто не удержит того, что Ты даруешь, и никто не даст того, что Ты удержал, и богатство или могущество не принесёт владельцу пользы перед Тобой.",
    "Hapana mungu apasaye kuabudiwa ila Mwenyezi Mungu peke yake, hana mshirika. Ufalme ni wake na sifa njema ni zake, naye ni Muweza wa kila jambo. Ewe Mwenyezi Mungu, hakuna awezaye kuzuia ulichokitoa, wala hakuna awezaye kutoa ulichokizuia, wala utajiri au cheo haumfai mwenye nao mbele yako.",
    "No hay más dios que Allah, Único, sin asociado. Suyo es el dominio y Suya es la alabanza, y Él tiene poder sobre todas las cosas. Oh Allah, nadie puede impedir lo que Tú concedes, ni conceder lo que Tú impides, y la riqueza o el poder de nadie le beneficia ante Ti.",
    "Es gibt keinen Gott außer Allah, den Einen, der keinen Teilhaber hat. Ihm gehört die Herrschaft, und Ihm gebührt das Lob, und Er hat Macht über alle Dinge. O Allah, niemand kann verwehren, was Du gibst, und niemand kann geben, was Du verwehrst, und Reichtum oder Ansehen nützt dem Besitzer bei Dir nichts.",
    "Allah'tan başka ilah yoktur; tektir, ortağı yoktur. Mülk O'nundur, hamd O'nadır ve O her şeye güç yetirendir. Allah'ım, senin verdiğine engel olacak, senin engellediğini verecek kimse yoktur; servet ve makam sahibine senin katında fayda vermez.",
    "अल्लाह के सिवा कोई पूज्य नहीं, वह अकेला है, उसका कोई साझीदार नहीं। उसी की बादशाही है और उसी के लिए सारी प्रशंसा है, और वह हर चीज़ पर सामर्थ्य रखता है। ऐ अल्लाह! जो तू दे उसे कोई रोकने वाला नहीं और जो तू रोक ले उसे कोई देने वाला नहीं, और किसी धनवान या सम्मान वाले को उसका धन या सम्मान तेरे सामने कुछ लाभ नहीं देता।",
    "اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں۔ اسی کی بادشاہی ہے اور اسی کے لیے تمام تعریف ہے، اور وہ ہر چیز پر قادر ہے۔ اے اللہ! جو تو دے اسے کوئی روکنے والا نہیں اور جو تو روک لے اسے کوئی دینے والا نہیں، اور کسی دولت مند یا عزت والے کو اس کی دولت یا عزت تیرے مقابلے میں کوئی فائدہ نہیں دیتی۔",
    "আল্লাহ ছাড়া কোনো উপাস্য নেই, তিনি একক, তাঁর কোনো শরিক নেই। রাজত্ব তাঁরই এবং প্রশংসা তাঁরই, আর তিনি সবকিছুর উপর ক্ষমতাবান। হে আল্লাহ! আপনি যা দেন তা রোধ করার কেউ নেই, আর আপনি যা রোধ করেন তা দেওয়ার কেউ নেই, এবং কোনো ধনী বা মর্যাদাবানের ধন বা মর্যাদা আপনার সামনে তার কোনো উপকারে আসে না।",
    "هیچ معبودی جز خدای یگانه نیست، او شریکی ندارد. فرمانروایی از آنِ اوست و ستایش از آنِ او، و او بر هر چیز تواناست. خدایا، آنچه تو بدهی هیچ‌کس مانع آن نمی‌شود و آنچه تو باز داری هیچ‌کس نمی‌دهد، و دارایی یا مقامِ هیچ صاحب‌مقامی در برابر تو سودی به او نمی‌رساند.",
)
T['after_salah_tahlil']['id'] = (
    "Tiada Tuhan selain Allah semata, tiada sekutu bagi-Nya. Bagi-Nya kerajaan dan bagi-Nya segala puji, dan Dia Maha Kuasa atas segala sesuatu. "
    "Ya Allah, tidak ada yang dapat menghalangi apa yang Engkau berikan, tidak ada yang dapat memberi apa yang Engkau halangi, "
    "dan kekayaan maupun kedudukan tidak berguna bagi pemiliknya di hadapan-Mu."
)

T['after_salah_three_quls'] = L(
    "Récite les sourates Al-Ikhlas, Al-Falaq et An-Nas, une fois chacune après chaque prière obligatoire (trois fois chacune après Fajr et Maghrib, selon certains récits).",
    "Bacalah surah Al-Ikhlas, Al-Falaq dan An-Nas masing-masing sekali selepas setiap solat fardu (tiga kali masing-masing selepas Subuh dan Maghrib, menurut sebahagian riwayat).",
    "每次主命拜之后，各诵读一遍《忠诚章》《曙光章》和《世人章》（据部分传述，晨礼和昏礼后各诵三遍）。",
    "Читай суры «Аль-Ихлас», «Аль-Фаляк» и «Ан-Нас» по одному разу после каждой обязательной молитвы (по некоторым преданиям — по три раза после фаджра и магриба).",
    "Soma Surat al-Ikhlas, al-Falaq na an-Nas mara moja kila moja baada ya kila swala ya faradhi (mara tatu kila moja baada ya Alfajiri na Magharibi, kwa mujibu wa baadhi ya riwaya).",
    "Recita las suras Al-Ijlas, Al-Falaq y An-Nas una vez cada una después de cada oración obligatoria (tres veces cada una después del Fayr y el Magrib, según algunas narraciones).",
    "Rezitiere die Suren al-Ikhlas, al-Falaq und an-Nas nach jedem Pflichtgebet je einmal (nach Fadschr und Maghrib je dreimal, nach manchen Überlieferungen).",
    "Her farz namazdan sonra İhlas, Felak ve Nas surelerini birer kez oku (bazı rivayetlere göre sabah ve akşam namazlarından sonra üçer kez).",
    "हर फ़र्ज़ नमाज़ के बाद सूरह अल-इख़लास, अल-फ़लक़ और अन-नास एक-एक बार पढ़ें (कुछ रिवायतों के अनुसार फ़ज्र और मग़रिब के बाद तीन-तीन बार)।",
    "ہر فرض نماز کے بعد سورۃ الاخلاص، الفلق اور الناس ایک ایک بار پڑھیں (بعض روایات کے مطابق فجر اور مغرب کے بعد تین تین بار)۔",
    "প্রতিটি ফরয নামাযের পর সূরা আল-ইখলাস, আল-ফালাক ও আন-নাস একবার করে পাঠ করুন (কিছু বর্ণনা অনুযায়ী ফজর ও মাগরিবের পর তিনবার করে)।",
    "پس از هر نماز واجب، سوره‌های اخلاص، فلق و ناس را هر کدام یک بار بخوان (طبق برخی روایات، پس از نماز صبح و مغرب هر کدام سه بار).",
)

T['after_salah_other_forms_note'] = L(
    "Il est des paroles dont celui qui les dit après chaque prière obligatoire ne sera jamais déçu : tasbih (Soubhan Allah) trente-trois fois, tahmid (Al-hamdou lillah) trente-trois fois et takbir (Allahou akbar) trente-quatre fois — une autre manière authentique de compter, en plus de la forme 33/33/33 avec le tahlil ci-dessus ; les deux sont une Sunna valide.",
    "Ada beberapa zikir susulan yang orang yang mengucapkannya selepas setiap solat fardu tidak akan rugi: tasbih (Subhanallah) tiga puluh tiga kali, tahmid (Alhamdulillah) tiga puluh tiga kali, dan takbir (Allahu Akbar) tiga puluh empat kali — satu bilangan lain yang sahih selain bentuk 33/33/33 dengan tahlil di atas; kedua-duanya sunnah yang betul.",
    "有一些随拜的赞念，每次主命拜后念诵者绝不会失望：颂圣（“赞美真主”）三十三遍，赞颂（“一切赞颂归于真主”）三十三遍，大赞（“真主至大”）三十四遍——这是除上述“三十三、三十三、三十三加作证词”之外的另一种可靠数法，两种都是正确的圣行。",
    "Есть слова, произносящий которые после каждой обязательной молитвы не будет разочарован: тасбих («Субхана-Ллах») тридцать три раза, тахмид («Аль-хамду ли-Ллях») тридцать три раза и такбир («Аллаху акбар») тридцать четыре раза — это ещё один достоверный счёт помимо варианта 33/33/33 с тахлилем, описанного выше; оба являются верной сунной.",
    "Kuna maneno ambayo anayeyasema baada ya kila swala ya faradhi hatakata tamaa: tasbihi (Subhanallah) mara thelathini na tatu, tahmidi (Alhamdulillah) mara thelathini na tatu, na takbiri (Allahu Akbar) mara thelathini na nne — hii ni hesabu nyingine sahihi mbali na ile ya 33/33/33 pamoja na tahlili iliyotangulia; zote mbili ni Sunna sahihi.",
    "Hay palabras cuyo recitador, después de cada oración obligatoria, nunca quedará decepcionado: tasbih (Subhanallah) treinta y tres veces, tahmid (Alhamdulillah) treinta y tres veces y takbir (Allahu Akbar) treinta y cuatro veces. Es otro conteo auténtico, además de la forma 33/33/33 con el tahlil indicada arriba; ambas son Sunna correcta.",
    "Es gibt Worte, deren Sprecher nach jedem Pflichtgebet nie enttäuscht wird: Tasbih (Subhanallah) dreiunddreißig Mal, Tahmid (Alhamdulillah) dreiunddreißig Mal und Takbir (Allahu akbar) vierunddreißig Mal — eine weitere authentische Zählweise neben der oben genannten Form 33/33/33 mit dem Tahlil; beide sind richtige Sunna.",
    "Öyle sözler vardır ki, her farz namazdan sonra onları söyleyen hayal kırıklığına uğramaz: otuz üç kez tesbih (Sübhanallah), otuz üç kez tahmid (Elhamdülillah) ve otuz dört kez tekbir (Allahu Ekber) — yukarıdaki 33/33/33 ve tevhid ile yapılan şeklin yanında sahih başka bir sayıdır; ikisi de doğru sünnettir.",
    "कुछ ऐसे कलिमात हैं कि हर फ़र्ज़ नमाज़ के बाद उन्हें कहने वाला कभी नाकाम नहीं होता: तैंतीस बार तस्बीह (सुब्हानल्लाह), तैंतीस बार तहमीद (अल्हम्दुलिल्लाह) और चौंतीस बार तकबीर (अल्लाहु अकबर) — यह ऊपर बताए गए 33/33/33 और तहलील वाले तरीक़े के अलावा एक और सही गिनती है; दोनों सही सुन्नत हैं।",
    "کچھ ایسے کلمات ہیں کہ ہر فرض نماز کے بعد انہیں کہنے والا کبھی ناکام نہیں ہوتا: تینتیس بار تسبیح (سبحان اللہ)، تینتیس بار تحمید (الحمد للہ) اور چونتیس بار تکبیر (اللہ اکبر) — یہ اوپر بیان کردہ 33/33/33 اور تہلیل والی صورت کے علاوہ ایک اور صحیح گنتی ہے؛ دونوں صحیح سنت ہیں۔",
    "এমন কিছু বাক্য আছে, প্রতিটি ফরয নামাযের পর যে তা বলে সে কখনো বঞ্চিত হয় না: তেত্রিশবার তাসবীহ (সুবহানাল্লাহ), তেত্রিশবার তাহমীদ (আলহামদুলিল্লাহ) এবং চৌত্রিশবার তাকবীর (আল্লাহু আকবার) — এটি উপরের ৩৩/৩৩/৩৩ ও তাহলীলের পদ্ধতির পাশাপাশি আরেকটি সহীহ গণনা; দুটোই সঠিক সুন্নাহ।",
    "کلماتی هست که هر که پس از هر نماز واجب آن‌ها را بگوید ناکام نمی‌ماند: سی‌وسه بار تسبیح (سبحان‌الله)، سی‌وسه بار تحمید (الحمدلله) و سی‌وچهار بار تکبیر (الله‌اکبر) — این شمارشی صحیح دیگر است در کنار شیوهٔ ۳۳/۳۳/۳۳ همراه با تهلیل که در بالا آمد؛ هر دو سنتی درست‌اند.",
)

T['morning_evening_allahumma_bika_amsayna'] = L(
    "Par Toi nous atteignons le soir, par Toi nous atteignons le matin ; par Toi nous vivons et par Toi nous mourons, et vers Toi est le retour.",
    "Dengan-Mu kami memasuki waktu petang, dengan-Mu kami memasuki waktu pagi; dengan-Mu kami hidup dan dengan-Mu kami mati, dan kepada-Mu tempat kembali.",
    "凭借你，我们迎来傍晚；凭借你，我们迎来清晨；凭借你，我们生存；凭借你，我们死亡；最终的归宿在你那里。",
    "С Тобой мы встретили вечер и с Тобой встретили утро; с Тобой мы живём и с Тобой умираем, и к Тебе — возвращение.",
    "Kwa uwezo wako tumefikia jioni, kwa uwezo wako tumefikia asubuhi; kwa uwezo wako tunaishi na kwa uwezo wako tunakufa, na kwako ndiko marejeo.",
    "Contigo llegamos a la tarde y contigo llegamos a la mañana; contigo vivimos y contigo morimos, y a Ti es el retorno.",
    "Durch Dich erreichen wir den Abend, und durch Dich erreichen wir den Morgen; durch Dich leben wir, und durch Dich sterben wir, und zu Dir ist die Heimkehr.",
    "Seninle akşamladık, seninle sabahladık; seninle yaşar, seninle ölürüz ve dönüş sanadır.",
    "तेरे ही सहारे हमने शाम की और तेरे ही सहारे सुबह की; तेरे ही सहारे हम जीते हैं और तेरे ही सहारे मरते हैं, और तेरी ही ओर लौटना है।",
    "تیرے ہی سہارے ہم نے شام کی اور تیرے ہی سہارے صبح کی؛ تیرے ہی سہارے ہم جیتے ہیں اور تیرے ہی سہارے مرتے ہیں، اور تیری ہی طرف لوٹنا ہے۔",
    "আপনার সাহায্যেই আমরা সন্ধ্যায় উপনীত হয়েছি এবং আপনার সাহায্যেই সকালে উপনীত হয়েছি; আপনার সাহায্যেই আমরা বাঁচি এবং আপনার সাহায্যেই মরি, আর আপনার কাছেই প্রত্যাবর্তন।",
    "به یاری تو شام کردیم و به یاری تو صبح کردیم؛ به تو زندگی می‌کنیم و به تو می‌میریم و بازگشت به سوی توست.",
)

# Morning and evening "dominion belongs to Allah": {r} reached, {t} this day/night, {a} after it.
MULK = {
    'fr': ("Nous voici {r}, et la royauté appartient à Allah, et louange à Allah. Il n'y a de divinité qu'Allah, Seul, sans associé. À Lui la royauté et à Lui la louange, et Il est capable de toute chose. Seigneur, je Te demande le bien de {t} et le bien de ce qui {a}, et je cherche refuge auprès de Toi contre le mal de {t} et le mal de ce qui {a}. Seigneur, je cherche refuge auprès de Toi contre la paresse et les méfaits de la vieillesse. Seigneur, je cherche refuge auprès de Toi contre le châtiment du Feu et le châtiment de la tombe.",
           ("au matin", "ce jour", "le suit"), ("au soir", "cette nuit", "la suit")),
    'ms': ("Kami memasuki waktu {r} dan kerajaan milik Allah, segala puji bagi Allah. Tiada Tuhan selain Allah Yang Maha Esa, tiada sekutu bagi-Nya. Bagi-Nya kerajaan dan bagi-Nya segala puji, dan Dia Maha Berkuasa atas segala sesuatu. Ya Tuhanku, aku memohon kepada-Mu kebaikan {t} dan kebaikan sesudahnya, dan aku berlindung kepada-Mu daripada kejahatan {t} dan kejahatan sesudahnya. Ya Tuhanku, aku berlindung kepada-Mu daripada kemalasan dan keburukan usia tua. Ya Tuhanku, aku berlindung kepada-Mu daripada azab di neraka dan azab di kubur.",
           ("pagi", "hari ini", ""), ("petang", "malam ini", "")),
    'zh': ("我们迎来了{r}，万物的主权属于真主，一切赞颂归于真主。除真主外绝无应受崇拜的，他是独一的，没有伙伴。主权属于他，赞颂也属于他，他对万物全能。我的主啊！我向你求取{t}的美善和其后的美善，并求你庇护我免遭{t}的邪恶和其后的邪恶。我的主啊！我求你庇护我免遭懒惰和年老的苦楚。我的主啊！我求你庇护我免遭火狱的刑罚和坟墓的刑罚。",
           ("早晨", "今天", ""), ("傍晚", "今夜", "")),
    'ru': ("Мы встретили {r}, и вся власть принадлежит Аллаху, и хвала Аллаху. Нет божества, кроме Аллаха Единого, у Которого нет сотоварища. Ему принадлежит власть, Ему хвала, и Он властен над всем сущим. Господи, я прошу Тебя о благе {t} и благе того, что {a}, и прибегаю к Тебе от зла {t} и зла того, что {a}. Господи, я прибегаю к Тебе от лени и немощи старости. Господи, я прибегаю к Тебе от мучений в Огне и мучений в могиле.",
           ("утро", "этого дня", "за ним"), ("вечер", "этой ночи", "за ней")),
    'sw': ("Tumefikia {r} na ufalme wote ni wa Mwenyezi Mungu, na sifa njema zote ni za Mwenyezi Mungu. Hapana mungu apasaye kuabudiwa ila Mwenyezi Mungu peke yake, hana mshirika. Ufalme ni wake na sifa njema ni zake, naye ni Muweza wa kila jambo. Mola wangu, nakuomba heri ya {t} na heri ya yanayofuata, na najikinga kwako na shari ya {t} na shari ya yanayofuata. Mola wangu, najikinga kwako na uvivu na ubaya wa uzee. Mola wangu, najikinga kwako na adhabu ya Moto na adhabu ya kaburi.",
           ("asubuhi", "siku hii", ""), ("jioni", "usiku huu", "")),
    'es': ("Hemos llegado a {r} y todo el dominio pertenece a Allah, y toda alabanza es para Allah. No hay más dios que Allah, Único, sin asociado. Suyo es el dominio y Suya es la alabanza, y Él tiene poder sobre todas las cosas. Señor mío, Te pido el bien de {t} y el bien de lo que viene después, y me refugio en Ti del mal de {t} y del mal de lo que viene después. Señor mío, me refugio en Ti de la pereza y de la maldad de la vejez. Señor mío, me refugio en Ti del castigo del Fuego y del castigo de la tumba.",
           ("la mañana", "este día", ""), ("la tarde", "esta noche", "")),
    'de': ("Wir haben {r} erreicht, und die Herrschaft gehört Allah, und alles Lob gebührt Allah. Es gibt keinen Gott außer Allah, den Einen, der keinen Teilhaber hat. Ihm gehört die Herrschaft, und Ihm gebührt das Lob, und Er hat Macht über alle Dinge. Mein Herr, ich bitte Dich um das Gute {t} und um das Gute dessen, was danach kommt, und ich suche Zuflucht bei Dir vor dem Übel {t} und vor dem Übel dessen, was danach kommt. Mein Herr, ich suche Zuflucht bei Dir vor Trägheit und den Beschwerden des Alters. Mein Herr, ich suche Zuflucht bei Dir vor der Strafe im Feuer und der Strafe im Grab.",
           ("den Morgen", "dieses Tages", ""), ("den Abend", "dieser Nacht", "")),
    'tr': ("{r} ve mülk Allah'ındır; hamd Allah'a mahsustur. Allah'tan başka ilah yoktur; tektir, ortağı yoktur. Mülk O'nundur, hamd O'nadır ve O her şeye güç yetirendir. Rabbim, senden {t} hayrını ve sonrasının hayrını isterim; {t} şerrinden ve sonrasının şerrinden sana sığınırım. Rabbim, tembellikten ve yaşlılığın kötülüğünden sana sığınırım. Rabbim, ateşteki azaptan ve kabirdeki azaptan sana sığınırım.",
           ("Sabaha erdik", "bu günün", ""), ("Akşama erdik", "bu gecenin", "")),
    'hi': ("हमने {r} की और सारी बादशाही अल्लाह की है, और सारी प्रशंसा अल्लाह के लिए है। अल्लाह के सिवा कोई पूज्य नहीं, वह अकेला है, उसका कोई साझीदार नहीं। उसी की बादशाही है और उसी के लिए सारी प्रशंसा है, और वह हर चीज़ पर सामर्थ्य रखता है। ऐ मेरे रब! मैं तुझसे {t} की भलाई और उसके बाद की भलाई माँगता हूँ, और {t} की बुराई और उसके बाद की बुराई से तेरी पनाह चाहता हूँ। ऐ मेरे रब! मैं सुस्ती और बुढ़ापे की बुराई से तेरी पनाह चाहता हूँ। ऐ मेरे रब! मैं आग के अज़ाब और क़ब्र के अज़ाब से तेरी पनाह चाहता हूँ।",
           ("सुबह", "आज के दिन", ""), ("शाम", "आज की रात", "")),
    'ur': ("ہم نے {r} کی اور ساری بادشاہی اللہ کی ہے، اور تمام تعریف اللہ کے لیے ہے۔ اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں۔ اسی کی بادشاہی ہے اور اسی کے لیے تمام تعریف ہے، اور وہ ہر چیز پر قادر ہے۔ اے میرے رب! میں تجھ سے {t} کی بھلائی اور اس کے بعد کی بھلائی مانگتا ہوں، اور {t} کے شر اور اس کے بعد کے شر سے تیری پناہ چاہتا ہوں۔ اے میرے رب! میں سستی اور بڑھاپے کی برائی سے تیری پناہ چاہتا ہوں۔ اے میرے رب! میں آگ کے عذاب اور قبر کے عذاب سے تیری پناہ چاہتا ہوں۔",
           ("صبح", "آج کے دن", ""), ("شام", "آج کی رات", "")),
    'bn': ("আমরা {r} উপনীত হলাম এবং সমস্ত রাজত্ব আল্লাহর, আর সমস্ত প্রশংসা আল্লাহর জন্য। আল্লাহ ছাড়া কোনো উপাস্য নেই, তিনি একক, তাঁর কোনো শরিক নেই। রাজত্ব তাঁরই এবং প্রশংসা তাঁরই, আর তিনি সবকিছুর উপর ক্ষমতাবান। হে আমার রব! আমি আপনার কাছে {t} কল্যাণ এবং এর পরের কল্যাণ চাই, আর {t} অকল্যাণ ও এর পরের অকল্যাণ থেকে আপনার আশ্রয় চাই। হে আমার রব! আমি অলসতা ও বার্ধক্যের খারাপি থেকে আপনার আশ্রয় চাই। হে আমার রব! আমি জাহান্নামের আযাব ও কবরের আযাব থেকে আপনার আশ্রয় চাই।",
           ("সকালে", "আজকের দিনের", ""), ("সন্ধ্যায়", "আজকের রাতের", "")),
    'fa': ("ما {r} کردیم و فرمانروایی از آنِ خداوند است و ستایش از آنِ خداوند. هیچ معبودی جز خدای یگانه نیست، او شریکی ندارد. فرمانروایی از آنِ اوست و ستایش از آنِ او، و او بر هر چیز تواناست. پروردگارا، خیرِ {t} و خیرِ آنچه پس از آن است را از تو می‌خواهم، و از شرِ {t} و شرِ آنچه پس از آن است به تو پناه می‌برم. پروردگارا، از تنبلی و ناخوشی‌های پیری به تو پناه می‌برم. پروردگارا، از عذاب آتش و عذاب قبر به تو پناه می‌برم.",
           ("صبح", "امروز", ""), ("شام", "امشب", "")),
}
def mulk(which):
    out = {}
    for l in LANGS:
        tmpl, m, e = MULK[l]
        r, t, a = m if which == 'm' else e
        out[l] = tmpl.replace('{r}', r).replace('{t}', t).replace('{a}', a)
    return out
T['morning_evening_asbahna_mulku_lillah'] = mulk('m')
T['morning_evening_amsayna_mulku_lillah'] = mulk('e')

T['morning_evening_three_quls'] = L(
    "Récite la sourate Al-Ikhlas (« Dis : Il est Allah, Unique ») ainsi que les deux sourates protectrices (Al-Falaq et An-Nas), trois fois chacune, le matin et le soir : elles te suffiront contre toute chose.",
    "Bacalah surah Al-Ikhlas (“Katakanlah: Dialah Allah, Yang Maha Esa”) bersama Al-Mu’awwidhatain (surah Al-Falaq dan surah An-Nas), tiga kali setiap satu, pada waktu pagi dan petang — ia akan mencukupkan kamu daripada segala sesuatu.",
    "早晚各诵读三遍《忠诚章》（“你说：他是真主，是独一的主”）以及两章求护佑的经文（《曙光章》与《世人章》），它们足以护你免遭一切。",
    "Читай суру «Аль-Ихлас» («Скажи: Он — Аллах Единый») вместе с двумя сурами-оберегами («Аль-Фаляк» и «Ан-Нас») по три раза утром и вечером — они оградят тебя от всего.",
    "Soma Surat al-Ikhlas (“Sema: Yeye Mwenyezi Mungu ni Mmoja”) pamoja na al-Mu’awwidhatayn (Surat al-Falaq na Surat an-Nas), mara tatu kila moja, asubuhi na jioni — zitakutosheleza dhidi ya kila kitu.",
    "Recita la sura Al-Ijlas («Di: Él es Allah, Uno») junto con las dos suras protectoras (Al-Falaq y An-Nas), tres veces cada una, por la mañana y por la tarde: te bastarán contra todo.",
    "Rezitiere die Sure al-Ikhlas („Sprich: Er ist Allah, Einer“) zusammen mit den beiden Schutzsuren (al-Falaq und an-Nas), morgens und abends je dreimal – sie genügen dir gegen alles.",
    "İhlas suresini (“De ki: O Allah bir tektir”) ve iki koruyucu sureyi (Felak ve Nas) sabah ve akşam üçer kez oku; her şeye karşı sana yeterler.",
    "सुबह और शाम सूरह अल-इख़लास (“कहो: वह अल्लाह एक है”) और दो पनाह माँगने वाली सूरतें (अल-फ़लक़ और अन-नास) तीन-तीन बार पढ़ें — ये हर चीज़ से आपके लिए काफ़ी होंगी।",
    "صبح اور شام سورۃ الاخلاص (“کہو: وہ اللہ ایک ہے”) اور دونوں پناہ مانگنے والی سورتیں (الفلق اور الناس) تین تین بار پڑھیں — یہ ہر چیز سے آپ کے لیے کافی ہوں گی۔",
    "সকাল ও সন্ধ্যায় সূরা আল-ইখলাস (“বলুন: তিনি আল্লাহ, এক”) এবং আশ্রয় প্রার্থনার দুই সূরা (আল-ফালাক ও আন-নাস) তিনবার করে পাঠ করুন — এগুলো সবকিছু থেকে আপনার জন্য যথেষ্ট হবে।",
    "صبح و شام سورهٔ اخلاص («بگو: او الله یکتا است») و دو سورهٔ پناه‌جویی (فلق و ناس) را سه بار بخوان؛ آن‌ها تو را در برابر هر چیز کافی‌اند.",
)

T['morning_evening_bismillah_protection'] = L(
    "Au nom d'Allah, avec le nom de Qui rien sur terre ni dans le ciel ne peut nuire, et Il est l'Audient, l'Omniscient.",
    "Dengan nama Allah yang bersama nama-Nya tiada sesuatu pun di bumi dan di langit yang dapat memudaratkan, dan Dia Maha Mendengar lagi Maha Mengetahui.",
    "以真主之名，有他的名字，天地间任何事物都不能为害，他是全聪的、全知的。",
    "С именем Аллаха, с именем Которого ничто на земле и на небе не причинит вреда, и Он — Слышащий, Знающий.",
    "Kwa jina la Mwenyezi Mungu ambaye pamoja na jina lake hakuna kitu duniani wala mbinguni kinachoweza kudhuru, naye ni Msikivu, Mjuzi.",
    "En el nombre de Allah, con cuyo nombre nada en la tierra ni en el cielo puede hacer daño, y Él es el Oyente, el Omnisciente.",
    "Im Namen Allahs, mit dessen Namen nichts auf der Erde und im Himmel schaden kann, und Er ist der Allhörende, der Allwissende.",
    "Allah'ın adıyla ki, O'nun adı anıldığında yerde ve gökte hiçbir şey zarar veremez; O işitendir, bilendir.",
    "अल्लाह के नाम से, जिसके नाम के साथ धरती और आकाश में कोई चीज़ नुक़सान नहीं पहुँचा सकती, और वह सब कुछ सुनने वाला, सब कुछ जानने वाला है।",
    "اللہ کے نام سے، جس کے نام کے ساتھ زمین اور آسمان میں کوئی چیز نقصان نہیں پہنچا سکتی، اور وہ سب کچھ سننے والا، سب کچھ جاننے والا ہے۔",
    "আল্লাহর নামে, যাঁর নামের সাথে পৃথিবী ও আকাশের কোনো কিছুই ক্ষতি করতে পারে না, আর তিনি সর্বশ্রোতা, সর্বজ্ঞ।",
    "به نام خداوندی که با نام او هیچ چیز در زمین و آسمان زیان نمی‌رساند، و او شنوای داناست.",
)

T['daily_life_before_sleeping'] = L(
    "C'est en Ton nom, ô Allah, que je meurs et que je vis.",
    "Dengan nama-Mu, ya Allah, aku mati dan aku hidup.",
    "主啊！我借你的名字而死，借你的名字而生。",
    "С Твоим именем, о Аллах, я умираю и оживаю.",
    "Kwa jina lako, ewe Mwenyezi Mungu, nakufa na ninaishi.",
    "En Tu nombre, oh Allah, muero y vivo.",
    "In Deinem Namen, o Allah, sterbe ich und lebe ich.",
    "Allah'ım, senin adınla ölür ve dirilirim.",
    "ऐ अल्लाह! तेरे ही नाम से मैं मरता हूँ और जीता हूँ।",
    "اے اللہ! تیرے ہی نام سے میں مرتا ہوں اور جیتا ہوں۔",
    "হে আল্লাহ! আপনার নামেই আমি মরি এবং বাঁচি।",
    "خدایا، به نام تو می‌میرم و زنده می‌شوم.",
)

T['daily_life_upon_waking'] = L(
    "Louange à Allah qui nous a rendu la vie après nous avoir fait mourir, et c'est vers Lui que sera la résurrection.",
    "Segala puji bagi Allah yang menghidupkan kami setelah mematikan kami, dan kepada-Nyalah kami dibangkitkan.",
    "一切赞颂归于真主，他使我们在使我们死亡之后复活，复活只归于他。",
    "Хвала Аллаху, Который оживил нас после того, как умертвил нас, и к Нему воскрешение.",
    "Sifa njema zote ni za Mwenyezi Mungu ambaye ametufufua baada ya kutufisha, na kwake ndiko kufufuliwa.",
    "Alabado sea Allah, que nos dio la vida después de habernos hecho morir, y a Él será la resurrección.",
    "Alles Lob gebührt Allah, der uns lebendig gemacht hat, nachdem Er uns hat sterben lassen, und zu Ihm ist die Auferstehung.",
    "Bizi öldürdükten sonra dirilten Allah'a hamdolsun; diriliş de O'nadır.",
    "सारी प्रशंसा उस अल्लाह के लिए है जिसने हमें मौत देने के बाद जीवन दिया, और उसी की ओर दोबारा उठकर जाना है।",
    "تمام تعریف اس اللہ کے لیے ہے جس نے ہمیں موت دینے کے بعد زندگی بخشی، اور اسی کی طرف دوبارہ اٹھ کر جانا ہے۔",
    "সমস্ত প্রশংসা আল্লাহর, যিনি আমাদের মৃত্যু দেওয়ার পর জীবিত করেছেন, আর তাঁরই কাছে পুনরুত্থান।",
    "ستایش خداوندی را که ما را پس از میراندن زنده کرد، و رستاخیز به سوی اوست.",
)

T['daily_life_waking_during_night'] = L(
    "Il n'y a de divinité qu'Allah, Seul, sans associé. À Lui la royauté et à Lui la louange, et Il est capable de toute chose. Louange à Allah, gloire à Allah, il n'y a de divinité qu'Allah, Allah est le Plus Grand, et il n'y a de force ni de puissance qu'en Allah.",
    "Tiada Tuhan selain Allah Yang Maha Esa, tiada sekutu bagi-Nya. Bagi-Nya kerajaan dan bagi-Nya segala puji, dan Dia Maha Berkuasa atas segala sesuatu. Segala puji bagi Allah, Maha Suci Allah, tiada Tuhan selain Allah, Allah Maha Besar, dan tiada daya serta kekuatan melainkan dengan pertolongan Allah.",
    "除真主外绝无应受崇拜的，他是独一的，没有伙伴。主权属于他，赞颂也属于他，他对万物全能。一切赞颂归于真主，真主超绝万物，除真主外绝无应受崇拜的，真主至大，除借真主的助佑外，既无能力也无力量。",
    "Нет божества, кроме Аллаха Единого, у Которого нет сотоварища. Ему принадлежит власть, Ему хвала, и Он властен над всем сущим. Хвала Аллаху, преславен Аллах, нет божества, кроме Аллаха, Аллах превелик, и нет мощи и силы ни у кого, кроме как у Аллаха.",
    "Hapana mungu apasaye kuabudiwa ila Mwenyezi Mungu peke yake, hana mshirika. Ufalme ni wake na sifa njema ni zake, naye ni Muweza wa kila jambo. Sifa njema ni za Mwenyezi Mungu, ametakasika Mwenyezi Mungu, hapana mungu ila Mwenyezi Mungu, Mwenyezi Mungu ni Mkubwa, na hakuna uwezo wala nguvu ila kwa Mwenyezi Mungu.",
    "No hay más dios que Allah, Único, sin asociado. Suyo es el dominio y Suya es la alabanza, y Él tiene poder sobre todas las cosas. Alabado sea Allah, glorificado sea Allah, no hay más dios que Allah, Allah es el Más Grande, y no hay poder ni fuerza sino por Allah.",
    "Es gibt keinen Gott außer Allah, den Einen, der keinen Teilhaber hat. Ihm gehört die Herrschaft, und Ihm gebührt das Lob, und Er hat Macht über alle Dinge. Lob gebührt Allah, gepriesen sei Allah, es gibt keinen Gott außer Allah, Allah ist am größten, und es gibt keine Macht und keine Kraft außer bei Allah.",
    "Allah'tan başka ilah yoktur; tektir, ortağı yoktur. Mülk O'nundur, hamd O'nadır ve O her şeye güç yetirendir. Hamd Allah'ındır, Allah'ı tesbih ederim, Allah'tan başka ilah yoktur, Allah en büyüktür; güç ve kuvvet ancak Allah'ladır.",
    "अल्लाह के सिवा कोई पूज्य नहीं, वह अकेला है, उसका कोई साझीदार नहीं। उसी की बादशाही है और उसी के लिए सारी प्रशंसा है, और वह हर चीज़ पर सामर्थ्य रखता है। अल्लाह की प्रशंसा है, अल्लाह पवित्र है, अल्लाह के सिवा कोई पूज्य नहीं, अल्लाह सबसे बड़ा है, और अल्लाह की मदद के बिना न कोई ताक़त है न कोई शक्ति।",
    "اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں۔ اسی کی بادشاہی ہے اور اسی کے لیے تمام تعریف ہے، اور وہ ہر چیز پر قادر ہے۔ اللہ کی تعریف ہے، اللہ پاک ہے، اللہ کے سوا کوئی معبود نہیں، اللہ سب سے بڑا ہے، اور اللہ کی مدد کے بغیر نہ کوئی طاقت ہے نہ کوئی قوت۔",
    "আল্লাহ ছাড়া কোনো উপাস্য নেই, তিনি একক, তাঁর কোনো শরিক নেই। রাজত্ব তাঁরই এবং প্রশংসা তাঁরই, আর তিনি সবকিছুর উপর ক্ষমতাবান। আল্লাহর প্রশংসা, আল্লাহ পবিত্র, আল্লাহ ছাড়া কোনো উপাস্য নেই, আল্লাহ সর্বমহান, আর আল্লাহর সাহায্য ছাড়া কোনো শক্তি নেই, কোনো ক্ষমতা নেই।",
    "هیچ معبودی جز خدای یگانه نیست، او شریکی ندارد. فرمانروایی از آنِ اوست و ستایش از آنِ او، و او بر هر چیز تواناست. ستایش خداوند را، پاک است خداوند، هیچ معبودی جز خدا نیست، خدا بزرگ‌تر است، و هیچ نیرو و توانی جز به یاری خدا نیست.",
)

T['daily_life_after_frightening_dream'] = L(
    "Je cherche refuge auprès des paroles parfaites d'Allah contre Sa colère, Son châtiment et le mal de Ses serviteurs, contre les suggestions des démons et contre le fait qu'ils s'approchent de moi.",
    "Aku berlindung dengan kalimat-kalimat Allah yang sempurna daripada kemurkaan-Nya, azab-Nya dan kejahatan hamba-hamba-Nya, serta daripada bisikan para syaitan dan daripada kehadiran mereka.",
    "我以真主完美的言辞，求护佑免遭他的震怒、他的惩罚、他的众仆的伤害，免遭恶魔的蛊惑，也免遭它们靠近我。",
    "Прибегаю к совершенным словам Аллаха от Его гнева, Его наказания и зла Его рабов, от наущений шайтанов и от того, чтобы они приблизились ко мне.",
    "Najikinga kwa maneno ya Mwenyezi Mungu yaliyokamilika na hasira yake, adhabu yake na shari ya waja wake, na wasiwasi wa mashetani na kuwa wanikaribie.",
    "Me refugio en las palabras perfectas de Allah de Su ira, de Su castigo y del mal de Sus siervos, de los susurros de los demonios y de que se me acerquen.",
    "Ich suche Zuflucht bei den vollkommenen Worten Allahs vor Seinem Zorn, Seiner Strafe und dem Übel Seiner Diener, vor den Einflüsterungen der Teufel und davor, dass sie sich mir nähern.",
    "Allah'ın eksiksiz kelimelerine; O'nun gazabından, azabından, kullarının şerrinden, şeytanların vesvesesinden ve onların yanıma gelmesinden sığınırım.",
    "मैं अल्लाह के मुकम्मल कलिमात की पनाह चाहता हूँ, उसके ग़ुस्से से, उसकी सज़ा से, उसके बंदों की बुराई से, शैतानों के वसवसों से और इस बात से कि वे मेरे पास आएँ।",
    "میں اللہ کے مکمل کلمات کی پناہ چاہتا ہوں، اس کے غضب سے، اس کی سزا سے، اس کے بندوں کے شر سے، شیطانوں کے وسوسوں سے اور اس سے کہ وہ میرے پاس آئیں۔",
    "আমি আল্লাহর পরিপূর্ণ বাণীসমূহের আশ্রয় চাই—তাঁর ক্রোধ, তাঁর শাস্তি ও তাঁর বান্দাদের অনিষ্ট থেকে, শয়তানদের কুমন্ত্রণা থেকে এবং তারা আমার কাছে আসা থেকে।",
    "به کلمات کامل خداوند پناه می‌برم، از خشم او، از عذاب او و از شر بندگانش، از وسوسه‌های شیاطین و از اینکه نزد من حاضر شوند.",
)

T['daily_life_getting_dressed'] = L(
    "Louange à Allah qui m'a vêtu de ce vêtement et me l'a procuré sans aucune force ni puissance de ma part.",
    "Segala puji bagi Allah yang memberiku pakaian ini dan mengurniakannya kepadaku tanpa daya dan kekuatan daripadaku.",
    "一切赞颂归于真主，他赐我这件衣服，并供给我，而这并非出自我的能力和力量。",
    "Хвала Аллаху, Который облачил меня в эту одежду и даровал мне её без какой-либо силы и мощи с моей стороны.",
    "Sifa njema zote ni za Mwenyezi Mungu ambaye amenivisha vazi hili na kuniruzuku bila uwezo wala nguvu kutoka kwangu.",
    "Alabado sea Allah, que me vistió con esta prenda y me la proveyó sin fuerza ni poder de mi parte.",
    "Alles Lob gebührt Allah, der mich mit diesem Gewand bekleidet und es mir ohne Macht und Kraft von mir beschert hat.",
    "Bana bu elbiseyi giydiren ve onu benim hiçbir güç ve kuvvetim olmaksızın nasip eden Allah'a hamdolsun.",
    "सारी प्रशंसा उस अल्लाह के लिए है जिसने मुझे यह कपड़ा पहनाया और मेरी किसी ताक़त और शक्ति के बिना मुझे यह रोज़ी दी।",
    "تمام تعریف اس اللہ کے لیے ہے جس نے مجھے یہ کپڑا پہنایا اور میری کسی طاقت اور قوت کے بغیر مجھے یہ رزق دیا۔",
    "সমস্ত প্রশংসা আল্লাহর, যিনি আমাকে এই পোশাক পরিয়েছেন এবং আমার কোনো শক্তি ও সামর্থ্য ছাড়াই তা আমাকে রিযিক হিসেবে দিয়েছেন।",
    "ستایش خداوندی را که این جامه را بر من پوشاند و بی‌آنکه نیرو و توانی از من باشد آن را روزی‌ام کرد.",
)

T['daily_life_wearing_new_clothes'] = L(
    "Ô Allah, à Toi la louange, c'est Toi qui m'en as vêtu. Je Te demande son bien et le bien de ce pour quoi il a été fait, et je cherche refuge auprès de Toi contre son mal et le mal de ce pour quoi il a été fait.",
    "Ya Allah, bagi-Mu segala puji, Engkaulah yang memakaikannya kepadaku. Aku memohon kepada-Mu kebaikannya dan kebaikan tujuan ia dibuat, dan aku berlindung kepada-Mu daripada keburukannya dan keburukan tujuan ia dibuat.",
    "主啊！一切赞颂归于你，是你让我穿上它。我向你求取它的美善，以及它被制作所为的美善；并求你庇护我免遭它的邪恶，以及它被制作所为的邪恶。",
    "О Аллах, Тебе хвала, это Ты облачил меня в неё. Я прошу Тебя о благе этой вещи и благе того, для чего она сделана, и прибегаю к Тебе от её зла и зла того, для чего она сделана.",
    "Ewe Mwenyezi Mungu, sifa njema ni zako, Wewe ndiye uliyenivisha. Nakuomba heri yake na heri ya kile kilichotengenezwa kwa ajili yake, na najikinga kwako na shari yake na shari ya kile kilichotengenezwa kwa ajili yake.",
    "Oh Allah, a Ti la alabanza, Tú me has vestido con ella. Te pido su bien y el bien de aquello para lo que fue hecha, y me refugio en Ti de su mal y del mal de aquello para lo que fue hecha.",
    "O Allah, Dir gebührt das Lob, Du hast mich damit bekleidet. Ich bitte Dich um das Gute daran und das Gute dessen, wofür es gemacht wurde, und ich suche Zuflucht bei Dir vor dem Übel daran und dem Übel dessen, wofür es gemacht wurde.",
    "Allah'ım, hamd sanadır; bunu bana sen giydirdin. Senden bunun hayrını ve yapılma amacının hayrını isterim; bunun şerrinden ve yapılma amacının şerrinden sana sığınırım.",
    "ऐ अल्लाह! सारी प्रशंसा तेरे ही लिए है, तूने ही मुझे यह पहनाया। मैं तुझसे इसकी भलाई और जिस मक़सद के लिए यह बना उसकी भलाई माँगता हूँ, और इसकी बुराई और जिस मक़सद के लिए यह बना उसकी बुराई से तेरी पनाह चाहता हूँ।",
    "اے اللہ! تمام تعریف تیرے ہی لیے ہے، تو نے ہی مجھے یہ پہنایا۔ میں تجھ سے اس کی بھلائی اور جس مقصد کے لیے یہ بنا اس کی بھلائی مانگتا ہوں، اور اس کے شر اور جس مقصد کے لیے یہ بنا اس کے شر سے تیری پناہ چاہتا ہوں۔",
    "হে আল্লাহ! সমস্ত প্রশংসা আপনারই, আপনিই আমাকে এটি পরিয়েছেন। আমি আপনার কাছে এর কল্যাণ এবং যে উদ্দেশ্যে এটি তৈরি হয়েছে তার কল্যাণ চাই, আর এর অকল্যাণ এবং যে উদ্দেশ্যে এটি তৈরি হয়েছে তার অকল্যাণ থেকে আপনার আশ্রয় চাই।",
    "خدایا، ستایش از آنِ توست، تو این را بر من پوشاندی. خیرِ آن و خیرِ آنچه برای آن ساخته شده را از تو می‌خواهم، و از شرِ آن و شرِ آنچه برای آن ساخته شده به تو پناه می‌برم.",
)

T['daily_life_forgot_bismillah'] = L(
    "Au nom d'Allah, au début comme à la fin.",
    "Dengan nama Allah pada awalnya dan pada akhirnya.",
    "以真主之名，无论开始还是结束。",
    "С именем Аллаха — в начале этого и в конце.",
    "Kwa jina la Mwenyezi Mungu, mwanzo wake na mwisho wake.",
    "En el nombre de Allah, en su comienzo y en su final.",
    "Im Namen Allahs, an seinem Anfang und an seinem Ende.",
    "Başında da sonunda da Allah'ın adıyla.",
    "अल्लाह के नाम से, इसके आरंभ में भी और अंत में भी।",
    "اللہ کے نام سے، اس کے شروع میں بھی اور اس کے آخر میں بھی۔",
    "আল্লাহর নামে, এর শুরুতে এবং এর শেষে।",
    "به نام خداوند، در آغاز آن و در پایان آن.",
)

T['daily_life_someone_feeds_you'] = L(
    "Ô Allah, bénis-les dans ce que Tu leur as accordé, pardonne-leur et fais-leur miséricorde.",
    "Ya Allah, berkatilah mereka dalam apa yang Engkau rezekikan kepada mereka, ampunilah mereka dan rahmatilah mereka.",
    "主啊！求你祝福你所赐予他们的，求你饶恕他们，求你怜悯他们。",
    "О Аллах, благослови их в том, чем Ты их наделил, прости их и помилуй их.",
    "Ewe Mwenyezi Mungu, wabariki katika ulichowaruzuku, wasamehe na uwarehemu.",
    "Oh Allah, bendice lo que les has proveído, perdónalos y ten misericordia de ellos.",
    "O Allah, segne sie in dem, was Du ihnen beschert hast, vergib ihnen und erbarme Dich ihrer.",
    "Allah'ım, onlara rızık verdiklerini bereketli kıl, onları bağışla ve onlara merhamet et.",
    "ऐ अल्लाह! तूने उन्हें जो रोज़ी दी है उसमें उन्हें बरकत दे, उन्हें माफ़ कर दे और उन पर रहम फ़रमा।",
    "اے اللہ! تو نے انہیں جو رزق دیا ہے اس میں انہیں برکت دے، انہیں معاف فرما اور ان پر رحم فرما۔",
    "হে আল্লাহ! আপনি তাদের যে রিযিক দিয়েছেন তাতে তাদের বরকত দিন, তাদের ক্ষমা করুন এবং তাদের প্রতি দয়া করুন।",
    "خدایا، در آنچه روزی‌شان کرده‌ای برکتشان ده، آنان را بیامرز و بر آنان رحم کن.",
)

T['daily_life_breaking_the_fast'] = L(
    "La soif est partie, les veines sont humectées et la récompense est confirmée, si Allah le veut.",
    "Dahaga telah hilang, urat-urat telah basah dan pahala telah tetap, insya-Allah.",
    "干渴已消，血管已润，若真主意欲，回赐已定。",
    "Жажда ушла, жилы увлажнились, и награда обеспечена, если пожелает Аллах.",
    "Kiu kimeondoka, mishipa imelowana, na ujira umethibiti, Mwenyezi Mungu akipenda.",
    "Se fue la sed, se humedecieron las venas y la recompensa está confirmada, si Allah quiere.",
    "Der Durst ist gegangen, die Adern sind befeuchtet, und der Lohn ist gewiss, wenn Allah will.",
    "Susuzluk gitti, damarlar ıslandı ve inşallah sevap kesinleşti.",
    "प्यास बुझ गई, रगें तर हो गईं और इंशा अल्लाह सवाब पक्का हो गया।",
    "پیاس بجھ گئی، رگیں تر ہو گئیں اور ان شاء اللہ اجر ثابت ہو گیا۔",
    "পিপাসা দূর হয়েছে, শিরাগুলো সিক্ত হয়েছে এবং ইনশাআল্লাহ প্রতিদান নিশ্চিত হয়েছে।",
    "تشنگی رفت، رگ‌ها تر شد و پاداش، اگر خدا بخواهد، ثابت گشت.",
)

# Ayat al-Kursi: Quran.com published translations, then a short sentence about when it is read.
q = json.load(open('quran_tr.json', encoding='utf-8-sig'))
TAIL = L(
    "À réciter en entier après chaque prière obligatoire.",
    "Dibaca sepenuhnya selepas setiap solat fardu.",
    "每次主命拜之后完整诵读。",
    "Читается полностью после каждой обязательной молитвы.",
    "Isomwe yote baada ya kila swala ya faradhi.",
    "Se recita completa después de cada oración obligatoria.",
    "Wird nach jedem Pflichtgebet vollständig rezitiert.",
    "Her farz namazdan sonra tamamı okunur.",
    "हर फ़र्ज़ नमाज़ के बाद पूरी पढ़ी जाती है।",
    "ہر فرض نماز کے بعد پوری پڑھی جاتی ہے۔",
    "প্রতিটি ফরয নামাযের পর সম্পূর্ণ পাঠ করা হয়।",
    "پس از هر نماز واجب به‌طور کامل خوانده می‌شود.",
)
def clean(s):
    s = re.sub(r'<sup[^>]*>.*?</sup>', '', s)
    s = re.sub(r'\s+', ' ', s).strip()
    s = re.sub(r'\s+([.,;:!?])', r'\1', s)
    return s
kursi = {}
for l in LANGS:
    kursi[l] = clean(q[l]['2:255'])
    if not re.search(r'[.!?。۔।»"]$', kursi[l]):
        kursi[l] += '۔' if l == 'ur' else ('।' if l in ('hi', 'bn') else ('。' if l == 'zh' else '.'))
    kursi[l] += ' ' + TAIL[l]
T['after_salah_ayatul_kursi'] = kursi

TWINS = {
    'morning_evening_sayyid_al_istighfar': 'needs_sayyid_istighfar',
    'daily_life_stopping_somewhere': 'needs_protection_words',
}

def dart(s):
    return json.dumps(s, ensure_ascii=False).replace('$', '\\$')

out = io.StringIO()
out.write("""/// Meanings for the older library entries that had only Arabic, English and
/// Indonesian.
///
/// Where the wording is the Qur'an, the translation is the published one on
/// Quran.com (fr Hamidullah, ms Basmeih, zh Ma Jian, ru Kuliev, sw
/// Al-Barwani, es Isa Garcia, de Bubenheim, tr Diyanet, hi al-Umari, ur
/// Jalandhari, bn Taisirul Quran, fa IslamHouse).
///
/// The hadith du'as were translated from the Arabic and the English meaning
/// already in the app, keeping the meaning close and the sentences natural.
/// They have not been through a scholar's review.
///
/// [kDuaGapTwins] points an entry at another library entry that has the same
/// Arabic and already carries every language.
library;

const kDuaGapTranslations = <String, Map<String, String>>{
""")
for eid, d in T.items():
    out.write("  %s: {\n" % dart(eid))
    for l in ['fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr', 'hi', 'ur', 'bn', 'fa']:
        if l in d:
            out.write("    %s: %s,\n" % (dart(l), dart(d[l])))
    out.write("  },\n")
out.write("};\n\nconst kDuaGapTwins = <String, String>{\n")
for k, v in TWINS.items():
    out.write("  %s: %s,\n" % (dart(k), dart(v)))
out.write("};\n")
open(r'..\seerah-mobile\seerah_app\lib\features\dua_library\data\content\dua_gap_translations.dart', 'w', encoding='utf-8').write(out.getvalue())
print(len(T), 'entries')
for l in LANGS:
    print(l, kursi[l][:90], '...', kursi[l][-70:])

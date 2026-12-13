"""Hand-written translations for the four Evening-adhkar parts that are not
shared, word-for-word, with any Morning-adhkar part (their Arabic differs by
more than just a morning/evening word swap, or they are new to the app).

Same shape as tr_part1.py/tr_part2.py: part id -> a 14-tuple of translations
in LANGS order (en, fr, id, ms, zh, ru, sw, es, de, tr, hi, ur, bn, fa).
"""

LANGS = ['en', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr',
         'hi', 'ur', 'bn', 'fa']

T = {}

# "O Allah, by You we enter the evening, and by You we enter the morning;
# by You we live and by You we die, and to You is the final destination."
T['bika_amsayna'] = (
    'O Allah, by You we reach the evening, and by You we reach the '
    'morning; by You we live and by You we die, and to You is the '
    'final destination.',
    "Ô Allah, c’est par Toi que nous atteignons le soir et par Toi que "
    "nous atteignons le matin ; par Toi nous vivons et par Toi nous "
    "mourons, et vers Toi est la destination finale.",
    'Ya Allah, dengan-Mu kami memasuki petang, dan dengan-Mu kami '
    'memasuki pagi; dengan-Mu kami hidup dan dengan-Mu kami mati, dan '
    'kepada-Mu kami kembali.',
    'Ya Allah, dengan-Mu kami berpetang dan dengan-Mu kami berpagi; '
    'dengan-Mu kami hidup dan dengan-Mu kami mati, dan kepada-Mu kami '
    'kembali.',
    '真主啊，因着你，我们迎来傍晚；因着你，我们迎来早晨；因着你，我们生存；因着你，我们死亡；最终的归宿也归于你。',
    'О Аллах, с Тобой мы встречаем вечер и с Тобой встречаем утро, с '
    'Тобой мы живём и с Тобой умираем, и к Тебе — конечный исход.',
    'Ee Allah, kwa Wewe tumefika jioni, na kwa Wewe tunafika asubuhi; '
    'kwa Wewe tunaishi na kwa Wewe tunakufa, na kwako Wewe ni marejeo '
    'ya mwisho.',
    'Oh Allah, contigo hemos anochecido y contigo amanecemos; contigo '
    'vivimos y contigo morimos, y hacia Ti es el destino final.',
    'O Allah, durch Dich erleben wir den Abend und durch Dich erleben '
    'wir den Morgen; durch Dich leben wir und durch Dich sterben wir, '
    'und zu Dir ist das endgültige Ziel.',
    "Allah’ım, Seninle akşama erdik, Seninle sabaha ereriz; Seninle "
    "yaşar, Seninle ölürüz ve dönüş sanadır.",
    'ऐ अल्लाह, तेरे ही सहारे हमने शाम की और तेरे ही सहारे हम सुबह करते '
    'हैं; तेरे ही सहारे हम जीते हैं और तेरे ही सहारे हम मरते हैं, और '
    'तेरी ही ओर अंतिम ठिकाना है।',
    'اے اللہ! تیرے ہی سہارے ہم نے شام کی اور تیرے ہی سہارے ہم صبح '
    'کرتے ہیں؛ تیرے ہی سہارے ہم جیتے ہیں اور تیرے ہی سہارے ہم مرتے '
    'ہیں، اور تیری ہی طرف آخری ٹھکانا ہے۔',
    'হে আল্লাহ, আপনার সাহায্যেই আমরা সন্ধ্যা করেছি এবং আপনার সাহায্যেই '
    'সকাল করি; আপনার সাহায্যেই আমরা বাঁচি, আপনার সাহায্যেই মরি, আর '
    'আপনার কাছেই শেষ প্রত্যাবর্তন।',
    'خدایا، به یاری تو شام کردیم و به یاری تو صبح می\u200cکنیم؛ به '
    'یاری تو زنده\u200cایم و به یاری تو می\u200cمیریم و بازگشت '
    'نهایی به سوی توست.',
)

# "We have reached the evening, and the dominion belongs to Allah..." —
# the evening wording of Muslim 2723, differing from asbahna_mulk by
# morning->evening and "this day"->"this night".
T['amsayna_mulk'] = (
    'We have reached the evening, and the dominion belongs to Allah. '
    'All praise is for Allah. There is no god but Allah alone, with no '
    'partner; His is the dominion and His is the praise, and He has '
    'power over all things. My Lord, I ask You for the good of this '
    'night and the good of what follows it, and I seek refuge in You '
    'from the evil of this night and the evil of what follows it. My '
    'Lord, I seek refuge in You from laziness and the misery of old '
    'age; my Lord, I seek refuge in You from punishment in the Fire '
    'and punishment in the grave.',
    "Nous voici au soir, et la royauté appartient à Allah. Louange à "
    "Allah. Il n’y a de divinité qu’Allah, l’Unique, sans associé ; à "
    "Lui la royauté, à Lui la louange, et Il est capable de toute "
    "chose. Seigneur, je Te demande le bien de cette nuit et le bien "
    "de ce qui la suit, et je cherche refuge auprès de Toi contre le "
    "mal de cette nuit et le mal de ce qui la suit. Seigneur, je "
    "cherche refuge auprès de Toi contre la paresse et la misère de la "
    "vieillesse ; Seigneur, je cherche refuge auprès de Toi contre le "
    "châtiment du Feu et le châtiment de la tombe.",
    'Kami memasuki petang dan kerajaan hanya milik Allah. Segala puji '
    'bagi Allah. Tiada tuhan selain Allah semata, tiada sekutu '
    'bagi-Nya; milik-Nya kerajaan dan milik-Nya segala puji, dan Dia '
    'Mahakuasa atas segala sesuatu. Wahai Tuhanku, aku memohon '
    'kepada-Mu kebaikan malam ini dan kebaikan sesudahnya, dan aku '
    'berlindung kepada-Mu dari keburukan malam ini dan keburukan '
    'sesudahnya. Wahai Tuhanku, aku berlindung kepada-Mu dari '
    'kemalasan dan buruknya usia tua; wahai Tuhanku, aku berlindung '
    'kepada-Mu dari azab di neraka dan azab di kubur.',
    'Kami memasuki petang dan kerajaan hanya milik Allah. Segala puji '
    'bagi Allah. Tiada tuhan selain Allah semata-mata, tiada sekutu '
    'bagi-Nya; milik-Nya kerajaan dan milik-Nya segala pujian, dan Dia '
    'Maha Berkuasa atas segala sesuatu. Wahai Tuhanku, aku memohon '
    'kepada-Mu kebaikan malam ini dan kebaikan sesudahnya, dan aku '
    'berlindung dengan-Mu daripada keburukan malam ini dan keburukan '
    'sesudahnya. Wahai Tuhanku, aku berlindung dengan-Mu daripada '
    'sifat malas dan buruknya usia tua; wahai Tuhanku, aku berlindung '
    'dengan-Mu daripada azab di dalam neraka dan azab di dalam kubur.',
    '我们迎来了夜晚，主权归于真主，一切赞颂归于真主。除真主外，再无应受崇拜的，他是独一的，没有伙伴；主权属于他，赞颂也属于他，他对万事全能。'
    '我的主啊，我向你祈求今夜的美好和今夜之后的美好，我求你庇护我免遭今夜的邪恶和今夜之后的邪恶。我的主啊，我求你庇护我免遭懒惰和年老的痛苦；'
    '我的主啊，我求你庇护我免遭火狱的刑罚和坟墓的刑罚。',
    'Мы встретили вечер, и власть принадлежит Аллаху. Хвала Аллаху. '
    'Нет божества, кроме одного лишь Аллаха, у которого нет '
    'сотоварища; Ему принадлежат власть и хвала, и Он способен на '
    'всё. Господи, я прошу у Тебя блага этой ночи и блага того, что '
    'за ней, и прибегаю к Тебе от зла этой ночи и зла того, что за '
    'ней. Господи, я прибегаю к Тебе от лени и бедствий старости; '
    'Господи, я прибегаю к Тебе от мучений в Огне и мучений в могиле.',
    'Tumefika jioni na ufalme ni wa Allah. Sifa zote njema ni za '
    'Allah. Hakuna mungu apasaye kuabudiwa ila Allah peke yake, hana '
    'mshirika; ufalme ni wake na sifa njema ni zake, naye ni Muweza '
    'wa kila kitu. Mola wangu, ninakuomba kheri ya usiku huu na kheri '
    'ya baada yake, na ninajilinda kwako kutokana na shari ya usiku '
    'huu na shari ya baada yake. Mola wangu, ninajilinda kwako '
    'kutokana na uvivu na ubaya wa uzee; Mola wangu, ninajilinda '
    'kwako kutokana na adhabu ya Moto na adhabu ya kaburi.',
    'Hemos anochecido y la soberanía pertenece a Allah. Alabado sea '
    'Allah. No hay más dios que Allah, único y sin asociado; suyos '
    'son el dominio y la alabanza, y Él tiene poder sobre todas las '
    'cosas. Señor mío, Te pido el bien de esta noche y el bien de lo '
    'que le sigue, y busco refugio en Ti del mal de esta noche y del '
    'mal de lo que le sigue. Señor mío, busco refugio en Ti de la '
    'pereza y de la miseria de la vejez; Señor mío, busco refugio en '
    'Ti del castigo del Fuego y del castigo de la tumba.',
    'Wir haben den Abend erreicht, und die Herrschaft gehört Allah. '
    'Alles Lob gebührt Allah. Es gibt keinen Gott außer Allah, dem '
    'Einen, ohne Teilhaber; Sein ist die Herrschaft und Sein ist das '
    'Lob, und Er hat Macht über alle Dinge. Mein Herr, ich bitte Dich '
    'um das Gute dieser Nacht und das Gute dessen, was danach kommt, '
    'und ich suche Zuflucht bei Dir vor dem Bösen dieser Nacht und '
    'dem Bösen dessen, was danach kommt. Mein Herr, ich suche Zuflucht '
    'bei Dir vor Faulheit und der Not des Alters; mein Herr, ich suche '
    'Zuflucht bei Dir vor der Strafe im Feuer und der Strafe im Grab.',
    "Akşama erdik ve mülk Allah’ındır. Hamd Allah’a mahsustur. Tek "
    "olan Allah’tan başka ilah yoktur, O’nun ortağı yoktur; mülk "
    "O’nundur, hamd O’nundur ve O her şeye kadirdir. Rabbim, senden "
    "bu gecenin hayrını ve ondan sonrasının hayrını dilerim; bu "
    "gecenin şerrinden ve ondan sonrasının şerrinden sana sığınırım. "
    "Rabbim, tembellikten ve yaşlılığın kötülüğünden sana sığınırım; "
    "Rabbim, ateşteki azaptan ve kabirdeki azaptan sana sığınırım.",
    'हमने शाम की और बादशाहत अल्लाह की है। सारी प्रशंसा अल्लाह के लिए '
    'है। अल्लाह के सिवा कोई पूज्य नहीं, वह अकेला है, उसका कोई '
    'साझीदार नहीं; बादशाहत उसी की है और प्रशंसा उसी की है और वह हर '
    'चीज़ पर सामर्थ्य रखता है। ऐ मेरे रब, मैं तुझसे इस रात की भलाई और '
    'इसके बाद की भलाई माँगता हूँ, और इस रात की बुराई और इसके बाद की '
    'बुराई से तेरी शरण चाहता हूँ। ऐ मेरे रब, मैं सुस्ती और बुढ़ापे की '
    'बुरी हालत से तेरी शरण चाहता हूँ; ऐ मेरे रब, मैं नरक की आग के '
    'अज़ाब और क़ब्र के अज़ाब से तेरी शरण चाहता हूँ।',
    'ہم نے شام کی اور بادشاہی اللہ کی ہے۔ تمام تعریف اللہ کے لیے '
    'ہے۔ اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک '
    'نہیں؛ بادشاہی اسی کی ہے اور تعریف اسی کی ہے اور وہ ہر چیز پر '
    'قادر ہے۔ اے میرے رب! میں تجھ سے اس رات کی بھلائی اور اس کے بعد '
    'کی بھلائی مانگتا ہوں، اور اس رات کی برائی اور اس کے بعد کی '
    'برائی سے تیری پناہ چاہتا ہوں۔ اے میرے رب! میں سستی اور بڑھاپے '
    'کی بری حالت سے تیری پناہ چاہتا ہوں؛ اے میرے رب! میں جہنم کے '
    'عذاب اور قبر کے عذاب سے تیری پناہ چاہتا ہوں۔',
    'আমরা সন্ধ্যায় উপনীত হয়েছি এবং রাজত্ব আল্লাহর। সমস্ত প্রশংসা '
    'আল্লাহর জন্য। আল্লাহ ছাড়া কোনো উপাস্য নেই, তিনি একক, তাঁর কোনো '
    'শরিক নেই; রাজত্ব তাঁরই, প্রশংসা তাঁরই এবং তিনি সবকিছুর ওপর '
    'ক্ষমতাবান। হে আমার রব, আমি আপনার কাছে এই রাতের কল্যাণ এবং এর '
    'পরের কল্যাণ প্রার্থনা করি, আর এই রাতের অকল্যাণ এবং এর পরের '
    'অকল্যাণ থেকে আপনার আশ্রয় চাই। হে আমার রব, আমি অলসতা ও '
    'বার্ধক্যের কষ্ট থেকে আপনার আশ্রয় চাই; হে আমার রব, আমি '
    'জাহান্নামের আজাব ও কবরের আজাব থেকে আপনার আশ্রয় চাই।',
    'شام کردیم و فرمانروایی از آنِ خداست. ستایش از آنِ خداست. '
    'معبودی جز خدای یگانه نیست، او را شریکی نیست؛ فرمانروایی و '
    'ستایش از آنِ اوست و او بر هر چیز تواناست. پروردگارا، از تو خیر '
    'این شب و خیر آنچه پس از آن است را می\u200cخواهم و از شرّ این '
    'شب و شرّ آنچه پس از آن است به تو پناه می\u200cبرم. پروردگارا، '
    'از تنبلی و سختیِ پیری به تو پناه می\u200cبرم؛ پروردگارا، از '
    'عذاب آتش و عذاب قبر به تو پناه می\u200cبرم.',
)

# "I have reached the evening praising You..." — the evening wording of
# asbahtu_uthni.
T['amsaytu_uthni'] = (
    'I have reached the evening praising You with gratitude, and I '
    'bear witness that there is no god but Allah.',
    "Je suis au soir à Te louer par ma gratitude, et je témoigne qu’il "
    "n’y a de divinité qu’Allah.",
    'Aku memasuki petang dengan memuji-Mu, dan aku bersaksi bahwa '
    'tiada tuhan selain Allah.',
    'Aku berpetang dengan memuji-Mu, dan aku bersaksi bahawa tiada '
    'tuhan selain Allah.',
    '我迎来夜晚，赞颂你，并作证除真主外再无应受崇拜的。',
    'Я встретил вечер, восхваляя Тебя, и свидетельствую, что нет '
    'божества, кроме Аллаха.',
    'Nimefika jioni nikikusifu kwa shukrani, na ninashuhudia kwamba '
    'hapana mungu ila Allah.',
    'He anochecido alabándote, y atestiguo que no hay más dios que '
    'Allah.',
    'Ich habe den Abend erreicht und lobpreise Dich, und ich bezeuge, '
    'dass es keinen Gott außer Allah gibt.',
    "Sana hamd ederek akşama erdim ve Allah’tan başka ilah "
    "olmadığına şahitlik ederim.",
    'मैंने तेरी प्रशंसा करते हुए शाम की, और मैं गवाही देता हूँ कि '
    'अल्लाह के सिवा कोई पूज्य नहीं।',
    'میں نے تیری تعریف کرتے ہوئے شام کی، اور میں گواہی دیتا ہوں کہ '
    'اللہ کے سوا کوئی معبود نہیں۔',
    'আমি আপনার প্রশংসা করতে করতে সন্ধ্যায় উপনীত হয়েছি, আর আমি '
    'সাক্ষ্য দিচ্ছি যে আল্লাহ ছাড়া কোনো উপাস্য নেই।',
    'در حالی که تو را می\u200cستایم شام کردم و گواهی می\u200cدهم که '
    'معبودی جز خدا نیست.',
)

# "I seek refuge in the perfect words of Allah from the evil of what He
# has created." (Muslim 2709 / Tirmidhi 3604) — new to the app; not in the
# Morning adhkar list.
T['kalimat_tammat'] = (
    'I seek refuge in the perfect words of Allah from the evil of '
    'what He has created.',
    "Je cherche refuge dans les paroles parfaites d’Allah contre le "
    "mal de ce qu’Il a créé.",
    'Aku berlindung dengan kalimat-kalimat Allah yang sempurna dari '
    'keburukan apa yang Dia ciptakan.',
    'Aku berlindung dengan kalimah-kalimah Allah yang sempurna '
    'daripada keburukan apa yang Dia ciptakan.',
    '我以真主完美的言辞求庇护，以免遭他所创造之物的邪恶。',
    'Я прибегаю к совершенным словам Аллаха от зла того, что Он '
    'сотворил.',
    'Najilinda kwa maneno kamili ya Allah kutokana na shari ya '
    'alivyoviumba.',
    'Busco refugio en las palabras perfectas de Allah del mal de lo '
    'que Él ha creado.',
    'Ich suche Zuflucht in den vollkommenen Worten Allahs vor dem '
    'Übel dessen, was Er erschaffen hat.',
    "Allah’ın tam ve kusursuz kelimelerine, yarattığı şeylerin "
    "şerrinden sığınırım.",
    'मैं अल्लाह के पूर्ण वचनों की शरण लेता हूँ, उसकी पैदा की हुई हर '
    'चीज़ की बुराई से।',
    'میں اللہ کے کامل کلمات کی پناہ لیتا ہوں، اس کی پیدا کی ہوئی ہر '
    'چیز کے شر سے۔',
    'আমি আল্লাহর পরিপূর্ণ বাণীসমূহের আশ্রয় গ্রহণ করছি, তাঁর সৃষ্ট '
    'সকল বস্তুর অনিষ্ট থেকে।',
    'به کلمات کامل خداوند پناه می\u200cبرم از شرّ آنچه آفریده است.',
)

for _k, _v in T.items():
    assert len(_v) == len(LANGS), (_k, len(_v))

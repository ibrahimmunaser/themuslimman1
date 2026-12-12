# -*- coding: utf-8 -*-
"""QA audit (Seerah) pass 2: repair corrupted placeholders, mistranslations of
"part" (machine part / piece), stale billing copy and other clear errors in the
language packs. Idempotent; run from seerah_app/."""
import json, re

FIX = {}

# ---------------------------------------------------------------- billing copy
BILL = {
 'ms': ("Bahagian ini memerlukan akses penuh.\nBuka semua {n} bahagian kursus Seerah dengan langganan bulanan.",
        "Anda telah memulakan perjalanan. Buka kursus penuh dengan langganan bulanan untuk meneruskan Seerah langkah demi langkah.",
        "Pilihan anda — bayar bulanan (batal bila-bila masa), atau bayar sekali untuk akses seumur hidup tanpa sebarang langganan."),
 'id': ("Bagian ini memerlukan akses penuh.\nBuka semua {n} bagian kursus Seerah dengan langganan bulanan.",
        "Anda sudah memulai perjalanan. Buka kursus lengkap dengan langganan bulanan untuk melanjutkan Seerah selangkah demi selangkah.",
        "Pilihan Anda — bayar bulanan (batalkan kapan saja), atau bayar sekali untuk akses seumur hidup tanpa langganan sama sekali."),
 'zh': ("此部分需要完整访问权限。\n通过月度订阅解锁西拉课程的全部 {n} 个部分。",
        "你已经迈出了第一步。通过月度订阅解锁完整课程，继续循序渐进地学习西拉。",
        "由你选择——按月付费（可随时取消），或一次性付费获得终身访问权限，完全无需订阅。"),
 'ru': ("Для этой части нужен полный доступ.\nОткройте все {n} частей курса по Сире по ежемесячной подписке.",
        "Вы начали путь. Откройте полный курс по ежемесячной подписке, чтобы продолжать изучать Сиру шаг за шагом.",
        "Выбор за вами — платите ежемесячно (отменить можно в любой момент) или оплатите один раз и получите пожизненный доступ без какой-либо подписки."),
 'sw': ("Sehemu hii inahitaji ufikiaji kamili.\nFungua sehemu zote {n} za kozi ya Sira kwa usajili wa kila mwezi.",
        "Umeanza safari. Fungua kozi kamili kwa usajili wa kila mwezi ili uendelee na Sira hatua kwa hatua.",
        "Chaguo ni lako — lipa kila mwezi (ghairi wakati wowote), au lipa mara moja kwa ufikiaji wa maisha yote bila usajili wowote."),
 'es': ("Esta parte requiere acceso completo.\nDesbloquea las {n} partes del curso de la Seerah con una suscripción mensual.",
        "Has empezado el camino. Desbloquea el curso completo con una suscripción mensual para continuar la Seerah paso a paso.",
        "Tú eliges: paga mensualmente (cancela cuando quieras) o paga una sola vez por acceso de por vida, sin ninguna suscripción."),
 'de': ("Für diesen Teil ist Vollzugriff erforderlich.\nSchalten Sie alle {n} Teile des Seerah-Kurses mit einem Monatsabonnement frei.",
        "Sie haben den Weg begonnen. Schalten Sie den gesamten Kurs mit einem Monatsabonnement frei, um die Seerah Schritt für Schritt fortzusetzen.",
        "Sie haben die Wahl – zahlen Sie monatlich (jederzeit kündbar) oder einmalig für lebenslangen Zugang ganz ohne Abonnement."),
 'tr': ("Bu bölüm tam erişim gerektirir.\nAylık abonelikle Siyer kursunun {n} bölümünün tamamının kilidini açın.",
        "Yola çıktınız. Siyer'i adım adım sürdürmek için aylık abonelikle tam kursun kilidini açın.",
        "Seçim sizin — aylık ödeyin (istediğiniz zaman iptal edin) ya da hiçbir abonelik olmadan ömür boyu erişim için tek seferde ödeyin."),
 'hi': ("इस भाग के लिए पूर्ण पहुँच आवश्यक है।\nमासिक सदस्यता के साथ सीरत पाठ्यक्रम के सभी {n} भाग अनलॉक करें।",
        "आपने यात्रा शुरू कर दी है। सीरत को क्रम से जारी रखने के लिए मासिक सदस्यता के साथ पूरा कोर्स अनलॉक करें।",
        "आपकी पसंद — मासिक भुगतान करें (कभी भी रद्द करें), या बिना किसी सदस्यता के आजीवन पहुँच के लिए एक बार भुगतान करें।"),
 'ur': ("اس حصے کے لیے مکمل رسائی درکار ہے۔\nماہانہ سبسکرپشن کے ساتھ سیرت کورس کے تمام {n} حصے کھولیں۔",
        "آپ نے سفر کا آغاز کر دیا ہے۔ سیرت کو قدم بہ قدم جاری رکھنے کے لیے ماہانہ سبسکرپشن کے ساتھ مکمل کورس کھولیں۔",
        "آپ کا انتخاب — ماہانہ ادائیگی کریں (جب چاہیں منسوخ کریں)، یا بغیر کسی سبسکرپشن کے تاحیات رسائی کے لیے ایک بار ادائیگی کریں۔"),
 'bn': ("এই অংশের জন্য পূর্ণ অ্যাক্সেস প্রয়োজন।\nমাসিক সাবস্ক্রিপশনের মাধ্যমে সীরাত কোর্সের সব {n}টি অংশ আনলক করুন।",
        "আপনি যাত্রা শুরু করেছেন। ধাপে ধাপে সীরাত চালিয়ে যেতে মাসিক সাবস্ক্রিপশনের মাধ্যমে পূর্ণ কোর্স আনলক করুন।",
        "আপনার পছন্দ — মাসিক পরিশোধ করুন (যেকোনো সময় বাতিল করুন), অথবা কোনো সাবস্ক্রিপশন ছাড়াই আজীবন অ্যাক্সেসের জন্য একবার পরিশোধ করুন।"),
 'fa': ("این قسمت به دسترسی کامل نیاز دارد.\nبا اشتراک ماهانه همهٔ {n} قسمت دورهٔ سیره را باز کنید.",
        "شما راه را آغاز کرده‌اید. برای ادامهٔ گام‌به‌گام سیره، دورهٔ کامل را با اشتراک ماهانه باز کنید.",
        "انتخاب با شماست — ماهانه پرداخت کنید (هر زمان لغو کنید) یا یک بار برای دسترسی مادام‌العمر بدون هیچ اشتراکی پرداخت کنید."),
}
for lang, (a, b, c) in BILL.items():
    FIX.setdefault(lang, {}).update({
        'requiresFullAccessBody': a,
        'unlockFullAccessBodyPlain': b,
        'faqIsSubscriptionAPlain': c,
    })

def add(lang, **kw):
    FIX.setdefault(lang, {}).update(kw)

# ------------------------------------------------------------------------ ru
add('ru',
  unlockAllParts='Открыть все {n} частей', partsLabel='Части', nPartsSuffix='{n} частей',
  searchPartsEllipsis='Поиск по частям…', noPartsFound='Части не найдены',
  nPartsTapToOpen='{n} частей • Нажмите на любую часть, чтобы открыть {type}',
  partsStudied='Изучено частей', partsStudiedOfTotal='Изучено {viewed} из {total} частей',
  passQuizForNParts='Пройдите тест (80%+) по {req}+ из {n} частей',
  partNotAvailable='Часть {n} сейчас недоступна. Пожалуйста, попробуйте ещё раз.',
  sectionNotAvailable='Раздел «{section}» недоступен для этой части',
  unlockFullProgressBody='Получите доступ ко всем {parts} частям из {eras} эпох. Видео, чтение, карточки и викторины для каждого урока.',
  studyAllParts='Изучите все {n} частей',
  hasSuccessfullyCompleted='успешно завершил(а) все {n} частей\nСиры Пророка Мухаммада ﷺ',
  resourceTypesStat='{n} типов ресурсов • по {parts} частей',
  passedWithPct='Вы прошли тест с результатом {pct}%',
  noQuizzesTakenYet='Вы ещё не проходили викторины', mindmapUnavailable='Ментальная карта недоступна',
  watchPartN='Смотреть — часть {n}', noSlidesForDeck='В этой презентации нет слайдов',
  searchTermsEllipsis='Поиск терминов…', tipReviewFlashcardsTitle='Повторите с карточками',
  tipCheckMindmapTitle='Загляните в ментальную карту', quizHistory='История викторин',
  quizHistoryTitle='История викторин', nViewedStudied='{n} изучено',
)
# ------------------------------------------------------------------------ zh
add('zh',
  unlockAllParts='解锁全部 {n} 个部分', nPartsSuffix='{n} 个部分',
  welcomeTagline='了解\n先知穆罕默德 ﷺ 的一生\n共 100 个结构化部分',
  searchPartsEllipsis='搜索部分…', noPartsFound='未找到任何部分',
  partNotAvailable='第 {n} 部分目前不可用。请再试一次。',
  sectionNotAvailable='此部分没有“{section}”',
  nPartsTapToOpen='{n} 个部分 • 点击任意部分即可打开{type}',
  partsStudiedOfTotal='已学习 {viewed}/{total} 个部分', partsStudied='已学习的部分',
  unlockFullProgressBody='访问 {eras} 个时代的全部 {parts} 个部分。每节课都有视频、阅读、抽认卡和测验。',
  studyAllParts='学习全部 {n} 个部分', passQuizForNParts='在 {n} 个部分中通过至少 {req} 个测验（80%+）',
  percentComplete='已完成 {n}%', questionXofY='第 {x} 题，共 {y} 题', nViewedStudied='已学习 {n} 个',
  shareCertificate='分享证书', noSlidesForDeck='此演示文稿没有幻灯片',
  welcomeCourseHeadline='100 部分的西拉课程', watchPartN='观看 — 第{n}部分',
)
# ------------------------------------------------------------------------ es
add('es',
  unlockAllParts='Desbloquear las {n} partes', nPartsSuffix='{n} partes',
  searchPartsEllipsis='Buscar partes…', noPartsFound='No se encontraron partes',
  partNotAvailable='La parte {n} no está disponible en este momento. Inténtalo de nuevo.',
  sectionNotAvailable='{section} no está disponible para esta parte',
  partsStudiedOfTotal='{viewed} de {total} partes estudiadas',
  unlockFullProgressBody='Accede a las {parts} partes de las {eras} épocas. Vídeos, lectura, tarjetas y cuestionarios en cada lección.',
  hasSuccessfullyCompleted='ha completado con éxito las {n} partes\nde la Seerah del Profeta Muhammad ﷺ',
  studyAllParts='Estudia las {n} partes',
  passQuizForNParts='Aprueba el cuestionario (80 %+) en {req}+ de las {n} partes',
  continueFullCourse='Continuar el curso completo de {n} partes', passedWithPct='Aprobaste con {pct}%',
  viewPlans='Ver planes', preparingEllipsis='Preparando…', tipGoInOrderTitle='Ve en orden',
  tipListenGoTitle='Escucha sobre la marcha', freeStartHere='Gratis — empieza aquí',
  shareCertificate='Compartir certificado', forward15='Avanzar 15 segundos',
  noSlidesForDeck='Esta presentación no tiene diapositivas', searchTermsEllipsis='Buscar términos…',
  nViewedStudied='{n} estudiadas',
)
# ------------------------------------------------------------------------ fr
add('fr',
  unlockAllParts='Débloquer les {n} parties', searchPartsEllipsis='Rechercher des parties…',
  noPartsFound='Aucune partie trouvée',
  partNotAvailable="La partie {n} n'est pas disponible pour le moment. Veuillez réessayer.",
  sectionNotAvailable="{section} n'est pas disponible pour cette partie",
  resourceTypesStat='{n} types de ressources • {parts} parties chacun',
  nPartsTapToOpen='{n} parties • Appuyez sur une partie pour ouvrir {type}',
  partsStudied='Parties étudiées', partsStudiedOfTotal='{viewed} parties étudiées sur {total}',
  unlockFullProgressBody='Accédez aux {parts} parties réparties sur {eras} époques. Vidéos, lecture, cartes mémoire et quiz pour chaque leçon.',
  hasSuccessfullyCompleted='a terminé avec succès les {n} parties\nde la Seerah du Prophète Muhammad ﷺ',
  studyAllParts='Étudiez les {n} parties',
  passQuizForNParts='Réussissez le quiz (80 %+) pour au moins {req} des {n} parties',
  continueFullCourse='Continuer le cours complet de {n} parties', seeAllScores='Voir tous les scores',
  shareCertificate='Partager le certificat', noQuizzesTakenYet="Aucun quiz passé pour l'instant",
)
# ------------------------------------------------------------------------ fa
add('fa',
  unlockAllParts='باز کردن قفل همهٔ {n} قسمت', partsLabel='قسمت‌ها', nPartsSuffix='{n} قسمت',
  searchPartsEllipsis='جستجوی قسمت‌ها…', noPartsFound='هیچ قسمتی یافت نشد',
  nPartsTapToOpen='{n} قسمت • برای باز کردن {type} روی هر قسمت بزنید',
  partsStudiedOfTotal='{viewed} از {total} قسمت مطالعه شد',
  unlockFullProgressBody='به همهٔ {parts} قسمت در {eras} دوره دسترسی پیدا کنید. ویدیو، متن، فلش‌کارت و آزمون برای هر درس.',
  hasSuccessfullyCompleted='همهٔ {n} قسمت سیرهٔ حضرت محمد ﷺ را\nبا موفقیت به پایان رسانده است',
  studyAllParts='همهٔ {n} قسمت را مطالعه کنید', scoreOutOfCorrect='{score} پاسخ درست از {total}',
  watchPartN='تماشا - قسمت {n}', quizPartN='آزمون - قسمت {n}',
  noQuizForPartYet='هنوز آزمونی برای این قسمت وجود ندارد', quizUnavailable='آزمون در دسترس نیست',
  continueWatching='ادامه تماشا', continueLearning='ادامه یادگیری', familyHousehold='خانواده و اهل خانه',
  tipGoInOrderTitle='به ترتیب پیش بروید', tipTestYourselfTitle='خودتان را بیازمایید',
  tipWatchFirstTitle='اول تماشا کنید', featureTrackProgressDetail='از همان جایی که متوقف شدید ادامه دهید',
  jazakAllahKhayran='جزاک‌الله خیراً!', noSlidesForDeck='این ارائه اسلایدی ندارد',
)
# ------------------------------------------------------------------------ tr
add('tr',
  unlockAllParts='Tüm {n} Bölümün Kilidini Aç', partsLabel='Bölümler', nPartsSuffix='{n} bölüm',
  welcomeTagline='Hz. Muhammed ﷺ\'in hayatını\n100 yapılandırılmış\nbölümde öğrenin',
  searchPartsEllipsis='Bölümlerde ara…', noPartsFound='Bölüm bulunamadı',
  partNotAvailable='{n}. bölüm şu anda kullanılamıyor. Lütfen tekrar deneyin.',
  sectionNotAvailable='{section}, bu bölüm için mevcut değil',
  resourceTypesStat='{n} kaynak türü • her biri {parts} bölüm',
  visualSummaryEachPart='Her bölüm için görsel özet',
  nPartsTapToOpen="{n} bölüm • {type} açmak için herhangi bir bölüme dokunun",
  partsStudied='İncelenen Bölümler', partsStudiedOfTotal='{total} bölümün {viewed} tanesi incelendi',
  unlockFullProgressBody='{eras} dönemdeki {parts} bölümün tamamına erişin. Her ders için videolar, okuma, bilgi kartları ve sınavlar.',
  hasSuccessfullyCompleted="Peygamber Muhammed ﷺ'in Siyeri'nin tüm {n} bölümünü\nbaşarıyla tamamladı",
  studyAllParts='Tüm {n} bölümü inceleyin',
  passQuizForNParts='{n} bölümün en az {req} tanesinde sınavı (%80+) geçin',
  createAccount='Hesap Oluştur', timelineOfSeerah="Siyer'in Zaman Çizelgesi",
  tipGoInOrderTitle='Sırayla ilerleyin', tipListenGoTitle='Hareket halindeyken dinleyin',
  tipWatchFirstTitle='Önce izleyin', shareCertificate='Sertifikayı Paylaş',
  noSlidesForDeck='Bu sunumda slayt yok', nViewedStudied='{n} incelendi',
)
# ------------------------------------------------------------------------ de
add('de',
  seeAllScores='Alle Ergebnisse ansehen', shareCertificate='Zertifikat teilen',
  quizHistory='Quiz-Verlauf', quizHistoryTitle='Quiz-Verlauf',
  tipReviewFlashcardsTitle='Mit Karteikarten wiederholen',
  pinchToZoom='Zum Zoomen zwei Finger zusammen- oder auseinanderziehen',
  unlockFullProgress='Vollen Fortschritt freischalten', forward15='15 Sekunden vor',
  unlockAllParts='Alle {n} Teile freischalten', nPartsSuffix='{n} Teile',
  studyAllParts='Alle {n} Teile durcharbeiten', partsStudiedOfTotal='{viewed} von {total} Teilen studiert',
  resourceTypesStat='{n} Ressourcentypen • je {parts} Teile',
  nPartsTapToOpen='{n} Teile • Tippen Sie auf einen Teil, um {type} zu öffnen',
  noSlidesForDeck='Diese Präsentation enthält keine Folien',
  continueFullCourse='Den vollständigen Kurs mit {n} Teilen fortsetzen',
)
# --------------------------------------------------------------------- ms / id
add('ms', studyAllParts='Kaji semua {n} bahagian',
  passQuizForNParts='Lulus kuiz (80%+) untuk {req}+ daripada {n} bahagian',
  continueFullCourse='Teruskan kursus penuh {n} bahagian', shareCertificate='Kongsi Sijil',
  quizHistory='Sejarah Kuiz', quizHistoryTitle='Sejarah Kuiz',
  unlockAllParts='Buka Semua {n} Bahagian', resourceTypesStat='{n} jenis sumber • {parts} bahagian setiap satu',
  partsStudiedOfTotal='{viewed} daripada {total} bahagian telah dikaji', nViewedStudied='{n} dikaji')
add('id', studyAllParts='Pelajari semua {n} bagian',
  passQuizForNParts='Lulus kuis (80%+) untuk {req}+ dari {n} bagian',
  continueFullCourse='Lanjutkan kursus penuh {n} bagian', unlockAllParts='Buka Kunci Semua {n} Bagian')
# ------------------------------------------------------------------------ hi
add('hi',
  nPartsSuffix='{n} भाग', countCards='{n} कार्ड', scoreLabel='स्कोर: {n}', nPassed='{n} उत्तीर्ण',
  clearSearch='खोज साफ़ करें', mindmap='माइंड मैप', restorePurchases='खरीदारी पुनर्स्थापित करें',
  welcomeRestore='खरीदारी पुनर्स्थापित करें', timelineOfSeerah='सीरत की समयरेखा',
  welcomeCourseHeadline='100-भाग सीरत कोर्स', nViewedStudied='{n} का अध्ययन किया',
  listenPartN='सुनें - भाग {n}', tipTestYourselfTitle='खुद को परखें', tipWatchFirstTitle='पहले देखें',
  resourceTypesStat='{n} संसाधन प्रकार • प्रत्येक में {parts} भाग',
)
# ------------------------------------------------------------------------ ur
add('ur',
  slideN='سلائیڈ {n}', noPartsFound='کوئی حصہ نہیں ملا', chooseYourPlan='اپنا پلان منتخب کریں',
  viewPlans='پلان دیکھیں', tipGoInOrderTitle='ترتیب سے چلیں', timelineOfSeerah='سیرت کی ٹائم لائن',
  welcomeCourseHeadline='100 حصوں پر مشتمل سیرت کورس', questionXofY='سوال {x} از {y}',
)
# ------------------------------------------------------------------------ bn
add('bn',
  clearSearch='অনুসন্ধান মুছুন', familyHousehold='পরিবার ও গৃহস্থালি', viewPlans='প্ল্যান দেখুন',
  welcomeCourseHeadline='100 অংশের সীরাত কোর্স', timelineOfSeerah='সীরাতের সময়রেখা',
  questionXofY='{y}টির মধ্যে প্রশ্ন {x}', nViewedStudied='{n}টি অধ্যয়ন করা হয়েছে',
  flashcardsUnavailable='ফ্ল্যাশকার্ড অনুপলব্ধ', tipReviewFlashcardsTitle='ফ্ল্যাশকার্ড দিয়ে পর্যালোচনা করুন',
)
# ------------------------------------------------------------------------ sw
SW_BASE = {'watch': 'Tazama', 'listen': 'Sikiliza', 'audio': 'Sauti', 'read': 'Soma', 'briefing': 'Muhtasari',
           'keyFacts': 'Mambo Muhimu', 'flashcards': 'Kadi za Kujifunzia', 'quiz': 'Maswali',
           'slides': 'Slaidi', 'infographics': 'Infografiki', 'mindmap': 'Ramani ya Mawazo'}
sw = {f'{k}PartN': f'{v} — Sehemu ya {{n}}' for k, v in SW_BASE.items()}
sw.update(
  nPartsSuffix='Sehemu {n}', allErasOfSeerah='Enzi zote {n} za Sira',
  partNotAvailable='Sehemu ya {n} haipatikani kwa sasa. Tafadhali jaribu tena.',
  assetNotAvailableGeneric='{title} haipatikani kwa sasa. Tafadhali jaribu tena.',
  sectionNotAvailable='{section} haipatikani kwa sehemu hii', countCards='Kadi {n}',
  questionXofY='Swali {x} kati ya {y}', scoreLabel='Alama: {n}', passedWithPct='Umefaulu kwa {pct}%',
  slideN='Slaidi {n}', resourceTypesStat='Aina {n} za rasilimali • Sehemu {parts} kila moja',
  nPassed='{n} zimefaulu', nViewedStudied='{n} zimesomwa',
  nPartsTapToOpen='Sehemu {n} • Gusa sehemu yoyote kufungua {type}',
  motherLabel='Mama: {name}', percentComplete='{n}% imekamilika',
  hasSuccessfullyCompleted='imekamilisha kwa mafanikio sehemu zote {n}\nza Sira ya Mtume Muhammad ﷺ',
  studyAllParts='Soma sehemu zote {n}',
  passQuizForNParts='Faulu maswali (80%+) kwa sehemu {req}+ kati ya {n}', versionLabel='Toleo {v}',
  avatarLabelSuffix='Avatar ya {label}', continueFullCourse='Endelea na kozi kamili ya sehemu {n}',
  flashcardAnswer='Jibu la kadi', flashcardQuestion='Swali la kadi',
  flashcardsUnavailable='Kadi za kujifunzia hazipatikani', infographics='Infografiki',
  infographicsUnavailable='Infografiki hazipatikani', shareCertificate='Shiriki Cheti',
  timelineOfSeerah='Ratiba ya Matukio ya Sira',
)
add('sw', **sw)

# Patterns: zh / bn put the number before the word "part" in ...PartN labels.
def partn_fix(lang, ui):
    for k, v in list(ui.items()):
        if not k.endswith('PartN'):
            continue
        if lang == 'zh':
            nv = re.sub(r'\s*[—–\-]+\s*\{n\}\s*部分', ' — 第{n}部分', v)
            nv = nv.replace('手表', '观看')
        elif lang == 'bn':
            nv = re.sub(r'\{n\}\s*অংশ', 'অংশ {n}', v)
        else:
            continue
        if nv != v:
            ui[k] = nv

# Corrupted honorific tokens in phrases.
PHRASE_FIX = {
 'ru': [
   ("Clan of Aminah, the Prophet's ﷺ mother.", "Клан Амины, матери Пророка ﷺ. Отсюда происходил Абд ар-Рахман ибн Ауф ؓ."),
   ("... → Ibrahim ؑ", "... → Ибрагим ؑ"),
   ("The first revelation came through Jibreel ؑ in the Cave of Hira", "Первое откровение пришло через Джибриля ؑ в пещере Хира, положив начало его пророческой миссии."),
   ("First clash with Byzantine forces. Zayd ibn Harithah", "Первое столкновение с византийскими войсками. Зайд ибн Хариса, Джафар и ибн Раваха ؓ приняли мученическую смерть."),
   ("The cubic structure in Makkah built by Ibrahim", "Кубическое строение в Мекке, возведённое Ибрагимом ؑ и Исмаилом ؑ. Кибла мусульман."),
 ],
 'zh': [
   ("The first revelation came through Jibreel ؑ in the Cave of Hira", "第一次启示通过吉布里勒 ؑ 在希拉山洞降临，开启了他的先知使命。"),
 ],
}

LANGS = ['ms','zh','ru','sw','es','de','tr','hi','ur','bn','fa','fr','id']
changed = 0
for lang in LANGS:
    path = f'assets/i18n/{lang}.json'
    d = json.loads(open(path, encoding='utf8', newline='').read())
    for k, v in FIX.get(lang, {}).items():
        if d['ui'].get(k) != v:
            d['ui'][k] = v
            changed += 1
    partn_fix(lang, d['ui'])
    for prefix, val in PHRASE_FIX.get(lang, []):
        hits = [k for k in d['phrases'] if k.startswith(prefix)]
        for k in hits:
            if d['phrases'][k] != val:
                d['phrases'][k] = val
                changed += 1
        if not hits:
            print('NO PHRASE MATCH', lang, prefix)
    open(path, 'w', encoding='utf8', newline='').write(
        json.dumps(d, ensure_ascii=False, separators=(',', ':')))
print('changed', changed)

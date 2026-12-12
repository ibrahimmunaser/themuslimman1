# -*- coding: utf-8 -*-
"""QA audit (Seerah): fill missing Seerah-screen strings in the language packs
and correct clear mistranslations. Idempotent; run from seerah_app/."""
import json

KEYS = ['accountSettings', 'alreadyLearningPrompt', 'freePartStartDescription',
        'freeSample', 'getTheFullCourse', 'nOfNCompleted', 'welcomeTitleLine1',
        'lockedNavBody']

NEW = {
 'ms': ['Tetapan akaun', 'Sudah belajar di peranti lain?',
        'Mulakan dengan Wahyu Pertama — malam di Gua Hira — kemudian ikuti Seerah sebagai satu kisah yang bersambung.',
        'Contoh percuma', 'Dapatkan kursus penuh',
        '{done} daripada {total} bahagian selesai', 'Seerah Lengkap',
        'Pilih pelan untuk membuka Pelajaran, Sumber, Rujukan dan Kemajuan — Wahyu Pertama (Bahagian 15) kekal percuma.'],
 'zh': ['账户设置', '已经在其他设备上学习了吗？',
        '从第一次启示开始——希拉山洞之夜——然后把西拉当作一个连贯的故事来追随。',
        '免费试学', '获取完整课程', '已完成 {done}/{total} 个部分', '完整西拉',
        '选择一个套餐即可解锁课程、资源、参考和进度——第一次启示（第15部分）无论如何都保持免费。'],
 'ru': ['Настройки аккаунта', 'Уже учитесь на другом устройстве?',
        'Начните с Первого откровения — ночи в пещере Хира — а затем следуйте за Сирой как за единой связной историей.',
        'Бесплатный пробный урок', 'Получить полный курс',
        'Пройдено частей: {done} из {total}', 'Полная Сира',
        'Выберите план, чтобы открыть «Уроки», «Ресурсы», «Справочник» и «Прогресс» — Первое откровение (часть 15) в любом случае остаётся бесплатным.'],
 'sw': ['Mipangilio ya akaunti', 'Tayari unajifunza kwenye kifaa kingine?',
        'Anza na Ufunuo wa Kwanza — usiku katika Pango la Hira — kisha fuata Sira kama hadithi moja iliyounganika.',
        'Sampuli ya bure', 'Pata kozi kamili',
        'Sehemu {done} kati ya {total} zimekamilika', 'Sira Kamili',
        'Chagua mpango ili kufungua Masomo, Rasilimali, Rejea, na Maendeleo — Ufunuo wa Kwanza (Sehemu ya 15) unabaki bure kwa vyovyote.'],
 'es': ['Ajustes de la cuenta', '¿Ya estás aprendiendo en otro dispositivo?',
        'Empieza con la Primera Revelación —la noche en la cueva de Hira— y sigue la Seerah como una historia continua.',
        'Muestra gratis', 'Obtén el curso completo',
        '{done} de {total} partes completadas', 'Seerah completa',
        'Elige un plan para desbloquear Lecciones, Recursos, Referencia y Progreso: la Primera Revelación (Parte 15) sigue siendo gratuita en cualquier caso.'],
 'de': ['Kontoeinstellungen', 'Lernen Sie bereits auf einem anderen Gerät?',
        'Beginnen Sie mit der Ersten Offenbarung – der Nacht in der Höhle Hira – und folgen Sie der Seerah dann als einer zusammenhängenden Geschichte.',
        'Gratis-Probe', 'Den vollständigen Kurs holen',
        '{done} von {total} Teilen abgeschlossen', 'Vollständige Seerah',
        'Wählen Sie einen Plan, um Lektionen, Ressourcen, Referenz und Fortschritt freizuschalten – Die Erste Offenbarung (Teil 15) bleibt in jedem Fall kostenlos.'],
 'tr': ['Hesap ayarları', 'Başka bir cihazda zaten öğreniyor musunuz?',
        "İlk Vahiy ile başlayın — Hira Mağarası'ndaki gece — ardından Siyer'i bütünlüklü tek bir hikâye olarak takip edin.",
        'Ücretsiz örnek', 'Tam kursu edinin',
        '{total} bölümün {done} tanesi tamamlandı', 'Tam Siyer',
        'Dersleri, Kaynakları, Referansı ve İlerlemeyi açmak için bir plan seçin — İlk Vahiy (Bölüm 15) her durumda ücretsiz kalır.'],
 'hi': ['खाता सेटिंग्स', 'क्या आप पहले से किसी दूसरे डिवाइस पर सीख रहे हैं?',
        'पहली वह्य से शुरू करें — हिरा की गुफा की वह रात — और फिर सीरत को एक जुड़ी हुई कहानी के रूप में आगे बढ़ें।',
        'निःशुल्क नमूना', 'पूरा कोर्स पाएँ',
        '{total} में से {done} भाग पूरे हुए', 'संपूर्ण सीरत',
        'पाठ, संसाधन, संदर्भ और प्रगति अनलॉक करने के लिए एक प्लान चुनें — पहली वह्य (भाग 15) हर हाल में निःशुल्क रहती है।'],
 'ur': ['اکاؤنٹ کی ترتیبات', 'کیا آپ پہلے ہی کسی اور ڈیوائس پر سیکھ رہے ہیں؟',
        'پہلی وحی سے آغاز کریں — غارِ حرا کی وہ رات — اور پھر سیرت کو ایک مسلسل کہانی کے طور پر آگے بڑھائیں۔',
        'مفت نمونہ', 'مکمل کورس حاصل کریں',
        '{total} میں سے {done} حصے مکمل', 'مکمل سیرت',
        'اسباق، وسائل، حوالہ اور پیش رفت کھولنے کے لیے ایک پلان منتخب کریں — پہلی وحی (حصہ 15) ہر صورت میں مفت رہتی ہے۔'],
 'bn': ['অ্যাকাউন্ট সেটিংস', 'আপনি কি ইতিমধ্যে অন্য ডিভাইসে শিখছেন?',
        'প্রথম ওহী দিয়ে শুরু করুন — হেরা গুহার সেই রাত — তারপর সীরাতকে একটি অখণ্ড গল্প হিসেবে অনুসরণ করুন।',
        'বিনামূল্যে নমুনা', 'সম্পূর্ণ কোর্স নিন',
        '{total}টির মধ্যে {done}টি অংশ সম্পন্ন', 'সম্পূর্ণ সীরাত',
        'পাঠ, সম্পদ, রেফারেন্স ও অগ্রগতি আনলক করতে একটি প্ল্যান বেছে নিন — প্রথম ওহী (অংশ 15) সবসময়ই বিনামূল্যে থাকে।'],
 'fa': ['تنظیمات حساب', 'آیا قبلاً در دستگاه دیگری در حال یادگیری هستید؟',
        'با اولین وحی — شب غار حرا — شروع کنید و سپس سیره را به‌عنوان یک روایت پیوسته دنبال کنید.',
        'نمونهٔ رایگان', 'دریافت دورهٔ کامل',
        '{done} از {total} قسمت تکمیل شد', 'سیرهٔ کامل',
        'برای باز کردن درس‌ها، منابع، مرجع و پیشرفت، یک طرح انتخاب کنید — اولین وحی (قسمت 15) در هر صورت رایگان می‌ماند.'],
}

# Clear mistranslations in existing UI strings (key -> value) per language.
UI_FIX = {
 'zh': {'navLessons': '课程', 'navProgress': '进度', 'navReference': '参考资料'},
 'ru': {'navReference': 'Справочник', 'partN': 'Часть {n}', 'parts': 'части'},
 'tr': {'navProgress': 'İlerleme', 'partN': 'Bölüm {n}', 'parts': 'bölümler'},
 'es': {'parts': 'partes'},
 'fa': {'parts': 'قسمت‌ها'},
 'sw': {'flashcards': 'Kadi za kujifunzia'},
}
# Phrases (part titles etc.)
PHRASE_FIX = {
 'zh': {'The First Revelation': '第一次启示'},
 'hi': {'The First Revelation': 'पहली वह्य'},
 'bn': {'The First Revelation': 'প্রথম ওহী'},
 'fa': {'The First Revelation': 'اولین وحی'},
 'ms': {'Islam Goes Global': 'Islam Menuju Dunia'},
}

changed = 0
for lang, vals in NEW.items():
    path = f'assets/i18n/{lang}.json'
    d = json.loads(open(path, encoding='utf8', newline='').read())
    for k, v in zip(KEYS, vals):
        cur = d['ui'].get(k)
        if cur != v:
            d['ui'][k] = v
            changed += 1
    for k, v in UI_FIX.get(lang, {}).items():
        if d['ui'].get(k) != v:
            d['ui'][k] = v
            changed += 1
    for k, v in PHRASE_FIX.get(lang, {}).items():
        if d['phrases'].get(k) != v:
            d['phrases'][k] = v
            changed += 1
    open(path, 'w', encoding='utf8', newline='').write(
        json.dumps(d, ensure_ascii=False, separators=(',', ':')))
print('changed', changed)

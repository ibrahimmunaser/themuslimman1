"""One-off: inserts the phrases the Salah QA audit found missing into
lib/l10n/salah_phrases_extra.dart (order: ar fr es de tr ur id ms hi bn fa ru zh sw).
Safe to re-run: skips keys already present."""
import io
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PATH = os.path.join(ROOT, 'lib', 'l10n', 'salah_phrases_extra.dart')

P = {
    'Athan sound': ['صوت الأذان', 'Son de l\u2019adhan', 'Sonido del adhan', 'Adhan-Klang', 'Ezan sesi', 'اذان کی آواز', 'Suara azan', 'Bunyi azan', 'अज़ान की ध्वनि', 'আজানের শব্দ', 'صدای اذان', 'Звук азана', '宣礼声音', 'Sauti ya adhana'],
    'Stop preview': ['إيقاف المعاينة', 'Arrêter l\u2019aperçu', 'Detener vista previa', 'Vorschau stoppen', 'Önizlemeyi durdur', 'پیش نظارہ روکیں', 'Hentikan pratinjau', 'Hentikan pratonton', 'पूर्वावलोकन रोकें', 'প্রিভিউ বন্ধ করুন', 'توقف پیش‌نمایش', 'Остановить прослушивание', '停止试听', 'Simamisha onyesho la awali'],
    'Preview': ['معاينة', 'Aperçu', 'Vista previa', 'Vorschau', 'Önizleme', 'پیش نظارہ', 'Pratinjau', 'Pratonton', 'पूर्वावलोकन', 'প্রিভিউ', 'پیش‌نمایش', 'Прослушать', '试听', 'Onyesho la awali'],
    'Try again': ['حاول مرة أخرى', 'Réessayer', 'Intentar de nuevo', 'Erneut versuchen', 'Tekrar dene', 'دوبارہ کوشش کریں', 'Coba lagi', 'Cuba lagi', 'फिर से कोशिश करें', 'আবার চেষ্টা করুন', 'دوباره تلاش کنید', 'Повторить', '重试', 'Jaribu tena'],
    'Full-screen takeover': ['ملء الشاشة عند التنبيه', 'Plein écran à l\u2019alarme', 'Pantalla completa al sonar', 'Vollbild beim Alarm', 'Alarmda tam ekran', 'الارم پر مکمل اسکرین', 'Layar penuh saat alarm', 'Skrin penuh semasa penggera', 'अलार्म पर पूर्ण स्क्रीन', 'অ্যালার্মে ফুল স্ক্রিন', 'تمام‌صفحه هنگام هشدار', 'Полный экран при сигнале', '闹钟全屏显示', 'Skrini nzima kengele inapolia'],
    'Full screen notifications': ['إشعارات ملء الشاشة', 'Notifications plein écran', 'Notificaciones a pantalla completa', 'Vollbildbenachrichtigungen', 'Tam ekran bildirimleri', 'فل اسکرین اطلاعات', 'Notifikasi layar penuh', 'Pemberitahuan skrin penuh', 'फ़ुल स्क्रीन सूचनाएँ', 'ফুল স্ক্রিন বিজ্ঞপ্তি', 'اعلان‌های تمام‌صفحه', 'Полноэкранные уведомления', '全屏通知', 'Arifa za skrini nzima'],
    'Full-screen reminders are off': ['تذكيرات ملء الشاشة متوقفة', 'Les rappels plein écran sont désactivés', 'Los recordatorios a pantalla completa están desactivados', 'Vollbild-Erinnerungen sind aus', 'Tam ekran hatırlatıcılar kapalı', 'مکمل اسکرین یاد دہانیاں بند ہیں', 'Pengingat layar penuh nonaktif', 'Peringatan skrin penuh dimatikan', 'पूर्ण-स्क्रीन रिमाइंडर बंद हैं', 'ফুল-স্ক্রিন রিমাইন্ডার বন্ধ', 'یادآورهای تمام‌صفحه خاموش است', 'Полноэкранные напоминания выключены', '全屏提醒已关闭', 'Vikumbusho vya skrini nzima vimezimwa'],
    'Android is only allowing a banner at the top of the screen. Turn on full-screen notifications so the call screen can open by itself.': [
        'يسمح أندرويد حاليًا بعرض شريط في أعلى الشاشة فقط. فعّل إشعارات ملء الشاشة لتُفتح شاشة الاتصال من تلقاء نفسها.',
        'Android n\u2019autorise qu\u2019une bannière en haut de l\u2019écran. Activez les notifications plein écran pour que l\u2019écran d\u2019appel s\u2019ouvre tout seul.',
        'Android solo permite un aviso en la parte superior de la pantalla. Activa las notificaciones a pantalla completa para que la pantalla de llamada se abra sola.',
        'Android erlaubt nur ein Banner am oberen Bildschirmrand. Schalte Vollbildbenachrichtigungen ein, damit sich der Anrufbildschirm von selbst öffnet.',
        'Android yalnızca ekranın üstünde bir banner göstermeye izin veriyor. Arama ekranının kendiliğinden açılması için tam ekran bildirimlerini aç.',
        'اینڈرائیڈ صرف اسکرین کے اوپر ایک بینر کی اجازت دے رہا ہے۔ مکمل اسکرین اطلاعات آن کریں تاکہ کال اسکرین خود کھل سکے۔',
        'Android hanya mengizinkan spanduk di bagian atas layar. Aktifkan notifikasi layar penuh agar layar panggilan dapat terbuka sendiri.',
        'Android hanya membenarkan sepanduk di bahagian atas skrin. Hidupkan pemberitahuan skrin penuh supaya skrin panggilan dapat dibuka sendiri.',
        'Android अभी केवल स्क्रीन के ऊपर एक बैनर की अनुमति दे रहा है। फ़ुल-स्क्रीन सूचनाएँ चालू करें ताकि कॉल स्क्रीन अपने-आप खुल सके।',
        'Android এখন শুধু স্ক্রিনের উপরে একটি ব্যানার দেখানোর অনুমতি দিচ্ছে। ফুল-স্ক্রিন বিজ্ঞপ্তি চালু করুন, যাতে কল স্ক্রিন নিজে থেকেই খুলতে পারে।',
        'اندروید فقط اجازهٔ نمایش یک بنر در بالای صفحه را می‌دهد. اعلان‌های تمام‌صفحه را روشن کنید تا صفحهٔ تماس خودکار باز شود.',
        'Android разрешает только баннер в верхней части экрана. Включите полноэкранные уведомления, чтобы экран вызова открывался сам.',
        'Android 目前只允许在屏幕顶部显示横幅。请开启全屏通知，这样来电界面才能自动打开。',
        'Android inaruhusu bango juu ya skrini pekee. Washa arifa za skrini nzima ili skrini ya simu ijifungue yenyewe.',
    ],
    'Bundled recording': ['تسجيل مضمّن', 'Enregistrement intégré', 'Grabación incluida', 'Mitgelieferte Aufnahme', 'Uygulamayla gelen kayıt', 'ایپ میں شامل ریکارڈنگ', 'Rekaman bawaan', 'Rakaman terbina dalam', 'ऐप में शामिल रिकॉर्डिंग', 'অ্যাপে অন্তর্ভুক্ত রেকর্ডিং', 'ضبط همراه برنامه', 'Встроенная запись', '内置录音', 'Rekodi iliyojumuishwa'],
    'Cambridge Central Mosque': ['مسجد كامبريدج المركزي', 'Mosquée centrale de Cambridge', 'Mezquita Central de Cambridge', 'Zentralmoschee Cambridge', 'Cambridge Merkez Camii', 'کیمبرج سینٹرل مسجد', 'Masjid Pusat Cambridge', 'Masjid Pusat Cambridge', 'कैम्ब्रिज सेंट्रल मस्जिद', 'কেমব্রিজ সেন্ট্রাল মসজিদ', 'مسجد مرکزی کمبریج', 'Центральная мечеть Кембриджа', '剑桥中央清真寺', 'Msikiti Mkuu wa Cambridge'],
    'Public domain (CC0), via Wikimedia Commons': ['ملكية عامة (CC0)، عبر ويكيميديا كومنز', 'Domaine public (CC0), depuis Wikimedia Commons', 'Dominio público (CC0), vía Wikimedia Commons', 'Gemeinfrei (CC0), über Wikimedia Commons', 'Kamu malı (CC0), Wikimedia Commons aracılığıyla', 'عوامی ملکیت (CC0)، بذریعہ وکی میڈیا کامنز', 'Domain publik (CC0), melalui Wikimedia Commons', 'Domain awam (CC0), melalui Wikimedia Commons', 'सार्वजनिक डोमेन (CC0), विकिमीडिया कॉमन्स के माध्यम से', 'পাবলিক ডোমেইন (CC0), উইকিমিডিয়া কমন্সের মাধ্যমে', 'مالکیت عمومی (CC0)، از طریق ویکی‌مدیا کامنز', 'Общественное достояние (CC0), через Wikimedia Commons', '公有领域（CC0），来自维基共享资源', 'Kikoa cha umma (CC0), kupitia Wikimedia Commons'],
    'Aaqib Azeez — CC BY-SA 4.0, via Wikimedia Commons': ['Aaqib Azeez — CC BY-SA 4.0، عبر ويكيميديا كومنز', 'Aaqib Azeez — CC BY-SA 4.0, depuis Wikimedia Commons', 'Aaqib Azeez — CC BY-SA 4.0, vía Wikimedia Commons', 'Aaqib Azeez — CC BY-SA 4.0, über Wikimedia Commons', 'Aaqib Azeez — CC BY-SA 4.0, Wikimedia Commons aracılığıyla', 'Aaqib Azeez — CC BY-SA 4.0، بذریعہ وکی میڈیا کامنز', 'Aaqib Azeez — CC BY-SA 4.0, melalui Wikimedia Commons', 'Aaqib Azeez — CC BY-SA 4.0, melalui Wikimedia Commons', 'Aaqib Azeez — CC BY-SA 4.0, विकिमीडिया कॉमन्स के माध्यम से', 'Aaqib Azeez — CC BY-SA 4.0, উইকিমিডিয়া কমন্সের মাধ্যমে', 'Aaqib Azeez — CC BY-SA 4.0، از طریق ویکی‌مدیا کامنز', 'Aaqib Azeez — CC BY-SA 4.0, через Wikimedia Commons', 'Aaqib Azeez — CC BY-SA 4.0，来自维基共享资源', 'Aaqib Azeez — CC BY-SA 4.0, kupitia Wikimedia Commons'],
}
# "Adhan N": the word is already translated elsewhere; keep the number.
ADHAN = ['أذان', 'Adhan', 'Adhan', 'Adhan', 'Ezan', 'اذان', 'Azan', 'Azan', 'अज़ान', 'আজান', 'اذان', 'Азан', '宣礼', 'Adhana']
for n in range(1, 5):
    P[f'Adhan {n}'] = [f'{w} {n}' for w in ADHAN]


def lit(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


text = io.open(PATH, encoding='utf-8', newline='').read()
nl = '\r\n' if '\r\n' in text else '\n'
marker = 'const Map<String, List<String>> extraPhrases = {' + nl
assert marker in text, 'marker not found'
block = ''
for key, vals in P.items():
    assert len(vals) == 14, key
    if f"  {lit(key)}: [" in text:
        continue
    block += f'  {lit(key)}: [' + nl + ''.join(f'    {lit(v)},' + nl for v in vals) + '  ],' + nl
text = text.replace(marker, marker + block, 1)
io.open(PATH, 'w', encoding='utf-8', newline='').write(text)
print('inserted', block.count(': ['), 'entries')

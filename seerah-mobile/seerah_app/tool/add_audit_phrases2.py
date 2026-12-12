"""Second batch of phrases found by the Salah QA audit (the Display-over-apps
and Full-screen-notifications status lines in Settings, found on a real phone
in Indonesian). Order: ar fr es de tr ur id ms hi bn fa ru zh sw. Re-runnable."""
import io
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PATH = os.path.join(ROOT, 'lib', 'l10n', 'salah_phrases_extra.dart')

P = {
    'On — the app can come forward while you are in another app. Tap to review in system settings.': [
        'مفعّل — يمكن للتطبيق أن يظهر أمامك وأنت داخل تطبيق آخر. انقر للمراجعة في إعدادات النظام.',
        'Activé — l\u2019application peut passer au premier plan quand vous êtes dans une autre application. Touchez pour revoir dans les réglages.',
        'Activado — la app puede pasar al frente mientras estás en otra app. Toca para revisarlo en ajustes.',
        'Ein — die App kann sich in den Vordergrund schalten, während du in einer anderen App bist. Tippe für die Systemeinstellungen.',
        'Açık — başka bir uygulamadayken uygulama öne gelebilir. Sistem ayarlarında görmek için dokunun.',
        'آن — جب آپ کسی اور ایپ میں ہوں تو یہ ایپ سامنے آ سکتی ہے۔ سسٹم سیٹنگز میں دیکھنے کے لیے ٹیپ کریں۔',
        'Aktif — aplikasi dapat tampil di depan saat Anda berada di aplikasi lain. Ketuk untuk meninjau di pengaturan sistem.',
        'Aktif — aplikasi boleh tampil di hadapan semasa anda berada dalam aplikasi lain. Ketik untuk menyemak dalam tetapan sistem.',
        'चालू — जब आप किसी दूसरे ऐप में हों, तब भी ऐप सामने आ सकता है। सिस्टम सेटिंग में देखने के लिए टैप करें।',
        'চালু — আপনি অন্য অ্যাপে থাকলেও অ্যাপটি সামনে আসতে পারে। সিস্টেম সেটিংসে দেখতে ট্যাপ করুন।',
        'روشن — وقتی در برنامهٔ دیگری هستید، برنامه می‌تواند جلو بیاید. برای بررسی در تنظیمات سیستم بزنید.',
        'Вкл. — приложение может выйти на передний план, пока вы в другом приложении. Нажмите, чтобы проверить в настройках системы.',
        '已开启 — 您在其他应用中时，本应用也可以弹到前台。点按可在系统设置中查看。',
        'Imewashwa — programu inaweza kuja mbele ukiwa kwenye programu nyingine. Gusa kukagua kwenye mipangilio ya mfumo.',
    ],
    'Off — while the phone is unlocked and you are in another app, a reminder stays a notification you have to tap.': [
        'متوقف — عندما يكون الهاتف مفتوحًا وأنت داخل تطبيق آخر، يبقى التذكير إشعارًا عليك النقر عليه.',
        'Désactivé — quand le téléphone est déverrouillé et que vous êtes dans une autre application, le rappel reste une notification sur laquelle il faut toucher.',
        'Desactivado — con el teléfono desbloqueado y en otra app, el recordatorio queda como una notificación que tienes que tocar.',
        'Aus — bei entsperrtem Telefon und in einer anderen App bleibt eine Erinnerung eine Benachrichtigung, die du antippen musst.',
        'Kapalı — telefon açıkken ve başka bir uygulamadayken hatırlatma, dokunmanız gereken bir bildirim olarak kalır.',
        'بند — فون ان لاک ہو اور آپ کسی اور ایپ میں ہوں تو یاد دہانی ایک اطلاع ہی رہتی ہے جس پر آپ کو ٹیپ کرنا پڑتا ہے۔',
        'Nonaktif — saat ponsel tidak terkunci dan Anda berada di aplikasi lain, pengingat tetap berupa notifikasi yang harus Anda ketuk.',
        'Dimatikan — semasa telefon tidak dikunci dan anda berada dalam aplikasi lain, peringatan kekal sebagai pemberitahuan yang perlu anda ketik.',
        'बंद — फ़ोन अनलॉक हो और आप किसी दूसरे ऐप में हों, तो रिमाइंडर एक सूचना ही रहता है जिस पर आपको टैप करना पड़ता है।',
        'বন্ধ — ফোন আনলক থাকা অবস্থায় আপনি অন্য অ্যাপে থাকলে রিমাইন্ডার একটি বিজ্ঞপ্তিই থাকে, যাতে আপনাকে ট্যাপ করতে হয়।',
        'خاموش — وقتی گوشی باز است و در برنامهٔ دیگری هستید، یادآوری فقط یک اعلان می‌ماند که باید روی آن بزنید.',
        'Выкл. — пока телефон разблокирован и вы в другом приложении, напоминание остаётся уведомлением, на которое нужно нажать.',
        '已关闭 — 手机已解锁且您在其他应用中时，提醒只会是一条需要点按的通知。',
        'Imezimwa — simu ikiwa imefunguliwa na uko kwenye programu nyingine, ukumbusho unabaki arifa unayopaswa kuigusa.',
    ],
    'On — a reminder can open the call screen by itself, including on the lock screen.': [
        'مفعّل — يمكن للتذكير فتح شاشة الاتصال من تلقاء نفسه، حتى على شاشة القفل.',
        'Activé — un rappel peut ouvrir tout seul l\u2019écran d\u2019appel, y compris sur l\u2019écran de verrouillage.',
        'Activado — un recordatorio puede abrir la pantalla de llamada por sí solo, también en la pantalla de bloqueo.',
        'Ein — eine Erinnerung kann den Anrufbildschirm von selbst öffnen, auch auf dem Sperrbildschirm.',
        'Açık — bir hatırlatma arama ekranını kendiliğinden açabilir, kilit ekranında da.',
        'آن — یاد دہانی کال اسکرین خود کھول سکتی ہے، لاک اسکرین پر بھی۔',
        'Aktif — pengingat dapat membuka layar panggilan dengan sendirinya, termasuk di layar kunci.',
        'Aktif — peringatan boleh membuka skrin panggilan dengan sendirinya, termasuk pada skrin kunci.',
        'चालू — रिमाइंडर कॉल स्क्रीन अपने-आप खोल सकता है, लॉक स्क्रीन पर भी।',
        'চালু — রিমাইন্ডার নিজে থেকেই কল স্ক্রিন খুলতে পারে, লক স্ক্রিনেও।',
        'روشن — یادآوری می‌تواند صفحهٔ تماس را خودکار باز کند، حتی روی صفحهٔ قفل.',
        'Вкл. — напоминание может само открыть экран вызова, в том числе на экране блокировки.',
        '已开启 — 提醒可以自动打开来电界面，锁屏时也可以。',
        'Imewashwa — ukumbusho unaweza kufungua skrini ya simu wenyewe, hata kwenye skrini ya kufunga.',
    ],
    'Off — reminders stay as a banner at the top of the screen, even when the other permissions are on.': [
        'متوقف — تبقى التذكيرات شريطًا في أعلى الشاشة، حتى لو كانت الأذونات الأخرى مفعّلة.',
        'Désactivé — les rappels restent une bannière en haut de l\u2019écran, même quand les autres autorisations sont activées.',
        'Desactivado — los recordatorios quedan como un aviso en la parte superior de la pantalla, aunque los demás permisos estén activados.',
        'Aus — Erinnerungen bleiben ein Banner am oberen Bildschirmrand, auch wenn die anderen Berechtigungen an sind.',
        'Kapalı — diğer izinler açık olsa bile hatırlatmalar ekranın üstünde bir banner olarak kalır.',
        'بند — دیگر اجازتیں آن ہونے پر بھی یاد دہانیاں اسکرین کے اوپر ایک بینر ہی رہتی ہیں۔',
        'Nonaktif — pengingat tetap berupa spanduk di bagian atas layar, meskipun izin lainnya aktif.',
        'Dimatikan — peringatan kekal sebagai sepanduk di bahagian atas skrin, walaupun kebenaran lain dihidupkan.',
        'बंद — बाकी अनुमतियाँ चालू होने पर भी रिमाइंडर स्क्रीन के ऊपर बैनर ही रहते हैं।',
        'বন্ধ — অন্য অনুমতিগুলো চালু থাকলেও রিমাইন্ডার স্ক্রিনের উপরে একটি ব্যানার হয়েই থাকে।',
        'خاموش — حتی وقتی مجوزهای دیگر روشن‌اند، یادآوری‌ها فقط یک بنر در بالای صفحه می‌مانند.',
        'Выкл. — напоминания остаются баннером в верхней части экрана, даже если остальные разрешения включены.',
        '已关闭 — 即使其他权限已开启，提醒也只会显示为屏幕顶部的横幅。',
        'Imezimwa — vikumbusho vinabaki bango juu ya skrini, hata ruhusa nyingine zikiwa zimewashwa.',
    ],
}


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
print('added', sum(1 for k in P if f"  {lit(k)}: [" in text), 'phrases')

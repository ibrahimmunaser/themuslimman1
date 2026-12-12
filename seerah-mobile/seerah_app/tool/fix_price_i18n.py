"""Fix price-page wording in the i18n packs (QA, Dec 10 2026).

The "continue the course" card shows ONE price. Product direction: that is
the LIFETIME (one-time) price, so the copy must say one-time. English / Arabic
/ French live in lib/l10n/app_strings.dart; this script updates the other
12 packs:

  unlockFullAccessBody       {price} is the lifetime price -> one-time wording
  unlockFullAccessBodyPlain  (no price available) -> one-time wording
  requiresFullAccessBody     locked-part screen -> neutral "choose a plan"
  planLifetime/planMonthly   a few literal / odd plan-name renderings
  id only: price-page wording fixes
"""
import json, sys

sys.stdout.reconfigure(encoding='utf-8')

BODY = {
    'bn': 'আপনি পথ শুরু করেছেন। সিরাহ ধাপে ধাপে চালিয়ে যেতে {only} {price} এক-বারের জন্য সম্পূর্ণ কোর্সটি আনলক করুন।',
    'de': 'Du hast den Weg begonnen. Schalte den gesamten Kurs einmalig für {only} {price} frei, um die Seerah Schritt für Schritt fortzusetzen.',
    'es': 'Empezaste el camino. Desbloquea el curso completo por {only} {price}, en un solo pago, para continuar la Sira paso a paso.',
    'fa': 'راه را شروع کردی. برای ادامه گام‌به‌گام سیره، دوره کامل را با یک پرداخت {only} {price} باز کن.',
    'fr': 'Vous avez commencé le chemin. Débloquez le cours complet pour {only} {price}, en une fois, pour continuer la Sîra étape par étape.',
    'hi': 'आपने रास्ता शुरू कर दिया। सीरत को क्रम से जारी रखने के लिए पूरा कोर्स {only} {price} में एक बार खोलें।',
    'id': 'Anda sudah memulai. Buka kursus lengkap seharga {only} {price}, sekali bayar, untuk melanjutkan Seerah langkah demi langkah.',
    'ms': 'Anda sudah memulakan. Buka kursus penuh pada harga {only} {price}, sekali bayar, untuk meneruskan Sirah langkah demi langkah.',
    'ru': 'Вы начали путь. Откройте полный курс разово за {only} {price}, чтобы продолжать сиру шаг за шагом.',
    'sw': 'Umeanza njia. Fungua kozi nzima kwa {only} {price}, malipo ya mara moja, ili kuendelea na Sira hatua kwa hatua.',
    'tr': 'Yola başladın. Siyer’e adım adım devam etmek için tüm kursu tek seferde {only} {price} karşılığında aç.',
    'ur': 'آپ نے راستہ شروع کر دیا۔ سیرت کو مرحلہ وار جاری رکھنے کے لیے مکمل کورس ایک بار {only} {price} میں کھولیں۔',
    'zh': '你已经开始了。以 {only} {price} 一次性解锁完整课程，按顺序继续学习圣训传记。',
}

PLAIN = {
    'bn': 'আপনি পথ শুরু করেছেন। সিরাহ ধাপে ধাপে চালিয়ে যেতে একবারের পেমেন্টে সম্পূর্ণ কোর্সটি আনলক করুন।',
    'de': 'Du hast den Weg begonnen. Schalte den gesamten Kurs mit einer Einmalzahlung frei, um die Seerah Schritt für Schritt fortzusetzen.',
    'es': 'Empezaste el camino. Desbloquea el curso completo con un solo pago para continuar la Sira paso a paso.',
    'fa': 'راه را شروع کردی. برای ادامه گام‌به‌گام سیره، دوره کامل را با یک پرداخت باز کن.',
    'fr': 'Vous avez commencé le chemin. Débloquez le cours complet par un paiement unique pour continuer la Sîra étape par étape.',
    'hi': 'आपने रास्ता शुरू कर दिया। सीरत को क्रम से जारी रखने के लिए पूरा कोर्स एक बार भुगतान करके खोलें।',
    'id': 'Anda sudah memulai. Buka kursus lengkap dengan sekali bayar untuk melanjutkan Seerah langkah demi langkah.',
    'ms': 'Anda sudah memulakan. Buka kursus penuh dengan bayaran sekali sahaja untuk meneruskan Sirah langkah demi langkah.',
    'ru': 'Вы начали путь. Откройте полный курс разовым платежом, чтобы продолжать сиру шаг за шагом.',
    'sw': 'Umeanza njia. Fungua kozi nzima kwa malipo ya mara moja ili kuendelea na Sira hatua kwa hatua.',
    'tr': 'Yola başladın. Siyer’e adım adım devam etmek için tüm kursu tek seferlik ödemeyle aç.',
    'ur': 'آپ نے راستہ شروع کر دیا۔ سیرت کو مرحلہ وار جاری رکھنے کے لیے مکمل کورس ایک بار ادائیگی کر کے کھولیں۔',
    'zh': '你已经开始了。一次性付款即可解锁完整课程，按顺序继续学习圣训传记。',
}

REQUIRES = {
    'bn': 'এই অংশের জন্য পূর্ণ অ্যাক্সেস প্রয়োজন।\nসীরাত কোর্সের সব {n}টি অংশ আনলক করতে একটি প্ল্যান বেছে নিন।',
    'de': 'Für diesen Teil ist Vollzugriff erforderlich.\nWählen Sie einen Tarif, um alle {n} Teile des Seerah-Kurses freizuschalten.',
    'es': 'Esta parte requiere acceso completo.\nElige un plan para desbloquear las {n} partes del curso de la Seerah.',
    'fa': 'این قسمت به دسترسی کامل نیاز دارد.\nبرای باز کردن همهٔ {n} قسمت دورهٔ سیره، یک طرح انتخاب کنید.',
    'fr': 'Cette partie nécessite un accès complet.\nChoisissez une formule pour débloquer les {n} parties du cours de la Sîra.',
    'hi': 'इस भाग के लिए पूर्ण पहुँच आवश्यक है।\nसीरत पाठ्यक्रम के सभी {n} भाग अनलॉक करने के लिए एक प्लान चुनें।',
    'id': 'Bagian ini memerlukan akses penuh.\nPilih paket untuk membuka semua {n} bagian kursus Seerah.',
    'ms': 'Bahagian ini memerlukan akses penuh.\nPilih pelan untuk membuka semua {n} bahagian kursus Seerah.',
    'ru': 'Для этой части нужен полный доступ.\nВыберите тариф, чтобы открыть все {n} частей курса по Сире.',
    'sw': 'Sehemu hii inahitaji ufikiaji kamili.\nChagua mpango ili kufungua sehemu zote {n} za kozi ya Sira.',
    'tr': 'Bu bölüm tam erişim gerektirir.\nSiyer kursunun {n} bölümünün tamamının kilidini açmak için bir plan seçin.',
    'ur': 'اس حصے کے لیے مکمل رسائی درکار ہے۔\nسیرت کورس کے تمام {n} حصے کھولنے کے لیے ایک پلان منتخب کریں۔',
    'zh': '此部分需要完整访问权限。\n选择一个方案，解锁西拉课程的全部 {n} 个部分。',
}

ID_FIXES = {
    'unlockAllPartsBody': 'Dapatkan akses penuh ke kursus Seerah — video, catatan bacaan, kartu kilas, dan kuis untuk setiap bagian.',
    'welcomeRestoreSuccess': 'Pembelian dipulihkan! Akses penuh telah dibuka.',
    'pendingPurchasesPlural': 'Anda memiliki {n} pembelian yang tertunda — ketuk Klaim untuk membuka akses. Tidak diperlukan akun.',
    'unlockFullProgressBody': 'Dapatkan akses ke semua {parts} bagian di {eras} era. Video, bacaan, kartu kilas, dan kuis untuk setiap pelajaran.',
}

PLAN_LIFETIME = {
    'de': 'Lebenslang',
    'es': 'De por vida',
    'fr': 'À vie',
    'fa': 'مادام‌العمر',
    'ms': 'Seumur hidup',
    'ru': 'Навсегда',
    'zh': '终身',
}
PLAN_MONTHLY = {'hi': 'मासिक'}


def load(p):
    return json.load(open(p, encoding='utf-8'))


def save(p, d):
    open(p, 'w', encoding='utf-8', newline='').write(
        json.dumps(d, ensure_ascii=False, separators=(',', ':')))


def main():
    for lang in BODY:
        p = f'assets/i18n/{lang}.json'
        d = load(p)
        ui = d['ui']
        ui['unlockFullAccessBody'] = BODY[lang]
        ui['unlockFullAccessBodyPlain'] = PLAIN[lang]
        if lang in REQUIRES:
            ui['requiresFullAccessBody'] = REQUIRES[lang]
        if lang in PLAN_LIFETIME:
            ui['planLifetime'] = PLAN_LIFETIME[lang]
        if lang in PLAN_MONTHLY:
            ui['planMonthly'] = PLAN_MONTHLY[lang]
        if lang == 'id':
            ui.update(ID_FIXES)
        save(p, d)
        print('updated', lang)


main()

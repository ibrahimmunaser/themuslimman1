"""Adds the Account-tab billing lines to the packs that showed them in English
(ms zh ru sw es de tr hi ur bn fa), and removes two strings that no screen
uses and that contradict the offer (faqMonthlyVsLifetimeA, refundInstantCancel).

Idempotent. Run from the app root: python tool/add_account_billing_i18n.py
"""
import json
import os

PACKS = os.path.join('assets', 'i18n')

KEYS = ['faqAPayment', 'lifetimeAccess', 'cancelsOn', 'renewsOn',
        'billedViaPlayStore', 'billedViaAppStore']

T = {
    'ms': [
        'Anda boleh melihat harga semasa dan mengurus pelan anda pada bila-bila masa daripada Pengebilan & Langganan dalam Akaun anda.',
        'Akses seumur hidup',
        'Tamat {date}',
        'Diperbaharui {date}',
        'Dibilkan melalui Google Play \u2014 lihat langganan anda untuk jumlah tepat.',
        'Dibilkan melalui App Store \u2014 lihat Tetapan untuk jumlah tepat.',
    ],
    'zh': [
        '\u60a8\u53ef\u4ee5\u968f\u65f6\u5728\u8d26\u6237\u4e2d\u7684\u201c\u8ba1\u8d39\u548c\u8ba2\u9605\u201d\u67e5\u770b\u5f53\u524d\u4ef7\u683c\u5e76\u7ba1\u7406\u60a8\u7684\u65b9\u6848\u3002',
        '\u7ec8\u8eab\u8bbf\u95ee',
        '{date} \u7ed3\u675f',
        '{date} \u7eed\u8ba2',
        '\u901a\u8fc7 Google Play \u8ba1\u8d39\uff0c\u5177\u4f53\u91d1\u989d\u8bf7\u67e5\u770b\u60a8\u7684\u8ba2\u9605\u3002',
        '\u901a\u8fc7 App Store \u8ba1\u8d39\uff0c\u5177\u4f53\u91d1\u989d\u8bf7\u67e5\u770b\u201c\u8bbe\u7f6e\u201d\u3002',
    ],
    'ru': [
        'Актуальные цены и управление тарифом доступны в любое время в разделе «Биллинг и подписка» вашего аккаунта.',
        'Пожизненный доступ',
        'Заканчивается {date}',
        'Продлевается {date}',
        'Оплата через Google Play \u2014 точную сумму смотрите в своих подписках.',
        'Оплата через App Store \u2014 точную сумму смотрите в настройках.',
    ],
    'sw': [
        'Unaweza kuona bei za sasa na kudhibiti mpango wako wakati wowote kupitia Bili na Usajili kwenye Akaunti yako.',
        'Ufikiaji wa maisha yote',
        'Inaisha {date}',
        'Inasasishwa {date}',
        'Inatozwa kupitia Google Play \u2014 angalia usajili wako kwa kiasi kamili.',
        'Inatozwa kupitia App Store \u2014 angalia Mipangilio kwa kiasi kamili.',
    ],
    'es': [
        'Puedes ver los precios actuales y gestionar tu plan en cualquier momento desde Facturación y suscripción, en tu cuenta.',
        'Acceso de por vida',
        'Termina el {date}',
        'Se renueva el {date}',
        'Cobrado a través de Google Play: consulta tus suscripciones para ver el importe exacto.',
        'Cobrado a través de App Store: consulta Ajustes para ver el importe exacto.',
    ],
    'de': [
        'Aktuelle Preise sehen und Ihr Paket verwalten Sie jederzeit unter \u201eAbrechnung und Abonnement\u201c in Ihrem Konto.',
        'Zugriff auf Lebenszeit',
        'Endet am {date}',
        'Verlängert sich am {date}',
        'Abrechnung über Google Play \u2014 den genauen Betrag sehen Sie in Ihren Abonnements.',
        'Abrechnung über den App Store \u2014 den genauen Betrag sehen Sie in den Einstellungen.',
    ],
    'tr': [
        'Güncel fiyatları görebilir ve planınızı istediğiniz zaman Hesabınızdaki Faturalandırma ve Abonelik bölümünden yönetebilirsiniz.',
        'Ömür boyu erişim',
        '{date} tarihinde sona erer',
        '{date} tarihinde yenilenir',
        'Google Play üzerinden faturalandırılır \u2014 tam tutar için aboneliklerinize bakın.',
        'App Store üzerinden faturalandırılır \u2014 tam tutar için Ayarlar\u2019a bakın.',
    ],
    'hi': [
        'आप अपने खाते में बिलिंग एवं सदस्यता से किसी भी समय वर्तमान कीमतें देख सकते हैं और अपना प्लान प्रबंधित कर सकते हैं।',
        'आजीवन पहुँच',
        '{date} को समाप्त',
        '{date} को नवीनीकृत',
        'Google Play के माध्यम से बिल किया जाता है \u2014 सटीक राशि के लिए अपनी सदस्यताएँ देखें।',
        'App Store के माध्यम से बिल किया जाता है \u2014 सटीक राशि के लिए सेटिंग्स देखें।',
    ],
    'ur': [
        'آپ اپنے اکاؤنٹ میں بلنگ اور سبسکرپشن سے کسی بھی وقت موجودہ قیمتیں دیکھ سکتے ہیں اور اپنا پلان منظم کر سکتے ہیں۔',
        'تاحیات رسائی',
        '{date} کو ختم',
        '{date} کو تجدید',
        'Google Play کے ذریعے بل کیا جاتا ہے \u2014 درست رقم کے لیے اپنی سبسکرپشنز دیکھیں۔',
        'App Store کے ذریعے بل کیا جاتا ہے \u2014 درست رقم کے لیے ترتیبات دیکھیں۔',
    ],
    'bn': [
        'আপনি আপনার অ্যাকাউন্টের বিলিং এবং সদস্যতা থেকে যেকোনো সময় বর্তমান মূল্য দেখতে এবং আপনার প্ল্যান পরিচালনা করতে পারেন।',
        'আজীবন অ্যাক্সেস',
        '{date} তারিখে শেষ',
        '{date} তারিখে নবায়ন',
        'Google Play-এর মাধ্যমে বিল করা হয় \u2014 সঠিক পরিমাণের জন্য আপনার সদস্যতাগুলো দেখুন।',
        'App Store-এর মাধ্যমে বিল করা হয় \u2014 সঠিক পরিমাণের জন্য সেটিংস দেখুন।',
    ],
    'fa': [
        'می\u200cتوانید در هر زمان از بخش «صورتحساب و اشتراک» در حساب خود، قیمت\u200cهای فعلی را ببینید و طرح خود را مدیریت کنید.',
        'دسترسی مادام\u200cالعمر',
        'پایان: {date}',
        'تمدید: {date}',
        'از طریق Google Play صورتحساب می\u200cشود \u2014 برای مبلغ دقیق، اشتراک\u200cهای خود را ببینید.',
        'از طریق App Store صورتحساب می\u200cشود \u2014 برای مبلغ دقیق، تنظیمات را ببینید.',
    ],
}

REMOVE = ['faqMonthlyVsLifetimeA', 'refundInstantCancel']

for lang in sorted(os.listdir(PACKS)):
    if not lang.endswith('.json'):
        continue
    code = lang[:-5]
    path = os.path.join(PACKS, lang)
    with open(path, 'rb') as f:
        raw = f.read()
    data = json.loads(raw.decode('utf8'))
    ui = data['ui']
    changed = False
    if code in T:
        for k, v in zip(KEYS, T[code]):
            if ui.get(k) != v:
                ui[k] = v
                changed = True
    for k in REMOVE:
        if k in ui:
            del ui[k]
            changed = True
    if changed:
        out = json.dumps(data, ensure_ascii=False, separators=(',', ':'))
        with open(path, 'wb') as f:
            f.write(out.encode('utf8'))
        print('updated', code)

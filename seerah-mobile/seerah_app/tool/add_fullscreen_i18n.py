# -*- coding: utf-8 -*-
"""Adds the 'fullscreen' / 'exitFullscreen' video-control labels in all
15 languages (en/ar/fr live in lib/l10n/app_strings.dart, the rest in the
assets/i18n packs). Idempotent; run from seerah_app/."""
import json

FS = {
 'en': 'Fullscreen', 'ar': 'ملء الشاشة', 'fr': 'Plein écran',
 'id': 'Layar penuh', 'ms': 'Skrin penuh', 'zh': '全屏',
 'ru': 'Полноэкранный режим', 'sw': 'Skrini nzima',
 'es': 'Pantalla completa', 'de': 'Vollbild', 'tr': 'Tam ekran',
 'hi': 'फ़ुल स्क्रीन', 'ur': 'مکمل اسکرین', 'bn': 'পূর্ণ পর্দা',
 'fa': 'تمام‌صفحه',
}
XFS = {
 'en': 'Exit fullscreen', 'ar': 'إنهاء ملء الشاشة', 'fr': 'Quitter le plein écran',
 'id': 'Keluar dari layar penuh', 'ms': 'Keluar skrin penuh', 'zh': '退出全屏',
 'ru': 'Выйти из полноэкранного режима', 'sw': 'Toka kwenye skrini nzima',
 'es': 'Salir de pantalla completa', 'de': 'Vollbild beenden',
 'tr': 'Tam ekrandan çık', 'hi': 'फ़ुल स्क्रीन से बाहर निकलें',
 'ur': 'مکمل اسکرین سے باہر نکلیں', 'bn': 'পূর্ণ পর্দা থেকে বের হন',
 'fa': 'خروج از حالت تمام‌صفحه',
}

for lang in FS:
    if lang in ('en', 'ar', 'fr'):
        continue
    p = 'assets/i18n/%s.json' % lang
    d = json.load(open(p, encoding='utf-8'))
    d['ui']['fullscreen'] = FS[lang]
    d['ui']['exitFullscreen'] = XFS[lang]
    open(p, 'w', encoding='utf-8', newline='').write(
        json.dumps(d, ensure_ascii=False, separators=(',', ':')))

p = 'lib/l10n/app_strings.dart'
s = open(p, encoding='utf-8', newline='').read()
nl = '\r\n' if '\r\n' in s else '\n'
s = s.replace('\r\n', '\n')
if "'exitFullscreen'" not in s:
    anchor = "  'forward15': {"
    assert anchor in s
    new = ("  'fullscreen': {\n    'en': '%s',\n    'ar': '%s',\n    'fr': '%s',\n  },\n"
           "  'exitFullscreen': {\n    'en': '%s',\n    'ar': '%s',\n    'fr': '%s',\n  },\n") % (
        FS['en'], FS['ar'], FS['fr'], XFS['en'], XFS['ar'], XFS['fr'])
    s = s.replace(anchor, new + anchor, 1)
open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', nl))

p = 'lib/features/course/widgets/video_tab.dart'
s = open(p, encoding='utf-8', newline='').read()
nl = '\r\n' if '\r\n' in s else '\n'
s = s.replace('\r\n', '\n')
old = "tooltip: chewie.isFullScreen\n                              ? 'Exit fullscreen'\n                              : 'Fullscreen',"
if old in s:
    s = s.replace(old, "tooltip: t(\n                            ProviderScope.containerOf(context).read(courseLangProvider),\n                            chewie.isFullScreen ? 'exitFullscreen' : 'fullscreen',\n                          ),")
else:
    print('video_tab tooltip text not found (already patched or reformatted)')
open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', nl))
print('ok')


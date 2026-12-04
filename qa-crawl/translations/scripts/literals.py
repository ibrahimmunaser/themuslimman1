# -*- coding: utf-8 -*-
"""Step 4: hardcoded user-visible English literals in lib/.

For every string literal outside lib/l10n it records the call context (callee +
named argument), whether the file gets automatic lookup (material `hide Text` +
localized_text.dart), and whether translateSalah() would translate the literal
(exact hit in _p / morePhrases / extraPhrases / notifPhrases or a dynamic regex).
Writes work/literals.json and work/literals_untranslated.txt
"""
import glob
import io
import json
import os
import re
from collections import defaultdict, Counter

from dartlit import APP, OUT, read, tokenize
from units import load

data = load()
LIB = os.path.join(APP, 'lib')
rel = lambda p: os.path.relpath(p, APP).replace('\\', '/')

TABLE = set()
for name in ('_p', 'morePhrases', 'extraPhrases'):
    TABLE |= set(data['salah_tables'][name]['entries'])
NOTIF = set(data['salah_tables']['notifPhrases']['entries'])
PHRASES = set()
for l, p in data['packs'].items():
    PHRASES |= set(p['phrases'])
APP_EN = defaultdict(list)
for k, e in data['app_strings'].items():
    if e['values'].get('en'):
        APP_EN[e['values']['en']].append(k)

DYN = [
    r'^(FAJR|DHUHR|ASR|MAGHRIB|ISHA)$',
    r'^in [\dhms ]+$',
    r'^Did you complete (\w+)\?$',
    r'^(\d+) km to the Kaaba, Makkah$',
    r'^Qibla is (\d+)° (\w+) of true North$',
    r'^(\d{1,2}:\d{2}) (AM|PM)$',
    r'^(\d+) (.+) (\d+) AH  •  (\w{3}), (\w{3}) (\d+)$',
    r'^(\w+) • (\w{3}), (\w{3}) (\d+) • (\d{1,2}:\d{2} (?:AM|PM))$',
    r'^(\d+(?:\.\d+)?)([KM])$',
    r'^(\d+(?:\.\d+)?)([hm])$',
    r'^(\d+) minutes$',
    r'^Version (.+)$',
    r'^(\d+) apps?(?:/categories)? guarded$',
    r'^Guarding (\d+) apps?\.$',
    r'^(\d+) selected — quick pick still replaces the list$',
    r'^We will remind you again in (\d+) minutes, in shaa Allah\.$',
    r"^Take a moment to make du'a for (.+)\.$",
    r'^(.+) — used when a prayer is set to adhan$',
    r'^(\d+) min before (.+)$',
    r'^On — (\d+) (?:person|people)$',
    r'^(\w+) has entered$',
    r'^Return for (\w+)\.$',
    r'^(\w+) time is still open\.$',
    r'^(.+?) devices may silence scheduled reminders to save battery\. Look for .Battery. or .Background activity. in this app.s system settings and remove restrictions\.$',
    r'^Alarm permission: (.+)$',
    r'^No offline match for "(.*)"\.$',
    r'^(.+) will stay closed until you answer or decline\.$',
    r'^e\.g\. (.+)$',
    r'^[NESW]{1,3}$',
    r'^O Allah, bless my ([a-z]+) with good health, a long life filled with goodness, and peace in (her|his) heart\.',
]
DYN = [re.compile(x, re.S) for x in DYN]


def would_translate(text):
    if text in TABLE:
        return 'table'
    if text in NOTIF:
        return 'notif-table'
    for rx in DYN:
        if rx.search(text):
            return 'dynamic'
    return None


INTERP = re.compile(r'\$\{[^}]*\}|\$[A-Za-z_][A-Za-z0-9_]*')


def probe(text):
    """For interpolated strings try representative substitutions."""
    if not INTERP.search(text):
        return would_translate(text)
    for sub in ('7', 'Fajr', 'NE', '6:33 PM'):
        r = would_translate(INTERP.sub(sub, text))
        if r:
            return r + '(interpolated)'
    return None


NOISE_CALLEES = set('''debugPrint print log AppLog DiagnosticsLog assert Key ValueKey GlobalKey RegExp Uri parse startsWith endsWith
contains getString setString getBool setBool getInt setInt remove jsonDecode MethodChannel invokeMethod EventChannel replaceAll
replaceFirst split indexOf go push pushNamed pushReplacement GoRoute containsKey fromJson getStringList setStringList StateError
ArgumentError UnimplementedError FormatException UnsupportedError addBreadcrumb captureException captureMessage setTag setExtra
Breadcrumb SentryEvent resolve Locale DateFormat NumberFormat AssetImage asset load loadString File Directory join
ProductDetails queryProductDetails launchUrl canLaunchUrl hasMatch firstMatch allMatches matchAsPrefix compareTo
AndroidNotificationChannelGroup tz getLocation lookupMimeType Platform LogicalKeyboardKey debugLabel Duration Tween
AndroidInitializationSettings d i w e info warn warning error fine record report reportError logEvent track registerAdapter'''.split())
NOISE_NAMED = set('''key name package fontFamily debugLabel restorationId tag heroTag path scheme host query id channelId
groupKey payload sound icon largeIcon category threadIdentifier identifier method url uri asset fontPackage semanticIdentifier
locale lang code type kind action value initialLocation fragment data route routeName productId sku entitlement event'''.split())
UI_NAMED = set('''label labelText hintText helperText errorText tooltip title subtitle semanticLabel semanticsLabel message
content text description body header placeholder buttonText confirmText cancelText confirmLabel cancelLabel caption heading
headline hint counterText prefixText suffixText emptyText emptyMessage actionLabel leadingText trailingText barrierLabel
channelName channelDescription summaryText bigText contentTitle ticker subText question answer note footer primaryLabel
secondaryLabel badge displayName titleText bodyText'''.split())
UI_CALLEES = set('''Text SelectableText Tooltip SnackBar AlertDialog Tab Chip InputDecoration TextSpan AutoSizeText RichText
BottomNavigationBarItem NavigationDestination ListTile ElevatedButton TextButton OutlinedButton showSnack _snack _showSnack
_toast showToast _showError _showMessage Semantics Exception'''.split())


def looks_prose(s):
    t = INTERP.sub('X', s).strip()
    if len(t) < 2:
        return False
    if not re.search(r'[A-Za-z]{2}', t):
        return False
    if re.match(r'^[a-z][A-Za-z0-9_]*$', t):                 # identifier / key
        return False
    if re.match(r'^[A-Z0-9_]+$', t) and len(t) > 12:           # CONSTANT
        return False
    if re.match(r'^(https?:|package:|dart:|assets/|/|\.\./|\./|[a-z]+://)', t) or re.search(r'\.(dart|png|jpg|json|mp3|ttf|svg|html?|gz|webp|tsv|gzdat|otf|m4a|wav|caf)$', t):
        return False
    if re.match(r'^[\w\-.]+@[\w\-.]+$', t) or re.match(r'^[a-z0-9_.\-/:]+$', t):   # ids, routes, channels
        return False
    if re.match(r'^[A-Za-z]+(?:[A-Z][a-z]+)+$', t) and ' ' not in t and not t[0].isupper():
        return False
    return True


rows = []
files = sorted(glob.glob(os.path.join(LIB, '**', '*.dart'), recursive=True))
for p in files:
    r = rel(p)
    if r.startswith('lib/l10n/'):
        continue
    src = read(p)
    hide = bool(re.search(r"import 'package:flutter/material\.dart'\s+hide\s+[^;]*\bText\b", src))
    auto = hide and 'localized_text.dart' in src
    toks = tokenize(src)
    stack = []      # [callee, named]
    i = 0
    n = len(toks)
    while i < n:
        t = toks[i]
        if t.kind == 'p' and t.val in '([{':
            callee = ''
            if t.val == '(' and i > 0 and toks[i - 1].kind == 'id':
                callee = toks[i - 1].val
                if i > 2 and toks[i - 2].kind == 'p' and toks[i - 2].val == '.' and toks[i - 3].kind == 'id':
                    callee = toks[i - 3].val + '.' + callee
            stack.append([callee if t.val == '(' else t.val, ''])
        elif t.kind == 'p' and t.val in ')]}':
            if stack:
                stack.pop()
        elif t.kind == 'p' and t.val == ',':
            if stack:
                stack[-1][1] = ''
        elif t.kind == 'id' and i + 1 < n and toks[i + 1].kind == 'p' and toks[i + 1].val == ':' and stack and not (i > 0 and toks[i - 1].kind == 'p' and toks[i - 1].val == '?'):
            stack[-1][1] = t.val
        elif t.kind == 'str':
            # merge adjacent literals
            parts = [t.val]
            j = i + 1
            interp = t.interp
            while j < n and toks[j].kind == 'str':
                parts.append(toks[j].val)
                interp = interp or toks[j].interp
                j += 1
            text = ''.join(parts)
            # statement-level noise: import/export/part/case
            k = i - 1
            head = toks[k].val if k >= 0 else ''
            is_import = False
            kk = i - 1
            while kk >= 0 and kk > i - 4:
                if toks[kk].kind == 'id' and toks[kk].val in ('import', 'export', 'part', 'library', 'case'):
                    is_import = True
                kk -= 1
            callees = [s[0] for s in stack if s[0] not in '[{' and s[0]]
            callee = callees[-1] if callees else ''
            named = stack[-1][1] if stack else ''
            short = callee.split('.')[-1]
            noise = is_import or short in NOISE_CALLEES or callee.split('.')[0] in ('AppLog', 'DiagnosticsLog', 'Sentry', 'prefs', '_prefs', 'debugPrint') \
                or named in NOISE_NAMED or any(c.split('.')[-1] in ('debugPrint', 'print', 'log', 'assert', 'RegExp', 'captureException', 'record') or c.split('.')[0] in ('AppLog', 'DiagnosticsLog') for c in callees)
            # map key / index / comparison?
            nxt = toks[j] if j < n else None
            prv = toks[i - 1] if i > 0 else None
            if nxt is not None and nxt.kind == 'p' and nxt.val == ':' and stack and stack[-1][0] == '{':
                noise = True                                   # map key
            if prv is not None and prv.kind == 'p' and prv.val in ('[', '==', '!='):
                if prv.val != '[' or (nxt is not None and nxt.kind == 'p' and nxt.val == ']' and i > 1 and toks[i - 2].kind in ('id',) ):
                    noise = True                               # x['key'] or == 'value'
            if nxt is not None and nxt.kind == 'p' and nxt.val in ('==', '!='):
                noise = True
            wrapped = any(c.split('.')[-1] in ('sl', 'translateSalah', 'translateNotifDynamic', 'translateSalahDynamic', '_tr', 'tr', '_l', 'loc', 'CoursePacks.phrase', 'phrase', 'locField') for c in callees)
            in_text = any(c == 'Text' or c.endswith('.Text') for c in callees[-3:])
            ui = short in UI_CALLEES or named in UI_NAMED or in_text
            if not noise and looks_prose(text):
                tr = probe(text)
                rows.append({'file': r, 'line': t.line, 'text': text, 'interp': interp, 'callee': callee, 'named': named,
                             'callees': callees[-4:], 'auto_file': auto, 'in_Text': in_text, 'wrapped_call': wrapped, 'ui_ctx': ui,
                             'translate': tr, 'in_phrase_pack': text in PHRASES, 'app_string_keys': APP_EN.get(text, [])})
            i = j
            continue
        i += 1

with io.open(os.path.join(OUT, 'work', 'literals.json'), 'w', encoding='utf-8') as f:
    json.dump(rows, f, ensure_ascii=False, indent=0)

# classification
def verdict(x):
    if x['translate'] and ((x['auto_file'] and x['in_Text']) or x['wrapped_call']):
        return 'TRANSLATED'
    if x['translate']:
        return 'IN-TABLE-BUT-CHECK-CALLSITE'      # table has it; literal not directly inside a wrapped Text / sl()
    if x['in_phrase_pack'] and x['wrapped_call']:
        return 'TRANSLATED(pack)'
    return 'NOT-IN-TABLE'


for x in rows:
    x['verdict'] = verdict(x)
c = Counter((x['verdict'], x['ui_ctx']) for x in rows)
with io.open(os.path.join(OUT, 'work', 'literals_summary.txt'), 'w', encoding='utf-8') as f:
    f.write('literal candidates: %d\n' % len(rows))
    for k, v in sorted(c.items(), key=lambda kv: -kv[1]):
        f.write('  %-32s ui_ctx=%-5s %d\n' % (k[0], k[1], v))
    f.write('\nper file NOT-IN-TABLE:\n')
    pf = Counter(x['file'] for x in rows if x['verdict'] == 'NOT-IN-TABLE')
    for k, v in pf.most_common():
        f.write('  %4d %s\n' % (v, k))
for name, pred in (('literals_untranslated.txt', lambda x: x['verdict'] == 'NOT-IN-TABLE'),
                   ('literals_check_callsite.txt', lambda x: x['verdict'] == 'IN-TABLE-BUT-CHECK-CALLSITE')):
    with io.open(os.path.join(OUT, 'work', name), 'w', encoding='utf-8') as f:
        cur = None
        for x in rows:
            if not pred(x):
                continue
            if x['file'] != cur:
                cur = x['file']
                f.write('\n### %s  [%s]\n' % (cur, 'auto Text' if x['auto_file'] else 'PLAIN Text'))
            f.write('%5d %s%s %-28s | %s\n' % (x['line'], 'T' if x['in_Text'] else ('u' if x['ui_ctx'] else ' '), '$' if x['interp'] else ' ',
                                              ('%s%s' % (x['callee'][-20:], (':' + x['named']) if x['named'] else ''))[:28], x['text'][:150].replace('\n', '\\n')))
with io.open(os.path.join(OUT, 'work', 'literals.json'), 'w', encoding='utf-8') as f:
    json.dump(rows, f, ensure_ascii=False, indent=0)
print(len(rows), c)

"""Lists every user-facing English string literal in the Salah feature.

Output: build/salah_strings.json, a list of
  {file, line, context, text, interpolated}

A literal counts as user-facing when it is passed to Text(), a label-like
named argument (title, subtitle, label, tooltip, hintText, labelText,
content, semanticLabel, message, body), to sl(context, ...) or t(...), or
when it is a field of AppStrings / an enum display label. Adjacent literals
('a' 'b') are joined the way Dart joins them.

Run from the project root:  python tool/extract_salah_strings.py
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCOPE_DIRS = ['lib/features/salah']
SKIP_FILES = {
    'full_quran_screen.dart', 'juz_reader_screen.dart', 'surah_reader_screen.dart',
    'quran_hub_screen.dart', 'debug_prayer_screen.dart', 'diagnostics_screen.dart',
    'dua_card_screen.dart', 'dua_reminders_screen.dart', 'tafsir_service.dart',
    'tafsir_translator.dart', 'quran_api_service.dart', 'quran_progress_service.dart',
    'quran_fonts.dart', 'quran_l10n.dart', 'quran_models.dart', 'quran_section.dart',
    'dua.dart', 'dua_animations.dart', 'dua_ameen_heart.dart', 'dua_reading_notes.dart',
    'go_to_ayah_dialog.dart', 'city_database.dart', 'guard_main.dart',
    'diagnostics_log.dart', 'app_config.dart',
}

CTX = re.compile(
    r'(?:\bText\(|\bText\.rich\(|\bsl\([^,()]+,\s*|\bt\([^,()]+,\s*|'
    r'\b(?:title|subtitle|label|tooltip|hintText|labelText|content|message|'
    r'body|semanticLabel|semanticsLabel|helperText|errorText|text|summary|'
    r'displayName|description)\s*:\s*(?:const\s+)?(?:Text\()?\s*)$'
)


CTX_ANY = re.compile(CTX.pattern[:-1])  # CTX without the end anchor


def tokens(src):
    """Yield (start, end, value, interpolated) for each string literal."""
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if src.startswith('//', i):
            j = src.find('\n', i)
            i = n if j < 0 else j
            continue
        if src.startswith('/*', i):
            j = src.find('*/', i + 2)
            i = n if j < 0 else j + 2
            continue
        raw = False
        k = i
        if c == 'r' and i + 1 < n and src[i + 1] in '\'"':
            raw = True
            k = i + 1
            c = src[k]
        if c in '\'"':
            # Prevent matching identifiers that end in r (e.g. `for'`).
            if raw and i > 0 and (src[i - 1].isalnum() or src[i - 1] == '_'):
                i += 1
                continue
            q = c
            triple = src.startswith(q * 3, k)
            delim = q * 3 if triple else q
            j = k + len(delim)
            out = []
            interp = False
            while j < n:
                if src.startswith(delim, j):
                    j += len(delim)
                    break
                ch = src[j]
                if not raw and ch == '\\' and j + 1 < n:
                    nxt = src[j + 1]
                    if nxt == 'u':
                        if src[j + 2:j + 3] == '{':
                            end = src.index('}', j)
                            out.append(chr(int(src[j + 3:end], 16)))
                            j = end + 1
                        else:
                            out.append(chr(int(src[j + 2:j + 6], 16)))
                            j += 6
                        continue
                    out.append({'n': '\n', 't': '\t'}.get(nxt, nxt))
                    j += 2
                    continue
                if not raw and ch == '$':
                    interp = True
                    if src[j + 1:j + 2] == '{':
                        depth = 1
                        j += 2
                        while j < n and depth:
                            if src[j] == '{':
                                depth += 1
                            elif src[j] == '}':
                                depth -= 1
                            j += 1
                        out.append('{}')
                        continue
                    m = re.match(r'\$[A-Za-z_]\w*', src[j:])
                    if m:
                        out.append('{}')
                        j += len(m.group(0))
                        continue
                out.append(ch)
                j += 1
            yield (i, j, ''.join(out), interp)
            i = j
            continue
        i += 1


def group_literals(src):
    """Join adjacent literals separated only by whitespace."""
    toks = list(tokens(src))
    groups = []
    for t in toks:
        if groups:
            prev = groups[-1]
            between = src[prev['end']:t[0]]
            if between.strip() == '':
                prev['text'] += t[2]
                prev['end'] = t[1]
                prev['interp'] = prev['interp'] or t[3]
                continue
        groups.append({'start': t[0], 'end': t[1], 'text': t[2], 'interp': t[3]})
    return groups


def main():
    found = []
    used_members = set()
    for dp, _, files in os.walk(os.path.join(ROOT, 'lib/features/salah')):
        for f in files:
            if f.endswith('.dart') and f not in SKIP_FILES:
                used_members.update(re.findall(
                    r'AppStrings\.(\w+)',
                    open(os.path.join(dp, f), encoding='utf-8').read()))
    for d in SCOPE_DIRS:
        for dp, _, files in os.walk(os.path.join(ROOT, d)):
            for f in files:
                if not f.endswith('.dart') or f in SKIP_FILES:
                    continue
                path = os.path.join(dp, f)
                src = open(path, encoding='utf-8').read()
                rel = os.path.relpath(path, ROOT).replace('\\', '/')
                in_app_strings = f in ('app_strings.dart', 'prayer_alert_mode.dart', 'prayer_settings.dart', 'salah_prayer.dart', 'athan_sound_picker.dart')
                for g in group_literals(src):
                    before = src[max(0, g['start'] - 80):g['start']]
                    m = CTX.search(before)
                    if not m and re.search(r'[?:]\s*$', before):
                        # A ternary branch: `subtitle: Text(ok ? 'A' : 'B')`.
                        # The branch is user-facing when a Text(/subtitle:/
                        # title: ... opener sits shortly before the condition.
                        back = src[max(0, g['start'] - 400):g['start']]
                        m = CTX_ANY.search(back)
                    text = g['text']
                    if not m and not in_app_strings:
                        continue
                    if not re.search(r'[A-Za-z]{2}', text):
                        continue
                    if text.startswith(('package:', 'assets/', 'http', 'dart:')):
                        continue
                    if re.fullmatch(r'[a-z][A-Za-z0-9_.]*', text) and ' ' not in text:
                        # identifier-looking keys (translation keys, ids)
                        continue
                    if re.search(r'\b(?:import|export|part)\s+$', before):
                        continue
                    member = None
                    if f == 'app_strings.dart':
                        mm = list(re.finditer(
                            r'static\s+(?:const\s+)?[\w<>?,\s]+?\s(\w+)\s*(?:=|\(|=>|\{)',
                            src[:g['start']]))
                        member = mm[-1].group(1) if mm else None
                        if member and member not in used_members:
                            continue
                    line = src.count('\n', 0, g['start']) + 1
                    found.append({
                        'member': member,
                        'file': rel,
                        'line': line,
                        'context': (m.group(0).strip() if m else 'AppStrings'),
                        'text': text,
                        'interpolated': g['interp'],
                    })
    out = os.path.join(ROOT, 'build')
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, 'salah_strings.json'), 'w', encoding='utf-8') as fh:
        json.dump(found, fh, ensure_ascii=False, indent=1)
    print(f'{len(found)} literals from {len({x["file"] for x in found})} files')


if __name__ == '__main__':
    sys.exit(main())

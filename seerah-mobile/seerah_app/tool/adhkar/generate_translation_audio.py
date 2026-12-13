"""Generates the spoken translation of every Morning adhkar part, in the 14
non-Arabic app languages, with ElevenLabs.

Source text:  part.translations in tool/adhkar/morning_adhkar.json
Output:       assets/audio/adhkar/<lang>/<part id>.mp3
Manifest:     tool/adhkar/translation_audio_manifest.json

The Arabic recitation is made by generate_adhkar_audio.py and is not touched.
The API key is read from ELEVENLABS_API_KEY and never written anywhere.

Run from the app root:
  python tool/adhkar/generate_translation_audio.py gen [--langs id,fr]
         [--only id,id] [--force] [--voice VOICE_ID] [--out DIR]
  python tool/adhkar/generate_translation_audio.py verify [--langs ..]
"""
import argparse
import difflib
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import generate_adhkar_audio as base  # noqa: E402

ROOT = base.ROOT
APP = base.APP
SOURCE = base.SOURCE
MANIFEST = os.path.join(ROOT, 'translation_audio_manifest.json')
OUT_DIR = base.OUT_DIR

LANGS = ['en', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr',
         'hi', 'ur', 'bn', 'fa']

# eleven_multilingual_v2 covers these; the rest need eleven_v3.
V2 = {'en', 'fr', 'id', 'ms', 'zh', 'ru', 'es', 'de', 'tr', 'hi'}
MODEL_V2 = 'eleven_multilingual_v2'
MODEL_V3 = 'eleven_v3'

# ISO 639-3 codes for speech-to-text verification.
STT = {'en': 'eng', 'fr': 'fra', 'id': 'ind', 'ms': 'msa', 'zh': 'zho',
       'ru': 'rus', 'sw': 'swa', 'es': 'spa', 'de': 'deu', 'tr': 'tur',
       'hi': 'hin', 'ur': 'urd', 'bn': 'ben', 'fa': 'fas'}


def model_for(lang):
    return MODEL_V2 if lang in V2 else MODEL_V3


def spoken(text):
    t = text.replace('\u00ab', '').replace('\u00bb', '')
    return re.sub(r'\s+', ' ', t).strip()


def tts(text, lang, voice, speed):
    model = model_for(lang)
    if model == MODEL_V3:
        settings = {'stability': 0.5}
    else:
        settings = {
            'stability': 0.6,
            'similarity_boost': 0.8,
            'style': 0.0,
            'speed': speed,
            'use_speaker_boost': True,
        }
    body = {
        'text': text,
        'model_id': model,
        'voice_settings': settings,
    }
    if model == MODEL_V2:
        body['language_code'] = lang
    req = urllib.request.Request(
        'https://api.elevenlabs.io/v1/text-to-speech/%s?output_format=%s'
        % (voice, base.OUTPUT_FORMAT),
        data=json.dumps(body).encode('utf8'),
        headers={
            'xi-api-key': base.key(),
            'Content-Type': 'application/json',
            'Accept': 'audio/mpeg',
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            return r.read()
    except urllib.error.HTTPError as e:
        sys.exit('TTS failed (%s) %s: %s' % (lang, e.code, e.read()[:300]))


def load_parts():
    with open(SOURCE, encoding='utf8') as f:
        data = json.load(f)
    return [p for item in data['items'] for p in item['parts']]


def pick(args):
    langs = args.langs.split(',') if args.langs else LANGS
    for lang in langs:
        if lang not in LANGS:
            sys.exit('unknown language ' + lang)
    only = set(args.only.split(',')) if args.only else None
    return langs, only


def cmd_gen(args):
    langs, only = pick(args)
    out = args.out or OUT_DIR
    manifest = {}
    if os.path.exists(MANIFEST) and not args.out:
        with open(MANIFEST, encoding='utf8') as f:
            manifest = json.load(f)
    chars = 0
    parts = load_parts()
    for lang in langs:
        folder = os.path.join(out, lang)
        os.makedirs(folder, exist_ok=True)
        for part in parts:
            pid = part['id']
            if only and pid not in only:
                continue
            text = spoken(part['translations'][lang])
            path = os.path.join(folder, pid + '.mp3')
            key = '%s/%s' % (lang, pid)
            prior = manifest.get(key, {})
            same = (
                prior.get('text') == text
                and prior.get('voice') == args.voice
                and prior.get('model') == model_for(lang)
            )
            if os.path.exists(path) and same and not args.force:
                continue
            audio = tts(text, lang, args.voice, args.speed)
            with open(path, 'wb') as f:
                f.write(audio)
            chars += len(text)
            print('wrote', key, len(audio), 'bytes', len(text), 'chars',
                  flush=True)
            if not args.out:
                manifest[key] = {
                    'file': 'assets/audio/adhkar/%s/%s.mp3' % (lang, pid),
                    'text': text,
                    'voice': args.voice,
                    'model': model_for(lang),
                }
                with open(MANIFEST, 'w', encoding='utf8', newline='\n') as f:
                    json.dump(manifest, f, ensure_ascii=False, indent=2)
                    f.write('\n')
    print('characters sent:', chars)
    if chars and not args.out:
        for lang in langs:
            subprocess.run(
                [sys.executable, os.path.join(ROOT, 'normalize_adhkar_audio.py'),
                 '--dir', os.path.join(out, lang), '--bitrate', '64k'],
                check=True,
            )


def stt(path, lang):
    import uuid
    boundary = uuid.uuid4().hex
    with open(path, 'rb') as f:
        audio = f.read()
    chunks = []
    for k, v in {'model_id': 'scribe_v1', 'language_code': STT[lang]}.items():
        chunks.append(
            ('--%s\r\nContent-Disposition: form-data; name="%s"\r\n\r\n%s\r\n'
             % (boundary, k, v)).encode()
        )
    chunks.append(
        ('--%s\r\nContent-Disposition: form-data; name="file"; '
         'filename="a.mp3"\r\nContent-Type: audio/mpeg\r\n\r\n' % boundary).encode()
    )
    chunks.append(audio)
    chunks.append(('\r\n--%s--\r\n' % boundary).encode())
    req = urllib.request.Request(
        'https://api.elevenlabs.io/v1/speech-to-text',
        data=b''.join(chunks),
        headers={
            'xi-api-key': base.key(),
            'Content-Type': 'multipart/form-data; boundary=%s' % boundary,
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            return json.load(r).get('text', '')
    except urllib.error.HTTPError as e:
        return 'STT_ERROR %s %s' % (e.code, e.read()[:200])


def norm(s):
    s = re.sub(r'[^\w\s]', ' ', s.lower())
    return re.sub(r'\s+', ' ', s).strip()


def cmd_verify(args):
    langs, only = pick(args)
    folder = args.dir or OUT_DIR
    worst = 1.0
    for lang in langs:
        for part in load_parts():
            pid = part['id']
            if only and pid not in only:
                continue
            path = os.path.join(folder, lang, pid + '.mp3')
            if not os.path.exists(path):
                print('MISSING', lang, pid)
                continue
            want = norm(spoken(part['translations'][lang]))
            heard = norm(stt(path, lang))
            ratio = difflib.SequenceMatcher(None, want, heard).ratio()
            worst = min(worst, ratio)
            print('%s %.2f %s/%s' % ('ok ' if ratio >= 0.8 else 'LOW', ratio,
                                     lang, pid), flush=True)
            if ratio < 0.8:
                print('   want:', want[:160])
                print('   heard:', heard[:160])
    print('worst match: %.2f' % worst)


def main():
    global SOURCE
    p = argparse.ArgumentParser()
    p.add_argument('--source')
    sub = p.add_subparsers(dest='cmd', required=True)
    g = sub.add_parser('gen')
    g.add_argument('--langs')
    g.add_argument('--only')
    g.add_argument('--force', action='store_true')
    g.add_argument('--voice', default=base.DEFAULT_VOICE)
    g.add_argument('--speed', type=float, default=0.95)
    g.add_argument('--out')
    v = sub.add_parser('verify')
    v.add_argument('--langs')
    v.add_argument('--only')
    v.add_argument('--dir')
    args = p.parse_args()
    if args.source:
        SOURCE = os.path.join(ROOT, args.source)
    if args.cmd == 'gen':
        cmd_gen(args)
    else:
        cmd_verify(args)


if __name__ == '__main__':
    main()

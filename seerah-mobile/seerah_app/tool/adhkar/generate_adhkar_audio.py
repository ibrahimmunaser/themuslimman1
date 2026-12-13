"""Generates the Arabic-only audio for the Morning adhkar screen with ElevenLabs.

Source text:  tool/adhkar/morning_adhkar.json
Output:       assets/audio/adhkar/<part id>.mp3
Manifest:     tool/adhkar/audio_manifest.json  (the exact text each clip speaks,
              the voice and the model; a test compares it with the app's text)

The API key is read from the ELEVENLABS_API_KEY environment variable and is
never written anywhere.

Run from the app root:
  python tool/adhkar/generate_adhkar_audio.py gen [--only id,id] [--force]
         [--voice VOICE_ID] [--model MODEL] [--speed 0.9] [--out DIR]
  python tool/adhkar/generate_adhkar_audio.py verify [--dir DIR]
"""
import argparse
import difflib
import json
import os
import re
import sys
import urllib.error
import urllib.request
import uuid

ROOT = os.path.dirname(os.path.abspath(__file__))
APP = os.path.abspath(os.path.join(ROOT, '..', '..'))
SOURCE = os.path.join(ROOT, 'morning_adhkar.json')
MANIFEST = os.path.join(ROOT, 'audio_manifest.json')
OUT_DIR = os.path.join(APP, 'assets', 'audio', 'adhkar')

# Ashraf, "Calm Documentary Narrator": Modern Standard Arabic, male.
DEFAULT_VOICE = 't8atLZaWuCcW6gENDwwa'
DEFAULT_MODEL = 'eleven_multilingual_v2'
OUTPUT_FORMAT = 'mp3_44100_64'

WAQF_MARKS = re.compile('[\u06d6-\u06dc]')
HARAKAT = re.compile('[\u064b-\u065f\u0670\u06d6-\u06ed\u0640]')


def key():
    k = os.environ.get('ELEVENLABS_API_KEY')
    if not k:
        sys.exit('ELEVENLABS_API_KEY is not set')
    return k


def speech_text(arabic):
    """What the voice is asked to say. The displayed text is unchanged."""
    t = arabic.replace('\ufdfa', 'صلى الله عليه وسلم')  # ﷺ
    t = t.replace('\u0671', '\u0627')  # alef wasla is read as an alef
    # Small waw, small yeh and the iqlab mark are not extra words.
    t = re.sub('[\u06e1\u06e2\u06e5\u06e6\u06ed]', '', t)
    t = WAQF_MARKS.sub('', t)  # small waqf signs are not spoken
    # The verse sign and the number inside it are not recited.
    t = re.sub('\u06dd[0-9\u0660-\u0669\u06f0-\u06f9]*', '،', t)
    t = re.sub(r'\s*\n\s*', '. ', t)  # basmala, then the text
    t = re.sub(r'\s+', ' ', t).strip()
    return t


def parts():
    with open(SOURCE, encoding='utf8') as f:
        data = json.load(f)
    for item in data['items']:
        for part in item['parts']:
            yield item, part


def tts(text, voice, model, speed):
    body = {
        'text': text,
        'model_id': model,
        'voice_settings': {
            'stability': 0.7,
            'similarity_boost': 0.8,
            'style': 0.0,
            'speed': speed,
            'use_speaker_boost': True,
        },
    }
    req = urllib.request.Request(
        'https://api.elevenlabs.io/v1/text-to-speech/%s?output_format=%s'
        % (voice, OUTPUT_FORMAT),
        data=json.dumps(body).encode('utf8'),
        headers={
            'xi-api-key': key(),
            'Content-Type': 'application/json',
            'Accept': 'audio/mpeg',
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=180) as r:
            return r.read()
    except urllib.error.HTTPError as e:
        sys.exit('TTS failed %s: %s' % (e.code, e.read()[:300]))


def transcribe(path):
    boundary = uuid.uuid4().hex
    with open(path, 'rb') as f:
        audio = f.read()
    fields = {'model_id': 'scribe_v1', 'language_code': 'ara'}
    chunks = []
    for k, v in fields.items():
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
            'xi-api-key': key(),
            'Content-Type': 'multipart/form-data; boundary=%s' % boundary,
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=180) as r:
            return json.load(r).get('text', '')
    except urllib.error.HTTPError as e:
        return 'STT_ERROR %s %s' % (e.code, e.read()[:200])


def plain(s):
    """Letters only: no marks, no punctuation, alef/yaa/taa-marbuta folded."""
    s = HARAKAT.sub('', s)
    s = s.replace('\ufdfa', 'صلى الله عليه وسلم')
    s = re.sub('[أإآٱ]', 'ا', s)
    s = s.replace('ى', 'ي').replace('ة', 'ه').replace('ؤ', 'و').replace('ئ', 'ي')
    s = re.sub('[^\u0621-\u064a ]', ' ', s)
    return re.sub(r'\s+', ' ', s).strip()


def cmd_gen(args):
    out = args.out or OUT_DIR
    os.makedirs(out, exist_ok=True)
    only = set(args.only.split(',')) if args.only else None
    manifest = {}
    if os.path.exists(MANIFEST) and not args.out:
        with open(MANIFEST, encoding='utf8') as f:
            manifest = json.load(f)
    chars = 0
    for item, part in parts():
        pid = part['id']
        if part.get('quran'):
            continue  # streamed from the Quran section's own CDN instead
        if only and pid not in only:
            continue
        path = os.path.join(out, pid + '.mp3')
        spoken = speech_text(part['arabic'])
        prior = manifest.get(pid, {})
        same = (
            prior.get('spoken') == spoken
            and prior.get('voice') == args.voice
            and prior.get('model') == args.model
            and prior.get('speed') == args.speed
        )
        if os.path.exists(path) and same and not args.force:
            print('keep', pid)
            continue
        audio = tts(spoken, args.voice, args.model, args.speed)
        with open(path, 'wb') as f:
            f.write(audio)
        chars += len(spoken)
        print('wrote', pid, len(audio), 'bytes', len(spoken), 'chars')
        if not args.out:
            manifest[pid] = {
                'file': 'assets/audio/adhkar/%s.mp3' % pid,
                'arabic': part['arabic'],
                'spoken': spoken,
                'voice': args.voice,
                'model': args.model,
                'speed': args.speed,
            }
    if not args.out:
        with open(MANIFEST, 'w', encoding='utf8', newline='\n') as f:
            json.dump(manifest, f, ensure_ascii=False, indent=2)
            f.write('\n')
    print('characters sent:', chars)
    if chars and not args.out:
        # ElevenLabs output is very quiet next to the Quran recitation.
        import subprocess
        subprocess.run(
            [sys.executable, os.path.join(ROOT, 'normalize_adhkar_audio.py')],
            check=True,
        )


def cmd_verify(args):
    folder = args.dir or OUT_DIR
    only = set(args.only.split(',')) if args.only else None
    worst = 1.0
    for item, part in parts():
        pid = part['id']
        if part.get('quran'):
            continue  # streamed from the Quran section's own CDN instead
        if only and pid not in only:
            continue
        path = os.path.join(folder, pid + '.mp3')
        if not os.path.exists(path):
            print('MISSING', pid)
            continue
        heard = plain(transcribe(path))
        want = plain(speech_text(part['arabic']))
        ratio = difflib.SequenceMatcher(None, want, heard).ratio()
        worst = min(worst, ratio)
        flag = 'ok ' if ratio >= 0.9 else 'LOW'
        print('%s %.2f %-22s %d bytes' % (flag, ratio, pid, os.path.getsize(path)))
        if ratio < 0.9:
            print('   want:', want)
            print('   heard:', heard)
    print('worst match: %.2f' % worst)


def main():
    global SOURCE
    p = argparse.ArgumentParser()
    p.add_argument('--source')
    sub = p.add_subparsers(dest='cmd', required=True)
    g = sub.add_parser('gen')
    g.add_argument('--only')
    g.add_argument('--force', action='store_true')
    g.add_argument('--voice', default=DEFAULT_VOICE)
    g.add_argument('--model', default=DEFAULT_MODEL)
    g.add_argument('--speed', type=float, default=0.9)
    g.add_argument('--out')
    v = sub.add_parser('verify')
    v.add_argument('--dir')
    v.add_argument('--only')
    args = p.parse_args()
    if args.source:
        SOURCE = os.path.join(ROOT, args.source)
    if args.cmd == 'gen':
        cmd_gen(args)
    else:
        cmd_verify(args)


if __name__ == '__main__':
    main()

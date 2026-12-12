"""Brings every bundled adhkar clip to the loudness of the Quran recitation.

The Quran items stream Mishary Alafasy from the Quran section's CDN, which
measures about -16 LUFS. The ElevenLabs clips come out near -41 LUFS, so
they were far quieter. This two-pass EBU R128 normalization (ffmpeg
loudnorm, linear, with a true-peak ceiling) raises each one to TARGET_LUFS
without clipping. It is idempotent: a clip already at the target is skipped.

Usage:  python tool/adhkar/normalize_adhkar_audio.py [--dir DIR]
Needs ffmpeg on PATH.
"""

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.abspath(__file__))
APP = os.path.dirname(os.path.dirname(ROOT))
OUT_DIR = os.path.join(APP, 'assets', 'audio', 'adhkar')

TARGET_LUFS = -17.0
TRUE_PEAK = -1.5
LOUDNESS_RANGE = 11
BITRATE = '96k'
TOLERANCE = 1.5  # LU: closer than this to the target counts as done


def run(args):
    return subprocess.run(
        args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True
    ).stdout


def measure(path):
    out = run([
        'ffmpeg', '-hide_banner', '-nostats', '-i', path, '-af',
        'loudnorm=I=%s:TP=%s:LRA=%s:print_format=json'
        % (TARGET_LUFS, TRUE_PEAK, LOUDNESS_RANGE),
        '-f', 'null', '-',
    ])
    block = re.search(r'\{[^{}]*"input_i"[^{}]*\}', out, re.S)
    if not block:
        sys.exit('could not measure %s:\n%s' % (path, out[-400:]))
    return json.loads(block.group(0))


def normalize(path):
    m = measure(path)
    current = float(m['input_i'])
    if abs(current - TARGET_LUFS) <= TOLERANCE:
        print('keep  %-26s %.1f LUFS' % (os.path.basename(path), current))
        return
    needed = TARGET_LUFS - current
    headroom = TRUE_PEAK - float(m['input_tp'])
    if needed > headroom + 0.5:
        # A short clip with one tall peak: plain gain would clip before it
        # got loud enough. Tame the peaks first, then let loudnorm do the rest.
        flt = (
            'acompressor=threshold=0.05:ratio=4:attack=5:release=100,'
            'loudnorm=I=%s:TP=%s:LRA=%s' % (TARGET_LUFS, TRUE_PEAK, LOUDNESS_RANGE)
        )
    else:
        flt = (
            'loudnorm=I=%s:TP=%s:LRA=%s:measured_I=%s:measured_TP=%s:'
            'measured_LRA=%s:measured_thresh=%s:offset=%s:linear=true'
            % (
                TARGET_LUFS, TRUE_PEAK, LOUDNESS_RANGE, m['input_i'],
                m['input_tp'], m['input_lra'], m['input_thresh'],
                m['target_offset'],
            )
        )
    tmp = tempfile.NamedTemporaryFile(suffix='.mp3', delete=False)
    tmp.close()
    out = run([
        'ffmpeg', '-hide_banner', '-nostats', '-y', '-i', path, '-af', flt,
        '-ar', '44100', '-ac', '1', '-c:a', 'libmp3lame', '-b:a', BITRATE,
        tmp.name,
    ])
    if not os.path.getsize(tmp.name):
        os.unlink(tmp.name)
        sys.exit('ffmpeg failed on %s:\n%s' % (path, out[-400:]))
    shutil.move(tmp.name, path)
    after = float(measure(path)['input_i'])
    if after < TARGET_LUFS - TOLERANCE - 1:
        # Very short clips (about two seconds) defeat loudnorm's gating.
        # Fall back to plain gain with a brick-wall limiter.
        gain = TARGET_LUFS - after
        tmp = tempfile.NamedTemporaryFile(suffix='.mp3', delete=False)
        tmp.close()
        run([
            'ffmpeg', '-hide_banner', '-nostats', '-y', '-i', path, '-af',
            'volume=%.1fdB,alimiter=limit=0.84:level=false' % gain,
            '-ar', '44100', '-ac', '1', '-c:a', 'libmp3lame', '-b:a', BITRATE,
            tmp.name,
        ])
        if os.path.getsize(tmp.name):
            shutil.move(tmp.name, path)
            after = float(measure(path)['input_i'])
        else:
            os.unlink(tmp.name)
    print('wrote %-26s %.1f -> %.1f LUFS' % (
        os.path.basename(path), current, after))


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--dir', default=OUT_DIR)
    p.add_argument('--bitrate', default='96k')
    args = p.parse_args()
    global BITRATE
    BITRATE = args.bitrate
    if not shutil.which('ffmpeg'):
        sys.exit('ffmpeg is not on PATH')
    for name in sorted(os.listdir(args.dir)):
        if name.endswith('.mp3'):
            normalize(os.path.join(args.dir, name))


if __name__ == '__main__':
    main()

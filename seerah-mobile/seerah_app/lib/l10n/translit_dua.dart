/// Writes the sound of an Arabic du'a in the reader's own script.
///
/// The source is the Latin spelling with long-vowel marks that every du'a
/// already carries (the Indonesian spelling: ā ī ū, ṣ ḥ ṭ ḍ ẓ, sy dz ts kh
/// gh). That spelling says exactly which vowels are long and which letters
/// are the heavy ones, so it converts cleanly:
///
///  * Hindi  → Devanagari      * Bengali → Bengali script
///  * Russian → Cyrillic        * Chinese → Chinese characters
///  * Turkish, French, German, Spanish → each language's own Latin spelling
///  * Indonesian, Malay → kept as is (they already read it natively)
///  * Arabic, Urdu, Persian → no Latin line (they read the Arabic script)
///  * English, Swahili → the English Latin spelling
library;

import 'course_numbers.dart';

/// Languages that get no transliteration line at all.
bool translitIsHidden(String lang) =>
    lang == 'ar' || lang == 'ur' || lang == 'fa';

/// [latin] is the id-style (or IJMES-style) spelling of the du'a.
String transliterateFor(String lang, String latin) {
  if (latin.isEmpty || translitIsHidden(lang)) return '';
  switch (lang) {
    case 'hi':
      return _abugida(latin, _hi, lang);
    case 'bn':
      return _abugida(latin, _bn, lang);
    case 'ru':
      return _cyrillic(latin);
    case 'zh':
      return _chinese(latin);
    case 'tr':
      return _latinTarget(latin, _tr, lang);
    case 'fr':
      return _latinTarget(latin, _fr, lang);
    case 'de':
      return _latinTarget(latin, _de, lang);
    case 'es':
      return _latinTarget(latin, _es, lang);
    default:
      return latin;
  }
}

// ── tokens ──────────────────────────────────────────────────────────────

/// kind: 'v' vowel, 'c' consonant, 'g' glottal stop / ʿayn, 'x' anything else.
class _T {
  final String k;
  final String s;
  final bool up;
  const _T(this.k, this.s, {this.up = false});
}

const _vowelChars = {
  'a': 'a', 'i': 'i', 'u': 'u',
  'ā': 'A', 'ī': 'I', 'ū': 'U',
  'â': 'A', 'î': 'I', 'û': 'U',
};

const _heavy = {'ṣ': 'S', 'ḥ': 'H', 'ṭ': 'T', 'ḍ': 'D', 'ẓ': 'Z'};

const _glottal = {"'", '’', 'ʿ', 'ʾ', 'ʻ', 'ʼ', '`'};

const _digraphs = {
  'sy': 'sy', 'dz': 'dz', 'ts': 'ts', 'kh': 'kh', 'gh': 'gh',
  'sh': 'sy', 'dh': 'dz', 'th': 'ts',
};

const _plain = {
  'b', 't', 'j', 'd', 'r', 'z', 's', 'f', 'q', 'k', 'l', 'm', 'n', 'h', 'w',
  'y', 'g', 'p', 'v', 'c', 'x', 'e', 'o',
};

bool _isLower(String c) => c.toLowerCase() == c;

List<_T> _tokenize(String input) {
  // "(3x)" is a count, not the letter x.
  final s = input.replaceAllMapped(
    RegExp(r'(\d)\s?x\b'),
    (m) => '${m.group(1)}×',
  );
  final out = <_T>[];
  final chars = s.split('');
  var i = 0;
  bool vowelAt(int j) =>
      j < chars.length && _vowelChars.containsKey(chars[j].toLowerCase());
  while (i < chars.length) {
    final ch = chars[i];
    final lc = ch.toLowerCase();
    final up = !_isLower(ch);
    if (_glottal.contains(ch)) {
      out.add(const _T('g', ''));
      i++;
    } else if (_vowelChars.containsKey(lc)) {
      final v = _vowelChars[lc]!;
      // a + y/w that is not followed by a vowel is a diphthong (ay, aw).
      // A doubled glide (awwal, qayyum) is a consonant, not a diphthong.
      if (v == 'a' &&
          i + 1 < chars.length &&
          (chars[i + 1].toLowerCase() == 'y' ||
              chars[i + 1].toLowerCase() == 'w') &&
          !vowelAt(i + 2) &&
          !(i + 2 < chars.length &&
              chars[i + 2].toLowerCase() == chars[i + 1].toLowerCase())) {
        out.add(_T('v', chars[i + 1].toLowerCase() == 'y' ? 'ay' : 'aw',
            up: up));
        i += 2;
      } else {
        out.add(_T('v', v, up: up));
        i++;
      }
    } else if (_heavy.containsKey(lc)) {
      out.add(_T('c', _heavy[lc]!, up: up));
      i++;
    } else if (i + 1 < chars.length &&
        _digraphs.containsKey('$lc${chars[i + 1].toLowerCase()}')) {
      out.add(_T('c', _digraphs['$lc${chars[i + 1].toLowerCase()}']!, up: up));
      i += 2;
    } else if (_plain.contains(lc)) {
      out.add(_T('c', lc, up: up));
      i++;
    } else {
      out.add(_T('x', ch));
      i++;
    }
  }
  return out;
}

/// Splits tokens into words (runs without 'x') and the 'x' separators.
List<List<_T>> _chunks(List<_T> tokens) {
  final chunks = <List<_T>>[];
  var word = <_T>[];
  for (final t in tokens) {
    if (t.k == 'x') {
      if (word.isNotEmpty) chunks.add(word);
      word = <_T>[];
      chunks.add([t]);
    } else {
      word.add(t);
    }
  }
  if (word.isNotEmpty) chunks.add(word);
  return chunks;
}

String _joinChunks(
  String latin,
  String lang,
  String Function(List<_T> word) renderWord,
) {
  final out = StringBuffer();
  for (final chunk in _chunks(_tokenize(latin))) {
    if (chunk.length == 1 && chunk.first.k == 'x') {
      out.write(chunk.first.s);
    } else {
      out.write(renderWord(chunk));
    }
  }
  return localizeNumerals(lang, out.toString());
}

String _cap(String s, bool up) =>
    up && s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : s;

// ── Hindi and Bengali (abugidas) ────────────────────────────────────────

class _Ab {
  final Map<String, String> cons;
  final Map<String, String> matra;
  final Map<String, String> indep;
  final String halant;
  final String finalA;
  const _Ab(this.cons, this.matra, this.indep, this.halant, this.finalA);
}

const _nuktaHi = '\u093C';

const _hi = _Ab(
  {
    'b': 'ब', 't': 'त', 'ts': 'स', 'j': 'ज', 'H': 'ह', 'kh': 'ख$_nuktaHi',
    'd': 'द', 'dz': 'ज$_nuktaHi', 'r': 'र', 'z': 'ज$_nuktaHi', 's': 'स',
    'sy': 'श', 'S': 'स', 'D': 'ज$_nuktaHi', 'T': 'त', 'Z': 'ज$_nuktaHi',
    'f': 'फ$_nuktaHi', 'q': 'क$_nuktaHi', 'k': 'क', 'l': 'ल', 'm': 'म',
    'n': 'न', 'h': 'ह', 'w': 'व', 'y': 'य', 'gh': 'ग$_nuktaHi', 'g': 'ग',
    'p': 'प', 'v': 'व', 'c': 'क', 'x': 'क्स', 'e': 'ए', 'o': 'ओ',
  },
  {
    'a': '', 'A': 'ा', 'i': 'ि', 'I': 'ी', 'u': 'ु', 'U': 'ू',
    'ay': 'ै', 'aw': 'ौ',
  },
  {
    'a': 'अ', 'A': 'आ', 'i': 'इ', 'I': 'ई', 'u': 'उ', 'U': 'ऊ',
    'ay': 'ऐ', 'aw': 'औ',
  },
  '्',
  'ा',
);

const _bn = _Ab(
  {
    'b': 'ব', 't': 'ত', 'ts': 'স', 'j': 'জ', 'H': 'হ', 'kh': 'খ',
    'd': 'দ', 'dz': 'য', 'r': 'র', 'z': 'য', 's': 'স', 'sy': 'শ',
    'S': 'স', 'D': 'দ', 'T': 'ত', 'Z': 'য', 'f': 'ফ', 'q': 'ক্ব',
    'k': 'ক', 'l': 'ল', 'm': 'ম', 'n': 'ন', 'h': 'হ', 'w': 'ওয়',
    'y': 'য়', 'gh': 'গ', 'g': 'গ', 'p': 'প', 'v': 'ভ', 'c': 'ক',
    'x': 'ক্স', 'e': 'এ', 'o': 'ও',
  },
  {
    'a': '', 'A': 'া', 'i': 'ি', 'I': 'ী', 'u': 'ু', 'U': 'ূ',
    'ay': 'ৈ', 'aw': 'ৌ',
  },
  {
    'a': 'অ', 'A': 'আ', 'i': 'ই', 'I': 'ঈ', 'u': 'উ', 'U': 'ঊ',
    'ay': 'ঐ', 'aw': 'ঔ',
  },
  '্',
  'া',
);

String _abugida(String latin, _Ab t, String lang) {
  return _joinChunks(latin, lang, (w) {
    final b = StringBuffer();
    final vowels = w.where((x) => x.k == 'v').length;
    var pending = false; // the last letter written is a bare consonant
    String? last; // the last consonant token
    for (var j = 0; j < w.length; j++) {
      final x = w[j];
      if (x.k == 'c') {
        // Bengali has no way to double the "w" glide (ওয়্ওয়), so write it once.
        if (pending && last == x.s && x.s == 'w' && identical(t, _bn)) {
          continue;
        }
        last = x.s;
        if (pending) b.write(t.halant);
        b.write(t.cons[x.s] ?? x.s);
        pending = true;
      } else if (x.k == 'g') {
        final next = j + 1 < w.length ? w[j + 1] : null;
        if (next != null && next.k == 'v' && pending) {
          b.write(t.halant);
          pending = false;
        }
      } else {
        if (pending) {
          if (x.s == 'a') {
            // A short "a" that ends a longer word is spoken, not dropped.
            if (j == w.length - 1 && vowels > 1) b.write(t.finalA);
          } else {
            b.write(t.matra[x.s] ?? '');
          }
        } else {
          b.write(t.indep[x.s] ?? '');
        }
        pending = false;
      }
    }
    return b.toString();
  });
}

// ── Russian (Cyrillic) ──────────────────────────────────────────────────

const _ruCons = {
  'b': 'б', 't': 'т', 'ts': 'с', 'j': 'дж', 'H': 'х', 'kh': 'х', 'd': 'д',
  'dz': 'з', 'r': 'р', 'z': 'з', 's': 'с', 'sy': 'ш', 'S': 'с', 'D': 'д',
  'T': 'т', 'Z': 'з', 'f': 'ф', 'q': 'к', 'k': 'к', 'l': 'л', 'm': 'м',
  'n': 'н', 'h': 'х', 'w': 'в', 'y': 'й', 'gh': 'г', 'g': 'г', 'p': 'п',
  'v': 'в', 'c': 'к', 'x': 'кс', 'e': 'э', 'o': 'о',
};

const _ruVowels = {
  'a': 'а', 'A': 'а', 'i': 'и', 'I': 'и', 'u': 'у', 'U': 'у',
  'ay': 'ай', 'aw': 'ау',
};

String _cyrillic(String latin) {
  return _joinChunks(latin, 'ru', (w) {
    final b = StringBuffer();
    for (var j = 0; j < w.length; j++) {
      final x = w[j];
      String piece;
      if (x.k == 'g') {
        final next = j + 1 < w.length ? w[j + 1] : null;
        piece = (j > 0 && next != null && next.k == 'v') ? 'ʼ' : '';
      } else if (x.k == 'c') {
        final next = j + 1 < w.length ? w[j + 1] : null;
        if (x.s == 'y' && next != null && next.k == 'v') {
          if (next.s == 'a' || next.s == 'A') {
            piece = 'я';
            j++;
          } else if (next.s == 'u' || next.s == 'U') {
            piece = 'ю';
            j++;
          } else {
            piece = 'йи';
            j++;
          }
        } else {
          piece = _ruCons[x.s] ?? x.s;
        }
      } else {
        piece = _ruVowels[x.s] ?? x.s;
      }
      b.write(j == 0 || b.isEmpty ? _cap(piece, x.up) : piece);
    }
    return b.toString();
  });
}

// ── Chinese characters ──────────────────────────────────────────────────

/// Consonant → characters for a / i / u. Long and short vowels sound the
/// same in Chinese writing, so they share a character.
const _zhCv = {
  'b': ['巴', '比', '布'],
  't': ['塔', '提', '图'],
  'ts': ['萨', '西', '苏'],
  'j': ['贾', '吉', '朱'],
  'H': ['哈', '希', '胡'],
  'h': ['哈', '希', '胡'],
  'kh': ['哈', '赫', '呼'],
  'd': ['达', '迪', '杜'],
  'dz': ['扎', '孜', '祖'],
  'r': ['拉', '里', '鲁'],
  'z': ['扎', '孜', '祖'],
  's': ['萨', '西', '苏'],
  'S': ['萨', '西', '苏'],
  'sy': ['沙', '什', '舒'],
  'D': ['达', '迪', '杜'],
  'T': ['塔', '提', '图'],
  'Z': ['扎', '孜', '祖'],
  'f': ['法', '菲', '弗'],
  'q': ['嘎', '基', '古'],
  'k': ['卡', '基', '库'],
  'l': ['拉', '里', '卢'],
  'm': ['玛', '米', '穆'],
  'n': ['纳', '尼', '努'],
  'w': ['瓦', '威', '乌'],
  'y': ['雅', '伊', '优'],
  'gh': ['嘎', '吉', '古'],
  'g': ['嘎', '吉', '古'],
};

const _zhCoda = {
  'b': '卜', 't': '特', 'ts': '斯', 'j': '吉', 'H': '赫', 'h': '赫',
  'kh': '赫', 'd': '德', 'dz': '兹', 'r': '尔', 'z': '兹', 's': '斯',
  'S': '斯', 'sy': '什', 'D': '德', 'T': '特', 'Z': '兹', 'f': '夫',
  'q': '格', 'k': '克', 'l': '勒', 'm': '姆', 'n': '恩', 'w': '乌',
  'y': '伊', 'gh': '格', 'g': '格',
};

const _zhInitial = {'a': '阿', 'i': '伊', 'u': '乌'};

int _zhVowelIndex(String v) {
  switch (v) {
    case 'i':
    case 'I':
      return 1;
    case 'u':
    case 'U':
      return 2;
    default:
      return 0;
  }
}

String _chinese(String latin) {
  return _joinChunks(latin, 'zh', (w) {
    final b = StringBuffer();
    var j = 0;
    while (j < w.length) {
      final x = w[j];
      if (x.k == 'g') {
        j++;
      } else if (x.k == 'v') {
        final base = x.s == 'ay' || x.s == 'aw' ? 'a' : x.s.toLowerCase();
        b.write(_zhInitial[base] ?? '阿');
        if (x.s == 'ay') b.write('伊');
        if (x.s == 'aw') b.write('乌');
        j++;
      } else {
        final next = j + 1 < w.length ? w[j + 1] : null;
        if (next != null && next.k == 'v') {
          final cv = _zhCv[x.s];
          if (cv == null) {
            b.write(x.s);
          } else if (next.s == 'ay' || next.s == 'aw') {
            b.write(cv[0]);
            b.write(next.s == 'ay' ? '伊' : '乌');
          } else {
            b.write(cv[_zhVowelIndex(next.s)]);
          }
          j += 2;
        } else {
          b.write(_zhCoda[x.s] ?? x.s);
          j++;
        }
      }
    }
    return b.toString();
  });
}

// ── Latin spellings (Turkish, French, German, Spanish) ──────────────────

class _Lat {
  final Map<String, String> cons;
  final Map<String, String> vowels;
  const _Lat(this.cons, this.vowels);
}

const _tr = _Lat(
  {
    'b': 'b', 't': 't', 'ts': 's', 'j': 'c', 'H': 'h', 'kh': 'h', 'd': 'd',
    'dz': 'z', 'r': 'r', 'z': 'z', 's': 's', 'sy': 'ş', 'S': 's', 'D': 'd',
    'T': 't', 'Z': 'z', 'f': 'f', 'q': 'k', 'k': 'k', 'l': 'l', 'm': 'm',
    'n': 'n', 'h': 'h', 'w': 'v', 'y': 'y', 'gh': 'ğ', 'g': 'g', 'p': 'p',
    'v': 'v', 'c': 'k', 'x': 'ks', 'e': 'e', 'o': 'o',
  },
  {
    'a': 'a', 'A': 'â', 'i': 'i', 'I': 'î', 'u': 'u', 'U': 'û',
    'ay': 'ey', 'aw': 'ev',
  },
);

const _fr = _Lat(
  {
    'b': 'b', 't': 't', 'ts': 'th', 'j': 'dj', 'H': 'h', 'kh': 'kh', 'd': 'd',
    'dz': 'dh', 'r': 'r', 'z': 'z', 's': 's', 'sy': 'ch', 'S': 's', 'D': 'd',
    'T': 't', 'Z': 'z', 'f': 'f', 'q': 'q', 'k': 'k', 'l': 'l', 'm': 'm',
    'n': 'n', 'h': 'h', 'w': 'w', 'y': 'y', 'gh': 'gh', 'g': 'g', 'p': 'p',
    'v': 'v', 'c': 'k', 'x': 'ks', 'e': 'e', 'o': 'o',
  },
  {
    'a': 'a', 'A': 'â', 'i': 'i', 'I': 'î', 'u': 'ou', 'U': 'oû',
    'ay': 'ay', 'aw': 'aw',
  },
);

const _de = _Lat(
  {
    'b': 'b', 't': 't', 'ts': 'th', 'j': 'dsch', 'H': 'h', 'kh': 'ch', 'd': 'd',
    'dz': 'dh', 'r': 'r', 'z': 's', 's': 's', 'sy': 'sch', 'S': 's', 'D': 'd',
    'T': 't', 'Z': 'z', 'f': 'f', 'q': 'q', 'k': 'k', 'l': 'l', 'm': 'm',
    'n': 'n', 'h': 'h', 'w': 'w', 'y': 'j', 'gh': 'gh', 'g': 'g', 'p': 'p',
    'v': 'v', 'c': 'k', 'x': 'ks', 'e': 'e', 'o': 'o',
  },
  {
    'a': 'a', 'A': 'ā', 'i': 'i', 'I': 'ī', 'u': 'u', 'U': 'ū',
    'ay': 'ai', 'aw': 'au',
  },
);

const _es = _Lat(
  {
    'b': 'b', 't': 't', 'ts': 'th', 'j': 'dy', 'H': 'j', 'kh': 'j', 'd': 'd',
    'dz': 'dh', 'r': 'r', 'z': 'z', 's': 's', 'sy': 'sh', 'S': 's', 'D': 'd',
    'T': 't', 'Z': 'z', 'f': 'f', 'q': 'q', 'k': 'k', 'l': 'l', 'm': 'm',
    'n': 'n', 'h': 'h', 'w': 'w', 'y': 'y', 'gh': 'gh', 'g': 'g', 'p': 'p',
    'v': 'v', 'c': 'k', 'x': 'ks', 'e': 'e', 'o': 'o',
  },
  {
    'a': 'a', 'A': 'á', 'i': 'i', 'I': 'í', 'u': 'u', 'U': 'ú',
    'ay': 'ay', 'aw': 'aw',
  },
);

String _latinTarget(String latin, _Lat t, String lang) {
  return _joinChunks(latin, lang, (w) {
    final b = StringBuffer();
    for (var j = 0; j < w.length; j++) {
      final x = w[j];
      String piece;
      if (x.k == 'g') {
        final next = j + 1 < w.length ? w[j + 1] : null;
        piece = (j > 0 && next != null && next.k == 'v') ? '’' : '';
      } else if (x.k == 'c') {
        piece = t.cons[x.s] ?? x.s;
      } else {
        piece = t.vowels[x.s] ?? x.s;
      }
      b.write(b.isEmpty ? _cap(piece, x.up) : piece);
    }
    return b.toString();
  });
}

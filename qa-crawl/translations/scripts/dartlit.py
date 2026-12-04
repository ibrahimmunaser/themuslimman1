# -*- coding: utf-8 -*-
"""Minimal Dart tokenizer + const-literal parser (maps, lists, sets, records,
constructor calls, adjacent string concatenation). Good enough for the l10n
tables and data files of this app. No Dart toolchain needed.
"""
import io
import re

APP = r'C:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app'
OUT = r'C:\Users\abe\Documents\Websites\Seerah\qa-crawl\translations'
LANGS = ['en', 'ar', 'fr', 'id', 'ms', 'zh', 'ru', 'sw', 'es', 'de', 'tr', 'hi', 'ur', 'bn', 'fa']
RTL = {'ar', 'ur', 'fa'}


def read(path):
    with io.open(path, 'r', encoding='utf-8') as f:
        return f.read()


class Tok(object):
    __slots__ = ('kind', 'val', 'pos', 'line', 'raw', 'interp')

    def __init__(self, kind, val, pos, line, raw=None, interp=False):
        self.kind = kind    # 'str' | 'id' | 'num' | 'p'
        self.val = val
        self.pos = pos
        self.line = line
        self.raw = raw
        self.interp = interp

    def __repr__(self):
        return 'Tok(%s,%r,L%d)' % (self.kind, self.val, self.line)


_ESC = {'n': '\n', 't': '\t', 'r': '\r', 'b': '\b', 'f': '\f', 'v': '\v'}


def _decode(body, raw):
    """Decode escapes. Returns (text, has_interpolation). Interpolations are
    kept verbatim as ${...} / $name."""
    if raw:
        return body, False
    out = []
    i = 0
    n = len(body)
    interp = False
    while i < n:
        c = body[i]
        if c == '\\' and i + 1 < n:
            d = body[i + 1]
            if d == 'u':
                if i + 2 < n and body[i + 2] == '{':
                    j = body.index('}', i)
                    out.append(chr(int(body[i + 3:j], 16)))
                    i = j + 1
                    continue
                out.append(chr(int(body[i + 2:i + 6], 16)))
                i += 6
                continue
            if d == 'x':
                out.append(chr(int(body[i + 2:i + 4], 16)))
                i += 4
                continue
            out.append(_ESC.get(d, d))
            i += 2
            continue
        if c == '$' and i + 1 < n and (body[i + 1] == '{' or body[i + 1].isalpha() or body[i + 1] == '_'):
            interp = True
        out.append(c)
        i += 1
    # merge surrogate pairs written as two \uXXXX escapes
    s = ''.join(out)
    try:
        s = s.encode('utf-16', 'surrogatepass').decode('utf-16')
    except Exception:
        pass
    return s, interp


def tokenize(src):
    toks = []
    i = 0
    n = len(src)
    line = 1
    while i < n:
        c = src[i]
        if c == '\n':
            line += 1
            i += 1
            continue
        if c in ' \t\r':
            i += 1
            continue
        if src.startswith('//', i):
            j = src.find('\n', i)
            i = n if j < 0 else j
            continue
        if src.startswith('/*', i):
            j = src.find('*/', i + 2)
            j = n if j < 0 else j + 2
            line += src.count('\n', i, j)
            i = j
            continue
        raw = False
        k = i
        if c == 'r' and k + 1 < n and src[k + 1] in '\'"':
            raw = True
            k += 1
        if src[k] in '\'"':
            q = src[k]
            triple = src.startswith(q * 3, k)
            ql = 3 if triple else 1
            j = k + ql
            depth = 0
            while j < n:
                ch = src[j]
                if not raw and ch == '\\':
                    j += 2
                    continue
                if not raw and ch == '$' and j + 1 < n and src[j + 1] == '{':
                    # skip interpolation expression (may contain quotes)
                    depth = 1
                    j += 2
                    while j < n and depth:
                        ch2 = src[j]
                        if ch2 == '{':
                            depth += 1
                        elif ch2 == '}':
                            depth -= 1
                        elif ch2 in '\'"':
                            # nested string inside interpolation
                            q2 = ch2
                            j += 1
                            while j < n and src[j] != q2:
                                if src[j] == '\\':
                                    j += 1
                                j += 1
                        j += 1
                    continue
                if src.startswith(q * ql, j):
                    break
                j += 1
            body = src[k + ql:j]
            text, interp = _decode(body, raw)
            toks.append(Tok('str', text, i, line, raw=src[i:j + ql], interp=interp))
            line += src.count('\n', i, j + ql)
            i = j + ql
            continue
        if c.isalpha() or c == '_' or c == '$':
            j = i + 1
            while j < n and (src[j].isalnum() or src[j] in '_$'):
                j += 1
            toks.append(Tok('id', src[i:j], i, line))
            i = j
            continue
        if c.isdigit():
            j = i + 1
            while j < n and (src[j].isalnum() or src[j] == '.' and j + 1 < n and src[j + 1].isdigit()):
                j += 1
            toks.append(Tok('num', src[i:j], i, line))
            i = j
            continue
        for op in ('...?', '...', '=>', '==', '!=', '<=', '>=', '&&', '||', '??', '?.', '++', '--'):
            if src.startswith(op, i):
                toks.append(Tok('p', op, i, line))
                i += len(op)
                break
        else:
            toks.append(Tok('p', c, i, line))
            i += 1
    return toks


class Opaque(object):
    def __init__(self, text):
        self.text = text

    def __repr__(self):
        return 'Opaque(%r)' % self.text


class Ctor(object):
    def __init__(self, name, args, named, line):
        self.name = name
        self.args = args
        self.named = named
        self.line = line

    def __repr__(self):
        return 'Ctor(%s)' % self.name


class S(str):
    """str carrying its source line."""
    line = 0


OPEN = {'(': ')', '[': ']', '{': '}'}


def _skip_balanced(toks, i):
    """toks[i] is an opener; return index after its closer."""
    depth = 0
    while i < len(toks):
        t = toks[i]
        if t.kind == 'p':
            if t.val in OPEN:
                depth += 1
            elif t.val in (')', ']', '}'):
                depth -= 1
                if depth == 0:
                    return i + 1
        i += 1
    return i


def _skip_generic(toks, i):
    if i < len(toks) and toks[i].kind == 'p' and toks[i].val == '<':
        depth = 0
        while i < len(toks):
            t = toks[i]
            if t.kind == 'p' and t.val == '<':
                depth += 1
            elif t.kind == 'p' and t.val == '>':
                depth -= 1
                if depth == 0:
                    return i + 1
            i += 1
    return i


def _opaque(toks, i):
    """Consume an arbitrary expression until , ; or an unbalanced closer."""
    start = i
    while i < len(toks):
        t = toks[i]
        if t.kind == 'p':
            if t.val in OPEN:
                i = _skip_balanced(toks, i)
                continue
            if t.val in (',', ';', ')', ']', '}'):
                break
        i += 1
    return Opaque(' '.join(str(x.val) for x in toks[start:i])), i


def parse_value(toks, i):
    while i < len(toks) and toks[i].kind == 'id' and toks[i].val in ('const', 'new'):
        i += 1
    i = _skip_generic(toks, i)
    t = toks[i]
    if t.kind == 'str':
        parts = [t.val]
        line = t.line
        j = i + 1
        while j < len(toks) and toks[j].kind == 'str':
            parts.append(toks[j].val)
            j += 1
        # if followed by an operator this is an expression, not a literal
        if j < len(toks) and toks[j].kind == 'p' and toks[j].val in ('+', '.', '?', '??', '=='):
            return _opaque(toks, i)
        s = S(''.join(parts))
        s.line = line
        return s, j
    if t.kind == 'p' and t.val == '[':
        items = []
        i += 1
        while True:
            if toks[i].kind == 'p' and toks[i].val == ']':
                return items, i + 1
            if toks[i].kind == 'p' and toks[i].val == ',':
                i += 1
                continue
            if (toks[i].kind == 'id' and toks[i].val in ('for', 'if')) or (toks[i].kind == 'p' and toks[i].val in ('...', '...?')):
                v, i = _opaque(toks, i)
                items.append(v)
                continue
            v, i = parse_value(toks, i)
            items.append(v)
    if t.kind == 'p' and t.val == '{':
        i += 1
        d = {}
        lst = []
        is_map = None
        while True:
            if toks[i].kind == 'p' and toks[i].val == '}':
                return (d if is_map or is_map is None and not lst else lst), i + 1
            if toks[i].kind == 'p' and toks[i].val == ',':
                i += 1
                continue
            if (toks[i].kind == 'id' and toks[i].val in ('for', 'if')) or (toks[i].kind == 'p' and toks[i].val in ('...', '...?')):
                v, i = _opaque(toks, i)
                d.setdefault('__opaque__', []).append(v)
                continue
            k, i = parse_value(toks, i)
            if toks[i].kind == 'p' and toks[i].val == ':':
                is_map = True
                v, i = parse_value(toks, i + 1)
                if isinstance(k, Opaque):
                    k = k.text
                if k in d:
                    d.setdefault('__dups__', []).append(str(k))
                d[k] = v
            else:
                is_map = False
                lst.append(k)
    if t.kind == 'p' and t.val == '(':
        # record / parenthesised
        items = []
        i += 1
        while True:
            if toks[i].kind == 'p' and toks[i].val == ')':
                return tuple(items), i + 1
            if toks[i].kind == 'p' and toks[i].val == ',':
                i += 1
                continue
            v, i = parse_value(toks, i)
            items.append(v)
    if t.kind == 'id':
        # Name / Name.sub / Name(...) / Name.sub(...)
        j = i + 1
        name = t.val
        while j + 1 < len(toks) and toks[j].kind == 'p' and toks[j].val == '.' and toks[j + 1].kind == 'id':
            name += '.' + toks[j + 1].val
            j += 2
        j = _skip_generic(toks, j) if (j < len(toks) and toks[j].kind == 'p' and toks[j].val == '<' and name[0].isupper()) else j
        if j < len(toks) and toks[j].kind == 'p' and toks[j].val == '(':
            args = []
            named = {}
            j += 1
            while True:
                if toks[j].kind == 'p' and toks[j].val == ')':
                    j += 1
                    break
                if toks[j].kind == 'p' and toks[j].val == ',':
                    j += 1
                    continue
                if toks[j].kind == 'id' and toks[j + 1].kind == 'p' and toks[j + 1].val == ':':
                    key = toks[j].val
                    v, j = parse_value(toks, j + 2)
                    named[key] = v
                else:
                    v, j = parse_value(toks, j)
                    args.append(v)
            # trailing operators => opaque
            if j < len(toks) and toks[j].kind == 'p' and toks[j].val in ('.', '+', '?', '??', '==', '!'):
                return _opaque(toks, i)
            return Ctor(name, args, named, t.line), j
        if j < len(toks) and toks[j].kind == 'p' and toks[j].val in (',', ';', ')', ']', '}', ':'):
            return Opaque(name), j
        return _opaque(toks, i)
    return _opaque(toks, i)


def find_decl(toks, name):
    """Index of the token after `name =` for a declaration of `name`."""
    for i in range(len(toks) - 1):
        if toks[i].kind == 'id' and toks[i].val == name and toks[i + 1].kind == 'p' and toks[i + 1].val == '=':
            return i + 2
    raise KeyError(name)


def parse_decl(toks, name):
    v, _ = parse_value(toks, find_decl(toks, name))
    return v


def line_of(v):
    return getattr(v, 'line', 0)


def all_decl_names(toks):
    """Top-level-ish `const|final [Type] name =` names."""
    out = []
    for i in range(len(toks) - 1):
        if toks[i].kind == 'id' and toks[i + 1].kind == 'p' and toks[i + 1].val == '=':
            k = i - 1
            seen = False
            while k >= 0 and k > i - 30:
                if toks[k].kind == 'id' and toks[k].val in ('const', 'final'):
                    seen = True
                    break
                if toks[k].kind == 'p' and toks[k].val in (';', '}', '{', '('):
                    break
                k -= 1
            if seen:
                out.append((toks[i].val, i + 2))
    return out

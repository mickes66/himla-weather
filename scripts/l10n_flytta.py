#!/usr/bin/env python3
"""Flyttar hårdkodade texter till översättningsfilerna (TODO.md, Språk).

    python3 scripts/l10n_flytta.py spec.py [spec.py ...]

En spec är en Python-fil med:
    FILE  = 'lib/ui/x.dart'
    EDITS = [(gammalt, nytt), ...]      # exakt en träff var
    KEYS  = {'nyckel': ('svenska', 'english', 'beskrivning', platshållare)}
platshållare: None, en lista namn (String) eller en dict namn -> typ
('int', 'String', 'num'). Lägger till import av language.dart vid behov.
"""
import json, os, re, sys

APP = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'app')

def arb(lang):
    return os.path.join(APP, 'lib', 'l10n', f'app_{lang}.arb')

def load(lang):
    with open(arb(lang)) as f:
        return json.load(f)

def save(lang, d):
    with open(arb(lang), 'w') as f:
        f.write(json.dumps(d, ensure_ascii=False, indent=2) + '\n')

def run(spec_path):
    spec = {}
    exec(open(spec_path).read(), spec)
    path = os.path.join(APP, spec['FILE'])
    s = open(path).read()
    for old, new in spec.get('EDITS', []):
        n = s.count(old)
        if n != 1:
            sys.exit(f'{spec["FILE"]}: {n} träffar för: {old[:80]!r}')
        s = s.replace(old, new)
    if 'tr.' in s and "language.dart'" not in s:
        imp = ("import 'language.dart';" if '/data/' in path
               else "import '../data/language.dart';")
        lines = s.split('\n')
        last = max(i for i, l in enumerate(lines) if l.startswith('import '))
        lines.insert(last + 1, imp)
        s = '\n'.join(lines)
    open(path, 'w').write(s)

    sv, en = load('sv'), load('en')
    for key, (tsv, ten, desc, ph) in spec.get('KEYS', {}).items():
        for d, t in ((sv, tsv), (en, ten)):
            if key in d and d[key] != t:
                sys.exit(f'{key} finns redan med annan text: {d[key]!r}')
            d[key] = t
        meta = {'description': desc}
        if ph:
            if isinstance(ph, (list, tuple)):
                ph = {p: 'String' for p in ph}
            meta['placeholders'] = {p: {'type': t} for p, t in ph.items()}
        sv['@' + key] = meta
        for p in (ph or {}):
            for d, t in ((sv, tsv), (en, ten)):
                if '{' + p not in d[key]:
                    sys.exit(f'{key}: platshållaren {p} saknas i {t!r}')
    save('sv', sv)
    save('en', en)
    print(f'{spec["FILE"]}: {len(spec.get("EDITS", []))} ändringar, '
          f'{len(spec.get("KEYS", {}))} nycklar')

for p in sys.argv[1:]:
    run(p)

#!/usr/bin/env python3
"""Check easy_localization keys used in lib/ against the JSON translation files.

Usage:  python3 tool/check_l10n.py [--prune]
  (no flag)  -> report missing keys + keys that are defined but never used
  --prune    -> delete the unused keys from both JSON files
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EN = ROOT / 'assets/translations/en.json'
AR = ROOT / 'assets/translations/ar.json'

TR_RE = re.compile(r"'([A-Za-z][A-Za-z0-9_]*)'\s*\.\s*tr\(")
LITERAL_RE = re.compile(r"'([A-Za-z][A-Za-z0-9_]*)'")
# `// ...` and `/* ... */` spans: documentation that mentions `'someKey'.tr()`
# must not count as a real usage.
COMMENT_RE = re.compile(r'//[^\n]*|/\*.*?\*/', re.S)


def used_keys() -> tuple[set[str], set[str]]:
    """Keys translated with `.tr(` plus every string literal in `lib/`.

    The second part covers keys selected dynamically (e.g. `(a ? 'x' : 'y').tr()`
    or a list of keys looped over), which the simple regex cannot follow; the
    caller intersects it with the defined keys.
    """
    used: set[str] = set()
    literals: set[str] = set()
    for path in (ROOT / 'lib').rglob('*.dart'):
        text = COMMENT_RE.sub(' ', path.read_text(encoding='utf-8'))
        used.update(TR_RE.findall(text))
        literals.update(LITERAL_RE.findall(text))
    return used, literals


def main() -> int:
    en = json.loads(EN.read_text(encoding='utf-8'))
    ar = json.loads(AR.read_text(encoding='utf-8'))
    direct, literals = used_keys()
    used = direct | (literals & set(en))

    missing = sorted(k for k in used if k not in en)
    unused = sorted(k for k in en if k not in used)
    ar_missing = sorted(k for k in used if k not in ar)

    print(f'used={len(used)} defined={len(en)}')
    if missing:
        print('\nMISSING from en.json/ar.json:')
        for k in missing:
            print('  ', k)
    if ar_missing:
        print('\nMISSING from ar.json only:')
        for k in ar_missing:
            print('  ', k)
    if unused:
        print(f'\nUNUSED ({len(unused)}):')
        for k in unused:
            print('  ', k)

    if '--prune' in sys.argv and unused:
        for k in unused:
            en.pop(k, None)
            ar.pop(k, None)
        for path, data in ((EN, en), (AR, ar)):
            with open(path, 'w', encoding='utf-8') as f:
                json.dump(data, f, ensure_ascii=False, indent=2, sort_keys=True)
                f.write('\n')
        print(f'\npruned {len(unused)} keys')

    return 1 if (missing or ar_missing) else 0


if __name__ == '__main__':
    raise SystemExit(main())

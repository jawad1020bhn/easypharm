"""Summarize a blutter-generated Dart function: ordered calls, strings, fields, object refs."""
import re, sys
ADDR = re.compile(r'// \*\* addr: (0x[0-9a-f]+), size: (0x[0-9a-f]+)')
CALL = re.compile(r'\bbl\s+#0x[0-9a-f]+\s+;\s+(\[[^\]]+\]\s*)?(.+)$')
STR  = re.compile(r'r\d+ = (".*")$|"([^"]{3,})"')
FIELD= re.compile(r'LoadField: r\d+ = r\d+->(field_\w+)|InitLateStaticField\((\w+)\) // (\[.*?\]) ?(.*)')
def outline(path, func_name, max_lines=400):
    lines = open(path, encoding='utf8', errors='ignore').read().split('\n')
    start = None
    for i, l in enumerate(lines):
        if re.match(r'^  [^ /].*\b' + re.escape(func_name) + r'\s*\(', l):
            start = i; break
    if start is None:
        return f'NOT FOUND: {func_name}'
    out = []; i = start
    depth_end = None
    for j in range(start + 1, len(lines)):
        l = lines[j]
        if re.match(r'^  \S', l) and not l.startswith('  //'):
            break
        m = CALL.search(l)
        if m:
            out.append(('CALL', (m.group(1) or '').strip(), m.group(2).strip()))
            continue
        m = re.search(r'r\d+ = ("[^"]*")', l)
        if m:
            out.append(('STR', m.group(1)[:200], ''))
            continue
        m = re.search(r'// (\[package:[^\]]+\] .*)$', l)
        if m and ('field' in l or 'Field' in l or 'Obj!' in l or 'Instance' in l):
            out.append(('REF', m.group(1)[:200], ''))
            continue
        if re.search(r'\b(cbz|cbnz|b\.(eq|ne|lt|gt|le|ge|hi|ls|hs|lo)|tbz|tbnz)\b', l):
            out.append(('BRANCH', l.strip()[:120], ''))
        if re.search(r'\bret\b', l):
            out.append(('RET', '', ''))
    return out
if __name__ == '__main__':
    path, name = sys.argv[1], sys.argv[2]
    res = outline(path, name)
    if isinstance(res, str):
        print(res); sys.exit()
    for kind, a, b in res[:int(sys.argv[3]) if len(sys.argv) > 3 else 200]:
        print(f'{kind:6} {a} {b}'.rstrip())

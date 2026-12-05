"""check.py [repo-dir]: every root variable has a real description, and README Inputs shows the same text."""
import re
import sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
PLACEHOLDER = re.compile(r"^(todo|tbd|fixme|xxx|n/?a|none|description|the variable|variable)\b", re.I)

blocks = {}
for tf in sorted(root.glob("*.tf")):
    text = tf.read_text()
    for m in re.finditer(r'^variable\s+"([A-Za-z0-9_-]+)"\s*\{(.*?)^\}', text, re.S | re.M):
        blocks[m.group(1)] = m.group(2)

readme = root / "README.md"
rows = {}
if readme.exists():
    for m in re.finditer(r'<a name="input_([A-Za-z0-9_-]+)"></a>[^|]*\|\s*(.*?)\s*\|', readme.read_text()):
        rows[m.group(1)] = m.group(2).replace("\\_", "_").replace("\\|", "|")

errors, warnings = [], []
for name, body in sorted(blocks.items()):
    m = re.search(r'^\s*description\s*=\s*(.*)$', body, re.M)
    if not m:
        errors.append(f'{name}: no description')
        continue
    value = m.group(1).strip()
    if value.startswith("<<"):
        warnings.append(f"{name}: heredoc description, README text not compared")
        continue
    q = re.match(r'^"((?:[^"\\]|\\.)*)"\s*(#.*)?$', value)
    if not q:
        errors.append(f"{name}: description must be one plain quoted string literal, got: {value}")
        continue
    desc = q.group(1)
    if not desc.strip():
        errors.append(f"{name}: empty description")
    elif PLACEHOLDER.match(desc.strip()) or desc.strip().lower().replace(" ", "_") == name:
        errors.append(f'{name}: placeholder description "{desc}"')
    elif len(desc.split()) < 2:
        errors.append(f'{name}: description too short to explain the input: "{desc}"')
    else:
        if desc[0].islower():
            warnings.append(f'{name}: description starts with a lowercase letter: "{desc}"')
        if name in rows and rows[name] != desc:
            errors.append(f'{name}: README description "{rows[name]}" differs from variables.tf "{desc}"')
        elif name not in rows and rows:
            errors.append(f"{name}: no README Inputs row")

for w in warnings:
    print("warning:", w)
for e in errors:
    print("error:", e)
if not errors:
    print(f"check: {len(blocks)} variables have usable descriptions")
sys.exit(1 if errors else 0)

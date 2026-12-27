#!/usr/bin/env python3
"""Checks SOURCES/translations/*.ts against the QML page and the English master.
Fails (exit 1) on a missing or extra string, an empty translation in a finished
file, or broken XML. Run by the PR check; safe to run locally."""
import glob, os, re, sys
import xml.etree.ElementTree as ET

root = os.path.dirname(os.path.abspath(__file__))
tdir = os.path.join(root, "SOURCES", "translations")
qml = open(os.path.join(root, "SOURCES", "ambience-sync.qml"), encoding="utf-8").read()
qml_ids = set(re.findall(r'qsTrId\("([^"]+)"\)', qml))

def load(path):
    tree = ET.parse(path)  # raises on broken XML
    out = {}
    for m in tree.getroot().iter("message"):
        out[m.get("id")] = (m.findtext("source") or "", (m.findtext("translation") or "").strip())
    return out

errors = []
master_path = os.path.join(tdir, "ambience-sync.ts")
master = load(master_path)
if set(master) != qml_ids:
    for i in sorted(qml_ids - set(master)): errors.append(f"master: id used in QML but missing from ambience-sync.ts: {i}")
    for i in sorted(set(master) - qml_ids): errors.append(f"master: id in ambience-sync.ts but not used in QML: {i}")

for path in sorted(glob.glob(os.path.join(tdir, "ambience-sync-*.ts"))):
    name = os.path.basename(path)
    try:
        tr = load(path)
    except ET.ParseError as e:
        errors.append(f"{name}: broken XML: {e}"); continue
    for i in sorted(set(master) - set(tr)): errors.append(f"{name}: missing string {i}")
    for i in sorted(set(tr) - set(master)): errors.append(f"{name}: unknown string {i}")
    for i, (src, t) in tr.items():
        if i in master and not t:
            errors.append(f"{name}: empty translation for {i}")
        if i in master and src != master[i][0]:
            errors.append(f"{name}: source text of {i} differs from the master (was the English changed?)")

if errors:
    print("\n".join(errors)); sys.exit(1)
print(f"ok: {len(master)} strings, {len(glob.glob(os.path.join(tdir, 'ambience-sync-*.ts')))} language file(s)")

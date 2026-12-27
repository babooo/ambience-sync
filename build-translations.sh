#!/bin/sh
# Compiles SOURCES/translations/*.ts into .qm files next to them.
# Needs Qt's lrelease (Ubuntu: qttools5-dev-tools; Sailfish SDK: qt5-qttools-linguist).
set -e
cd "$(dirname "$0")/SOURCES/translations"
LR=$(command -v lrelease || command -v lrelease-qt5 || true)
[ -z "$LR" ] && [ -x /usr/lib/qt5/bin/lrelease ] && LR=/usr/lib/qt5/bin/lrelease
if [ -z "$LR" ]; then echo "lrelease not found" >&2; exit 1; fi
for ts in *.ts; do
    "$LR" -idbased -silent "$ts" -qm "${ts%.ts}.qm"
done
ls -l *.qm

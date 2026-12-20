#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/web
touch build/.gdignore
godot --headless --import
tests/run.sh
godot --headless --export-release Web build/web/index.html
for ext in html pck wasm js; do test -s build/web/index.$ext; done
grep -q 'GODOT_THREADS_ENABLED = false' build/web/index.html
cp BETA.md ASSETS.md GODOT-LICENSE.txt GODOT-COPYRIGHT.txt art/OFL.txt build/web/
python3 tools/offline.py build/web

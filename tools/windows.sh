#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/windows
touch build/.gdignore
godot --headless --export-release Windows build/windows/FastCars.exe
test -s build/windows/FastCars.pck
test -s build/windows/FastCars.exe
cp README.md BETA.md GODOT-LICENSE.txt GODOT-COPYRIGHT.txt ASSETS.md art/OFL.txt build/windows/
(cd build/windows && zip -q -FS ../FastCars-Windows-x64.zip FastCars.exe FastCars.pck *.txt *.md)
unzip -tq build/FastCars-Windows-x64.zip

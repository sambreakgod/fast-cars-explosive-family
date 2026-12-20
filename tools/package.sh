#!/usr/bin/env bash
# Run tools/web.sh and tools/native.sh first.
set -euo pipefail
cd "$(dirname "$0")/.."
test -s build/web/index.pck
mkdir -p releases build/itch
(cd build/web && zip -q -FS ../../releases/fast-cars-web.zip *)
cp releases/fast-cars-web.zip build/FastCars-1.8.0-Web.zip
cp build/FastCars-Windows-x64.zip build/FastCars-1.8.0-Windows-x64.zip
if [[ ${1:-} != --desktop-web ]]; then
    cp build/FastCars-Android-test.apk build/FastCars-1.8.0-Android-test.apk
fi
# itch.io provides its own hosting. Omit the PWA registration and offline cache.
python3 tools/itch.py
(cd build/itch && zip -q -FS ../FastCars-1.8.0-itch.zip *)
for file in build/FastCars-1.8.0-*.zip; do unzip -tq "$file"; done
makensis -V2 tools/installer.nsi

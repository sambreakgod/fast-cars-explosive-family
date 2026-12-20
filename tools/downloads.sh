#!/usr/bin/env bash
# Only include distributable packages. Keep test-signed APKs outside release assets.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's|^config/version="\([0-9.]*\)"|\1|p' project.godot)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
mkdir -p build/downloads
prefix="FastCars-$version"
cp build/"$prefix"-{Setup.exe,Web.zip,Windows-x64.zip,itch.zip} build/downloads/
git archive --format=zip --prefix=fast-cars-explosive-family/ -o "build/downloads/$prefix-source.zip" HEAD
cd build/downloads
for file in "$prefix"-*.zip; do unzip -tq "$file"; done
sha256sum "$prefix"-* > SHA256SUMS.txt
sha256sum -c SHA256SUMS.txt

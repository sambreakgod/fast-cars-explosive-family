#!/usr/bin/env bash
# Build local test packages with the standard Godot 4.7.2 templates installed.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?Set ANDROID_HOME and the Android SDK path in Godot}"
sdk=$(find "$ANDROID_HOME/build-tools" -maxdepth 2 -name apksigner | sort -V | tail -1)
test -x "$sdk"
mkdir -p build/windows build/android
touch build/.gdignore
godot --headless --export-release Windows build/windows/FastCars.exe
test -s build/windows/FastCars.pck
test -s build/windows/FastCars.exe
cp README.md GODOT-LICENSE.txt GODOT-COPYRIGHT.txt ASSETS.md art/OFL.txt build/windows/
(cd build/windows && zip -q -FS ../FastCars-Windows-x64.zip FastCars.exe FastCars.pck *.txt *.md)
unzip -tq build/FastCars-Windows-x64.zip
godot --headless --export-release Android build/android/unsigned.apk
# Private local test key only. Never include the signing key in downloads.
keys="${XDG_DATA_HOME:-$HOME/.local/share}/family-test-signing"
mkdir -p "$keys"
chmod 700 "$keys"
if [[ ! -f "$keys/rc.p12" ]]; then
    (umask 077; openssl rand -hex 25 > "$keys/pass")
    keytool -genkeypair -noprompt -keystore "$keys/rc.p12" -storepass:file "$keys/pass" \
        -alias rc -keyalg RSA -keysize 3072 -validity 3650 -dname "CN=BreakGod Local Test"
fi
"$sdk" sign --ks "$keys/rc.p12" --ks-pass "file:$keys/pass" --ks-key-alias rc \
    --out build/FastCars-Android-test.apk build/android/unsigned.apk
"$sdk" verify --verbose build/FastCars-Android-test.apk
"$(dirname "$sdk")/zipalign" -c -P 16 4 build/FastCars-Android-test.apk
"$(dirname "$sdk")/aapt" dump badging build/FastCars-Android-test.apk | grep -E "^package:|^native-code:|^sdkVersion:"

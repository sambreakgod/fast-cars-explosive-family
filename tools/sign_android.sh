#!/usr/bin/env bash
# Run in the publisher's signing environment. There is no test-key fallback.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?Android SDK required}" "${ANDROID_KEYSTORE:?Publisher keystore required}"
: "${ANDROID_ALIAS:?Publisher alias required}" "${ANDROID_STORE_PASS:?Store password required}"
: "${ANDROID_KEY_PASS:?Private key password required}" "${ANDROID_CERT_SHA256:?Expected signing certificate digest required}"
sdk=$(find "$ANDROID_HOME/build-tools" -maxdepth 2 -name apksigner | sort -V | tail -1)
test -x "$sdk"
mkdir -p build/android
touch build/.gdignore
stage="$(mktemp -d "$PWD/build/android/publish.XXXXXX")"
godot --headless --export-release Android "$stage/unsigned.apk"
"$sdk" sign --ks "$ANDROID_KEYSTORE" --ks-key-alias "$ANDROID_ALIAS" \
  --ks-pass env:ANDROID_STORE_PASS --key-pass env:ANDROID_KEY_PASS \
  --out "$stage/signed.apk" "$stage/unsigned.apk"
"$sdk" verify --verbose --print-certs "$stage/signed.apk" >"$stage/certificate.txt"
actual=$(awk '/Signer #1 certificate SHA-256 digest:/ {print $NF}' "$stage/certificate.txt")
expected=$(printf %s "$ANDROID_CERT_SHA256" | tr -d ':' | tr A-F a-f)
[[ -n "$actual" && "$actual" == "$expected" ]] || { echo 'Unexpected signing certificate' >&2; exit 1; }
"$(dirname "$sdk")/zipalign" -c -P 16 4 "$stage/signed.apk"
mv "$stage/signed.apk" build/FastCars-1.8.0-Android-release.apk

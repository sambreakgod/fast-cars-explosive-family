#!/usr/bin/env bash
# Source in Bash to put the pinned Linux editor on PATH.
set -euo pipefail
version=4.7.2
base="https://github.com/godotengine/godot-builds/releases/download/$version-stable/Godot_v$version-stable"
templates="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$version.stable"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/family-godot"
mkdir -p "$templates" "$cache"
export PATH="$cache:$PATH"
if ! godot --version 2>/dev/null | grep -q '^4\.7\.2\.stable'; then
    curl -fLsS --retry 3 "${base}_linux.x86_64.zip" -o "$cache/editor.zip"
    echo "9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65  $cache/editor.zip" | sha512sum -c -
    unzip -oq "$cache/editor.zip" -d "$cache"
    ln -sf "Godot_v$version-stable_linux.x86_64" "$cache/godot"
fi
if ! echo "33a52b6d9b1ce32d3683caaa3ea4b997a3f84c76a92a2e4a98a115b46da55d887854c9ef49bbf3b45b9629938110837978132c3a8cda26d278eb020bd6a9b8ea  $templates/web_nothreads_release.zip" | sha512sum -c --status -; then
    curl -fLsS --retry 3 "${base}_export_templates.tpz" -o "$cache/templates.tpz"
    echo "ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079  $cache/templates.tpz" | sha512sum -c -
    unzip -ojq "$cache/templates.tpz" 'templates/web_nothreads_*.zip' 'templates/windows_release_x86_64*.exe' -d "$templates"
    unlink "$cache/templates.tpz"
fi
godot --version

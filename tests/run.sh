#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
export FAMILY_TEST=isolated
godot --headless --check-only -s scripts/game.gd
timeout 90 godot --headless --script tests/smoke.gd 2>&1 | tee "$XDG_DATA_HOME/test.log"
grep -q 'FAMILY TEST: .* 0 failures' "$XDG_DATA_HOME/test.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/test.log" || exit 1
timeout 20 godot --headless --script tests/reload.gd
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/opening.gd 2>&1 | tee "$XDG_DATA_HOME/opening.log"
grep -q 'PASS opening five waves' "$XDG_DATA_HOME/opening.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/opening.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/beta3.gd 2>&1 | tee "$XDG_DATA_HOME/beta3.log"
grep -q 'BETA 3: .* 0 failures' "$XDG_DATA_HOME/beta3.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/beta3.log" || exit 1

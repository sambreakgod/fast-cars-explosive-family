#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
export FAMILY_TEST=isolated
unset FAMILY_CAMPAIGN FAMILY_TOUR
godot --headless --check-only -s scripts/game.gd
timeout 90 godot --headless --script tests/smoke.gd 2>&1 | tee "$XDG_DATA_HOME/test.log"
grep -q 'FAMILY TEST: .* 0 failures' "$XDG_DATA_HOME/test.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/test.log" || exit 1
timeout 20 godot --headless --script tests/reload.gd
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/opening.gd 2>&1 | tee "$XDG_DATA_HOME/opening.log"
grep -q 'PASS opening ten waves' "$XDG_DATA_HOME/opening.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/opening.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/beta3.gd 2>&1 | tee "$XDG_DATA_HOME/beta3.log"
grep -q 'BETA 3: .* 0 failures' "$XDG_DATA_HOME/beta3.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/beta3.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/beta4.gd 2>&1 | tee "$XDG_DATA_HOME/beta4.log"
grep -q 'BETA 4: .* 0 failures' "$XDG_DATA_HOME/beta4.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/beta4.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
FAMILY_CAMPAIGN=1 timeout 120 godot --headless --script tests/opening.gd 2>&1 | tee "$XDG_DATA_HOME/campaign.log"
grep -q 'PASS campaign' "$XDG_DATA_HOME/campaign.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/campaign.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 20 godot --headless --script tests/audio.gd 2>&1 | tee "$XDG_DATA_HOME/audio.log"
grep -q 'PASS audio mixer' "$XDG_DATA_HOME/audio.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/audio.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/beta5.gd 2>&1 | tee "$XDG_DATA_HOME/beta5.log"
grep -q 'BETA 5: .* 0 failures' "$XDG_DATA_HOME/beta5.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/beta5.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/beta6.gd 2>&1 | tee "$XDG_DATA_HOME/beta6.log"
grep -q 'BETA 6: .* 0 failures' "$XDG_DATA_HOME/beta6.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/beta6.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/release.gd 2>&1 | tee "$XDG_DATA_HOME/release.log"
grep -q 'RC: .* 0 failures' "$XDG_DATA_HOME/release.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/release.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/patrol.gd 2>&1 | tee "$XDG_DATA_HOME/patrol.log"
grep -q 'PATROL: .* 0 failures' "$XDG_DATA_HOME/patrol.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/patrol.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/carnage.gd 2>&1 | tee "$XDG_DATA_HOME/carnage.log"
grep -q 'CARNAGE: .* 0 failures' "$XDG_DATA_HOME/carnage.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/carnage.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/lab.gd 2>&1 | tee "$XDG_DATA_HOME/lab.log"
grep -q 'LAB: .* 0 failures' "$XDG_DATA_HOME/lab.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/lab.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/tour.gd 2>&1 | tee "$XDG_DATA_HOME/tour.log"
grep -q 'TOUR: .* 0 failures' "$XDG_DATA_HOME/tour.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/tour.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
FAMILY_TOUR=1 FAMILY_CAMPAIGN=1 timeout 120 godot --headless --script tests/opening.gd 2>&1 | tee "$XDG_DATA_HOME/route.log"
grep -q 'PASS tour' "$XDG_DATA_HOME/route.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/route.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/throttle.gd 2>&1 | tee "$XDG_DATA_HOME/throttle.log"
grep -q 'THROTTLE: .* 0 failures' "$XDG_DATA_HOME/throttle.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/throttle.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/definitive.gd 2>&1 | tee "$XDG_DATA_HOME/definitive.log"
grep -q 'EDITION: .* 0 failures' "$XDG_DATA_HOME/definitive.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/definitive.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 90 godot --headless --script tests/showroom.gd 2>&1 | tee "$XDG_DATA_HOME/showroom.log"
grep -q 'SHOWROOM: .* 0 failures' "$XDG_DATA_HOME/showroom.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/showroom.log" || exit 1
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
timeout 20 godot --headless --script tests/beta_ready.gd 2>&1 | tee "$XDG_DATA_HOME/beta.log"
grep -q 'PASS beta feedback' "$XDG_DATA_HOME/beta.log"
! grep -q 'ERROR:' "$XDG_DATA_HOME/beta.log" || exit 1

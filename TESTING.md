# Beta Ready · 1.8

- Run `tools/web.sh`. The suite includes both campaigns, the ten-wave unupgraded opening, recovery after a partial temporary write, separate menu and pause return paths, meter timing, and overlapping audio limits.
- To reproduce the browser upgrade, extract the 1.7 web ZIP into `build/previous` with index.html at its root. Run `python tests/upgrade.py` with Playwright, Chromium and a fresh 1.8 web build. Allow two minutes for the worker update. The test compares complete exported saves before and after an in-place cache upgrade and intercepts both GitHub drafts locally.
- Serve build/web on port 3000 and run tests/browser.py, tests/club.py, tests/showroom.py, tests/transfer.py and tests/browser_audio.py with Python. Run tests/offline.py separately.
- On a display, run the rendering benchmark from the project root after import. Output includes all frames from the initial blast through cleanup, in milliseconds. Run in an isolated directory to protect existing progress.

```bash
mkdir -p build
XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")" FAMILY_TEST=isolated godot --audio-driver Dummy --disable-vsync --script tests/burst.gd
```

## Baseline observations

- The seeded stock touch simulation cleared the first ten Story waves in 45.8–49.2 seconds per wave, earning 125 coins on wave one and 1,440 total by wave ten. This buys two first tiers after the first wave and all seven first tiers plus several further upgrades by wave ten. The tier-three fifty-wave simulation earned 8,607 against 5,880 for all base upgrades. It starts with free upgrades and can inspect enemy state. Retain prices until human testing.
- The Linux llvmpipe software renderer at a 1280 × 720 window measured median / p95 / worst intervals of 12.10 / 32.29 / 86.23 ms for 60 simultaneous wrecks, and 10.04 / 21.89 / 63.22 ms with reduced effects. Each setting used 300 frames after warm-up. Long frames remain above 16.7 ms. Repeat on target GPUs and phones before making performance claims.

## Device sign-off

Follow [the tester guide](BETA.md). Record build, device, OS version, browser, input method, first confusing action, wave reached, first purchase, sound concerns, peak frame time and any reproducible defect.

- [ ] Android Chrome and installed APK on a physical phone
- [ ] iPhone Safari and Home Screen relaunch
- [ ] Windows portable and installer, including a real controller
- [ ] First-time player completes practice, then reaches a boss without help
- [ ] Normal and reduced effects during sustained play, offline relaunch, audio interruptions, simultaneous drag and fire, screen rotation and safe margins

# Showroom Showdown checks

- Run tools/web.sh. The 28 new checks include 1.6 migration, per-car parts, model locks, movement, three complete timed runs, a forced collision, Derby settlement, rank abilities, rematches, daily and weekly payouts, events and bonus return.
- Serve build/web on port 3000. Run python tests/showroom.py and python tests/browser.py. Check the keyboard and touch routes into racing and back. On hardware check gamepad disconnect, drag and boost together, and three successive track changes.
- Finish a campaign boss and start a bonus sprint. Return from both the podium and the pit screen. Check the next wave, campaign score, ammo, health and purchased upgrades. Confirm only the racing rewards changed.
- Inspect the release artifact checksums and draft from the main-branch workflow. Confirm the draft stays unpublished and excludes test signing credentials and APKs. Test the installer and phone before release.

# Arcade Definitive Edition checks

- Run tools/web.sh. The 22 extra checks cover save compatibility, slot bonuses, guard, late civilian spawns, grades, scorecard resets, co-op, cosmetic codes and prices.
- Serve build/web on 127.0.0.1 port 3000. Run python tests/browser.py and python tests/browser_audio.py --street. Serve build/itch on 127.0.0.1 port 3001 after running tools/package.sh. Run python tests/definitive.py for embedded play.
- On hardware, compare reduced effects, shape cues and large targets. Try mixed gamepad and touchscreen play with Touch guard enabled. Check civilian warnings at every weapon range and confirm the app pauses on disconnect.
- Install and uninstall the unsigned Windows build in a clean standard user account. Check the Start menu, gamepad control, existing saves and update behaviour. Test the APK on an Android phone, repeat on mobile Safari, and check the signing certificate before production distribution.

# Full Throttle checks

- Run tools/web.sh for the full suite, including tests/throttle.gd, save migration, four weapons, rematches, prestige and 13 music loops.
- Serve build/web on port 3000. Run python tests/throttle.py, python tests/street.py and python tests/browser_audio.py --street. Check Boost selection with touch, delayed impacts, co-op, master mute and resume.
- Confirm the two secret crews in Career after unlocking. Compare the voice mix, impact timing, gear shifts and handset speakers with headphones. Try reduced effects and check frame pacing during a tanker chain on physical devices.

# Family Forever checks

- Run tools/web.sh for both campaign simulations and the 33 World Tour checks. They cover 1.3 backup import, checkpoints, armour, weather, ambushes, unlocks, both endings and gallery isolation.
- With build/web served on port 3000, run python tests/tour.py and python tests/browser.py. Verify World Tour, theatre, original story, map, menu, pause, retry and mobile HUD. Use tests/club.py, tests/street.py, tests/carnage.py and tests/lab.py for the Arcade routes.
- On a phone, check that the armour ring and damage smoke remain distinct in each storm. Try the large target setting and controller navigation. Check film playback, skipping and returning to the gallery with reduced effects.
- Play the three ten-wave legs and collect a badge in each city. After the alternate ending, watch through the credits and check both endings in the gallery. Revisit Miami and check that the original Story stars remain intact.

# Babygeddon checks

- Run tools/web.sh for the full suite including tests/lab.gd. The 45 lab checks exercise migration, all six launches, effect timing, range isolation, upgrades, no repairs, minute rewards, boss arrival, achievements and costume persistence.
- Serve build/web on port 3000 and run python tests/lab.py. Check title, Career, Baby Lab, firing range and Survival in Chromium. Run tests/browser.py and tests/transfer.py for desktop, mobile emulation and backups.
- On physical devices, equip all six babies. Confirm pointer, touch, keyboard and gamepad selections. Compare Midnight and classic sprites after relaunch. Try firing beside civilians with delayed and homing attacks.
- Survive three minutes with overlapping fields, record frame times and check speaker levels. Confirm no free repairs at a minute boundary, no score farming in the range, and the next run starts with zero perks.

# Maximum Carnage checks

- Run tools/web.sh for 37 additional checks in tests/carnage.gd. These cover old backup import, both stages of bridge collapse, replay isolation, attack warnings, four boss victories and medal persistence.
- Serve build/web on port 3000. Run python tests/carnage.py with Chromium, Playwright and Pillow to enter the arena, drop the left span, pause, watch the replay and return.
- On hardware, test both flyovers with touch assist and reduced effects. Test co-op replays with two controllers, including a disconnect. Confirm old recordings disappear at the next wave.
- Play each duel with stock gear. Check the secret unlock after restarting, first-win bonuses, counter windows and rematches. Profile a late Endless chain with highlights enabled.

# Street Wars test checklist

- Run tests/run.sh for the 18 additional patrol checks. These cover simulated controller events, concurrent launches, civilian penalties, barriers, record isolation and RC1 backup migration.
- Serve build/web on port 3000. Run python tests/street.py for both menu routes and python tests/browser_audio.py --street for gameplay levels, mute and resume.
- Check two physical controllers, one controller with mouse, and I/J/K/L with U while P1 fires. Disconnect each pad mid-shot. Resume and verify no stuck inputs.
- Check a wanted racer at both screen edges with reduced effects on and off. Confirm the roadblock expires after one hit and escorts pass safely.

## Release candidate checks

- Run tools/web.sh to include tests/release.gd for simulated gamepad input, transfer integrity, undo, tankers, finishers, the Phantom unlock and the idle display.
- Serve build/web on localhost port 3000. Run python tests/transfer.py with Chromium and Playwright to download, replace and undo a profile.
- On Windows x64 extract the ZIP and start the EXE. On Android install the signed test APK. Check audio, overlays, pause/resume, persistence and safe areas on physical hardware.
- Exercise mapped Xbox, PlayStation and generic pads on native and web builds. Disconnect during fire, reconnect and resume. Verify trigger release and stick dead zones.
- Verify the five gallery unlocks, all three customisation slots after restart, the first Phantom reward and subsequent rematches. Repeat with reduced effects.
- Review the trailer opening and closing titles, audio fades and all eight screenshots before distribution.

Run from the project root after importing in Godot. The test runner uses an isolated temporary data directory under build. It never writes the player's save.

## Automated coverage

- [x] Run tools/web.sh using Godot 4.7.2. Check import, script parsing, test exit status, non-empty export files and disabled threading.
- [x] Run tests/run.sh. Expect 192 base checks, 49 Beta 3 checks, 29 Beta 4 checks, 29 Beta 5 checks 45 Beta 6 checks, 18 RC1 checks and 18 patrol checks, a save reload check in a second Godot process and a separate five-wave playthrough.
- [x] Verify legacy star migration, locked wave handling, replay and retry, best ratings, outfits, unlock notices, pickups, reduced effects, timed boss intros and attack changes across all five bosses.
- [x] Verify cooldown, indicated landing position, touch drag and release, split shots, delayed sticking, sonic stun, bounce, stock consumption and nuclear civilian immunity.
- [x] Verify exact chain score and combo tiers, civilian and pedestrian penalties, ordinary, heavy and boss escapes, defeat, restart, pause and Family First.
- [x] Simulate 50 story waves. Check wave timing, all ten boss spawns, victory, achievement and area progression. This uses direct impact calls with civilians isolated. It checks the rules and schedule, not human difficulty.
- [x] Check all six mode starts, purchase and reload an upgrade, reject malformed JSON and preserve high scores across a process restart.
- [x] Verify assisted lead, assist toggle, stun, arc endpoints, boss warning priority and boss HUD cleanup.
- [x] Run tests/opening.gd through the test runner. This plays the first ten waves at a simulated 60 updates per second with touch input, cooldowns and civilians. It requires the boss warning, a close pair and a combo. It is separate from the 50-wave schedule test.
- [x] Destroy 60 cars simultaneously and verify effect cleanup. This test measures simulation time only.
- [x] Serve build/web and run python tests/browser.py. Check Chromium desktop and a landscape touch viewport. Capture menus, inspect the rendered canvas, drag Tin in the touch viewport, select Fat Freddie, fire, pause and restart. Screenshots go to build/checks. Browser automation uses a fresh profile and checks console errors.

- [x] Verify intro skip, automatic panels, all city transitions, ending, stock daily loadout, repeatable roster, medal rollover, difficulty, secret suit, traffic variants and civilian warning.
- [x] Run the extended tests/opening.gd campaign through tests/run.sh with tier-three upgrades, civilian traffic, touch targeting and active cooldowns. The simulated player reads vehicle state and avoids projected civilian hits. A separate opening run uses no upgrades.
- [x] Run `python tests/offline.py` after the web build. The test serves a nested path, waits for service worker activation, stops the HTTP server, disables network access and reloads the game in Chromium.

- [x] Verify safe and unsafe precision shots, breakable signs, streak resets and rewards, simultaneous drag and aim, phase-three telegraphs, all five special attacks, and frozen traffic and firing during boss finishes.

- [x] Check tutorial isolation, five consecutive bosses, early counters and late cancellations, mission claim limits, weekly rollover, garage navigation and the seventh outfit in tests/beta6.gd.
- Run `python tests/club.py` against the exported game on port 3000. Touch through the tutorial, settings and challenges and inspect the captured gallery, guide and Boss Rush screens in build/checks.

## Audio checks

- Run `tests/run.sh` to check imported loops, crossfade completion, saved levels, master mute and returning to a paused wave.
- Serve the web export on port 3000 and run `python tests/browser_audio.py`. This records the browser mix while firing, checks sampled peaks and verifies silence and recovery using the pause mixer. Inspect `build/checks/gameplay.webm` and `build/checks/mixer.png` for the result.

## Release playtest still needed

- [ ] Install on a physical phone and relaunch in airplane mode. Confirm a later release replaces the cached game after closing all tabs.

- [ ] Play ten uninterrupted waves without test helpers. Check health, supply and coin economy. Compare regular and major bosses.
- [ ] Complete a campaign manually with normal civilian traffic. Check late-game challenge balance, outfits, all achievements and maximum upgrade tiers.
- [ ] Test real Android Chrome and iOS Safari. Check multi-touch movement while firing, cutouts, orientation changes, music resumption and persistence after closing the browser.
- [ ] Measure sustained 60 FPS and frame-time spikes during mass explosions on representative phones and PCs. Listen for clipping with several engine and blast effects.
- [ ] Test native packaged desktop and mobile builds, Safari and Firefox. Verify Pages after enabling Actions and pushing main.

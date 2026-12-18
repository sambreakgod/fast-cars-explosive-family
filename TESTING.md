# Beta test checklist

Run from the project root after importing in Godot. The test runner uses an isolated temporary data directory under build. It never writes the player's save.

## Automated coverage

- [x] Run tools/web.sh using Godot 4.7.2. Check import, script parsing, test exit status, non-empty export files and disabled threading.
- [x] Run tests/run.sh. Expect 184 passing checks plus a save reload check in a second Godot process.
- [x] Verify cooldown, indicated landing position, touch drag and release, split shots, delayed sticking, sonic stun, bounce, stock consumption and nuclear civilian immunity.
- [x] Verify exact chain score and combo tiers, civilian and pedestrian penalties, ordinary, heavy and boss escapes, defeat, restart, pause and Family First.
- [x] Simulate 50 story waves. Check wave timing, all ten boss spawns, victory, achievement and area progression. This uses direct impact calls with civilians isolated. It checks the rules and schedule, not human difficulty.
- [x] Check all five mode starts, purchase and reload an upgrade, reject malformed JSON and preserve high scores across a process restart.
- [x] Destroy 60 cars simultaneously and verify effect cleanup. This test measures simulation time only.
- [x] Serve build/web and run python tests/browser.py. Check Chromium desktop and a landscape touch viewport. Capture menus, inspect the rendered canvas, select Fat Freddie, fire, pause and restart. Screenshots go to build/checks. Browser automation uses a fresh profile and checks console errors.

## Release playtest still needed

- [ ] Play ten uninterrupted waves without test helpers. Check health, supply and coin economy. Compare regular and major bosses.
- [ ] Complete a campaign manually with normal civilian traffic. Check late-game challenge balance, outfits, all achievements and maximum upgrade tiers.
- [ ] Test real Android Chrome and iOS Safari. Check multi-touch movement while firing, cutouts, orientation changes, music resumption and persistence after closing the browser.
- [ ] Measure sustained 60 FPS and frame-time spikes during mass explosions on representative phones and PCs. Listen for clipping with several engine and blast effects.
- [ ] Test native packaged desktop and mobile builds, Safari and Firefox. Verify Pages after enabling Actions and pushing main.

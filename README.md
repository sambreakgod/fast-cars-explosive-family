# Fast Cars: Explosive Family

A Godot arcade game for solo play and local co-op from BreakGod Studios. NOS-2000 has watched too many street-racing films. Tin Petrol and Michelle Nitro defend a six-lane freeway with a squad of indestructible, parachute-equipped super babies.

![Title illustration](art/title.png)

## Beta Ready · 1.8

See the [playtest guide, feedback questions and troubleshooting](BETA.md). **Learn to play** is on the title screen. **Feedback** in Settings or either pause menu offers a live frame counter, bug reports and a survey. GitHub drafts contain the displayed diagnostics. Download or copy both forms locally for private feedback.

The save format is unchanged. Writes now finish in a temporary file before replacing the previous save. Large chains limit overlapping debris and score labels. Repeated sounds have lower levels, more spacing and subtle pitch variation.

## Showroom Showdown · 1.7

Choose **Arcade → Showroom / Race** or open **Showroom** at the top of the main Garage. Boy Racer is always available. Destroy a standard rival or a boss on the freeway to drive its model. The 15-car roster uses your existing trophy collection. Browse with Prev and Next. Each owned car keeps its own paint, wing, rims and underglow. Race settings are cosmetic and free.

- **Sprint** has a 32-second limit. Cycle between Sunset Strip (1,200 m), Midnight Mile (1,280 m) and Hell Run (1,350 m). The last two need some nitro. Beat the clock to earn 60 extra coins and unlock legendary gold paint for a third of the cars. Win all three to unlock every gold variant.
- **Bonus sprint** appears on Story and World Tour results after every boss wave. Return to Results from the race pause or podium screen to continue with your original score, defence and checkpoint.
- **Derby** is endless. Survive increasingly dense traffic and ram rivals with NOS. Passing a rival earns one coin, smashing one earns five, up to 180 per run. Blue lightning pickups add 40 fuel. A crash costs one hit point and slows you down.
- **Steer** with A/D, left/right, left stick, D-pad or by dragging across the road. Acceleration is automatic. Space, controller A or the yellow NOS button spends 50 fuel to boost and ram for 1.45 seconds. Escape, Start or the pause icon pauses. Finish a run for rewards. Quitting mid-race forfeits that run.

**Rewards** offers 50 daily coins and a 175-coin weekly contract. Resets use UTC midnight and Monday. Claim them locally, once per period. Race XP raises the driver rank at 100, 300 and 750 XP. Select Michelle for an extra hit point at 100 XP or Junior for faster NOS recovery at 300 XP. Beat each collected boss in a harder rematch with extra armour, faster attack cycles and escort cars for a first-win bonus of 125 coins. Story and Endless can also surprise you with extra pursuit traffic, a repair or a turbo drop after wave three.

Earn Finish Line for winning a sprint, Scrap King for surviving 30 seconds in Derby, Golden Keys for all three courses and Vengeance for a boss rematch victory. High scores shows the original eight achievements. Career and Rewards show the additional medals.

### Release downloads

The Showroom downloads workflow runs when project.godot changes on main or when dispatched on main. It packages web, itch, portable Windows, per-user installer, source and checksums, uploads a workflow artifact and creates an unpublished draft for the version in project.godot. It refuses to replace a published release or update a draft from a different commit. Production signing remains a publisher step. Test APKs are excluded. Use tools/web.sh, tools/windows.sh, tools/package.sh --desktop-web and tools/downloads.sh to reproduce from a clean checkout with NSIS 3 installed. For the staged preview use tools/showroom_reel.sh with a display and FFmpeg.

## Arcade Definitive Edition · 1.6

- In the Story opening, Michelle offers one extra delivery in slot 3 or 5. Choose either or continue without it. Replays in the theatre never grant supplies.
- Open **Run stats** after clearing a wave, losing, or while paused. Deliveries combine Tin's throws and co-op air support. Twins and secondary attacks count as one throw. A restart starts a fresh run. Stars, story records and achievements still use the previous scoring rules.
- **Settings → Touch + FX** adds Shape cues (X for rivals, O for safe traffic) and Touch guard. Guard holds assisted or direct touch fire when a civilian is predicted near the initial impact. Keep aiming to resume. Bounces, delayed attacks, turret shells and moving targets can still hit civilians. Mouse fire stays manual. Reduced effects shortens trails and skips debris.
- Upgrades now cost 60, 105, 155, 220 and 300 coins. The full set costs 5,880 coins. No prior purchases change. Three letters in Credits reveal a pair of session-only visual cheats. Try the AI's initials in both directions.

| Wave grade | Requirement |
| --- | --- |
| S+ | No faults and at least three bullseyes |
| S | No faults |
| A / B | One / two faults |
| C | Three or four faults |
| D | Five or more faults, or a lost wave |

A civilian penalty counts as two faults, an escape as one. A bullseye is a direct hit with a precision-capable delivery. The stats screen shows run totals and the current wave separately.

### Packaging 1.6.0

Run tools/web.sh and tools/native.sh, then tools/package.sh with NSIS 3 on PATH. The per-user Windows installer and portable archive are unsigned. The installer adds a Start menu shortcut and an uninstaller that preserves user saves. Upload the itch ZIP as an HTML game with index.html at the root, 16:9 landscape, fullscreen allowed. It excludes the Pages service worker. The Pages ZIP supports offline use.

For a production Android APK, use tools/sign_android.sh on the signing machine with ANDROID_HOME, ANDROID_KEYSTORE, ANDROID_ALIAS, ANDROID_STORE_PASS, ANDROID_KEY_PASS and ANDROID_CERT_SHA256 supplied by the publisher. The expected digest identifies the trusted signing certificate. Never commit credentials or distribute the local test APK as a production build.

Run tools/definitive_reel.sh with a display, FFmpeg and zip for a staged trailer with in-engine sound and screenshots. Use a draft GitHub release for review before making downloads public.

## Full Throttle · 1.5

Open **Arcade → Baby Lab → Boost**. Pick a portrait, then Equip. The four Boost weapons share slot upgrades and Midnight access with the original lab. Switch back with Classic. Restore returns that slot to stock. The firing range uses the selected page with infinite ammo and a disposable profile.

| Slot | Boost | How to use it |
| --- | --- | --- |
| 4 | Baby Shark Tank | Drop a turret near traffic. It fires up to four guided shells in 2.2 seconds. Keep civilians clear of the impacts. |
| 5 | Grand Theft Toddler | Steal a nearby ordinary rival and ram the next target. The car explodes after 0.55 seconds even if alone. The ram spares civilians. |
| 6 | The Mother-in-Law | Reverse ordinary rivals in the circle for 1.5 seconds. Follow up with a blast. |
| 7 | Tax Deduction | Earn eight extra coins per wreck, including the chain. Normal civilian penalties apply. |

Black Hole Barry remains in Classic slot 3. Stock-only events still use the original weapons. Daily rotates between rapid fire, faster traffic and wider blasts at midnight UTC.

In **Arcade → Street Wars**, Axel and Clutch take turns challenging you. Each remembers the last result. Look for fuel tankers in pairs and hit them to set off a chain. Win three bounties to unlock the Pit Bots crew. Finish all 50 Story waves to unlock Pit Devils. These alternate characters use the same controls and stats. Select unlocked teams under **Arcade → High scores → Career → Suit**. Finishing the story adds one prestige rank and resets the story checkpoint to wave one. Each rank adds five coins per story checkpoint clear up to 25 extra coins. Existing completed campaigns start at rank one.

Turn up Voices in the mixer to hear the new synthetic announcer. The firing range, Survival and Daily share a new music loop. Reduced effects skips engine debris and wet road reflections. Run tools/throttle_reel.sh with a display and FFmpeg to record 15 seconds of staged gameplay with the in-game mixer.

## Family Forever · 1.4

Choose **Story** to play the original five cities or **World Tour** for a separate 30-wave campaign. Both share upgrades, coins and cosmetics. World Tour is available from the start. Each city has ten waves and two boss encounters.

| City | Weather | Boss |
| --- | --- | --- |
| Miami Vice Grip | Flash floods make rivals weave | Hydro Planer |
| Dubai or Die | Sandstorms push rivals to the right | The Gold Standard |
| Motor Hell | Heat surges trigger bursts of speed | Infernal Combustion |

Watch the weather countdown above the ammo bar. Every wave brings two cyan armoured vans at nine seconds. One hit breaks the armour. A second costs city defence. Escort both vans in a single wave to collect that city's badge. At 23 seconds a captain ambushes the convoy route with two flankers. Destroy the captain for a 750-point bonus.

Clear the tour to see its ending. Earn one convoy badge in each city and clear wave 30 for the alternate ending. Let the final scene play through for the post-credits gag. **Arcade → Story theatre** replays unlocked scenes from either campaign without changing your checkpoint.

**Arcade** also contains Endless, Survival, Street Wars, Maximum Carnage, Challenges, Learn to play, High scores, Credits and Baby Lab. The title screen keeps Story, Map, World Tour, Arcade, Garage and Settings within one tap.

## Babygeddon · 1.3

Open **Arcade → Baby Lab**. Choose a portrait and select **Equip** to replace that slot, or **Restore** to switch back. The cyan square marks equipped babies. Slots 1 and 8 stay fixed. Practice, Daily and Weekly always use the original kit. Previously saved profiles start with the original kit.

| Slot | New baby | Effect |
| --- | --- | --- |
| 2 | Magnetic Maggie | Pulls enemies together for a blast after 0.44 seconds |
| 3 | Black Hole Barry | Spins enemies inward for 1.25 seconds before detonating |
| 4 | Disco Dave | Makes nearby rivals dance and slows their advance |
| 5 | Electric Eddie | Jumps between nearby rivals with a chain of electrical blasts |
| 6 | Ice Ice Baby | Freezes cars and makes them slide into another lane |
| 7 | Rambo Junior | Launches a salvo of homing rockets at separate targets |

Each upgrade adds eight pixels of reach. Disco and ice upgrades extend the effect. Eddie and Junior gain another target per tier. The three tiers cost 75, 150 and 225 coins per baby. Watch for civilians near secondary targets and delayed explosions.

**Firing range** gives you all six new babies with unlimited ammo. Choose a portrait before entering to select your starting weapon. Use Pause → Baby Lab to leave. Practice kills, coins and achievements stay in a temporary profile.

**Survival** starts one continuous run with a single city defence meter. No repairs or wave breaks. A random perk and extra ammunition arrive every minute. Bosses arrive every three minutes. Repair crates become turbo boosts. Pause stops the run timer. Best time and score persist, but the current run ends when you quit. Survive one minute for the first three Midnight costumes and three minutes for the other three. Select the suit button in Baby Lab to switch each one.

**Arcade → High Scores → Career** shows records and three new medals. Wreck five enemies in one blast for Pileup Pro. Fire all six new weapons outside the range to earn Full House and the Mint outfit. Ten boss wins unlock Boss Breaker and Ember. Cycle unlocked looks with the Career suit button. Boss wins, largest pileup and lab launches start tracking in 1.3. Existing lifetime kills, coins earned and bullseyes carry over.

## Maximum Carnage · 1.2

Choose **Arcade → Maximum Carnage**. Each duel starts with full health. Clear the boss and any surviving escorts to earn the first-win bonus of 100 coins. The three initial wins reveal Karen in a Caravan. Wins and the best duel score are saved separately from Story.

| Rival | Counterplay |
| --- | --- |
| The Mothertrucker | Watch for a jackknife. Detonate the dropped tanker when the cab passes close. |
| Carzilla | Destroy the escorts before the scrap magnet absorbs them for repairs. |
| The Undertaker | Save area damage for the returning wrecks with cyan halos. |
| Karen in a Caravan | Aim for the return lane after the trailer swings out. |

Hit the yellow counter ring for extra damage. When it turns cyan, a direct hit can cancel the attack.

**Flyovers** appear in Story from wave 4, Endless, Street Wars and Maximum Carnage. Hit a striped chevron with an explosive delivery to drop the span inward after 0.45 seconds. Each span works once. Falling debris spares civilians, but the initial delivery still carries the normal penalty.

**Replay** appears on Pause and after a wave with a recorded kill or collapse. Watch the strongest moment on a half-speed loop, then choose Back. Boss knockouts take priority. The replay is a short in-memory reconstruction of the action without the live HUD or recorded audio. Starting a new wave clears it.

## Street Wars · 1.1

Select **Arcade → Street Wars 1–2P**. Both modes run endless waves with a boss every fifth wave. A yellow **Wanted** tag marks a two-hit racer worth 500 extra points. A police warning precedes each striped roadblock. The barrier stops one ordinary hostile for 2.2 seconds. Bosses and civilians pass through.

- **Solo pursuit** uses the regular controls, including touch. The helicopter follows wanted cars.
- **Local co-op** adds traffic. P1 controls Tin and the special ammo. P2 pilots the helicopter by moving the cyan reticle and fires unlimited standard deliveries on a separate cooldown. Both players share points, city health, combos, Family First and civilian penalties.

| Connected controllers | P1 on the bridge | P2 in the helicopter |
| --- | --- | --- |
| None | Mouse and A/D | Aim with I/J/K/L. Hold U to fire. |
| One | Mouse and A/D | Right stick and RT/R2 or A/Cross |
| Two | First controller | Second controller, right stick and RT/R2 or A/Cross |

Connect the controllers and press a button on each before starting in a browser. Either controller can pause with Start. On disconnect, reconnect before resuming to keep both seats. Seats are assigned again on resume. Shared-screen co-op needs a keyboard or controllers for P2.

Each mode has its own local record on the Street Wars screen. Neither advances the campaign. RC1 saves and backup codes load with both new records set to zero. Keep a copy of your older backup if you plan to return to RC1.

## Definitive Edition · 1.0 RC1

Finish a wave on a streak of three or more to trigger slow motion with full effects enabled. Watch for explosive tankers from wave four in Story and Endless. Knock down six roadside signs in a single wave to unlock the Phantom duel in **Garage → Style → Art Gallery**. The first victory pays 200 coins. Style also lets you change hair, eyewear and cybernetic arms. Reach each city or collect its boss print to reveal its poster.

The studio animation leads into the title screen. After 24 idle seconds the cabinet starts cycling through animated artwork. Press a button to return.

### Gamepad

Use the D-pad in menus, A/Cross to select and B/Circle to go back. Move with the left stick and aim with the right. Hold RT/R2 or A/Cross to fire, cycle ammunition with the shoulder buttons, collect at the reticle with X/Square and activate Family First with Y/Triangle. Start/Options pauses. Disconnecting the active pad pauses gameplay. Browser support varies by gamepad mapping.

### Move a save

In **Settings → Saves**, choose **Export**. Keep the downloaded text file on web or save the copied code on native platforms. On the other device choose **Paste → Review**, verify the wave and coins, then **Replace**. **Review undo** lets you restore the profile from before the last import. Transfers include settings. The checksum detects corruption. The code is unencrypted, so keep it private.

### Native test builds and press kit

Extract the Windows x64 ZIP and keep FastCars.exe beside FastCars.pck. The executable is unsigned. The Android APK uses a local test key for sideloading on ARM64 or x86-64 devices. Different builds signed with different keys cannot update each other. Export your save before uninstalling.

To rebuild on Linux, install the standard Godot 4.7.2 export templates, a JDK, Android SDK platform and build tools, OpenSSL and zip/unzip. Configure the SDK and Java paths in Godot, set ANDROID_HOME and run tools/web.sh followed by tools/native.sh. Keep the test key under the local data directory private. Use separate production signing for any public release.

Run tools/reel.sh with a display and FFmpeg to create build/FastCars-Press.zip. It includes the cover, eight screenshots and a 24-second trailer rendered from scripted scenes with a music overlay.
Run tools/tour_reel.sh with the same prerequisites to render build/WorldTour.mp4, a 12-second preview of staged gameplay with track11.ogg.

## Family Business

Select **Arcade → Learn to play** for a three-step practice session. Hit the marked rival, switch to Fat Freddie to take out a pair, then activate Family First. Practice does not affect scores, coins or story progress. The first three story waves have lighter traffic.

Open **Arcade → Challenges → Boss Rush / Missions / More** for the following options.

- **Boss Rush** pits you against all five bosses in sequence. Defence carries over with the usual between-wave repairs. Hit within the yellow warning ring for two extra damage. The ring turns cyan in the last 0.48 seconds, when a direct hit can also cancel the attack. A counter knockout triggers a special finish. Win all five for 100 extra coins.
- **Weekly** uses stock gear and a rotating city, enemy roster and objective. Clear the wave and meet the goal for 150 extra coins once each week. Your weekly record and reward reset on Monday at midnight UTC.
- **Missions** pays 75 coins per completed objective. Select Claim to collect each reward once.
- **Ammo guide** animates all eight delivery types. Tap a portrait to preview the shot.
- **Collection** shows 15 original side-view designs. Destroy each of the ten regular rivals and five bosses to reveal them. Boss prints include a skyline and battle rig. The collection is also accessible from the Garage. Unlock the Ghost suit and collect all five boss prints for the Viper suit.

Existing saves retain progress, purchases and audio preferences. The collection and precision mission track hits from Beta 6 onward. Lifetime kills count toward the first mission.

Use **Settings → Touch + FX** to increase touch target sizes, change drag speed or disable dynamic lighting. Reduced effects also disables the helicopter and searchlight. Character voices remain optional and use offline speech synthesis.

## Arcade scoring

**Go for a bullseye.** Land Baby Boom, The Twins, NOS Baby or Bouncing Barry within 10 pixels of an unshielded target for 50 extra points. A precision kill with a civilian just outside the blast (within 12 pixels of the edge) earns another 150 points. Hitting a civilian with the same blast cancels both bonuses. Each bonus applies once per impact, independent of chain multipliers.

**Watch the streak counter.** Destroy 5, 7, 9, 11 or 13 enemies in a row depending on the city for 25 extra coins once per wave. Civilian hits and escapes break the streak. The six illuminated shoulder signs each award 50 points once per wave when caught in a direct explosion. Sonic and nuclear shots leave them intact.

**Read the boss warning.** In their last damage phase, bosses can double back, deploy flying cars, call in an armoured roadblock, send twin hot rods or accelerate all hostile traffic. Traffic and firing freeze briefly for each boss finish. Reduced effects shortens this pause and skips the close-up.

On touchscreens, hold Tin with one finger while aiming with another. A cyan line shows the lead provided by touch assist. The ring around the crosshair counts down to your next shot.

## Story and daily challenges

Start **Play** at wave one for the opening comic. Follow the story through four city transitions and the ending. Panels advance automatically. Choose Continue to move ahead or Skip to jump straight into action. The city map lets you replay unlocked waves directly.

- Choose **Cruise**, **Arcade** or **Overdrive** in Settings. This changes traffic density and speed. Campaign progress and mode records are shared across difficulties.
- Open **Arcade → Challenges → Daily** for a single wave with stock equipment and a daily enemy roster. The city rotates at midnight UTC. Enemy movements and drops can vary. Clear the wave for bronze, meet one optional objective for silver, or protect every civilian and stop every escape for gold. Gold unlocks a permanent prism trail. Records are local.
- Watch for police interceptors steering toward Tin, charging monster trucks, shielded lorries and weaving flying cars. The pink civilian warning predicts danger at first impact. Check the road again before a delayed detonation or bounce.
- Find a sixth suit by clearing wave 40 and collecting 100 story stars. Reduced effects turns off the Family First portrait flash and lightning.

## City map and rewards

**City map** shows the five stops and ten waves in each. Select a city to preview it, then select an unlocked wave. Story continues the current story checkpoint. Replaying an earlier wave can raise its star rating and earn coins without moving that checkpoint. A clear earns one star, protecting civilians earns another and preventing all escapes earns the third. Older saves get one star per recorded clear.

Boss introductions pause traffic briefly. As bosses take damage they transform, changing their attacks. Their warnings stay fixed until each move finishes. Aim above a shielded car to hit it from behind.

Every sixth wreck in a wave drops a crate. Bosses drop repairs. Tap the crate, click it or move Tin underneath to catch it. A red cross restores up to 12 defence, lightning grants six seconds of faster shots and gold ammo adds a special delivery. Uncollected drops expire. Reduced effects limits wrecks and rain and turns off debris, shake and flashes.

## Audio mixer

Open **Settings → Audio mixer** or pause a wave and select **Audio mixer**. Use the minus and plus buttons to adjust music, effects and voices in 10% steps. Master mute preserves all three levels. Music and effects start at 70%. Synthetic voices start muted and dialogue captions stay visible. Settings save automatically.

The soundtrack uses sixteen-bar stereo loops with a half-second crossfade between tracks. Pausing lowers the current track and keeps its place. Opening the mixer restores the gameplay volume for preview.

## Driving tips

The first three waves introduce predictable racers and paired targets. Hit one early while the pair is close enough to chain. Watch for the boss warning above the road on wave five. The segmented bar shows the boss's health and next move. The family fades when traffic approaches the bridge so you can see late targets.

Touch assist predicts where the nearest hostile will be when your shot lands. Hold to see the blast radius. Turn assistance off under Settings to aim manually. Your existing save works with this release.

## Play

Use Godot **4.7.2 standard** for the tested build. Import project.godot, open the project, and press F5. All game art and audio are included. No Python tooling is needed to play natively.

For browser play, extract the release ZIP into its own folder and run `python -m http.server 3000` from that folder. Open the server in a WebGL 2 browser. Directly opening index.html from disk prevents the browser from loading WebAssembly. The initial tap or click enables audio. Use landscape on mobile.

For offline play, load the game over HTTPS or localhost and leave the first visit online while the browser caches the game. Use Install app or Add to Home Screen where supported. Reopen the same site or installed app to play offline. Close all game tabs and reopen online to pick up a waiting update. Browser storage limits or clearing site data can remove the cached build and save.

| Action | Keyboard and mouse | Touch |
|---|---|---|
| Move | A/D or arrows | Drag Tin along the bridge |
| Launch | Aim and left click | Tap the freeway |
| Repeat standard shots | Hold left click | Hold on the freeway |
| Choose a shot | 1–8 or click a portrait | Tap a portrait |
| Family First | Space | Tap charged meter |
| Pause | Escape or pause icon | Pause icon |
| Menus | Arrows and Enter, or click | Tap |
| Fullscreen | F | Settings → Fullscreen, where supported |

When aiming manually, lead moving cars slightly. Aim for red chevrons. Protect cyan SAFE vans and walkers. A disguised sleeper becomes vulnerable when its red lights appear. A shield blocks hits from the front, so aim behind it. Destroying adjacent enemies can trigger a chain. Keep your streak for multipliers at 3, 6, 10 and 20 kills. The Family First gauge activates eight seconds of faster fire, larger blasts, slowed traffic and double points.

| Slot | Delivery |
|---|---|
| 1 | Baby Boom, unlimited outside Family Planning |
| 2 | The Twins, split across lanes |
| 3 | Fat Freddie, wide blast |
| 4 | Sticky Ricky, timed charge |
| 5 | NOS Baby, rapid impact |
| 6 | Crying Colin, sonic stun |
| 7 | Bouncing Barry, up to three rebounds |
| 8 | Nuclear Nigel, clears ordinary hostiles |

Special shots revert to Baby Boom. Earn coins to buy five tiers of seven permanent Garage upgrades. Complete story waves 3, 5 and 10 to unlock Rush Hour, Family Planning and Divorce Mode. Suits unlock after waves 5, 10, 20 and 40. Story saves the next wave, with an encounter every fifth wave. A boss escape costs 30 defence and requires retrying the wave. Regular waves take roughly 45–60 seconds. Endless starts at wave one. High Scores also shows the eight achievements.

The versioned save is user://family-v1.json. Browser storage is local to the site and browser profile. Clearing site data clears progress. Settings include touch assistance, sound, reduced effects and scanlines.

## Build and test on Linux x86-64

Use Bash, curl, unzip, sha512sum, timeout and Python 3. From the project root run the following.

```bash
source tools/install.sh
tools/web.sh
python -m http.server 3000 --bind 127.0.0.1 -d build/web
```

The installer reuses Godot 4.7.2 or downloads and verifies the official Linux editor and export templates. A fresh template download is about 1.2 GB. The web script imports assets, runs the isolated tests, and exports a single-threaded build. On other platforms install the matching official templates through Godot, export the Web preset to build/web/index.html and run `python3 tools/offline.py build/web` to package offline support. The project uses Compatibility rendering and nearest-neighbour 640 × 360 scaling.

Run `tests/run.sh` after changes. For browser checks use `python tests/browser.py` from another terminal with Chromium, Python Playwright and Pillow installed. See [TESTING.md](TESTING.md) and [ROADMAP.md](ROADMAP.md).

## Publish

Set GitHub Pages **Source** to **GitHub Actions** in the repository settings. Push to main or run Family Arcade on main to build and deploy. Pull requests only build and test. The workflow publishes build/web directly, with threading disabled and no cross-origin isolation requirement. The checked-in ZIP is a snapshot. Rebuild from source for later releases.

## Project map

- game.tscn and scripts/game.gd handle rendering, input, HUD and menus.
- scripts/cabinet.gd draws the campaign map, garage, scores and shared controls.
- scripts/freeway.gd runs traffic, waves, projectiles, scoring and boss logic.
- scripts/profile.gd owns versioned local storage and unlocks.
- sound.tscn and scripts/sound.gd manage music and pooled effects.
- [ASSETS.md](ASSETS.md) documents artwork, original sound generation and licensing.

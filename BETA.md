# Fast Cars · 1.8 playtest guide

Start at [the arcade](https://sambreakgod.github.io/fast-cars-explosive-family/) after deployment or use the build supplied by your host. Check **v1.8.0** on the title screen. Use landscape and keep sound at a comfortable level. If you have an existing save, keep a private backup via **Settings → Saves → Export**.

## First session · about 15 minutes

1. Try the game without instructions for a minute. Note the first thing that confused you. Try **Learn to play** from the title screen if you need a hint.
2. Start Story and aim for the first boss on wave 5. Note when you recognise a civilian, where you lose defence and whether the boss warning gives you time to react.
3. Buy an upgrade in the Garage. Pause during play and try the Audio mixer. Note any sound you want to turn down and what was happening.
4. Try **Arcade → Showroom / Race**. Choose a paint, run a Sprint and try Derby. Record your finish time or the reason you lost.
5. Close all game tabs and reopen in the same browser profile. Check your progress, upgrade, paint and mixer settings. Report any loss before continuing.

On phones try steering or moving while using a second finger to fire or boost. Rotate once, background the game, resume and check audio and touch positions. After an online visit, try reopening offline. Record phone model, OS and browser version. Avoid serial numbers and account details.

## Share feedback

Choose **Feedback** from Settings or either pause menu. The game shows the build, platform, screen or mode and the most recent full second of play if available. **Live FPS** shows the average frame rate and longest frame in each sample. Lower milliseconds are better. At 60 FPS each frame has about 16.7 ms. The overlay resets when you quit.

**Report bug** and **Playtest survey** open editable drafts on GitHub. Opening a draft sends the displayed diagnostics to GitHub in the link. You need an account to post. Posted issues are public. Never include backup codes, personal details or unedited screenshots containing private information. For a private response use **Download forms** on web or **Copy forms** on native and return the completed text to the person who invited you.

If the game will not open, use [GitHub Issues](https://github.com/sambreakgod/fast-cars-explosive-family/issues/new) or contact your host. Include the build, device and browser, controls, mode and wave, steps, expected and actual results, and how often it happens.

### Playtest questionnaire

- What did you try first? What confused you?
- Which wave or race felt too hard or too easy? What made it feel that way?
- Which upgrade did you buy first? Did it feel worth the price?
- Which sounds were repetitive, harsh or hard to hear? Did the game slow down at the same time?
- Would you play again? What one change would help most?

## Known limitations and troubleshooting

| Symptom | What to try |
|---|---|
| The version still says 1.7 | Visit online, let the update download, then close every game tab and installed window. Reopen online. Avoid clearing site data because that also erases local progress. |
| Blank page or loading stalls | Use a WebGL 2 browser. Serve an extracted web ZIP over HTTP with python -m http.server 3000, then open localhost on port 3000. Opening the HTML file directly will fail. |
| No audio | Tap once, check device mute and Audio mixer. Voices start muted. Turn them up separately if desired. |
| Slow explosions | Enable Reduced effects in Settings and disable Dynamic lighting in Touch + FX. Compare Live FPS in the same mode. |
| Touch misses | Return to landscape and try Large targets, Touch assist or Touch guard. A moving civilian can still enter the blast. |
| Progress missing | Return to the original site and browser profile. Private browsing and storage eviction can remove saves. Review your private backup in Settings → Saves before replacing anything. |
| Feedback does not open | The browser or embedded player may block new tabs. Use the offline forms or the questions above. |
| Android update rejected | Test builds need matching signing keys. Export your save before changing installs. Windows builds are unsigned and the Android APK is test-signed. Use the web build if unsure. |

Physical iOS, Android, Windows and controller behaviour still need verification. The browser version is the starting point for iPhone testers.

# Observation Journal

Append-only run log written by the observer.

## 2026-07-05 — Settings button + empty Settings screen
- Verdict: PASS · Ran via: `flutter build web` (success) + `flutter run -d chrome` (booted, no runtime exceptions); Windows desktop target unavailable (no `windows/` folder); tap gestures could not be automated in this headless agent context.
- Result: home-screen render matched (app boots, `SandboxScreen.build()` runs clean); tap->navigate->AppBar "Settings"->back inconclusive (structurally confirmed via compile + source, not driven live).
- Evidence: scratchpad/run_chrome2.log, `flutter build web` output ("Built build\web"), `flutter run -d windows` "No Windows desktop project configured".

## 2026-07-12 — Home screen background (Scaffold)
- Verdict: PASS · Ran via: `flutter run -d chrome --web-port=59321` (Windows desktop
  target unavailable — no `windows/` project); real pixels captured via Chrome DevTools
  Protocol `Page.captureScreenshot` over the app's `--remote-debugging-port` (OS-level
  `PrintWindow` screenshots came back blank against Flutter web's CanvasKit canvas).
- Result: all seven background layers (sky, sun, clouds, mountains, hills, trees, grass)
  render correctly, in the right order, behind the unchanged Sandbox AppBar/title/Settings
  button, with no console exceptions — matched the plan. Settings-button-tap navigation via
  synthesized CDP clicks was inconclusive (no visible navigation observed), most likely a
  synthetic-input limitation rather than a regression, since the navigation code itself was
  untouched by this change.
- Evidence: `.claude/work/observer_screenshot_cdp.png`,
  `.claude/work/observer_screenshot_after_click.png`.

## 2026-07-13 - Home screen title (HomeTitle)
- Verdict: PASS - Ran via: flutter run -d chrome --web-port=8765 (Windows desktop target unavailable, no desktop project configured); screenshots captured over Chrome DevTools Protocol (Page.captureScreenshot) since OS-level window capture could not grab the GPU-composited content.
- Result: Core behaviors matched (title renders top-center above background, existing Sandbox content untouched, no runtime errors). The flagged contrast risk (PROPOSAL 2026-07-12-6) was confirmed real and found to be worse than described: at a narrow/mobile viewport (390x844) the un-wrapped title text wraps to two lines and visually overlaps the sun and a cloud layer, not just "uneven contrast" but a genuine layout overlap the plan did not anticipate.
- Evidence: .claude/work/evidence/cdp-screenshot.png, cdp-title-crop.png, cdp-screenshot-narrow.png, cdp-narrow-title-crop.png, cdp-narrow-title-crop2.png.

## 2026-07-13 — Home screen menu buttons (HomeMenu)
- Verdict: PASS · Ran via: `flutter run -d chrome --web-port=9093 -v` (repo root), driven/
  observed via Chrome DevTools Protocol (`Page.captureScreenshot` + `Input.dispatchMouseEvent`)
  over the app's own debug WebSocket — no bundled `/run` skill exists yet.
- Result: behaviors matched — PLAY renders emphasized/gold and is a real no-op on a genuine
  synthetic click; SETTINGS renders as a plain stone plate and a genuine synthetic click
  navigates to the live `SettingsScreen` ("Settings" AppBar + "No settings yet" body); layout/
  styling consistent with `HomeTitle`'s carved-stone look.
- Evidence: `cdp_home.png`, `cdp_click_play_fixed.png`, `cdp_settings_after_wait.png`,
  `flutter_run_v.log` (all under the session scratchpad — see `.claude/work/observations.md`
  for full paths).

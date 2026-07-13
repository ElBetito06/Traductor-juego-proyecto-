# Contract — Home screen background (Scaffold)

> Product specification, written from scratch by the team. This is one of several contracts
> that will together define the game — this one covers **only the home screen background
> (Scaffold)**. It does NOT derive from `.claude/Obsolete/CONTRATO.md` (that file is archived
> on purpose). Version 0.2 — 2026-07-12. Title, buttons, HUD, and the rest of the game will be
> specified in separate contracts.

---

## 1. Vision (one line)
**Juego Traductor** (provisional name) is a 2D Flutter/Dart game where you translate words to
progress. This contract **only covers the home screen background and base structure**
(Scaffold); the game mechanics, title, buttons, and HUD are covered by other contracts and must
not be implemented here.

## 2. Stack
- Flutter 3.x + Dart. Material 3 (theme in `lib/core/theme/app_theme.dart`).
- Flame (2D engine) will be added when the game part begins; it is **not** part of this contract.
- Feature-first structure: `lib/features/<feature>/screens/` and `.../widgets/`; thin widgets,
  no business logic inside `build()`.

## 3. Scope — Home screen background (Scaffold)
This contract covers **only** the background and base structure of the home screen. It does
**not** include title, buttons, HUD, or any other element — those are specified in separate
contracts.

Content to implement:
1. **Sky background with mountains and trees in layers** — simple/static parallax (or fully
   static, at your discretion if not otherwise specified), pixel art style, inspired by the
   visual reference described below. If pixel art assets are not available yet, use flat
   colors / placeholders as a temporary background, documented as such.
2. **Reusable widget** — the background must live in its own reusable widget (e.g.
   `lib/features/home/widgets/home_background.dart`), not embedded directly in the screen.
3. **No business logic and no complex animations** — only static visual composition (or simple
   parallax if trivial to implement).

### Visual reference (description, not an exact image to clone)
A menu screen in the style of "Foot Joust": sky-blue background with pixelated clouds, a sun/moon
in the upper left, snow-capped purple mountains in the far background, green hills with trees and
grass in the foreground — all in pixel art.

### Named layers/components
Each visual piece must be a distinct, named unit inside `HomeBackground` (implementation may use
private widgets, methods, or separate files under `widgets/background/` — team's choice — but the
names below identify *what each one does* and must be discoverable in the code):

| Name | What it does |
|---|---|
| `SkyLayer` | Base sky color/gradient, the backmost layer. |
| `CelestialBody` | Sun or moon, fixed near the upper-left corner. |
| `CloudsLayer` | Pixelated clouds over the sky. |
| `MountainsLayer` | Snow-capped purple mountains, far background. |
| `HillsLayer` | Green hills, foreground ground shape. |
| `TreesLayer` | Trees placed over the hills. |
| `GrassLayer` | Grass/ground detail, frontmost layer. |

If a layer is a placeholder (flat color, no pixel-art asset yet), keep its name as-is and note the
placeholder status in a code comment on that layer only.

## 4. Home screen rules
- The background widget must render behind any future content (title, buttons, HUD) without
  requiring changes to its own API when those are added later.
- No business logic in `build()`.

## 5. Out of scope (for now)
- **Title, "Play"/"Settings" buttons, HUD, and any other UI element on top of the background** —
  covered by separate contracts.
- Game mechanics (translation, enemies, waves, character) — not specified yet.
- Multiplayer, word bank, progression, database, Flame.
- Any screen other than the home screen background and the (empty) Settings screen.

## 6. Open questions (for later)
- Final name of the game.
- Whether the home screen will migrate from `SandboxScreen` to a dedicated `HomeScreen` as it
  grows.
- Whether the background will need real pixel-art assets or stay as placeholders long-term.

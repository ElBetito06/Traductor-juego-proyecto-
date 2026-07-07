# Contract — Juego Traductor (MVP)

> Product specification, written from scratch by the team. **Current scope: only the home
> screen MVP.** It does NOT derive from `.claude/Obsolete/CONTRATO.md` (that file is archived
> on purpose). Version 0.1 — 2026-07-05. The rest of the game will be specified later.

---

## 1. Vision (one line)
**Juego Traductor** (provisional name) is a 2D Flutter/Dart game where you translate words to
progress. For now this contract **only covers the home screen**; the game mechanics are not yet
specified and must not be implemented yet.

## 2. Stack
- Flutter 3.x + Dart. Material 3 (theme in `lib/core/theme/app_theme.dart`).
- Flame (2D engine) will be added when the game part begins; it is **not** part of this MVP.
- Feature-first structure: `lib/features/<feature>/screens/` and `.../widgets/`; thin widgets,
  no business logic inside `build()`.

## 3. MVP scope — Home screen
The home screen is, for now, the existing `SandboxScreen`
(`lib/features/sandbox/screens/sandbox_screen.dart`), mounted as `home` in `lib/main.dart`.
It is reused as the MVP home screen (team decision; the Sandbox stops being just a "test"
screen and becomes the entry point).

It must contain:
1. **Game title** — visible text near the top with the provisional name "Juego Traductor".
2. **"Play" button** — the primary button. In the MVP it may not lead anywhere yet (or open a
   placeholder); the game itself is not implemented yet.
3. **"Settings" button** — opens an **empty** settings menu/screen (no options yet), ready to be
   populated later.

## 4. Home screen rules
- The controls ("Play", "Settings") must be visible and accessible (with a label or tooltip).
- Tapping "Settings" navigates to a screen titled "Settings" with an empty/placeholder body and a
  working back action.
- No business logic in `build()`; navigation is the only thing wired up.

## 5. Out of scope (for now)
- Game mechanics (translation, enemies, waves, character) — not specified yet.
- Multiplayer, word bank, progression, database, Flame.
- Any screen other than the home screen and the (empty) Settings screen.

## 6. Open questions (for later)
- Final name of the game.
- What "Play" does exactly (which screen it opens) once the game exists.
- Whether the home screen will migrate from `SandboxScreen` to a dedicated `HomeScreen` as it grows.

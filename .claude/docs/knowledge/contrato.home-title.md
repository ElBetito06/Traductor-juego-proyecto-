# Contract — Home screen title

> Product specification, written from scratch by the team. This is one of several contracts
> that will together define the game — this one covers **only the home screen title** (game
> name text/logo). It assumes [`contrato.home-background.md`](contrato.home-background.md) is
> already implemented and approved (the background exists as a widget). This contract does
> **not** touch the background, buttons, or HUD. Version 0.2 — 2026-07-20 (superseded the
> stone/metal carved style with a zombie-horror decayed style; layout/wiring unchanged).

---

## 1. Vision (one line)
**Juego Traductor** (provisional name) is a 2D Flutter/Dart game with a **zombie apocalypse
theme** where you translate words to progress. This contract **only covers the home screen
title** — the background, buttons, and HUD are covered by other contracts and must not be
touched here.

## 2. Stack
- Flutter 3.x + Dart. Material 3 (theme in `lib/core/theme/app_theme.dart`).
- Feature-first structure: `lib/features/home/screens/` and `.../widgets/`; thin widgets, no
  business logic inside `build()`.

## 3. Scope — Home screen title
This contract covers **only** the title text/logo on the home screen, placed on top of the
already-implemented background. It does **not** include the background itself, menu buttons,
HUD, XP bar, or any other element.

Content to implement:
1. **Game name text/logo**, positioned top-center of the screen, on top of the existing
   background widget.
2. **Style**: pixel-art typography with a "decayed"/"blood-and-rust" style outline or shadow
   (visual reference below). If a pixel-art font is not imported into the project yet, use a
   placeholder `TextStyle` (Flutter built-in), with a code comment documenting that it must be
   replaced by a custom pixel-art font later.
3. **Own widget**: must live in `lib/features/home/widgets/home_title.dart`.
4. **No business logic.** No animation is required; an optional simple fade-in, or an optional
   subtle flicker (like a dying neon/warning sign) is allowed if trivial to implement, but it
   must not block or delay the widget being usable/visible.

### Visual reference (description, not an exact text/logo to clone)
Large, centered title at the top of the screen, letters styled with a dripping-blood/rusted-metal
decayed look (dark red fill, jagged black outline, irregular worn edges) — evoking survival-horror
zombie-apocalypse title art. This describes the **visual style only** (blood/rust decayed look);
do not copy any actual text, name, or logo from an existing game.

## 4. Home screen rules
- `HomeTitle` renders on top of the background without modifying the background widget's API.
- No business logic in `build()`.
- No dependency on buttons, HUD, or any widget not yet implemented.

## 5. Out of scope (for now)
- **Background** — already covered by `contrato.home-background.md`; do not modify it.
- **Menu buttons** ("Play"/"Settings"/etc.), HUD, XP bar, and any other UI element — covered by
  separate contracts.
- Game mechanics (translation, enemies, waves, character) — not specified yet.
- Multiplayer, word bank, progression, database, Flame.
- Any screen other than the home screen.

## 6. Open questions (for later)
- Final name of the game (placeholder text will be used until decided).
- Which pixel-art font to import, and licensing.
- Whether the fade-in animation will be adopted or dropped once real assets exist.
- Whether to keep the fade-in or switch to the optional flicker effect once real assets exist.

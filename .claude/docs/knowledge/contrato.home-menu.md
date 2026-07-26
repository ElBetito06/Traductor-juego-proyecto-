# Contract — Home screen menu buttons

> Product specification, written from scratch by the team. This is one of several contracts
> that will together define the game — this one covers **only the home screen menu buttons**.
> It assumes [`contrato.home-background.md`](contrato.home-background.md) and
> [`contrato.home-title.md`](contrato.home-title.md) are already implemented and approved. This
> contract does **not** touch the background, the title, or the HUD. Version 0.2 — 2026-07-20
> (superseded the stone-plate style with a weathered wood/rusted-metal barricade style;
> buttons/wiring unchanged).

---

## 1. Vision (one line)
**Juego Traductor** (provisional name) is a 2D Flutter/Dart game with a **zombie apocalypse
theme** where you translate words to progress. This contract **only covers the home screen menu
buttons** — the background, title, and HUD are covered by other contracts and must not be
touched here.

## 2. Stack
- Flutter 3.x + Dart. Material 3 (theme in `lib/core/theme/app_theme.dart`).
- Feature-first structure: `lib/features/home/screens/` and `.../widgets/`; thin widgets, no
  business logic inside `build()`.

## 3. Scope — Home screen menu buttons
This contract covers **only** the column of menu buttons on the home screen, placed on top of
the already-implemented background and below the title. It does **not** include the background,
the title, HUD, XP bar, or high score.

Content to implement:
1. **A centered column of buttons**, matching the actual scope of this MVP (no unimplemented
   features):
   1. **"PLAY"** — primary button, visually emphasized over the others.
   2. **"SETTINGS"** — navigates to the existing `SettingsScreen`
      (`lib/features/settings/screens/settings_screen.dart`).
   - Do not add buttons for features that don't exist yet in this game (e.g. no "Loot",
     "Journal", "Shop", "Multiplayer"). Only add a third button here if a corresponding screen
     already exists in the codebase at implementation time.
2. **Callback per button**: each button has a defined `onTap`/callback.
   - `SETTINGS` performs real minimal navigation to `SettingsScreen`.
   - `PLAY` may be a placeholder (no-op, or a `// TODO` comment) since no gameplay screen exists
     yet — do not invent or stub a gameplay screen as part of this contract.
3. **Visual style**: rectangular "barricade plank"/"rusted metal sign" buttons (nail or bolt
   details, weathered edges) with pixel-art text, visually consistent with the title's
   blood/rust decayed style (`HomeTitle`). If a pixel-art font/asset is not available yet, use a
   placeholder `TextStyle`/`BoxDecoration`, documented with a code comment noting it must be
   replaced later.
4. **Own reusable widget**: must live in `lib/features/home/widgets/home_menu.dart`, built from
   a list/model of button entries (label + callback) rendered via a single reusable button
   builder — not one hardcoded widget per button.
5. **Accessibility**: every button must have a readable `Semantics`/`tooltip` label matching its
   visible text.

### Visual reference (description, not an exact layout to clone)
A column of rectangular weathered wood/rusted metal buttons (barricade-plank or warning-sign
look, nail/bolt details, optional blood-splatter accent), centered horizontally, placed in the
lower half of the screen. This describes the **visual style and layout only** (barricade/sign
buttons, vertical column, lower half); do not copy button names or count from any reference
game.

## 4. Home screen rules
- `HomeMenu` renders on top of the background and below/after the title, without modifying the
  API of `HomeBackground` or `HomeTitle`.
- No business logic in `build()`.
- No dependency on HUD, XP bar, or any widget not yet implemented.

## 5. Out of scope (for now)
- **Background** — already covered by `contrato.home-background.md`; do not modify it.
- **Title** — already covered by `contrato.home-title.md`; do not modify it.
- **HUD, XP bar, high score** — not part of this contract.
- Game mechanics (translation, enemies, waves, character) — not specified yet.
- A real `PLAY` destination/gameplay screen — out of scope until a gameplay contract exists.
- Multiplayer, word bank, progression, database, Flame.
- Any screen other than the home screen.

## 6. Open questions (for later)
- Whether a third menu button (e.g. "How to play") will be added once its screen exists.
- Which pixel-art font/asset set will be shared between the title and the buttons.
- Whether PLAY should use a more "urgent"/warning-sign accent to stand out among the barricade
  buttons, replacing the old gold-tint emphasis.
- Whether `SandboxScreen` will be renamed/replaced by a dedicated `HomeScreen` once the menu is
  wired in, and where that composition (`Stack` of background + title + menu) should live.

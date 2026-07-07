# Verification Rules — Juego Traductor

> Assertive rules the verifier checks on every iteration. Human-owned. Version 0.1 —
> 2026-07-05. Each rule: `ID · statement · how to check · severity`.

## Automated oracles
- `OR-1` · `flutter analyze` reports no new errors or warnings · how to check: run `flutter analyze` · severity: high
- `OR-2` · Tests pass · how to check: run `flutter test` (if there are no tests, the suite must not fail) · severity: high
- `OR-3` · Code is formatted · how to check: `dart format --output=none --set-exit-if-changed .` · severity: medium

## Judgment rules (checked by reading the code)
- `R-4` · No business logic inside `build()`; thin widgets · how to check: read the touched widgets · severity: medium
- `R-5` · Every screen lives under `lib/features/<feature>/screens/` · how to check: read the paths of created/modified files · severity: medium
- `R-6` · No files changed outside those listed in the plan (`## Affected files`) · how to check: compare the diff against the plan · severity: medium

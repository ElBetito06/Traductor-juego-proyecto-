# Learnings Inbox

Append-only inbox of candidate learnings drafted by the knowledge-curator. Each block is a
proposal awaiting a human's `/promote-learning` decision. Nothing here is truth until a human
promotes it into `.claude/docs/knowledge/**` or `.claude/docs/verification/**`.

## 2026-07-05 — Settings button + empty Settings screen

### PROPOSAL 2026-07-05-1 · status: proposed
- **Learning:** The repo carries two pre-existing hygiene failures that trip the whole-repo oracles even when a change is clean: `lib/core/theme/app_theme.dart` is unformatted (fails OR-3) and the default template test `test/widget_test.dart` ("Counter increments smoke test") fails against this non-counter app (fails OR-2). Both are byte-identical to HEAD, so scope a separate hygiene task to format the theme file and replace/remove the template test.
- **Category:** gotcha
- **Evidence:** verification-report.md lines 7, 9, 29–32 (empty `git diff HEAD` for both files; repo-wide OR-2/OR-3 fail while the scoped run passes); changes.md lines 26–27; observations.md line 27.
- **Proposed destination:** knowledge/learnings.md
- **Confidence / caveat:** high — confirmed by two independent handoffs; the human should decide whether to also tighten the OR-2/OR-3 rules to scope-per-change vs. keep the repo-wide gate.

### PROPOSAL 2026-07-05-2 · status: proposed
- **Learning:** This repo has no `windows/` platform folder, so `flutter run -d windows` fails with "No Windows desktop project configured"; runtime observation must target the web (Chrome/Edge) build instead. Toolchain observed: Flutter 3.44.3 (stable) / Dart 3.12.2.
- **Category:** gotcha
- **Evidence:** observations.md lines 5, 7, 21, 25 (`flutter run -d windows` output; `flutter build web`/`flutter run -d chrome` succeeded); journal.md line 6.
- **Proposed destination:** knowledge/learnings.md
- **Confidence / caveat:** high — direct tooling output. If a Windows desktop target is later added, this learning should be retired.

### PROPOSAL 2026-07-05-3 · status: proposed
- **Learning:** There is no widget/integration test asserting navigation flows, so in the non-interactive agent context tap/back gestures cannot be driven or screenshotted (web target does not support `flutter screenshot`); the Settings tap -> AppBar -> back interaction could only be confirmed structurally (compiled + source-read), not observed at runtime. An integration test for the Settings-button flow would make this behavior directly observable each iteration.
- **Category:** rule-candidate
- **Evidence:** observations.md lines 10, 14–16, 22, 30 (tap steps marked "inconclusive — structurally confirmed, not runtime-driven"); verification-report.md line 22 (live tap/back "deferred-to-observation").
- **Proposed destination:** verification/rules.md
- **Suggested rule (if rule-candidate):** `R-7 · Each new navigation flow (button -> screen -> back) ships with a widget/integration test asserting the route change · how to check: read test/ for a test that pumps the widget, taps the control, and verifies the destination screen + pop · severity: low`
- **Confidence / caveat:** medium — the observability gap is well-evidenced, but whether to harden it into an oracle rule (and at what severity) is a human/team judgment call; a mandatory-test rule may be too strong for an early MVP, so it is proposed at low severity for the human to calibrate.

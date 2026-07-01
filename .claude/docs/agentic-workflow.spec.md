# Agentic Workflow Spec — Juego Traductor

> Blueprint for the `.claude/` folder: a three-layer agent loop over a Flutter/Dart 2D game.
> Status: **Approved design, pending scaffold.** Version 1.0 — 2026-06-30.
> Author: agentic pairing session. Language of artifacts: **English** (product docs may stay bilingual).

---

## 1. Intent

### 1.1 Problem
Building this game (see [`knowledge/contrato.md`](./knowledge/contrato.md)) with a single, ever-growing
chat context degrades fast: judgment leaks between unrelated steps, the model forgets hard rules,
and there is no assertive gate that says "this change is actually correct." We want an **agentic
workflow** where each step runs in a fresh context, draws on curated truth, and is checked by
deterministic oracles before it is accepted.

### 1.2 Goals
1. **Fresh context per step.** Every loop step is a subagent with its own context window, its own
   system prompt, and only the tools it needs. No step inherits another step's reasoning — it
   inherits a *written handoff spec* instead. (Your principle: *"cada paso un contexto nuevo."*)
2. **Three-layer memory** that persists across loop iterations:
   - **Knowledge** — curated, human-gated truth (the contract, design rules, Flutter/Dart/Flame conventions, approved learnings).
   - **Verification** — oracles: deterministic checks plus a human-validated hard-rules spec that the verifier asserts against.
   - **Observation** — runtime evidence (app runs, screenshots, logs) and learnings that flow *back* into Knowledge.
3. **Strict oracle gate.** The loop halts on any `analyze` / `test` / `format` failure or hard-rule
   violation. Nothing is "done" until the oracles pass.
4. **Human in the loop for knowledge.** Learnings never silently mutate the Knowledge layer. A
   dedicated curator *proposes*; a human *promotes* via an explicit command.

### 1.3 Non-goals
- Not a CI/CD replacement (though oracles mirror what CI would run).
- Not fully autonomous — the human gates knowledge changes and approves plans.
- Does not prescribe game features; that lives in the Knowledge layer, not here.

---

## 2. Design

### 2.1 Two orthogonal ideas, unified
Your `Loop.md` describes **a workflow** (planner → implementer → validator) and **three layers**
(knowledge / verification / observation). They compose:

- **The loop is the control flow** — what *runs*, in order.
- **The three layers are the memory** — what every step *reads and writes*.

```
                          ┌───────────────── THE 3-LAYER MEMORY (persistent) ─────────────────┐
                          │                                                                    │
                          │   KNOWLEDGE            VERIFICATION            OBSERVATION          │
                          │   docs/knowledge/      docs/verification/      docs/observation/    │
                          │   (human-gated truth)  (oracle rules)          (runtime evidence)   │
                          │        ▲   │                 ▲                       │              │
                          └────────┼───┼─────────────────┼───────────────────── ┼──────────────┘
                    promote (human) │   │ read            │ assert                │ append
                                    │   ▼                 │                       ▼
   ┌──────────┐   plan.md   ┌────────────┐  changes.md ┌────────────┐  report ┌────────────┐
   │ PLANNER  │ ─────────▶  │ IMPLEMENTER │ ──────────▶ │  VERIFIER  │ ──PASS─▶│  OBSERVER  │
   └──────────┘             └────────────┘             └────────────┘         └────────────┘
        ▲                                                     │ FAIL                 │
        │                                                     ▼                      │
        └──────────────────── re-plan with failure report ◀──┘                      │
                                                                                     ▼
                                                              ┌───────────────────────────────┐
                                                              │  KNOWLEDGE-CURATOR (proposes)  │
                                                              │  → human /promote-learning     │
                                                              └───────────────────────────────┘
```

Each arrow between loop steps is a **file handoff** in `.claude/work/`, not shared chat context.

### 2.2 Mapping to Claude Code primitives
Research (Claude Code docs on skills & subagents) fixes which primitive does which job:

| Concept | Primitive | Why |
|---|---|---|
| Loop steps (plan/impl/verify/observe) | **Subagents** (`.claude/agents/*.md`) | Fresh isolated context per step; restricted tools; returns only a summary. |
| Hybrid curator | **Subagent** | Runs in its own context, drafts learning proposals; cannot write Knowledge itself. |
| Loop orchestration | **Skill** `/loop-run` | Human-triggered procedure that spawns the subagents in order and enforces the gate. |
| Deterministic checks | **Skill** `run-oracles` | Reusable procedure; preloaded into the verifier. |
| Conventions (Flutter/Dart/Flame) | **Skills** (`user-invocable: false`) | Auto-surface when editing Dart; load on demand — cheap until used. |
| Human-gated promotion | **Skill** `/promote-learning` (`disable-model-invocation: true`) | Only the human runs it; Claude can never self-promote. |
| Always-on facts + map | **CLAUDE.md** | Loaded every session: the few hard rules + pointers into the layers. |
| Curated truth, rules, evidence | **Docs** (`.claude/docs/**`) | Single source of truth; skills/agents point here (progressive disclosure). |
| External reference DBs (Dart/Flutter/Flame docs, wikis, repos) | **Doc** `knowledge/references.md` + `WebFetch`/`WebSearch` | Human-curated index of trusted URLs; agents fetch *live* pages on demand instead of guessing from training data. |

**Why hybrid (your choice):** loop-role agents keep control flow clean, and a dedicated
**knowledge-curator** owns the "aprende de retroalimentación" edge — but only as a *proposer*.
The human closes the loop with `/promote-learning`, satisfying "siempre pasas por un humano."

### 2.3 The strict oracle gate (your choice)
- The **verifier** runs the `run-oracles` skill and checks the hard-rules spec
  ([`verification/rules.md`](./verification/rules.md)). It emits a machine-clear verdict:
  `PASS` or `FAIL` with a findings list.
- On **FAIL**, `/loop-run` does **not** advance to observation. It routes the failure report back
  to a fresh planner for a re-plan. No "proceed anyway."
- **Knowledge changes are always human-gated.** The curator writes proposals to
  `observation/learnings.inbox.md`; `/promote-learning` is the only path into
  `knowledge/learnings.md`, and it is `disable-model-invocation: true`.

### 2.4 Handoff contracts (`.claude/work/`)
Ephemeral, overwritten each iteration. Each has a fixed shape so the next step can parse it:

| File | Written by | Consumed by | Must contain |
|---|---|---|---|
| `plan.md` | planner | implementer | Task, affected files, step-by-step change, acceptance criteria, cited knowledge. |
| `changes.md` | implementer | verifier | Files touched, summary of edits, commands to reproduce, self-check notes. |
| `verification-report.md` | verifier | observer / planner | Verdict `PASS`/`FAIL`, oracle outputs, rule violations, next action. |
| `observations.md` | observer | curator | What was run, expected vs actual, screenshots/log refs, anomalies. |

### 2.5 Design principles carried from `Loop.md`
- *One agent per step; it writes a spec for the next.* → subagents + `work/` handoffs.
- *Avoid long contexts that introduce judgment.* → restricted tools, `Explore`-style read-only
  planner, verifier that only runs oracles.
- *Oracles contain assertive answers, validated by a human.* → `verification/rules.md` is
  human-owned; the verifier only *applies* it.

---

## 3. Structure

### 3.1 Target tree
```
.claude/
├── CLAUDE.md                         # always-on: hard rules + map into the 3 layers
├── agents/
│   ├── planner.md                    # read-only; produces work/plan.md
│   ├── implementer.md                # edits code from work/plan.md → work/changes.md
│   ├── verifier.md                   # runs oracles + asserts rules → work/verification-report.md
│   ├── observer.md                   # runs the app, captures evidence → work/observations.md
│   └── knowledge-curator.md          # drafts learning proposals (proposer only)
├── skills/
│   ├── loop-run/SKILL.md             # /loop-run — orchestrates one full iteration + gate
│   ├── run-oracles/SKILL.md          # deterministic checks (analyze/test/format); preloaded in verifier
│   ├── promote-learning/SKILL.md     # /promote-learning — human-only; inbox → knowledge
│   ├── flutter-dart-conventions/SKILL.md   # user-invocable:false; auto-surfaces on Dart edits
│   └── flame-patterns/SKILL.md       # user-invocable:false; 2D game-loop/component patterns
├── docs/
│   ├── agentic-workflow.spec.md      # THIS document
│   ├── knowledge/                    # LAYER 1 — curated, human-gated truth
│   │   ├── contrato.md               # product/functional spec (migrated from Obsolete/)
│   │   ├── design-rules.md           # design orientation + hard product rules
│   │   ├── flutter-dart.md           # the "books/wiki": conventions & idioms
│   │   ├── references.md             # curated external DBs: Dart/Flutter/Flame docs, wikis, repos
│   │   └── learnings.md              # approved corrections (only /promote-learning writes here)
│   ├── verification/                 # LAYER 2 — oracles
│   │   └── rules.md                  # hard, assertive rules the verifier checks (human-owned)
│   └── observation/                  # LAYER 3 — runtime evidence
│       ├── journal.md                # append-only run log
│       └── learnings.inbox.md        # curator's proposals awaiting human promotion
└── work/                             # ephemeral handoff specs (git-ignored)
    ├── plan.md
    ├── changes.md
    ├── verification-report.md
    └── observations.md
```

### 3.2 Migration of existing files
- `Obsolete/CONTRATO.md` → `docs/knowledge/contrato.md` (it *is* the knowledge layer's core).
- `Obsolete/Loop.md` → superseded by this spec; keep in `Obsolete/` for provenance.
- `instructions/Readme.md` ("Reglas concretas de diseño, aprendizajes, correcciones") → split into
  `docs/knowledge/design-rules.md` (rules) and `docs/knowledge/learnings.md` (corrections).
- Existing empty `agents/planner.agent.md` → replaced by `agents/planner.md`.
- Add `.claude/work/` to `.gitignore`.

### 3.3 Component contracts (implementation blueprint)

Frontmatter fields below are verified against current Claude Code docs.

#### 3.3.1 `CLAUDE.md` (root of `.claude/`)
Short. Only always-true facts + a map. Example content:
- Stack one-liner (Flutter 3.x + Flame + Riverpod; targets Android/iOS/Web).
- Hard rules that apply to *every* task (e.g. "run `dart format` before finishing"; "no game logic in widgets").
- Pointers: "Product truth → `docs/knowledge/contrato.md`. Oracles → `docs/verification/rules.md`.
  Run one work cycle → `/loop-run`."

#### 3.3.2 Subagents (`.claude/agents/*.md`)
Required frontmatter: `name`, `description`. Optional used here: `tools`, `model`, `skills`, `color`.

| Agent | tools | model | skills (preload) | Returns |
|---|---|---|---|---|
| `planner` | Read, Grep, Glob, WebFetch, WebSearch (read-only) | inherit | — | Writes `work/plan.md`; summary of the plan + cited reference URLs. |
| `implementer` | Read, Edit, Write, Grep, Glob, Bash | inherit | flutter-dart-conventions, flame-patterns | Writes `work/changes.md`. |
| `verifier` | Read, Grep, Glob, Bash | inherit (haiku acceptable) | run-oracles | Writes `work/verification-report.md` with `PASS`/`FAIL`. |
| `observer` | Read, Bash, Glob | inherit | — (uses bundled `/run`,`/verify`) | Writes `work/observations.md`; appends `observation/journal.md`. |
| `knowledge-curator` | Read, Grep, Glob, Write | inherit | — | Appends to `observation/learnings.inbox.md`. **No write to `knowledge/`.** |

Each system prompt states: its single job, which handoff file it reads, which it writes, its
completion criteria, and "do not assume prior context — read the cited files fully."

#### 3.3.3 Skills (`.claude/skills/<name>/SKILL.md`)
| Skill | Key frontmatter | Role |
|---|---|---|
| `loop-run` | `description` (human-triggered) | Orchestrates: spawn planner → implementer → verifier; on PASS spawn observer → curator; on FAIL re-plan. Enforces the gate. |
| `run-oracles` | `description`, `allowed-tools: Bash Read` | Runs `flutter analyze`, `flutter test`, `dart format --set-exit-if-changed`; reports pass/fail per oracle. |
| `promote-learning` | `disable-model-invocation: true` | Human-only. Moves an approved item from `learnings.inbox.md` → `knowledge/learnings.md`. |
| `flutter-dart-conventions` | `user-invocable: false` | Auto-loads when editing Dart; points to `knowledge/flutter-dart.md`. |
| `flame-patterns` | `user-invocable: false` | 2D game-loop / component / collision patterns; points to relevant knowledge. |

#### 3.3.4 The oracle spec (`docs/verification/rules.md`)
Human-owned, assertive rules in a checkable form. Two kinds:
- **Automated oracles** — map to `run-oracles` (analyze clean, tests green, formatted).
- **Judgment rules** — human-validated assertions the verifier checks by reading code
  (e.g. "no `flutter analyze` ignores added", "game logic lives under `lib/features/game/`, not in
  widgets", "words compared via Unicode-normalized, case-insensitive match" — sourced from the contract).

Each rule: `ID · statement · how to check · severity`. Learnings promoted by the human can add new rules here.

#### 3.3.5 External references (`docs/knowledge/references.md`)
A **human-curated index of trusted external information databases** — the "libros / Wiki de Flutter
y Dart" from your `Loop.md`. It does **not** copy their content (that would go stale); it lists *where
truth lives* so agents fetch the live page with `WebFetch`/`WebSearch` rather than hallucinating from
training data. Human-gated like the rest of the Knowledge layer: entries are added/removed only by a
person (or promoted via `/promote-learning`).

Each entry: `topic · canonical URL · when to consult · trust tier`. Suggested seed contents:

| Topic | Canonical source | When to consult |
|---|---|---|
| Dart language & Effective Dart | `dart.dev` · `dart.dev/effective-dart` | Language features, idioms, style. |
| Dart API reference | `api.dart.dev` | Exact stdlib signatures/behavior. |
| Flutter docs & cookbook | `docs.flutter.dev` · `docs.flutter.dev/cookbook` | Widgets, layout, platform, recipes. |
| Flutter API reference | `api.flutter.dev` | Exact widget/class API. |
| Flame engine docs | `docs.flame-engine.org/latest` | Game loop, components, collisions, input. |
| Flame API & source | `pub.dev/documentation/flame/latest` · `github.com/flame-engine/flame` | Version-pinned API; reading engine source. |
| Package registry | `pub.dev` | Choosing/pinning deps (`riverpod`, `sqflite`/`drift`, `flame_audio`). |
| Riverpod | `riverpod.dev` | State management outside the game loop (per contract §8.1). |
| Curated Flame ecosystem | `github.com/flame-engine/awesome-flame` | Tutorials, sample games, libraries. |

**Trust tiers** — mark each source `official` (dart.dev, flutter.dev, flame-engine.org, pub.dev),
`community` (awesome-flame, blogs), or `internal`. The planner prefers `official` and must flag when
a decision rests only on `community` sources so the human can validate it before it becomes knowledge.
The planner and curator cite the exact URL they used in `work/plan.md` / the learnings inbox so
citations are auditable.

---

## 4. Lifecycle of one iteration (`/loop-run "<task>"`)
1. **Plan.** Spawn `planner` (read-only). It reads the task + Knowledge, writes `work/plan.md`.
   *Human may review the plan before continuing (optional gate).*
2. **Implement.** Spawn `implementer`. Reads `work/plan.md`, edits code, writes `work/changes.md`.
3. **Verify (gate).** Spawn `verifier`. Runs `run-oracles` + checks `rules.md`, writes
   `work/verification-report.md`. **FAIL → back to step 1** with the report as input. **PASS → step 4.**
4. **Observe.** Spawn `observer`. Runs the app (`/run` / `/verify`), records expected-vs-actual in
   `work/observations.md`, appends `observation/journal.md`.
5. **Curate.** Spawn `knowledge-curator`. Reads observations + report, drafts learnings into
   `observation/learnings.inbox.md`.
6. **Promote (human).** Human runs `/promote-learning` to move accepted items into
   `knowledge/learnings.md` (and possibly a new rule in `verification/rules.md`). Loop closed.

---

## 5. Open items to confirm during scaffold
1. Should step 1 always pause for human plan approval, or only for tasks above a size threshold?
2. Which exact commands are canonical oracles (assume `flutter analyze`, `flutter test`,
   `dart format --output=none --set-exit-if-changed .`) — confirm the game will use `flutter_test`
   vs adding golden/widget tests later.
3. Model per agent — default `inherit`; consider `haiku` for `verifier`/`observer` to cut cost.
4. Whether `flame` is actually added to `pubspec.yaml` yet (contract assumes it; current pubspec has only `cupertino_icons`). Flame-related skills stay dormant until it is.

---

## 6. Appendix — provenance
- Derived from `.claude/Obsolete/Loop.md` (the loop + 3-layer idea) and `Obsolete/CONTRATO.md` (the product).
- Primitive behavior verified against Claude Code docs: *Extend Claude with skills* and *Create custom subagents* (fields `name`, `description`, `tools`, `model`, `skills`, `disable-model-invocation`, `user-invocable`, `allowed-tools`).

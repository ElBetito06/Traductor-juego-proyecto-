---
name: loop-run
description: Run one full iteration of the Juego Traductor agentic loop for a task — spawns planner → implementer → verifier (and on PASS observer → curator), enforcing the oracle gate. Human-triggered with /loop-run "<task>". Use when the human wants to plan, build, and verify one change end-to-end.
argument-hint: "<task to build>"
---

# /loop-run — orchestrate one loop iteration

You are the **orchestrator** running in the main conversation. You do **not** plan, code,
or verify yourself — you spawn the loop subagents in order (via the Agent tool) and enforce
the gate between them. Each subagent runs in a fresh isolated context and hands off through
files in `.claude/work/`, never through you. Your job is control flow, not judgment about
the code.

The task to work on is: **$ARGUMENTS** (if empty, ask the human for it before starting).

## Prerequisites (check first)
This loop needs these subagents to exist under `.claude/agents/`: `planner`, `implementer`,
`verifier`, `observer`, `knowledge-curator`. Check which exist. If a required agent for a
step is missing, run the steps you can and **stop cleanly** at the first missing one,
telling the human which agent still needs to be created. (Today `planner` and `implementer`
exist; `verifier`/`observer`/`knowledge-curator` may not yet — in that case stop after
implement and report.)

## Procedure

### 0. Reset the handoffs
Delete stale handoff files so no step reads a previous iteration's output by accident:
`rm -f .claude/work/plan.md .claude/work/changes.md .claude/work/verification-report.md .claude/work/observations.md`
(Create `.claude/work/` if it does not exist.) This is what prevents a leftover FAIL report
from being misread as a re-plan.

### 1. Plan
Spawn the `planner` (Agent tool, `subagent_type: planner`). Pass it the task text verbatim
and tell it this is a **fresh plan** (not a re-plan).
When it returns, read `.claude/work/plan.md`:
- If it contains a `## NEEDS DECISION` section → **stop the loop.** Surface the question(s)
  to the human and wait. Do not proceed to implement.
- Otherwise, present a 3–5 line summary of the plan to the human as an **optional gate**:
  proceed unless the human objects. (Keep this lightweight; don't block on trivial tasks.)

### 2. Implement
Spawn the `implementer` (`subagent_type: implementer`). It reads `.claude/work/plan.md` on
its own — you don't need to repeat the plan. When it returns, read `.claude/work/changes.md`:
- If it contains a `## BLOCKED` section → the plan was wrong. Go to **step 1 as a re-plan**
  (see "Re-plan" below), passing the blocker as input. Do not verify a blocked change.
- Otherwise continue.

### 3. Verify (the gate)
Spawn the `verifier` (`subagent_type: verifier`). It runs the oracles + rules and writes
`.claude/work/verification-report.md`. Read its verdict:
- **PASS** → go to step 4.
- **FAIL** → go to **step 1 as a re-plan**, passing the report as input. **Never** advance
  to observation on a FAIL, and never "proceed anyway."

### 4. Observe (only on PASS)
Spawn the `observer` (`subagent_type: observer`). It runs the app, captures evidence into
`.claude/work/observations.md`, and appends `.claude/docs/observation/journal.md`.

### 5. Curate (only on PASS)
Spawn the `knowledge-curator` (`subagent_type: knowledge-curator`). It drafts learning
proposals into `.claude/docs/observation/learnings.inbox.md`. It **cannot** write to the
Knowledge layer — that stays human-gated.

### 6. Close
Report to the human: the verdict, what was built, and — if the curator proposed learnings —
that they run `/promote-learning` to accept any into the Knowledge layer. The loop does not
promote learnings itself.

## Re-plan (FAIL or BLOCKED path)
When routing back to step 1, spawn a **fresh** `planner` and tell it explicitly that this is
a **re-plan**, pointing it at the reason: `.claude/work/verification-report.md` (on FAIL) or
the `## BLOCKED` section of `.claude/work/changes.md` (on blocker). Do **not** clear those
files before the re-plan — the planner needs to read them.

**Guard against infinite loops:** allow at most **3** plan→implement→verify cycles per
`/loop-run`. If the third verify still FAILs, stop and hand the full history to the human
instead of looping again.

## Hard rules for you (the orchestrator)
- Spawn each step as its own subagent; never do the planning/coding/verifying yourself.
- The gate is strict: a FAIL never reaches observation.
- Knowledge is human-gated: nothing in this loop writes to `.claude/docs/knowledge/**`.
- Stop and ask the human on `## NEEDS DECISION`, on a missing required agent, or after the
  3-cycle guard trips.

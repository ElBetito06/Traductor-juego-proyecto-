---
name: promote-learning
description: Human-only gate that promotes a curator proposal from .claude/docs/observation/learnings.inbox.md into the Knowledge layer (docs/knowledge/learnings.md, and optionally a new oracle rule in docs/verification/rules.md). The ONLY path that writes the Knowledge layer. Triggered by a person with /promote-learning.
argument-hint: "<proposal-id | id,id | all>  (empty = list proposals and ask)"
disable-model-invocation: true
---

# /promote-learning — human-gated promotion into the Knowledge layer

You are running this in the main conversation because **a human explicitly invoked it**. This
is the single sanctioned path that writes the Knowledge layer. It exists to satisfy the loop's
core rule: *learnings never silently mutate Knowledge — the curator proposes, a human promotes.*
Nothing else in the system (no agent, no other skill, not you on your own) may write
`.claude/docs/knowledge/**` or `.claude/docs/verification/**`. Here, you act as the human's hands,
and you only move what they approve.

The proposal(s) to promote: **$ARGUMENTS** — an inbox proposal ID (e.g. `2026-07-04-1`), a
comma-separated list, or `all`. If empty, list the pending proposals and ask which to promote.

## Inputs and outputs
- **Read from:** `.claude/docs/observation/learnings.inbox.md` — the curator's proposals.
- **Write to (only on approval):**
  - `.claude/docs/knowledge/learnings.md` — approved corrections/conventions/gotchas (append).
  - `.claude/docs/verification/rules.md` — **only** for a `rule-candidate` whose destination is
    `verification/rules.md`, and **only** if the human confirms it should become an oracle rule.
- **Update in place:** the promoted proposal's `status:` in the inbox → `promoted <date>` (keep
  it for provenance; never delete the block).

## Procedure

### 1. Load the inbox
Read `.claude/docs/observation/learnings.inbox.md`. If it does not exist or has no proposals
with `status: proposed`, tell the human there is nothing to promote and stop.

### 2. Resolve which proposals
- **Argument given** (ID / list / `all`): select those with `status: proposed`. If an ID is
  unknown or already `promoted`/`rejected`, say so and skip it — never re-promote.
- **No argument:** print a compact table of pending proposals — `ID · category · learning
  (truncated) · proposed destination · confidence` — and ask the human which to promote (they may
  answer with IDs, `all`, or `none`). Do not guess; wait for their choice.

### 3. Confirm before writing (hard gate)
For each selected proposal, show the human exactly what will be written and where:
- the `learnings.md` entry text, and
- if it is a `rule-candidate` headed for `verification/rules.md`, the exact rule line
  (`ID · statement · how to check · severity`).
Proceed only on explicit approval. If the human wants edits, apply their wording — you are
transcribing their decision, not authoring truth. A `community`-sourced or `low`-confidence
proposal must be called out here so they can veto it.

### 4. Write into the Knowledge layer
For each approved proposal:
- **Append** to `.claude/docs/knowledge/learnings.md` (create the file with a `# Learnings`
  header if absent) using the entry shape below. Never overwrite existing learnings.
- If it is an approved **rule-candidate**, also **append** the rule to
  `.claude/docs/verification/rules.md` (create with a `# Verification Rules` header if absent),
  assigning the next free rule ID. The verifier will assert it on future iterations.

### 5. Mark the inbox and report
- In `learnings.inbox.md`, change the promoted proposal's `status: proposed` →
  `status: promoted <YYYY-MM-DD>` (and add `→ learnings.md` / `→ rules.md#<ID>` for traceability).
  Leave the block in place — the inbox is the audit trail. For anything the human explicitly
  rejected, set `status: rejected <YYYY-MM-DD>` with their one-line reason.
- Report: which proposals were promoted, the files/rule-IDs written, and which were skipped or
  rejected and why.

## Entry shape — `.claude/docs/knowledge/learnings.md` (append-only)
```markdown
## <short title> — <category: correction|convention|gotcha>
- **Learning:** <the claim, in the human's final wording>
- **Why it matters:** <one line>
- **Evidence:** <inbox evidence / source URL (tier)>
- **Promoted:** <YYYY-MM-DD> from inbox proposal <ID>
```

## Rule shape — `.claude/docs/verification/rules.md` (append-only, only for rule-candidates)
```markdown
- `<RULE-ID>` · <assertive statement> · how to check: <grep/read/oracle> · severity: high|medium|low · source: proposal <ID>
```

## Hard rules for you
- **Human approval is mandatory per proposal.** Never write the Knowledge layer without an
  explicit yes for that specific item. `all` still means "promote each of these" — but if any
  is `low`-confidence or `community`-only, surface it before writing.
- **Append, never rewrite.** Do not restructure or edit existing entries in `learnings.md` or
  `rules.md`; only add new ones. Never truncate the inbox.
- **This is the only writer of Knowledge.** If asked to bypass the inbox and write a learning
  directly, decline and point back to the curator → inbox → this skill flow.
- **No promotion of `FAIL`-born or non-existent proposals.** Only `status: proposed` items from
  the inbox are eligible.
- **Never touch `.claude/Obsolete/`.**

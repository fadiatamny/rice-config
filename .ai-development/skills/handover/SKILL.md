---
name: handover
description: Pass work between agents or sessions, or brief a human reviewer. Keep decisions and evidence pointers, not history or raw output.
---

# Handover Protocol

## Principle

Pass decisions, not transcripts: the goal, the boundaries, and what is already
decided — never the conversation that produced them.

## Budget

Aim for 15 lines / 200 words. Never forward mission history, earlier agent
reports, or raw tool output; cite evidence by path, line, or URL. The one
exception is `summarizer`, which receives the worker and review reports because
compressing them is its job. Drop anything the receiver can rediscover with one
cheap read.

## Outbound brief

1. **Objective** — one imperative sentence.
2. **Scope** — exact files or surface, and what is excluded.
3. **Acceptance criteria** — verifiable.
4. **Decisions already made** — do not relitigate.
5. **Evidence** — paths, lines, URLs.
6. **Worktree** — directory and branch when the runner provides one; otherwise
   "shared workspace".
7. **Expected report** — the inbound fields below.

## Inbound report

Changed files; branch and worktree directory when applicable; commit SHA only
when an explicitly authorized commit was made; decisions; unresolved concerns
or blockers; actual validation and its limits, including checks not run.

## Future-session handoff

Link the existing task record and relevant slice, if any. State the next
outcome and where to recheck the evidence. Note when it was verified and
against which revision or snapshot, or flag it as unverified. Flag any approval
pause; the next outcome does not authorize resuming. Point to recorded details
rather than copying them.

## Human review brief

When a human needs to review or decide, state the change or decision at issue,
what was observed and where, what is missing or unverified, the likely impact,
and whether and how the change can be reversed. Separate observations from
inferences; the brief is not a formal verdict.

## Escalation

Raise a blocker when current state contradicts the brief. Do not guess past a
conflict or widen scope to resolve one.

## Milestone handoff

`summarizer` compresses the worker and review reports into one handover of this
shape, following the inbound rules for branch, worktree directory, and commit
SHA. That handover — not the reports behind it — is what gets forwarded.

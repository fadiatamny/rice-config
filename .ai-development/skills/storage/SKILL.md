---
name: storage
description: Create, update, and resume durable local task notes for multi-step work.
---

# Storage

Use one local record per project task:
`~/.ai-development/tasks/YYYY-MM-DD-short-slug/`.
Reuse the existing task directory on resume; if a new task's name collides, use
a unique suffix. Name one primary owner in `TASK.md`; that agent maintains the
record. Subagents return findings through `handover` unless explicitly assigned
a separate notes file.

Before creating a directory or writing any record, including on resume,
resolve the task directory and each intended write path with symlinks
followed. Check existing ancestors, including `~/.ai-development` and `tasks`,
and existing record-file links; for a new path, resolve its nearest existing
ancestor and check where the remaining components would land. Check whether
the resolved destinations are inside a Git checkout (including linked
worktrees), even if Git would ignore the notes. If they are, or if safe
resolution cannot be confirmed, stop and report the path and blocker before
writing anything. Do not auto-migrate records or choose another task store.

- `TASK.md`: primary owner, current task status, blockers affecting the task,
  and next action. Before nontrivial coding, add a concise spec: problem,
  intended outcome, scope and non-goals, and key decisions with rationale.
  Keep substantial design decisions here unless project documentation edits
  are in scope. Separate accepted decisions, open decisions, and in-scope
  unknowns; link each unresolved item to the slices it affects, if any.
  For each observable acceptance criterion, record where and how to verify
  it and an expected result derived independently of the implementation.
  For an approval gate, record what is paused and what the user needs to
  approve. For work without slices, record actual validation and its limits
  here, separately from the plan.
- `TODO.md` (substantial work): one ordered slice list with stable IDs. For
  each slice, record outcome and linked criteria, exact file scope, owner,
  status, and prerequisites or real blockers (with what would clear them).
  Make slices independently verifiable where practical. Record the planned
  check (where, how, and expected result) separately from actual evidence
  (what was checked, result, evidence location, and any omissions or static
  limits). Select only authorized slices with met prerequisites and no live
  blockers. An open decision or unknown blocks a slice if it prevents meeting
  the slice's criteria. Keep slice status here, not in a parallel tracker or
  a duplicate list.
- `NOTES.md` (when useful): source links, checkout paths and revisions, evidence,
  findings, and rejected options. Link supporting detail from the relevant
  criterion or slice rather than duplicating status or pasting raw output.

Use exactly one current task status in `TASK.md`:

- **active** — work can proceed within existing authorization.
- **waiting for approval** — work has paused pending the user's explicit
  go-ahead.
- **blocked** — a dependency, conflict, or missing evidence prevents progress;
  record what would unblock it.
- **done** — the agreed scope is complete; record any validation limits.

Set **waiting for approval** at a user-requested pause. For in-flight work,
follow the pause procedure in `development-pipeline` immediately; do not
wait for the record write. Record affected workers and slices, stop attempts
and known status, and where any quarantined changes or results remain. If
the record cannot be written safely, report the pause and blocker without
writing. Preserve the pause through handoff, compaction, and resume. A
handoff, reopening the task, or a recorded next action is not authorization.

Create `TASK.md` before multi-step work begins and `TODO.md` before starting
substantial implementation. Tiny, unambiguous changes do not need a separate
spec or slice list. Refresh the record when a decision, status, blocker, or
evidence changes, at each milestone, and before handoff or requested
compaction. Mark slices complete only when verified to the agreed extent;
record missing checks and static limits without implying runtime proof.
On resume, read `TASK.md` and any `TODO.md` first, then relevant linked notes.
Check status and authorization, then confirm current file state before
continuing; notes do not override current files, policy, or the user's latest
instructions.

Keep these records local and out of Git. Never write secrets, private environment
contents, or full transcripts. Include the exact task directory path in the
handoff or compaction context so the next session knows what to reopen. If the
store is unwritable, say so; do not claim a checkpoint was saved.

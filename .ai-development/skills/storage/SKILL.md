---
name: storage
description: Create, update, and resume durable local task notes for multi-step work.
---

# Storage

Use one directory per task: `~/.ai-development/tasks/YYYY-MM-DD-short-slug/`.
Reuse the existing task directory on resume; if a new task's name collides, use
a unique suffix. Name one primary owner in `TASK.md`; that agent maintains the
record. Subagents return findings through `handover` unless explicitly assigned
a separate notes file.

- `TASK.md`: primary owner, objective, scope and exclusions, current status,
  accepted decisions and rationale, blockers, validation actually performed,
  and the next action. For an approval gate, record what is paused and what
  the user needs to approve.
- `TODO.md`: an ordered checklist. For each delegated item, record the assigned
  agent, exact scope, and expected result. Mark items complete only when
  verified or clearly note the limits of static review.
- `NOTES.md` (when useful): source links, checkout paths and revisions, evidence,
  findings, and rejected options. Link to evidence instead of pasting raw output.

Use exactly one current status:

- **active** — work can proceed within existing authorization.
- **waiting for approval** — work has paused pending the user's explicit
  go-ahead.
- **blocked** — a dependency, conflict, or missing evidence prevents progress;
  record what would unblock it.
- **done** — the agreed scope is complete; record any validation limits.

Set **waiting for approval** at a user-requested pause. Preserve the pause
through handoff, compaction, and resume. Do not start, delegate, or continue
the paused work until the user explicitly gives the go-ahead. A handoff,
reopening the task, or a recorded next action is not authorization.

Create `TASK.md` and `TODO.md` before work begins. Refresh the record when a
decision or blocker changes, at each milestone, and before handoff or requested
compaction. On resume, read `TASK.md` and `TODO.md` first, then relevant notes.
Check status and authorization, then confirm current file state before
continuing; notes do not override current files, policy, or the user's latest
instructions.

Keep these records local and out of Git. Never write secrets, private environment
contents, or full transcripts. Include the exact task directory path in the
handoff or compaction context so the next session knows what to reopen. If the
store is unwritable, say so; do not claim a checkpoint was saved.

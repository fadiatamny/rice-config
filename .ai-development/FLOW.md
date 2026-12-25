# Development Flow

This is a human-facing map of the workflow. [POLICY.md](POLICY.md) sets the
rules; the linked skills and persona describe how agents apply them.

## Implementation flow

For multi-step work, the primary agent owns the task record. A user-requested
pause can happen at any step. Stop new work and signal in-flight workers as
described below; handoff or reopening the task does not lift the pause.

```mermaid
flowchart TD
    intake["Implementation request or resume"] --> check["Check scope, task status, and authorization"]
    check --> approval{"Waiting for approval?"}
    approval -->|Yes| paused["Stop dispatch; signal owned workers and descendants; quarantine late output"]
    paused -->|Explicit user go-ahead| recheck["Recheck authorization, blockers, nested worker status, and files"]
    recheck --> resumeReady{"Unblocked and authorized?"}
    resumeReady -->|Yes| resume["Resume paused step"]
    resumeReady -->|No| hold["Stop; report the blocker or missing authorization"]
    approval -->|No| ready{"Unblocked and authorized?"}
    ready -->|No| hold
    ready -->|Yes| tiny{"Tiny, clear, low-risk change?"}
    tiny -->|Yes| direct["Implement directly"]
    tiny -->|No| spec["Record spec before coding: outcome, boundaries, criteria and expected checks"]
    spec --> assign["For substantial work, track slices locally and select ready ones"]
    assign --> implement["Implement in scope; where TDD fits and is authorized, fail → fix → same check passes per slice"]
    implement --> formal{"Would independent review reduce risk?"}
    direct --> self["Self-check: no formal verdict"]
    formal -->|No| self
    formal -->|Yes| review["Janitor static review: pinned base, scope, evidence"]
    self --> close["Report evidence, omissions and validation limits against criteria"]
    review -->|PASS| close
    review -->|First FAIL| repair["One focused repair"]
    repair --> rereview["Fresh Janitor review"]
    rereview -->|PASS| close
    rereview -->|Second FAIL| stop["Stop and ask the user"]
```

## Text fallback

| Step | What happens | Source |
| --- | --- | --- |
| Check and pause | Check scope, status and authorization before choosing the tiny or spec-first path. On pause, stop dispatch and stop owned workers and descendants through native controls or stop messages where possible. Report unconfirmed nested state and preserve partial changes and late results without integrating. After explicit user go-ahead, recheck authorization, blockers, workers and files. Do not re-dispatch affected or overlapping work while a worker may still be active. | [Development pipeline](skills/development-pipeline/SKILL.md#pausing-in-flight-work), [Storage](skills/storage/SKILL.md) |
| Plan | Keep tiny, clear, low-risk changes lightweight. Otherwise, before coding, record the problem, outcome and non-goals, key decisions, and observable criteria with where and how to check them against independently expected results. Architect helps with consequential decisions; Orchestrator brings material questions to the user. | [Development pipeline](skills/development-pipeline/SKILL.md), [Architect](agents/architect/PERSONA.md) |
| Track and assign | One primary agent owns the local record. For substantial work, give slices stable IDs and track outcome, exact file scope, owner, status, real blockers, and planned checks separately from actual evidence. Select ready, authorized slices and make them independently verifiable where practical. | [Storage](skills/storage/SKILL.md), [Handover](skills/handover/SKILL.md) |
| Implement | Refresh relevant files, stay in scope, and preserve unrelated work. Where TDD fits and execution is explicitly authorized, confirm one public-behavior check fails for the intended reason, make the minimal fix, and confirm the same check passes. Repeat for the next applicable slice. New tests are not mandatory; do not execute checks without explicit permission. | [State tracker](skills/state-tracker/SKILL.md), [Development pipeline](skills/development-pipeline/SKILL.md) |
| Review | Self-check when independent review would not materially reduce risk. For formal review, pin the base and scope and provide evidence; only Janitor issues PASS or FAIL. Formal review is static. Map evidence and omissions to criteria and state validation limits. | [Review checklist](skills/review/SKILL.md), [Janitor persona](agents/janitor/PERSONA.md) |
| Repair or hand off | On formal FAIL, allow one focused repair and re-review. If it still fails, stop and ask the user. Report decisions, blockers, and validation limits. | [Development pipeline](skills/development-pipeline/SKILL.md), [Handover](skills/handover/SKILL.md) |

For a bug or regression, Developer uses the [debug skill](skills/debug/SKILL.md)
to work from evidence rather than guesses. Runtime checks still need authorization.

Say “wait, what?”, “you lost me”, or “explain this topic” for the missing
context. Ask for a TL;DR or short summary for the gist, or say “guide me” or
“walk me through doing it” for help doing it yourself. No special commands are
needed. An explicit fix request paired with an explanation uses the ordinary
implementation flow; the explanation does not lift an existing pause.

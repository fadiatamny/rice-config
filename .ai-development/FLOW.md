# Development Flow

This is a human-facing map of the workflow. [POLICY.md](POLICY.md) sets the
rules; the linked skills and persona describe how agents apply them.

## Implementation flow

For multi-step work, the primary agent owns the task record. A user-requested
pause can happen at any step; handoff or reopening the task does not lift it.

```mermaid
flowchart TD
    intake["Implementation request or resume"] --> check["Check scope, task status, and authorization"]
    check --> approval{"Waiting for approval?"}
    approval -->|Yes| paused["Record what is paused and what needs approval"]
    paused -->|Explicit user go-ahead| resume["Recheck authorization and files; resume paused step"]
    approval -->|No| plan["Plan acceptance criteria and file scope"]
    plan --> tiny{"Tiny, clear, low-risk change?"}
    tiny -->|Yes| direct["Implement directly"]
    tiny -->|No| assign["Map tasks and assign as needed"]
    assign --> implement["Implement within assigned scope"]
    implement --> formal{"Would independent review reduce risk?"}
    direct --> self["Self-check: no formal verdict"]
    formal -->|No| self
    formal -->|Yes| review["Janitor static review: pinned base, scope, evidence"]
    self --> close["Close and report validation limits"]
    review -->|PASS| close
    review -->|First FAIL| repair["One focused repair"]
    repair --> rereview["Fresh Janitor review"]
    rereview -->|PASS| close
    rereview -->|Second FAIL| stop["Stop and ask the user"]
```

## Text fallback

| Step | What happens | Source |
| --- | --- | --- |
| Plan and assign | Define acceptance criteria and file boundaries. Architect helps with consequential decisions; Orchestrator brings the questions to the user. | [Development pipeline](skills/development-pipeline/SKILL.md), [Architect](agents/architect/PERSONA.md), [Handover](skills/handover/SKILL.md) |
| Track and pause | One primary agent owns the local record. A requested pause stays in effect across handoff and resume until the user explicitly says to proceed. | [Storage](skills/storage/SKILL.md) |
| Implement | Refresh relevant files before deciding or editing. Stay within assigned scope and preserve unrelated work. | [State tracker](skills/state-tracker/SKILL.md), [Development pipeline](skills/development-pipeline/SKILL.md) |
| Review | Self-check tiny changes. For formal review, pin the base and scope and provide evidence; only Janitor issues PASS or FAIL. Formal review is static. | [Review checklist](skills/review/SKILL.md), [Janitor persona](agents/janitor/PERSONA.md) |
| Repair or hand off | On formal FAIL, allow one focused repair and re-review. If it still fails, stop and ask the user. Report decisions, blockers, and validation limits. | [Development pipeline](skills/development-pipeline/SKILL.md), [Handover](skills/handover/SKILL.md) |

For a bug or regression, Developer uses the [debug skill](skills/debug/SKILL.md)
to work from evidence rather than guesses. Runtime checks still need authorization.

Say “wait, what?”, “you lost me”, or “explain this topic” for the missing
context. Ask for a TL;DR or short summary for the gist, or say “guide me” or
“walk me through doing it” for help doing it yourself. No special commands are
needed, and none of these requests restarts paused work.

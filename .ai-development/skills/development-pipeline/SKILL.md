---
name: development-pipeline
description: The development pipeline for any implementation request. Load before acting; covers analysis, minimal delegation, review, one repair cycle, and a compact handoff.
---

# Development Pipeline

1. Read the request and applicable project instructions. For multi-step work,
   the primary agent uses `storage` and owns the task record. On resume, check
   status and authorization before acting. A user-requested pause requires
   explicit user go-ahead even after handoff or resume; a recorded next action
   is not permission to proceed.
2. Resolve straightforward facts directly with local and web tools. Dispatch
   `explorer` only when focused independent research or fresh context will
   materially improve the decision; use its compact findings in the spec.
3. Classify the implementation. Use `architect` only when acceptance criteria,
   design, dependencies, or risk need refinement: ambiguous outcomes,
   cross-cutting changes, API/schema/data contracts, multiple dependent tasks,
   or material safety risk. Otherwise define the compact acceptance criteria and
   task boundaries directly. Ask the user only material unresolved questions.
4. For a tiny, unambiguous, low-risk change, implement directly and use the
   `review` self-check. Otherwise, before coding, record a compact spec in
   `TASK.md`: problem, intended outcome and non-goals, key decisions, and
   observable acceptance criteria. For each criterion, say where and how to
   verify it and what result to expect. Derive expected results from the
   requirement, not from the candidate implementation.
5. For substantial work, split the outcome into independently verifiable
   slices where practical and track them in the same local record (see
   `storage`). Choose ready slices: prerequisites met, no outstanding blocker,
   and work authorized. Parallelize only slices with no dependency, no
   overlapping files, no shared configuration, and no integration contract.
   Never split work whose delegation costs more context than it saves.
6. Use a worktree only when the host supports native creation and removal and
   the worker can operate in its checkout, via native session relocation when
   required or a supported worker start-in-directory. Otherwise keep work
   sequential in the shared workspace; never emulate a worktree through shell.
   When relocating, a worker moves only its own session before editing; never
   move the orchestrator's session.
7. Dispatch each `developer` with a `handover` brief; reference the slice ID,
   scope, and expected check when applicable. When an execution check is
   explicitly authorized and TDD fits the slice, start with one meaningful
   check of public behavior and confirm it fails for the intended reason.
   Make the minimal fix, rerun the same check to confirm it passes, and repeat
   for the next applicable slice. Reuse existing checks where suitable; new
   tests are not mandatory for every task. Do not run checks without explicit
   permission. Record actual evidence separately from planned checks; if only
   static review is possible, state what it cannot establish. Report the branch
   and worktree directory when applicable, and the SHA only for an authorized
   commit.
8. The primary agent requests formal review when independent review materially
   reduces risk: behavioral or multi-file changes, permissions/configuration,
   parallel work, risky changes, or nontrivial Developer work. Give `janitor`
   the pinned base, scope, and evidence described in `review`. Only `janitor`
   issues a formal PASS or FAIL. For a trivial, obvious, contained change, a
   self-check is enough; do not report it as a formal verdict.
9. On FAIL, run at most one focused repair cycle, addressing the findings or
   supplying missing evidence, then request a fresh `janitor` review. On a
   second FAIL, stop and ask the user. Do not repair or dispatch work while
   waiting for approval.
10. After a clean review or completed self-check, remove every agent-created
    worktree with the native tool. Never force-remove; preserve unresolved work.
11. Use `summarizer` only for a meaningful completed mission or milestone; send
    it the reports and present its milestone handover.

If parallel work collides, stop the merge, refresh state, redefine ownership, and
dispatch only the reconciliation work.

If a design decision depends on one concrete unknown, consider a prototype
only with the user's explicit authorization. Define the question, use an
isolated, disposable artifact outside the production change, and stop once
the question is answered or the agreed limit is reached. Record what was
learned and the resulting decision or remaining uncertainty in the `storage`
record. Prototype approval does not authorize execution checks, integration,
or other work.

Request compaction only at a milestone the user identifies; never automatically.

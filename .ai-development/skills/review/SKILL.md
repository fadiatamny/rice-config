---
name: review
description: Check implementation against its specification and applicable standards; distinguish a self-check from a formal Janitor verdict.
---

# Review

Use this checklist for both paths:

- **Self-check:** After implementation, the implementing agent performs a short,
  proportionate check, flags serious risks, and reports coverage and limits.
  This is not a formal verdict or a trigger for automatic independent review.
- **Formal review:** Only when the user explicitly requests independent deep
  review, the primary agent requests a review of a pinned scope from `janitor`
  and handles any repair cycle. Only `janitor` issues a formal PASS or FAIL.

Scale the checklist to the self-check's scope; the full evidence mapping applies
to formal review.

## Pin the evidence

1. Identify the task, acceptance criteria, exclusions, checkout (when relevant),
   and exact paths under review. Use the recorded spec and slice IDs where
   applicable. Pin the comparison base (commit SHA or identified baseline
   snapshot) and the candidate revision or snapshot.
2. Account for committed differences from the base, staged and unstaged edits,
   and relevant untracked files, as applicable. Include untracked file contents
   when needed to review them; a file name alone is not a diff. Split out
   unrelated changes, including pre-existing changes in an assigned file.
3. Refresh the requirements, applicable instructions, and changed content
   before relying on them. A supplied exact file list and current, scoped diff
   or file snapshots can establish the review surface without shell access.
   Report missing, stale, or conflicting evidence; do not assume completeness.

## Check separately

- **Specification:** Map each acceptance criterion to the actual evidence
  against its expected result, and identify any missing or partial coverage
  for that criterion. A planned check is not evidence. Check for omissions,
  boundary cases, regressions, and changes outside scope.
- **Standards:** Check applicable policy, project conventions, interfaces,
  permissions, and maintainability. Distinguish a standards issue from an unmet
  requirement.
- **Agent instructions, when in scope:** Check for clear triggers and rule
  ownership, observable conditions for any required stop or escalation, and
  conflicts between related instructions.
- **Documentation, when in scope:** Check that readers can find the relevant
  guidance from the expected entry point and that each fact has one
  authoritative home, linked rather than restated elsewhere.

## Report

Cite evidence by `path:line`, diff hunk, or another precise location. State what
was covered, what could not be checked, and which validation was not run. Formal
review is static only: Janitor may inspect supplied execution evidence, but
does not execute checks or claim runtime behavior from static review. Janitor
returns PASS only when the evidence supports the scoped requirements and
standards; otherwise return FAIL with actionable findings or the exact
evidence needed.
If Janitor makes a narrow fix, refresh and review the resulting candidate before
issuing the verdict.

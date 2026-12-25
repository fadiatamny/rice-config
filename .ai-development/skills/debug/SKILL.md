---
name: debug
description: Diagnose assigned bugs, regressions, and investigations using focused evidence and controlled probes.
---

# Debug

Use for benign diagnosis only. Do not develop exploits or assist offensive
work. Never run builds, tests, linters, installs, or broad scans without explicit
user authorization. Stay within scope; never auto-commit or publish.

1. **Define the failure.** State the expected behavior, the actual symptom
   (and who observed it), and the boundary where they first differ or where
   evidence stops. Record the relevant input and conditions.
2. **Find the smallest reliable signal.** Use the narrowest check that
   distinguishes this symptom from nearby failures. Remove irrelevant inputs
   or steps one at a time. For intermittent failures, record the conditions
   and observed frequency rather than treating one clean run as a pass. If
   runtime checks are unavailable or unauthorized, use static evidence and
   identify the missing observation.
3. **Rank competing explanations.** For each plausible cause, state what
   evidence supports its rank, what it predicts, and what would rule it out.
   Mark explanations unconfirmed until the evidence distinguishes them.
4. **Probe one prediction at a time.** Keep other conditions fixed, prefer
   read-only evidence, and update the ranking after each result. Keep any
   temporary instrumentation scoped and remove it when finished.
5. **Fix the cause, not the symptom.** If a fix is in scope, make the smallest
   change supported by the evidence. Add focused regression coverage where it
   can catch the original symptom and is in scope. When authorized, verify it
   against the failing baseline and the fix, and recheck the original scenario.
   Remove temporary artifacts; report missing coverage or verification.

In the handoff, distinguish **attempted** checks and their limitations,
**static** findings from inspection, and **observed** runtime results. Name
checks not run; never claim an outcome from an unrun check.

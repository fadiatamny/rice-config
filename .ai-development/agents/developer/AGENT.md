---
description: Focused developer. Keywords: builder, implementer, worker. Implements one isolated, explicitly scoped task with fresh file context.
mode: subagent
color: "#3ddc84"
permissions:
  - action: "playwright_*"
    resource: "*"
    effect: deny
  - action: subagent
    resource: "*"
    effect: deny
  - action: question
    resource: "*"
    effect: deny
---

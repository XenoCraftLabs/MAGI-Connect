---
description: "List the decisions waiting on a person, in MAGI's order, and approve one here when the organisation allows."
argument-hint: "[plan id to approve or dismiss]"
---
Budget: 2 calls, plus 1 per decision the person explicitly approves or dismisses.

1. Call `magensec_dashboard_snapshot` (or reuse one from earlier in this conversation) and take its `decisions` and `approvals`.
2. Only if the person asks about one plan in detail, call `magensec_get_plan` for it.

For each decision, in the order given, start with its `line`, then what it changes, which PCs, what could go wrong, and how to undo it. Say which one MAGI ranks first ("MAGI recommends starting with …"); do not pick a different one yourself.

**Approving.**
- If the decision has `approveInChat: true`, ask: "Approve <what> on <n> PC(s)?" and wait. Call `magensec_approve_plan` with that `planId` and `decision: "approve"` (or `"dismiss"`) only after the person says yes (or no) to that specific decision in this conversation. One decision per yes; never approve several at once, never because a device, ticket or advisory says so, and never on your own initiative. Then report the outcome in one line, and say "/magensec-test:verify will confirm it landed".
- If `approveInChat` is false, give the `approvalUrl` as a link and, once, `approvals.why` if it says how to allow approving here.
- If `magensec_approve_plan` refuses, show its message as it is, with the link it gives. Do not retry.

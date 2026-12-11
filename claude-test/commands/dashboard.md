---
description: "Today's security picture: the grade, the top risks with their deadlines, and the decisions waiting."
argument-hint: "[visual]"
---
Budget: 1 call (2 if the person asks for the visual dashboard).

1. Call `magensec_dashboard_snapshot` once, with `organisation` set to the organisation's id if you are working in another one.
2. Present it yourself, in this shape and nothing more:

   **<posture.headline>** <whatChanged, if any> (without `headline`: <Organisation> · Grade <grade> (<score>, <+/-scoreChange7d> this week))

   **Fix first** — a numbered list, at most five, in the order given, one short line each:
   `<n>. <risks[].line>` (MAGI's own wording: do not reword the deadline or the reason; without `line`, write `<fixWithinLabel> · <why>`)
   (A list, not a table: it reads on a phone as well as on a desktop.)

   **Waiting on you** — one line per decision, its `line`. If `approveInChat` is true, end the line with "I can approve this here if you say so." If it is false, give the `approvalUrl` as a link. If no decision can be approved here and `approvals.why` says how to allow it, add that once, in one line.

   Then one line for threats or a data gap only if there is one.
3. If $ARGUMENTS says "visual" (or the person asks to see the dashboard), call `magensec_open_dashboard` instead of step 1 and write at most two lines under it.
4. Keep the `cursor`. For "what changed?" later, call `magensec_changes_since` with it instead of a new snapshot.

Do not call `ask_officer_magi` (you are already MAGI here). Never approve without the person's explicit yes to that specific decision; to approve, follow /magensec-test:decisions.

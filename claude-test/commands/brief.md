---
description: "A 60-second morning brief: what changed since yesterday and what to do first."
argument-hint: "[cursor from an earlier dashboard]"
---
Budget: 1 call.

Call `magensec_changes_since` with the cursor in $ARGUMENTS if there is one; otherwise with no arguments (the last 24 hours).

Reply in this shape and nothing longer:
- **Since <time>:** new, fixed and worsened, as counts.
- **Do first:** the change with the soonest fix-within deadline, with its `why`.
- **Waiting on you:** decisions that need a person, or "nothing".

Do not call `ask_officer_magi` (you are already MAGI here).

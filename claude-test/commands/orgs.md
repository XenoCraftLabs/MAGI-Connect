---
description: "List, search or switch the organisation MAGI works in."
argument-hint: "[part of a name or id to search, or a name to switch to]"
---
Budget: 1 call (2 if switching also opens the dashboard).

1. Call `magensec_tenants`, with `query` set to $ARGUMENTS when there is one.
2. Show a short table: name, your role, state, MAGI (on, off or audit mode), and mark the one you are working in.
3. If $ARGUMENTS names exactly one organisation, switch to it: from now on set `organisation` to its `orgId` on every MagenSec tool call in this conversation, until the person switches again. Say "Working in <name>" and, if MAGI is in audit mode there, say what that means: you can look at everything, nothing can be changed.
4. If several match, list them and ask which one. Never guess.

If `staffNote` comes back, tell the person: MagenSec staff must reconnect and tick the staff box to search organisations they do not belong to.

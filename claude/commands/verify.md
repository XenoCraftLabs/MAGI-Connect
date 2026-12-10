---
description: "Check that approved fixes actually landed."
argument-hint: "[cursor or plan id]"
---
Budget: 2 calls.

1. Call `magensec_changes_since` with the cursor in $ARGUMENTS (or no arguments).
2. If $ARGUMENTS names a plan id, call `magensec_get_plan` for it.

For each fix say one of: **confirmed** (the alert closed), **pending** (the PC has not reported yet; say when it last reported), or **failed** (say what the plan reported). Do not poll. If anything is pending, tell the person to run /verify again later.

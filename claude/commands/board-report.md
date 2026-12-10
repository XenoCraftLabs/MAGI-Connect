---
description: "Write a one-page security report for the board, owner or insurer."
argument-hint: "[board | insurer | weekly]"
---
Budget: 3 calls, plus 1 to save if asked.

1. Call `magensec_dashboard_snapshot`.
2. Call `magensec_security_trend`.
3. Call `magensec_peer_benchmark`.

Use the report-writer skill and the template it gives for the kind in $ARGUMENTS (default board). Show the draft. Save it with `magensec_save_report` and `confirm: true` only after the person says to.

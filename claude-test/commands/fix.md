---
description: "MAGI recommends fixes for the top risks. Nothing runs until a person approves."
argument-hint: "[minimum CVSS, default 7]"
---
Budget: 3 calls.

1. Call `magensec_dashboard_snapshot` with `risks: 10` unless you already have this session's snapshot.
2. Call `magensec_create_remediation_plan` with `minCvss` from $ARGUMENTS (default 7). It proposes at most 10 plans.
3. Optionally call `magensec_field_whatif` with the proposed moves to show how exposure changes.

Report under "MAGI recommends": the plans, what MagenSec cannot fix automatically and who should do it by hand, and the expected drop in exposure. End with: for each plan with `approveInChat: true`, offer to approve it here (follow /magensec-test:decisions); give the `approvalUrl` for the rest; then "run /magensec-test:verify."

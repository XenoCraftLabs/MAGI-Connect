---
description: "Investigate one PC, alert or finding end to end."
argument-hint: "<PC name, CVE or finding id>"
---
Budget: 4 calls.

1. If $ARGUMENTS is a PC, call `magensec_device_details`. If it is a CVE, call `magensec_cve_details`. If it is a finding id (`vuln-…` or `edr-…`), call `magensec_events` with `classes` set to the matching class and a 7-day `since`.
2. Call `magensec_activity_log` for the same PC or period.
3. Use the osint-enrichment skill for at most two public lookups if a CVE or detection name is involved.
4. If the person wants it tracked, call `magensec_triage` with the finding id, a state and any ticket reference.

Write a short timeline, the likely cause, the blast radius and the next step. Label anything you inferred as inferred.

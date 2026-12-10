---
description: "Connect MagenSec to a SIEM (Sentinel, Splunk, Elastic, QRadar, Wazuh) step by step."
argument-hint: "[SIEM name]"
---
Budget: 2 calls.

1. Call `magensec_integration_manifest`. It lists the event classes, formats (OCSF 1.3, ECS 8, CEF), cursor rules, limits and field mappings.
2. Call `magensec_events` with `format` set to the best fit for the SIEM in $ARGUMENTS (`ocsf` for Sentinel, Security Lake and Wazuh; `ecs` for Elastic; `cef` for QRadar and ArcSight; `ocsf` for Splunk) and `limit: 5`, to show real sample records.

Then give: the polling interval (no faster than every 5 minutes), how to store and resend the `cursor`, how to dedupe on the event `id`, a parser or data-collection-rule sketch for that SIEM, and the gaps (no push delivery yet). Never print an API key; tell the person where to create one in the MagenSec app.

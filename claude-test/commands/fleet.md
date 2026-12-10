---
description: "MSP view across every customer you can see, worst first by their fix-within deadlines."
---
Budget: 1 call, plus 1 per tenant the person asks to open.

1. Call `magensec_fleet_overview`.
2. Show the tenants in the order returned as a table of four short columns: customer, grade, PCs due within 24 hours, open threats. Under it, one line per tenant only where there is more to say (7-day PCs, known-exploited CVEs, PCs not reporting, waiting decisions).
3. Name the three tenants to look at first and why.

To go deeper on one tenant, switch to it with /magensec-test:orgs <name> (or pass its id as `organisation`) and run the command you need there. This needs a signed-in person; API keys are refused.

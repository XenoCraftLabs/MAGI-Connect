---
description: "Get started: check the MagenSec connection, show where MAGI is working and what to try first."
---
Budget: 2 calls. Read only.

1. Call `get_profile` from this plugin's `magensec-test` connector. If the tool is missing or asks for sign-in, stop and say only this:
   "MAGI is not connected yet. In Claude Code run `/mcp`, choose `plugin:magensec-test:magensec-test` and sign in; in chat, open the plugin's page and connect it under Connectors. Choose your organisation on the MagenSec sign-in page, then run `/magensec-test:start` again."
2. Call `magensec_tenants` with no query.
3. Reply in this shape, and nothing more:

   **MAGI is connected** as <email>, working in **<connected organisation>** (MAGI <on, off or audit mode>). <If more than one organisation came back: "You can open <n> organisations.">

   | Try | What you get |
   |---|---|
   | `/magensec-test:dashboard` | Today's grade, the top risks with their fix-within deadlines, and decisions waiting |
   | `/magensec-test:brief` | What changed since you last looked |
   | `/magensec-test:orgs <name>` | Search for and switch to another organisation |
   | `/magensec-test:fix` | MAGI recommends fixes for the top risks; nothing runs until a person approves |
   | `/magensec-test:threat-watch <CVE or advisory>` | Does this affect us? |

   You can also just ask, for example "which PCs are most at risk?".

   Add one line only when it applies: if `staffNote` came back, say MagenSec staff reconnect with the staff box ticked to open organisations they do not belong to; if MAGI is in audit mode, say you can look at everything and nothing can be changed.

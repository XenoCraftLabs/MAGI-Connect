# MAGI in ChatGPT

A ChatGPT app is an MCP server that OpenAI's platform connects to; it is registered with OpenAI,
not installed from a repository. MAGI's server is MagenSec's `https://portal.magensec.app/mcp`,
the same endpoint the Claude plugin uses, and it already speaks to ChatGPT:

- OAuth 2.1 sign-in with dynamic client registration, so ChatGPT can connect a person's account.
- `openai/outputTemplate` and the related `_meta` keys on the dashboard tool, so
  `magensec_dashboard_snapshot` renders MAGI's inline dashboard.
- MCP prompts (`security_dashboard`, `threat_watch`, `msp_morning`, `siem_onboarding`) and server
  instructions that tell the assistant to speak as MAGI.

This folder holds what the listing needs. OpenAI changes its submission process often, so check
the current Apps SDK documentation before submitting.

## Listing

- **Name:** MAGI by MagenSec
- **Short description:** MAGI, your agentic AI Security Officer, in ChatGPT.
- **Long description:** MAGI watches your Windows PCs, ranks what to fix by deadline (24 hours,
  7 days, 30 days), checks outside threat news against your own PCs, recommends fixes for a
  person to approve, and confirms they worked. MSPs can switch between customers in one
  conversation.
- **Server URL:** `https://portal.magensec.app/mcp`
- **Authentication:** OAuth (MagenSec sign-in).

## Starter prompts

- "Show my security dashboard."
- "What changed since yesterday, and what should I fix first?"
- "Does this advisory affect us?" (then paste it)
- "List my organisations and switch to <name>."
- "Write a one-page security report for our insurer."

## What stays the same as in Claude

The organisation switching, audit mode, call budgets and the rule that a person approves every
change are enforced by the server, so they hold in ChatGPT too. The Claude plugin's commands
and skills are Claude-specific; their rules reach ChatGPT through the server's instructions and
prompts.

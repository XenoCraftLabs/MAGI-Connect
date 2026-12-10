> **Test environment.** This is `magensec-test`, the working copy of the MagenSec plugin. It connects to
> MagenSec Test (`https://test-portal.magensec.app/mcp`) and is for XenoCraft staff only. Change it here, try it
> with `./build.ps1`, then publish with `./build.ps1 publish`.

# MagenSec for Claude

MAGI, MagenSec's agentic AI Security Officer, working with you in Claude: today's risks with their
fix-within deadlines, what changed, threats in the news checked against your PCs, and fixes MAGI
recommends. A person still approves every change.

## Get started

You need a MagenSec account (https://magensec.app). Then:

**In Claude Code**

1. Install the plugin:
   ```
   /plugin marketplace add XenoCraftLabs/MAGI-Connect
   /plugin install magensec-test@magensec
   ```
2. Run `/mcp`, choose `plugin:magensec-test:magensec-test` and sign in. On the MagenSec page, choose
   your organisation and what MAGI may do.
3. Run `/magensec-test:start`. It checks the connection, says which organisation MAGI is working in
   and what to try first.

**In chat (claude.ai, desktop, mobile)**

1. Add the plugin, open its page and connect it under **Connectors**.
2. Sign in to MagenSec and choose your organisation.
3. Ask "get started with MagenSec". Chat has no slash commands for plugins; Claude uses the same
   instructions when a request fits, so you can just ask, for example "what should I fix first?".

If something does not work, run `/magensec-test:start` (or ask "is MagenSec connected?"): it says
what is missing.

## Commands

Commands are namespaced: `/dashboard` below is `/magensec-test:dashboard`.

| Command | What it does | Calls |
|---|---|---|
| `/start` | Check the connection, show where MAGI is working and what to try first | 2 |
| `/dashboard` | Today's grade, top risks and decisions waiting; `/dashboard visual` draws the dashboard | 1 |
| `/brief` | What changed since the last look | 1 |
| `/orgs` | List, search or switch the organisation MAGI works in (MSPs, staff) | 1 |
| `/decisions` | Decisions waiting on a person, with a recommendation; approves here when your organisation allows and you say yes | 2 |
| `/fix` | MAGI recommends fixes for the top risks (a person approves) | 3 |
| `/verify` | Confirm approved fixes landed | 2 |
| `/whatif` | Blast radius of a breached PC, before and after fixes | 2 |
| `/threat-watch` | Does this advisory or news story affect us? | 1 + 2 web |
| `/audit` | Controls, evidence and gaps | 3 |
| `/board-report` | One-page report for board, owner or insurer | 3 (+1 to save) |
| `/investigate` | One PC, CVE or finding end to end | 4 |
| `/fleet` | MSP: every customer, worst first by fix-within deadlines | 1 |
| `/siem-setup` | Connect MagenSec events to a SIEM | 2 |

Each command has a fixed call budget. Inside Claude, MAGI reasons with Claude's model rather than
MagenSec's in-app model, so a session costs a handful of tool calls.

## Approving fixes

MAGI proposes fixes; nothing changes on a PC until a person approves. If your organisation has
turned on "Let my AI assistant approve fixes" (MagenSec > MAGI > Rules), an owner or co-admin who
ticked approve when signing in can approve one decision at a time in the conversation, by saying
yes to it. Otherwise, and always for containment and audit-policy changes, MAGI gives the link to
approve in MagenSec and says what would allow approving here.

## Organisations and audit mode

A connection starts in the organisation chosen when signing in. `/magensec-test:orgs` lists and searches
the others you can open and switches between them without reconnecting; MAGI then names the
organisation in each answer. Your role is checked again in each organisation, so a read-only role
there stays read-only.

Where MAGI is off and you are MagenSec staff, MAGI works in **audit mode**: you can read
everything, including what MAGI would ask if it were on, and nothing can be changed. Staff reach
organisations they do not belong to only if they tick the staff box when signing in; those
connections are read only, and each read appears in that organisation's Activity Log.

## Skills

- **security-officer**: speaking as MAGI; budgets, MAGI's order, organisations and audit mode, never approving on its own.
- **osint-enrichment**: CISA KEV, vendor advisories, NVD, EPSS; at most two lookups; never sends customer names out.
- **report-writer**: board, insurer, weekly, incident, MSP review and audit templates.

## Privacy and support

- **Connector:** the plugin talks only to its MagenSec connector, `https://test-portal.magensec.app/mcp`.
  What MAGI reads there (device names, software, vulnerabilities, threats, decisions) goes to Claude
  to answer you.
- **What MagenSec stores:** only what you ask MAGI to record (saved reports, triage notes, business
  profile answers, proposed fixes, and approvals where your organisation allows them), under your
  name, shown in the organisation's Activity Log. MagenSec does not receive the rest of the
  conversation.
- **Outside lookups:** the osint-enrichment skill may make up to two public web lookups per request,
  to CISA's Known Exploited Vulnerabilities catalogue, the vendor's advisory, NVD
  (nvd.nist.gov) or FIRST EPSS (api.first.org), by CVE id, product and version only. It never sends
  organisation names, PC names, user names or IP addresses.
- **Privacy policy:** https://magensec.app/terms#privacy (see "AI Assistant Connections").
- **Sign-in only:** this plugin signs in through your browser (OAuth) and reads nothing from your
  computer. Owners can see and revoke every assistant connection in the MagenSec app (Rules →
  Assistant connections).
- **Support:** support@magensec.app, including security concerns. Plugin issues can also be opened at
  https://github.com/XenoCraftLabs/MAGI-Connect/issues.

---
name: report-writer
description: "Templates for security reports a small business or MSP sends to a board, owner, insurer, auditor or customer, built from MagenSec evidence. Use for /board-report, /audit write-ups, weekly summaries, incident notes and MSP quarterly reviews."
---

# Report writer

Draft in Markdown. Show the draft. Save with `magensec_save_report` (`confirm: true`, the right `kind`, `periodFrom`/`periodTo`, and `sources` listing the tools and public pages used) only after the person says to save. Saved reports are kept per organisation and listed by `magensec_reports`.

Never include API keys, passwords, personal data beyond what the evidence already names, or raw tool output. Round numbers sensibly. Every claim should trace to a MagenSec tool or a cited public source.

## board (kind `board`) — one page

1. **Headline**: grade, direction since last period, one sentence.
2. **Three numbers**: critical exposures, known-exploited exposures, PCs out of date.
3. **What we fixed**: count and the biggest one.
4. **What still worries us**: top two risks, in business words (what could stop, what could leak).
5. **Compared with peers**: from `magensec_peer_benchmark`, only if the cohort is large enough.
6. **Decision needed**: one ask, with cost and the risk of not doing it.

## insurer (kind `insurer`)

Answer the controls insurers ask about: MFA, endpoint protection on every PC, patch cadence (days to patch critical), backups, admin rights, email authentication (from `magensec_external_surface`: SPF, DMARC, DKIM). For each give **yes / partly / no** and the evidence.

## weekly (kind `weekly`)

New, fixed, worsened; decisions approved and waiting; anything known-exploited. Ten lines.

## incident (kind `incident`)

Timeline (UTC), affected PCs, what was detected, what was done, current state, lessons. Mark inferred steps.

## msp-review (kind `msp-review`)

Per customer: grade trend, work done, open risks, next quarter's projects taken from MAGI's open recommendations and deadlines, with effort. End with the value delivered in numbers.

## audit and analysis (kinds `audit`, `analysis`)

Controls table with evidence, then gaps in priority order with owners and dates.

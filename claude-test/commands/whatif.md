---
description: "What could an attacker reach if this PC were breached, and what would our fixes change?"
argument-hint: "<PC name> [move ids]"
---
Budget: 2 calls.

1. Call `magensec_field` once to get the PC ids and move ids.
2. Call `magensec_field_whatif` with the PC named in $ARGUMENTS and any move ids given.

Explain the before and after in plain words: which crown jewels are reachable, in how many hops, and which move cuts the most paths. Nothing is changed by this command.

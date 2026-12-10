# MAGI-Connect

MAGI is MagenSec's agentic AI Security Officer. MAGI Connect extends MAGI into the AI assistants
people already use, so MAGI can work with the power of Claude and ChatGPT: MAGI brings the
evidence, the deadlines and its recommendations; the assistant's model helps it explain, research
public threat intelligence, write and check. A person still approves every change.

## Use it

**Claude:** the `magensec` plugin. Getting started takes three steps; see
[claude/README.md](claude/README.md).

```
/plugin marketplace add XenoCraftLabs/MAGI-Connect
/plugin install magensec@magensec
```

**ChatGPT:** see [openai/README.md](openai/README.md).

## What is here

| Path | What it is |
|---|---|
| `claude/` | `magensec`: the published Claude plugin, connected to production. Generated, never edited by hand |
| `claude-test/` | `magensec-test`: the working copy, connected to MagenSec Test. Edit here |
| `.claude-plugin/marketplace.json` | The Claude plugin marketplace `magensec` (it must sit at the repository root) |
| `build.ps1`, `scripts/plugin.mjs` | Build, install, promote and publish the plugin |
| `openai/` | MAGI as a ChatGPT app: listing text, starter prompts and setup notes |
| [DEVELOPING.md](DEVELOPING.md) | How to change, test and publish the plugin, and how to unblock yourself |

The MCP server, its tools and the dashboard live in the MagenSec repository; this one holds only
what each assistant needs to install and present MAGI. Nothing here is secret: no keys, tokens or
customer data belong in this repository.

## Develop

```powershell
./build.ps1            # build and install magensec-test in Claude Code
./build.ps1 promote    # write claude/ from claude-test/
./build.ps1 deploy     # deploy the MagenSec server to Test and record it
./build.ps1 release    # deploy Prod and publish the plugin (asks first)
./build.ps1 publish    # commit, tag and push the plugin only
```

Read [DEVELOPING.md](DEVELOPING.md) first.

## Support

support@magensec.app, or open an issue in this repository.

## Licence

The contents of this repository are under the [MIT licence](LICENSE). It covers these plugin
files only: the MagenSec service they connect to needs a MagenSec account and plan, and the
MagenSec and MAGI names and logos are not licensed by it.

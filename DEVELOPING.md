# Developing the MagenSec Claude plugin

For XenoCraft engineers. Users only need the plugin's own [README](claude/README.md).

## How it fits together

| Piece | Where | Notes |
|---|---|---|
| MCP server, tools, dashboard app | MagenSec repo, `MagenSec-V2/Edge` (`src/routes/mcp.ts`, `src/lib/signal-*.ts`); design in `MagenSec-V2/Docs/product/signal-mcp.md` | Deployed with MagenSec: `npm run deploy:test`, then `npm run deploy:prod` |
| `claude-test/` | this repo | Plugin `magensec-test`, connector `magensec-test` at `https://test-portal.magensec.app/mcp`. **The working copy: edit here** |
| `claude/` | this repo | Plugin `magensec`, connector `magensec` at `https://portal.magensec.app/mcp`. Produced by `promote`. **Never edit by hand** |
| `.claude-plugin/marketplace.json` | this repo, root | Marketplace `magensec` listing both plugins |
| `build.ps1` | this repo, root | The tool for everything below |
| `scripts/plugin.mjs` | this repo | The folder and version rules `build.ps1` calls |
| `openai/` | this repo | ChatGPT app listing material (not built by `build.ps1`) |

A plugin's code is only commands, skills and a connector setting; MAGI's tools live on the
MagenSec server. A change to what a tool returns is a MagenSec change: deploy it to Test, then try
it with `magensec-test`.

## Setup

- PowerShell 7 (`pwsh`), Node.js 20+, Git.
- Claude Code. The Claude desktop app bundles it; `build.ps1` finds it under
  `%LOCALAPPDATA%\Claude-Data\<package>\claude-code\<version>\<build>\claude.exe`. The app's own
  `claude.exe` (under `WindowsApps`) opens the app instead of running a command, so do not use it
  for `claude plugin ...`. To use another binary, set `CLAUDE_CLI`.
- For `deploy` and `release`: the MagenSec repository checked out next to this one
  (`../MagenSec`), or set `MAGENSEC_REPO`, with its own setup done (`npm install` in
  `MagenSec-V2/Edge`, Cloudflare sign-in; see that repository's
  `MagenSec-V2/Docs/appendices/commands.md`).
- A MagenSec Test account (`https://test-portal.magensec.app`). MagenSec staff are site admins
  listed in the Edge config's `SITE_ADMINS`.

## The loop

| Step | Command | What happens |
|---|---|---|
| 1. Change | edit `claude-test/` | Write `/magensec-test:<command>` and `` `magensec-test` `` exactly like that; promote rewrites them |
| 2. Build | `./build.ps1` | Bumps the build number, validates, installs `magensec-test` in Claude Code from this folder, writes `dist/magensec-test.zip` |
| 3. Try | Claude Code: `/reload-plugins`, then `/magensec-test:start` | First time: `/mcp` → `plugin:magensec-test:magensec-test` → sign in (tick the staff box to test audit mode). For chat: Plugins → Add → Upload plugin with `dist/magensec-test.zip` |
| 4. Promote | `./build.ps1 promote` | Writes `claude/`, checks it, validates both plugins and the marketplace. Review with `git diff -- claude` |
| 5. Commit | `git commit` / `git push` | Commit `claude-test/` and `claude/` together. Pushing changes `claude/` on `main`, which is what users and the directory install |
| 6. Publish a version | `./build.ps1 publish` | Promote, commit, tag `magensec--v<version>`, push `main` (asks first), move the working copy to the next patch. Then **Re-validate** in the directory portal |

Server changes go to Test with `./build.ps1 deploy` (see Releasing with MagenSec below).

Other commands: `./build.ps1 status` (versions, installed plugins, MCP servers), `check` (fails if
`claude/` was edited by hand), `reset` (rebuild `claude-test/` from `claude/`, dropping unpromoted
changes), `install` (step 2 without the version bump and zip), `pack [prod]`, `help`.
Every run writes `logs/<time>-<command>.log`.

### What is and is not published

The Claude directory and `/plugin install` read `claude/` from `main` on GitHub. Nothing in `dist/`
is published: the zips exist only to try a build in claude.ai chat by uploading it to your own
account. `dist/`, `logs/` and `*.zip` are git-ignored.

### How promote works

It is not a git diff or patch. `promote` rebuilds every file of `claude/` from `claude-test/` and
changes only:

| In `claude-test/` | In `claude/` |
|---|---|
| plugin name `magensec-test` | `magensec` |
| `` `magensec-test` `` connector, `plugin:magensec-test:magensec-test` | `` `magensec` ``, `plugin:magensec:magensec` |
| `https://test-portal.magensec.app/mcp` | `https://portal.magensec.app/mcp` |
| `/magensec-test:<command>`, `magensec-test@magensec` | `/magensec:<command>`, `magensec@magensec` |
| the test notice at the top of `README.md` | removed |
| description prefix `TEST ENVIRONMENT ...` | removed |
| version `0.3.1-dev.5` | `0.3.1` |

`promote` refuses if anything else in the output still names `magensec-test` or `test-portal`
(for example the name in prose without backticks). `check` repeats the rebuild and compares,
ignoring only the version. The rules are in `scripts/plugin.mjs`.

### Versions

`claude-test/.claude-plugin/plugin.json` holds the next release plus a build counter
(`0.3.0-dev.4`). Every `./build.ps1` bumps the counter, so `/plugin` shows which build is loaded.
`publish` releases `0.3.0`, tags `magensec--v0.3.0` and moves the working copy to `0.3.1-dev.0`. For
a minor or major release, edit the version in `claude-test/` before publishing. MagenSec's release
ids (time plus hash) are not used: the directory and `/plugin update` compare semantic versions.

## Environments and connections

- `magensec-test` (Test) and `magensec` (production) are separate plugins with separate
  connectors and separate sign-ins. A Test sign-in cannot open production data or the reverse.
- A Claude session can also have a **MagenSec account connector** (added in claude.ai Settings →
  Connectors). It shows up in Claude Code as a server with a long id, it is production, and before
  the Signal release it has no `magensec_tenants`. The plugins' security-officer skill tells MAGI
  never to fall back to it; when testing, turn it off in `/mcp`.
- A plugin uploaded as a zip in claude.ai is tied to your account and also appears in the desktop
  app's sessions (for example `plugin:magensec:magensec`). Remove old uploads (such as `magi`)
  under Plugins so they do not compete.
- `./build.ps1` makes this folder your `magensec` marketplace (replacing the GitHub one on that
  machine). To go back: `claude plugin marketplace remove magensec`, then
  `/plugin marketplace add XenoCraftLabs/MAGI-Connect`.
- In a Claude Team or Enterprise organisation, an Owner can make `magensec-test` available to
  staff only. It is never submitted to the public directory.

## Releasing with MagenSec

`build.ps1` drives the MagenSec side too, so a release is three commands, all run here:

| Command | What it does |
|---|---|
| `./build.ps1 deploy` | In the MagenSec repo, `npm run deploy:test` (snapshots the code into a release and deploys it to Test). Then checks `/healthz` and `/readyz` on `test-portal` and `api-test`, and commits only `infra/releases/latest.txt` and `infra/secrets.manifest.json` as "Record test release". It pushes that commit when it is the only one waiting on `main`; otherwise it says so and leaves the push to you |
| `./build.ps1` | Builds and installs `magensec-test` to try against Test |
| `./build.ps1 release` | Checks the plugin can be published (clean tree, unused tag), asks once, then `npm run deploy:prod` (promotes the release that is on Test, unchanged), checks `portal` health, commits "Record prod release", and runs `publish` |

`./build.ps1 deploy prod` does only the Prod half, asking first; `-Yes` skips the questions (for
when a person has already approved). Prod's health checks cover `portal.magensec.app` only:
`api.magensec.app` is still the V1 service. If health fails, nothing is recorded and the run stops;
the log in `logs/` has the deploy output.

1. `./build.ps1 deploy`, then `./build.ps1`, then try `/magensec-test:start`, `/magensec-test:dashboard`,
   `/magensec-test:orgs <name>`, and audit mode with the staff box ticked (`/magensec-test:fix`
   must be refused in an organisation where MAGI is off).
2. `./build.ps1 release` once a person has approved Prod, then Re-validate in the directory
   portal (https://claude.ai/directory/manage).

## Evaluations

`claude-test/evals/` holds a small suite that checks how Claude answers with the plugin: the
dashboard shape and MAGI's own wording, one voice (no competing plan or ranking, including when
asked to compare or when the person disagrees), approval only on an explicit yes to one plan, and
device names treated as data. The MagenSec connector is replaced by hand-written mocks in
`evals/mocks/magensec-test/` (one file per tool, the snapshot from
`fixtures/snapshot.json`, made-up data), so no account or network is needed. `promote` never
copies `evals/` into `claude/`, and `reset` keeps it.

Run it with the Claude Code CLI after signing it in once (`/login`):

    claude plugin eval claude-test --runs 1 --ablation none --no-publish

Every run uses your own Claude account. Add a case when an answer goes wrong in a way the suite
did not catch. The mocks do not carry the server's instructions, so the suite checks the plugin's
skill and commands; the server instructions repeat the same rules for people without the plugin.

## Directory submission

- Portal: https://claude.ai/directory/manage → Submit new → Plugin bundle → repository
  `XenoCraftLabs/MAGI-Connect`, plugin path `claude`, branch `main`.
- Blocking checks run locally too: `./build.ps1 promote` runs `claude plugin validate`.
- Warnings that need no action: `icon` and `privacyPolicyUrl` in `plugin.json` (the directory reads
  them for the listing; Claude Code ignores them).
- Quote every frontmatter `description` in commands and skills; the directory flags values YAML
  could misread (for example ones containing `: `).
- The directory policy refuses web addresses, domains, emails, install or download words,
  package-manager and shell commands, `$VARIABLES` (other than `$ARGUMENTS`) and settings-file
  names in commands and skills. Only the plugin's README.md, plugin.json and .mcp.json may hold
  addresses. `scripts/plugin.mjs` refuses such text on promote and check, so a refusal shows up
  locally first. Name sources ("CISA's Known Exploited Vulnerabilities catalogue") instead of
  linking them. Version 0.3.4 was refused for addresses in two skills; 0.3.5 removed them.
- The credential check reads "pass `x`" as a password: write "set `organisation` to …".
- The name `magi` was refused as too close to the existing `mabl`; the plugin is `magensec`.
- Questions: directory@anthropic.com.

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| Running `claude.exe ... plugin validate` opens the Claude app | That is the desktop app. Use `./build.ps1`, or the Claude Code binary it prints |
| `/magensec-test:...` is missing after a build | Run `/reload-plugins` or start a new session. `./build.ps1 status` shows what is installed |
| "MAGI is not connected" / tools missing / "needs authentication" | Sign in: `/mcp` → `plugin:magensec-test:magensec-test`. Renaming a connector needs a new sign-in |
| Answers say "locked to org_magensec" or `magensec_tenants` is missing | The session used the production account connector or an old plugin. Turn those off in `/mcp`, use `magensec-test` |
| `/orgs <name>` finds nothing | You are not a member and did not tick the staff box when signing in, or the organisation exists only in the other environment |
| `check` fails | Someone edited `claude/` by hand. Move the change into `claude-test/` and `promote`, or `reset` if `claude/` is right |
| `promote` refuses: "names the Test plugin or host" | Prose names `magensec-test` or `test-portal` without backticks. Use the forms in the promote table |
| No slash commands in claude.ai chat | Expected: chat loads commands as skills. Ask in words |
| Directory: name refused | See Directory submission above |
| `deploy`: "MagenSec checkout not found" | Clone it next to this folder or set `MAGENSEC_REPO` |
| `deploy` fails inside `npm run deploy:...` | A MagenSec problem (Cloudflare sign-in, a missing secret); the log shows it. Fix it there and run `deploy` again |
| `deploy`: "Not healthy" | The worker is deployed but unhealthy and nothing was recorded. Check the Cloudflare dashboard; redeploy or roll back in the MagenSec repo |
| "Another build.ps1 run is changing things" | `build`, `promote`, `publish`, `deploy`, `release` and `reset` run one at a time. Wait for the other run (its log is the newest in `logs/`) |
| Git warns "LF will be replaced by CRLF" | Harmless; `.gitattributes` keeps plugin files LF in the repository |

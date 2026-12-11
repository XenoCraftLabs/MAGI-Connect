#!/usr/bin/env node
// Folder and version engine for the MAGI Claude plugin. Developers run build.ps1, which calls this.
//
// claude-test/ (`magensec-test`, MagenSec Test) is where changes are made and tried.
// claude/      (`magensec`, production) is what is published. It is produced from claude-test/ by
//              `promote`, never edited by hand.
//
//   node scripts/plugin.mjs promote          write claude/ from claude-test/
//   node scripts/plugin.mjs reset            write claude-test/ from claude/ (drops unpromoted changes)
//   node scripts/plugin.mjs check            exit 1 if claude/ is not the promoted claude-test/
//   node scripts/plugin.mjs version          print claude-test's version
//   node scripts/plugin.mjs version build    0.3.0-dev.4 -> 0.3.0-dev.5 (every build)
//   node scripts/plugin.mjs version next     0.3.0-dev.9 -> 0.3.1-dev.0 (after a publish)
//
// Sync is not a git diff: `promote` rebuilds every file of claude/ from claude-test/, changing only
// the plugin name, the connector name and URL, the /magensec-test: prefix in prose, the README notice
// and the -dev.N part of the version. `check` rebuilds the same way and compares.

import { readdirSync, readFileSync, writeFileSync, mkdirSync, rmSync, existsSync } from "node:fs";
import { join, relative, dirname, extname, sep } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
// Each plugin names its MCP server after its environment, so a session that has both (or also a
// MagenSec account connector) shows which environment every tool belongs to.
const PROD = { dir: "claude", name: "magensec", server: "magensec", mcp: "https://portal.magensec.app/mcp" };
const TEST = { dir: "claude-test", name: "magensec-test", server: "magensec-test", mcp: "https://test-portal.magensec.app/mcp" };
const MARKETPLACE = "magensec";
const TEST_PREFIX = "TEST ENVIRONMENT (XenoCraft staff only). ";
const MANIFEST = ".claude-plugin/plugin.json";
const TEXT = new Set([".md", ".json", ".txt", ""]);
const VERSION = /^(\d+)\.(\d+)\.(\d+)(?:-dev\.(\d+))?$/;

const NOTICE =
  "> **Test environment.** This is `magensec-test`, the working copy of the MAGI plugin. It connects to\n" +
  "> MagenSec Test (`" + TEST.mcp + "`) and is for XenoCraft staff only. Change it here, try it\n" +
  "> with `./build.ps1`, then publish with `./build.ps1 publish`.\n\n";

// Text is written with LF and compared without CR, so Git's line-ending conversion on Windows
// checkouts never makes `check` report a difference.
const lf = (text) => text.replace(/\r\n/g, "\n");
const escape = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

function walk(dir) {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const path = join(dir, entry.name);
    if (entry.isSymbolicLink()) throw new Error(`Symlinks are not allowed: ${relative(root, path)}`);
    return entry.isDirectory() ? walk(path) : [path];
  });
}

function rewrite(rel, text, from, to) {
  let out = lf(text);
  if (from === TEST && rel === "README.md") {
    // Accept an older notice too, so a notice wording change does not strand the folder.
    const end = out.startsWith("> **Test environment.**") ? out.indexOf("\n\n") + 2 : -1;
    if (end < 2) throw new Error("claude-test/README.md must keep its test-environment notice at the top.");
    out = out.slice(end);
  }
  out = out
    .replaceAll(`plugin:${from.name}:${from.server}`, `plugin:${to.name}:${to.server}`)
    .replaceAll(from.mcp, to.mcp)
    .replaceAll(`${from.name}@${MARKETPLACE}`, `${to.name}@${MARKETPLACE}`)
    .replace(new RegExp(`(^|[^\\w-])/${escape(from.name)}:`, "g"), `$1/${to.name}:`)
    .replace(new RegExp(`(["\`])${escape(from.server)}(["\`])`, "g"), `$1${to.server}$2`);
  return to === TEST && rel === "README.md" ? NOTICE + out : out;
}

const parseVersion = (version) => {
  const m = VERSION.exec(version ?? "");
  if (!m) throw new Error(`Version "${version}" must look like 1.2.3 or 1.2.3-dev.4.`);
  return { major: +m[1], minor: +m[2], patch: +m[3], dev: m[4] === undefined ? null : +m[4] };
};

// Builds the files of `to` from the folder of `from`.
const EVALS = "evals";

function build(from, to) {
  const source = join(root, from.dir);
  const files = new Map();
  for (const path of walk(source)) {
    const rel = relative(source, path).split(sep).join("/");
    // The eval suite is for development only: it is never promoted, published or reset.
    if (rel.startsWith(`${EVALS}/`)) continue;
    const bytes = readFileSync(path);
    if (rel === MANIFEST) {
      const manifest = JSON.parse(lf(bytes.toString("utf8")));
      if (manifest.name !== from.name) throw new Error(`${from.dir}/${rel} must be named "${from.name}".`);
      manifest.name = to.name;
      const plain = manifest.description.startsWith(TEST_PREFIX) ? manifest.description.slice(TEST_PREFIX.length) : manifest.description;
      manifest.description = to === TEST ? TEST_PREFIX + plain : plain;
      const v = parseVersion(manifest.version);
      const base = `${v.major}.${v.minor}.${v.patch}`;
      manifest.version = to === PROD ? base : `${base}-dev.${v.dev ?? 0}`;
      files.set(rel, Buffer.from(JSON.stringify(manifest, null, 2) + "\n"));
    } else if (TEXT.has(extname(rel))) {
      files.set(rel, Buffer.from(rewrite(rel, bytes.toString("utf8"), from, to)));
    } else {
      files.set(rel, bytes);
    }
  }
  // Nothing that names Test may reach the published plugin. Prose that says "magensec-test" or
  // "test-portal" without backticks would slip past the rules above, so refuse it here.
  if (to === PROD) {
    for (const [rel, bytes] of files) {
      if (TEXT.has(extname(rel)) && /magensec-test|test-portal\.magensec\.app/.test(bytes.toString("utf8"))) {
        throw new Error(`claude-test/${rel} names the Test plugin or host in a way promote cannot rewrite. Write \`magensec-test\` in backticks, /magensec-test:<command>, or the full Test URL.`);
      }
    }
  }
  directoryText(files);
  const mcp = files.get(".mcp.json")?.toString("utf8") ?? "";
  const servers = Object.keys(JSON.parse(mcp || "{}").mcpServers ?? {});
  if (!mcp.includes(to.mcp) || mcp.includes(from.mcp) || servers.join() !== to.server) {
    throw new Error(`${from.dir}/.mcp.json must have one server, "${from.server}", at ${from.mcp}; update scripts/plugin.mjs if the connector moved.`);
  }
  return files;
}

// The directory's policy check refuses web addresses, emails, install or download steps, shell and
// package-manager commands, $VARIABLES and settings-file names in a plugin's skills and commands.
// Only README.md and LICENSE at the plugin root, plugin.json and .mcp.json may hold addresses.
const DIRECTORY_TEXT = [
  [/https?:\/\/|www\./i, "a web address"],
  [/\b[a-z0-9-]+(\.[a-z0-9-]+)*\.(com|org|gov|app|io|net|dev|ai|co|uk|in)\b/i, "a domain"],
  [/[a-z0-9._%+-]+@[a-z0-9-]+\./i, "an email address"],
  [/\b(npm|npx|pip|curl|wget|brew|winget|choco)\b/i, "a package manager or download command"],
  [/\b(download|install(ing|ed|s)?)\b/i, "an install or download step"],
  [/\.mcp\.json|plugin\.json|CLAUDE\.md|settings\.json/i, "a settings or credentials file name"],
  [/\$\{|\$(?!ARGUMENTS\b)[A-Z_]{2,}/, "a variable"],
  [/SessionStart|--allowedTools|window\.top|&#\d+;/, "a hook, option or code-like text"],
  [/\]\([^)]*\s[^)]*\)/, "a link whose target has a space"],
];
function directoryText(files) {
  const problems = [];
  for (const [rel, bytes] of files) {
    if (extname(rel) !== ".md" || rel === "README.md") continue;
    const lines = bytes.toString("utf8").split("\n");
    lines.forEach((line, i) => {
      for (const [pattern, what] of DIRECTORY_TEXT) if (pattern.test(line)) problems.push(`${rel}:${i + 1} has ${what}: ${line.trim().slice(0, 100)}`);
    });
  }
  if (problems.length) throw new Error(`The directory refuses this text outside README.md:\n  ${problems.join("\n  ")}`);
}

function write(target, files) {
  const dir = join(root, target.dir);
  if (existsSync(dir)) {
    for (const entry of readdirSync(dir)) if (entry !== EVALS) rmSync(join(dir, entry), { recursive: true, force: true });
  }
  for (const [rel, bytes] of files) {
    const path = join(dir, rel);
    mkdirSync(dirname(path), { recursive: true });
    writeFileSync(path, bytes);
  }
  console.log(`Wrote ${target.dir}/ (${files.size} files), connected to ${target.mcp}.`);
}

// claude/ keeps the version it was published with while claude-test/ moves on, so the version
// field is left out of the comparison; everything else must match exactly.
function same(rel, onDisk, expected) {
  if (rel === MANIFEST) {
    const strip = (text) => { const { version, ...rest } = JSON.parse(lf(text)); return JSON.stringify(rest); };
    return strip(onDisk.toString("utf8")) === strip(expected.toString("utf8"));
  }
  return TEXT.has(extname(rel)) ? lf(onDisk.toString("utf8")) === expected.toString("utf8") : onDisk.equals(expected);
}

function differences(target, files) {
  const dir = join(root, target.dir);
  const problems = [];
  for (const [rel, bytes] of files) {
    const path = join(dir, rel);
    if (!existsSync(path)) problems.push(`missing ${rel}`);
    else if (!same(rel, readFileSync(path), bytes)) problems.push(`differs ${rel}`);
  }
  if (existsSync(dir)) {
    for (const path of walk(dir)) {
      const rel = relative(dir, path).split(sep).join("/");
      if (!files.has(rel)) problems.push(`extra   ${rel}`);
    }
  }
  return problems;
}

function version(action) {
  const path = join(root, TEST.dir, MANIFEST);
  const manifest = JSON.parse(lf(readFileSync(path, "utf8")));
  const v = parseVersion(manifest.version);
  if (!action) return console.log(manifest.version);
  if (action === "build") manifest.version = `${v.major}.${v.minor}.${v.patch}-dev.${(v.dev ?? 0) + 1}`;
  else if (action === "next") manifest.version = `${v.major}.${v.minor}.${v.patch + 1}-dev.0`;
  else throw new Error(`Unknown version action "${action}": use build or next.`);
  writeFileSync(path, JSON.stringify(manifest, null, 2) + "\n");
  console.log(manifest.version);
}

const [command, arg] = process.argv.slice(2);
try {
  switch (command) {
    case "promote": write(PROD, build(TEST, PROD)); break;
    case "reset": write(TEST, build(PROD, TEST)); break;
    case "version": version(arg); break;
    case "check": {
      const problems = differences(PROD, build(TEST, PROD));
      if (problems.length) {
        console.error(`claude/ is not the promoted claude-test/. Run "./build.ps1 promote" (or "./build.ps1 reset" if claude/ is right).\n  ${problems.join("\n  ")}`);
        process.exit(1);
      }
      console.log("claude/ is the promoted claude-test/.");
      break;
    }
    default:
      console.error("Usage: node scripts/plugin.mjs promote | reset | check | version [build|next]");
      process.exit(2);
  }
} catch (error) {
  console.error(error.message);
  process.exit(1);
}

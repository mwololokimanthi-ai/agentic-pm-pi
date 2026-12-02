#!/usr/bin/env bash
# Install the pi APM templates into a project with no interactive prompts.
#
#   bash install.sh [target-dir] [options]
#
# What it does, in order:
#   1. requires apm >= 1.0.5, installing the latest CLI with npm when it is older
#   2. records the bundle repository in ~/.apm/config.json with the disclaimer
#      skipped, because `apm custom` refuses to run without a TTY otherwise
#   3. resolves the latest release tag and runs `apm custom -t <tag> -a pi`
#   4. on a project that is already initialized, replaces `.agents/` from the
#      release archive instead, because `apm update` is interactive-only and
#      `.apm/` holds session state that must survive an upgrade
#   5. trusts the project in ~/.pi/agent/trust.json, without which pi loads none
#      of the installed skills
#   6. verifies that the ten skills carry valid frontmatter and prints the smoke test
#
# Options:
#   -t, --tag <tag>      install a specific release instead of the latest
#   -T, --trust <dir>    trust <dir> instead of the project root; use a parent to
#                        cover every git worktree under it in one entry
#   -n, --no-trust       skip the trust step
#   -c, --no-cli         fail instead of installing a newer apm CLI
#   -h, --help           this text
set -euo pipefail

REPO="mwololokimanthi-ai/agentic-pm-pi"
MIN_CLI="1.0.5"
TARGET="."
TAG=""
TRUST_DIR=""
DO_TRUST=1
ALLOW_CLI_INSTALL=1

die() { printf 'install: %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

while [ $# -gt 0 ]; do
  case "$1" in
    -t|--tag) TAG="${2:-}"; shift 2 ;;
    -T|--trust) TRUST_DIR="${2:-}"; shift 2 ;;
    -n|--no-trust) DO_TRUST=0; shift ;;
    -c|--no-cli) ALLOW_CLI_INSTALL=0; shift ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) die "unknown option $1" ;;
    *) TARGET="$1"; shift ;;
  esac
done

command -v node >/dev/null || die "node is required (pi ships one)"
[ -d "$TARGET" ] || die "no such directory: $TARGET"
cd "$TARGET"
TARGET="$(pwd)"

# 1. CLI version
cli_ok() {
  local v
  v="$(apm --version 2>/dev/null | tr -d '[:space:]' || true)"
  [ -n "$v" ] || return 1
  [ "$(printf '%s\n%s\n' "$v" "$MIN_CLI" | sort -V | head -1)" = "$MIN_CLI" ]
}
if ! cli_ok; then
  [ "$ALLOW_CLI_INSTALL" = 1 ] || die "apm CLI is below $MIN_CLI; run: npm i -g agentic-pm@latest"
  say "install: apm CLI below $MIN_CLI, installing the latest"
  npm i -g agentic-pm@latest --no-audit --no-fund >/dev/null 2>&1 || die "npm i -g agentic-pm@latest failed"
  cli_ok || die "apm is still below $MIN_CLI after the install; check PATH"
fi

# 2. Saved repository, disclaimer skipped
node - "$REPO" <<'NODE'
const fs = require('fs'), path = require('path'), os = require('os');
const repo = process.argv[1];
const dir = path.join(os.homedir(), '.apm');
const file = path.join(dir, 'config.json');
let cfg = { customRepos: [] };
try { cfg = JSON.parse(fs.readFileSync(file, 'utf8')); } catch { /* fresh */ }
cfg.customRepos = cfg.customRepos || [];
const found = cfg.customRepos.find((r) => r.repo === repo);
if (found) { found.skipDisclaimer = true; }
else { cfg.customRepos.push({ repo, addedAt: new Date().toISOString(), skipDisclaimer: true }); }
fs.mkdirSync(dir, { recursive: true });
fs.writeFileSync(file, JSON.stringify(cfg, null, 2) + '\n');
NODE

# 3. Resolve the release. `apm custom` and `apm update` both refuse to choose a
#    release without a TTY, so the tag is always resolved here and passed down.
if [ -z "$TAG" ]; then
  TAG="$(curl -fsS "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null | node -e '
    let s = "";
    process.stdin.on("data", (d) => (s += d)).on("end", () => {
      try { const j = JSON.parse(s); if (j.tag_name) process.stdout.write(j.tag_name); } catch {}
    });')"
  [ -n "$TAG" ] || die "could not resolve the latest release of $REPO; pass -t <tag>"
fi
say "install: release $TAG"

# 4. Three cases:
#    a. no .apm/ at all          -> `apm custom` scaffolds .apm/ and .agents/
#    b. .apm/metadata.json       -> replace .agents/, bump the metadata
#    c. .apm/ but no metadata    -> replace .agents/, write the metadata, leave
#                                   the existing .apm/ documents alone
#    `apm update` is not used: it calls selectRelease whenever a newer release
#    exists, which needs a TTY. Case c exists because a project can already be
#    running APM from before metadata.json was introduced, with a live
#    plan/spec/tracker that must never be overwritten by bundle templates.
overlay_bundle() {
  local write_meta="$1"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  url="https://github.com/$REPO/releases/download/$TAG/pi.zip"
  curl -fsSL "$url" -o "$tmp/pi.zip" || die "download failed: $url"
  unzip -q "$tmp/pi.zip" -d "$tmp/bundle" || die "unzip failed"
  [ -d "$tmp/bundle/.agents/skills" ] || die "bundle layout unexpected: no .agents/skills"
  mkdir -p .agents
  cp -a "$tmp/bundle/.agents/skills/." .agents/skills/
  cp -a "$tmp/bundle/.agents/apm-guides/." .agents/apm-guides/
  node - "$TAG" "$tmp/bundle" "$write_meta" <<'NODE'
const fs = require('fs'), path = require('path');
const [tag, bundle, create] = process.argv.slice(2);
const file = '.apm/metadata.json';
let meta;
if (create === 'create') {
  const hex = Math.random().toString(16).slice(2, 8);
  meta = {
    sessionId: `${new Date().toISOString().slice(0, 10)}-${hex}`,
    source: 'custom',
    repository: process.env.INSTALL_REPO,
    releaseVersion: tag,
    cliVersion: null,
    assistants: ['pi'],
    assistantNames: { pi: 'Pi coding agent (project install under .agents/)' },
  };
} else {
  meta = JSON.parse(fs.readFileSync(file, 'utf8'));
  meta.releaseVersion = tag;
}
const files = [];
const walk = (dir) => {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p);
    else files.push(p.replace(bundle + '/', ''));
  }
};
walk(path.join(bundle, '.agents'));
meta.installedAt = new Date().toISOString();
meta.installedFiles = meta.installedFiles || {};
meta.installedFiles.pi = files.sort();
fs.writeFileSync(file, JSON.stringify(meta, null, 2) + '\n');
NODE
}

if [ ! -d .apm ]; then
  say "install: running apm custom -t $TAG -a pi"
  apm custom -r "$REPO" -t "$TAG" -a pi -f || die "apm custom failed"
elif [ -f .apm/metadata.json ]; then
  current="$(node -e 'try{process.stdout.write(require("./.apm/metadata.json").releaseVersion||"")}catch{}')"
  say "install: already initialized on ${current:-an unknown release}, replacing .agents/"
  overlay_bundle update
else
  say "install: .apm/ exists without metadata.json, replacing .agents/ and leaving .apm/ documents untouched"
  INSTALL_REPO="$REPO" overlay_bundle create
fi

# 5. Project trust
if [ "$DO_TRUST" = 1 ]; then
  if [ -z "$TRUST_DIR" ]; then
    TRUST_DIR="$(git rev-parse --show-toplevel 2>/dev/null || printf '%s' "$TARGET")"
  fi
  TRUST_DIR="$(cd "$TRUST_DIR" && pwd)"
  node - "$TRUST_DIR" <<'NODE'
const fs = require('fs'), path = require('path'), os = require('os');
const dir = process.env.PI_CODING_AGENT_DIR || path.join(os.homedir(), '.pi', 'agent');
const file = path.join(dir, 'trust.json');
const key = process.argv[2];
let data = {};
try { data = JSON.parse(fs.readFileSync(file, 'utf8')); } catch { /* fresh */ }
if (data[key] === true) { console.log(`install: trust already recorded for ${key}`); process.exit(0); }
data[key] = true;
fs.mkdirSync(dir, { recursive: true });
const tmp = `${file}.tmp-${process.pid}`;
fs.writeFileSync(tmp, JSON.stringify(data, null, 2) + '\n');
fs.renameSync(tmp, file);
console.log(`install: trusted ${key}`);
NODE
fi

# 6. Verify
skills=$(find .agents/skills -maxdepth 2 -name SKILL.md 2>/dev/null | wc -l | tr -d ' ')
valid=$(grep -l '^name:' .agents/skills/*/SKILL.md 2>/dev/null | wc -l | tr -d ' ')
guides=$(find .agents/apm-guides -maxdepth 1 -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
[ "$skills" -ge 10 ] || die "expected at least 10 skills under .agents/skills, found $skills"
[ "$valid" -eq "$skills" ] || die "$skills SKILL.md files, only $valid carry a name field"

say ""
say "install: $skills skills ($valid with frontmatter), $guides guides"
say "install: smoke test ->  pi -p \"/skill:apm-3-initiate-worker\""
if git rev-parse --git-dir >/dev/null 2>&1; then
  say "install: commit .agents/ so every git worktree of this repository inherits the skills"
fi

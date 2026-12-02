# Pi fork of the APM templates

This repository is a fork of
[`sdi2200262/agentic-project-management`](https://github.com/sdi2200262/agentic-project-management)
that adds a `pi` installation target and re-applies the local additions the owner's
previous hand-patched install carried.

## What the fork adds

| Change | Where | Why |
|---|---|---|
| `pi` target | `build/build-config.json` | Installs to `.agents/skills/` and `.agents/apm-guides/`, both of which pi reads natively |
| `/skill:<name>` invocation | `build/processors/placeholders.js` | Pi addressable skill invocation |
| `{PI_ONLY:...}` conditional | `build/processors/placeholders.js` | Pi-only paragraphs that must not reach other bundles |
| coms delivery notifications | `templates/skills/apm-communication/SKILL.md` §3.3 | Wake an idle peer instead of relying on the User to carry messages |
| Output representation rules | `templates/skills/apm-communication/SKILL.md` §2.1 | Artifact register vs User register; Mermaid and tables over binary images |
| Bus path rules | `templates/skills/apm-communication/SKILL.md` §3 | Bus paths resolve from the project root, including parallel-dispatch worktrees |
| Ledger pane contract | `templates/guides/pane-contract.md` | Referenced only by pi-only text in Manager and Worker initiation |

## Build

```sh
npm install
VERSION=1.3.0-pi.2 npm run build:release
```

The build writes `dist/pi.zip` and `dist/apm-release.json`. The manifest's
`minCliVersion` is `1.0.5`, so the CLI must be at least 1.0.5 to install.

## Publish a release

```sh
git tag v1.3.0-pi.2
git push fork pi-templates v1.3.0-pi.2
gh release create v1.3.0-pi.2 --repo mwololokimanthi-ai/agentic-pm-pi \
  dist/pi.zip dist/agents.zip dist/claude.zip dist/agents-single-skill.zip \
  dist/claude-single-skill.zip dist/apm-release.json
```

The upstream workflow `.github/workflows/release-templates.yml` does the same on
`workflow_dispatch`.

## Install into a project

One command, no prompts, safe to re-run:

```sh
bash install.sh /path/to/project
```

or without a checkout:

```sh
bash <(curl -fsSL https://raw.githubusercontent.com/mwololokimanthi-ai/agentic-pm-pi/pi-templates/install.sh) /path/to/project
```

It performs the six steps that a bare `apm custom` leaves to the user:

| Step | Why it is needed |
|---|---|
| Install `agentic-pm@latest` when the CLI is below 1.0.5 | The manifest declares `minCliVersion: 1.0.5` |
| Save the repository with `skipDisclaimer: true` in `~/.apm/config.json` | Without it `apm custom` refuses with `Cannot ask "Do you understand and accept the risks?" without an interactive terminal` |
| Resolve the latest tag and pass `-t` | Without `-t` it refuses with `Cannot ask "Select a release:" without an interactive terminal` |
| Run `apm custom -t <tag> -a pi -f` | The sanctioned initializer; writes `.apm/` and `.agents/` |
| Add the project root to `~/.pi/agent/trust.json` | Pi loads nothing from `.agents/skills` without project trust |
| Verify ten skills with frontmatter and print the smoke test | A failed install should not look like a successful one |

**An initialized project is upgraded by replacing `.agents/`, not by `apm update`.** `apm update` calls `selectRelease` whenever a newer release exists, and that call needs a TTY, so it can never run unattended. The installer downloads `pi.zip` for the target tag, overwrites `.agents/skills/` and `.agents/apm-guides/`, updates `releaseVersion` and `installedFiles` in `.apm/metadata.json`, and never touches `plan.md`, `spec.md`, `tracker.md` or `memory/` — verified by checksumming all three before and after an upgrade run.

`-T <dir>` trusts a chosen ancestor instead of the project root. Trust inherits: one entry for `/home/dell/wt` covers every worktree under it, which is the cheapest way to make a multi-worktree project work.

### Worktrees need no install at all

`.agents/` is stateless configuration. Commit it once in the planning repository and every worktree, clone and CI checkout has the skills the moment it is created. Measured: a fresh `git worktree add` of a repository with committed `.agents/`, plus one trust entry on the parent directory, answered `/skill:apm-3-initiate-worker` with no install step. Only `.apm/` is per-tree state, and only the canonical planning tree should hold a live one.

This writes `.agents/skills/`, `.agents/apm-guides/`, `.apm/` and
`.apm/metadata.json` in the current directory. Pi discovers `.agents/skills/`
from the working directory up to the repository root, so each git worktree needs
its own install unless `.agents/` is committed.

**Pi gates project `.agents/skills/` behind project trust.** On first start in a
fresh project pi asks whether to trust it; answer yes, or pass `--approve` for a
single run. Without trust the ten skills are installed on disk and silently not
loaded (`dist/core/package-manager.js:2202`, `projectTrusted ? collectAncestorAgentsSkillDirs(cwd) : []`).
The trust decision is stored in `~/.pi/agent/trust.json`. A user-level install at
`~/.agents/skills/` needs no trust but does not satisfy the bundle's
`.agents/apm-guides/...` references.

Verify an install by forcing a skill rather than asking the model whether it can
see one:

```sh
cd <installed project> && pi -p "/skill:apm-3-initiate-worker"
```

It answers by asking for the agent ID per §1.1 of that skill.

## Merge a new upstream release

```sh
git fetch origin            # origin is upstream, push URL disabled
git merge v1.4.0            # resolve conflicts in the files listed above
VERSION=<upstream>-pi.N npm run build:release
```

## Known wart

`templates/guides/pane-contract.md` ships in every bundle because the build
copies all guides to all targets; only the pi bundle references it. The file
opens by stating that it applies only to the `ledger` tmux session, so it is
inert elsewhere.

## Visibility

The repository is public because `apm custom` downloads release assets through
the unauthenticated browser URL. Measured 2026-12-02: with a valid token,
`https://github.com/<owner>/<repo>/releases/download/<tag>/<asset>` returns
**404**, while `https://api.github.com/repos/<owner>/<repo>/releases/assets/<id>`
returns **302**. A private repository therefore cannot be installed with
`apm custom`, `apm update` or `apm restore`. It is a pushed clone, not a GitHub
fork object, so visibility can be switched back.

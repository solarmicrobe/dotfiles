# dotfiles
Dotfiles managed by `chezmoi`

## Agent rules and public-content skills

Canonical shared agent behavior lives in `.chezmoitemplates/personal-rules.md.tmpl` and renders to:

- `~/AGENTS.md`
- `~/.codex/AGENTS.md`
- `~/.claude/CLAUDE.md`

Claude's single global entry point is `~/.claude/CLAUDE.md`. The former `~/CLAUDE.md` template has been
removed because it duplicated user instructions in the ancestor hierarchy. Removing a source template does not
remove an already deployed file: before applying this migration, compare `~/CLAUDE.md` with
`~/.claude/CLAUDE.md`. If they are identical, back up and remove the home-level copy. If they differ, preserve
and reconcile the custom content first. On work machines, do not remove a company-owned `~/CLAUDE.md`.
`~/AGENTS.md` remains for compatibility; Codex's global entry point is `~/.codex/AGENTS.md`.

The baseline owns ordinary reply style and session-context discipline. Optional procedures load independently:

- `writing.md`: substantial prose drafting and editing.
- `creative-disclosure.md`: creative releases or an explicit AIL request; check applicability and provenance before assigning a level, and confirm disclosures before creative release.
- `planning.md`: execution sequencing and verification.
- `durable-artifacts.md`: workflow-skill routing for tickets, specs, plans, PRs, and non-ephemeral docs.
- `deferred-work.md`: saved TODO/deferred-entry discovery and maintenance; ordinary task continuation does not trigger it.

Task-specific modules live under `agent-rules/` and render to `~/agent-rules/`. The public-content workflow files are:

- `agent-rules/profiles/public-content.md`
- `agent-rules/skills/public-content-extractor.md`
- `agent-rules/skills/confidentiality-guardian.md`
- `agent-rules/skills/thought-leadership-editor.md`
- `agent-rules/skills/research-agenda-manager.md`

Codex-native skill packages are also managed by chezmoi under `dot_codex/skills/` and render to:

- `~/.codex/skills/public-content-extractor/`
- `~/.codex/skills/confidentiality-guardian/`
- `~/.codex/skills/thought-leadership-editor/`
- `~/.codex/skills/research-agenda-manager/`

The native `SKILL.md` files provide discovery metadata and point to the canonical bodies under
`agent-rules/skills/`; they reuse already-loaded guidance rather than duplicating its workflow.

These paths are installed by chezmoi whether or not Codex has already created `~/.codex/`. Existing Codex installs use the same target path.

The public-content workflow is available to both W2 and consulting contexts, but it is never automatic. Agents must not scan repositories, email, tickets, chats, notes, or documents for public-content ideas without explicit instruction. W2 material must protect employer IP and confidentiality; consulting material must protect client confidentiality and contractual obligations. The Confidentiality Guardian is required before any source-derived idea advances toward public drafting.

To render and inspect the shared agent files locally:

```bash
chezmoi execute-template --file AGENTS.md.tmpl
chezmoi execute-template --file dot_codex/AGENTS.md.tmpl
chezmoi execute-template --file dot_claude/CLAUDE.md.tmpl
```

To validate the agent-rule integration:

```bash
scripts/validate-agent-rules.sh
```

The [context-loading checks](docs/context-loading-checks.md) describe fresh-session routing and compaction checks.
The script checks structure and references; it does not prove model routing or actual client loading.

To add another public-content skill, add a Markdown file under `agent-rules/skills/`, reference it from `agent-rules/profiles/public-content.md`, and add only a concise root-file summary to `.chezmoitemplates/personal-rules.md.tmpl` if the skill must be discoverable before loading the profile.
For Codex-native invocation, also add a matching package under `dot_codex/skills/<skill-name>/` with `SKILL.md` and `agents/openai.yaml`.

# Initial setup
The first run will ask to fill out the `.chezmoi.yaml` settings file. There are two main tags I use which should be exclusive from each set:
* Email address: Main email for this user; used in git config
* Full name: Name of person; used in git config and other places
* Machine type: desktop, laptop, server, or container
* Context: personal, work, or consulting

Other tags:
* Hackintosh - For use with non-apple hardware
* [workplace] - For use when a tool might be extremely specific to a company and might not carry forward to another job

## MacOS
```bash
xcode-select --install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install chezmoi 1password-cli
brew install --cask 1password
chezmoi init solarmicrobe/dotfiles
```

## WSL (Ubuntu)
```bash
sudo snap install chezmoi --classic
curl -sS https://downloads.1password.com/linux/keys/1password.asc | \
  sudo gpg --dearmor --output /usr/share/keyrings/1password-archive-keyring.gpg && \
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] https://downloads.1password.com/linux/debian/$(dpkg --print-architecture) stable main" | \
  sudo tee /etc/apt/sources.list.d/1password.list && \
  sudo mkdir -p /etc/debsig/policies/AC2D62742012EA22/ && \
  curl -sS https://downloads.1password.com/linux/debian/debsig/1password.pol | \
  sudo tee /etc/debsig/policies/AC2D62742012EA22/1password.pol && \
  sudo mkdir -p /usr/share/debsig/keyrings/AC2D62742012EA22 && \
  curl -sS https://downloads.1password.com/linux/keys/1password.asc | \
  sudo gpg --dearmor --output /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg && \
  sudo apt update && sudo apt install 1password-cli
chezmoi init solarmicrobe/dotfiles
```

## Source durability, worktrees, and backups

See [Source, worktrees, caches, and backup boundaries](docs/source-worktrees-and-backups.md)
for macOS/toolchain cache conventions, Git LFS, private remote build caches, stable
worktree locations and the checkpoint/backup eligibility gate. Canonical agent
execution rules are in `agent-rules/source-durability.md`, routed through `git.md`.

The `project-worktree type/description [start-point]` helper creates conventional
branches under `<repo>/.worktrees`; it never commits, pushes, moves or deletes existing work.
Codex/Claude managed roots must be configured or inventoried separately. Kopia is
in the personal/consulting Brewfile. Git LFS is optional: install it separately for
repositories that use it. This dotfiles repository and the worktree helper do not require it.

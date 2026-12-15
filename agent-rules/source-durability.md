# Source durability, worktrees, and generated data

Load for source checkout/worktree creation, checkpointing, session end, compaction,
handoff, or decisions to exclude development data from backups.

## Source and checkpoint contract

- Use a named branch with the repository's conventional naming scheme. Default:
  `type/short-kebab-summary`. Attach detached agent worktrees to an appropriate
  branch before producing durable work; do not change a branch owned by another task.
- Checkpoint agent-owned changes after meaningful units and before session end,
  compaction, or handoff. Commit selected owned paths, push to the approved remote,
  and verify the live remote branch SHA matches the local checkpoint. A local commit,
  cached tracking ref, stash, transcript, or worktree is not an off-machine checkpoint.
- This personal policy authorizes routine checkpoint commits/pushes of agent-owned
  work to the repository's already approved remote. More specific repository/company
  restrictions and explicit user instructions still apply. Do not create a public
  remote, expand sharing, force-push, or change remote ownership to satisfy this rule.
- Preserve human edits and changes from other tasks. Never sweep them into a checkpoint,
  discard them, or commit credentials, local databases, or generated assets indiscriminately.
  If owned and human edits cannot safely be separated, retain the worktree and report
  the unresolved state. `git add -A` is not the default checkpoint mechanism.
- A checkpoint may contain unfinished work: use a conventional commit, state the
  failing or unrun checks in the handoff, and keep normal review/merge gates intact.
  Push after completed checkpoint commits; long intervals between commits still
  require local backup coverage. Git cannot remotely save uncommitted edits by itself.
- Git LFS is optional; this dotfiles repository and the worktree helper do not require it.
  For repositories using Git LFS, verify required objects were uploaded as well as the Git ref. Preserve
  required untracked/ignored inputs separately. A pushed pointer alone is insufficient.
- If push/authentication/network/LFS verification fails, do not claim durability or
  make the checkout eligible for backup exclusion, pruning, or deletion. Record the
  branch, local SHA, failure, dirty paths, and next action in the handoff.

## Locations and backup eligibility

- Primary repositories: `~/src/<owner>/<repo>`; manually created worktrees:
  `<primary-repo>/.worktrees/<type>/<summary>`. Use `project-worktree` when available.
  Do not start durable development work in `/tmp` or a build-cache directory.
- Agent-managed roots must be explicit and inventoried. Prefer the fork's named-worktree mode at `<primary-repo>/.worktrees/<branch>`
  once its feature build is verified; upstream managed worktrees use the configured absolute root. Claude/custom launchers should use the manual
  helper or a tested creation/removal hook pair. Until configured, inventory native
  roots such as `~/.codex/worktrees` and repository-local `.claude/worktrees` too.
  Do not move existing app-managed worktrees or rewrite their pointers blindly.
- A worktree is replaceable only after its branch and LFS checkpoint are verified,
  dirty/untracked/required ignored state is accounted for, and dependencies can be
  recreated. Never blanket-exclude the worktree root while this gate is unresolved.
- Retain independent protection for primary repository metadata, local-only work,
  configuration, secrets, durable artifacts, and important source/LFS archives.
  Worktrees share Git metadata; they are not independent repository backups.

## Generated data and caches

- macOS cache root: `~/Library/Caches/dev/<tool>/<repo-id>/<worktree-id>`; on Linux
  use `${XDG_CACHE_HOME:-~/.cache}/dev`. Use the tool's native path setting and isolate
  incompatible toolchains, build flags, architectures and concurrent worktrees.
- `/tmp` or `$TMPDIR` is for disposable scratch, not source changes, handoff evidence,
  credentials, or irreplaceable artifacts. Do not relocate an entire tool home merely
  because part of it is a cache: Cargo/NuGet/npm/agent homes also contain durable state.
- Remote S3/compiler caches are performance infrastructure, not source backups.
  Use approved private storage and separate trust/tenant/toolchain namespaces; do
  not publish client or employer outputs or share writable caches across trust boundaries.
- Keep source, lockfiles, toolchain pins, patches and build configuration. Put intended
  binary source assets in Git LFS when justified; never put compiler/package caches
  in LFS. Keep release artifacts and authoritative datasets in appropriate durable storage.

The human guide and current primary references are in the dotfiles repository at
`docs/source-worktrees-and-backups.md`.

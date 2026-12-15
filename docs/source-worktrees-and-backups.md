# Source, worktrees, caches, and backup boundaries

Use pushed checkpoints for agent work, independent backups for local-only state,
and disposable cache locations for generated data. These are complementary layers.
This guide sets defaults; it does not migrate existing worktrees, change every tool's
cache settings, or make a directory safe to exclude without checking its contents.

## macOS conventions and useful lists

Apple defines `~/Library/Caches` for reproducible cached data, Application Support
for durable application support/state, and a per-user temporary directory available
through `$TMPDIR`/the system API. `/tmp` is scratch, not a durable workspace.
These are conventions, not a comprehensive cross-application backup exclusion list.
Applications also put databases and offline work in surprising places.

Backup hints include Apple's exclusion resource attribute and `tmutil isexcluded`,
plus the cross-platform `CACHEDIR.TAG` specification. A Time Machine exclusion does
not automatically configure Kopia, and `.noindex` suppresses Spotlight indexing,
not backup. Kopia has explicit policies, ignore patterns and cache-directory support;
test its actual resulting snapshot rather than assuming it follows another product's list.

[Asimov](https://github.com/AsimovMac/asimov) maintains a useful macOS
Time Machine developer-dependency list. It pairs directories with nearby project
sentinels, such as `node_modules` with `package.json` and `target` with
`Cargo.toml` or `pom.xml`, and offers a dry run. Use its patterns as review
inputs for explicit Kopia policy, not as automatic permission to exclude them.
Vendored source, locally modified dependencies, unpublished Maven artifacts and
mixed-use tool homes still need protection. No Asimov service or exclusions are
enabled by this guide.

| Tool/data | Discover the actual path | Separation approach |
| --- | --- | --- |
| macOS app caches | `~/Library/Caches`; app-specific locations need inspection | Exclude verified caches, retain Application Support databases/state. |
| Xcode | Settings > Locations; usual DerivedData is `~/Library/Developer/Xcode/DerivedData` | Relocate DerivedData if useful; keep source and necessary signing/release artifacts. |
| Rust/Cargo | Repo Cargo config and target overrides | Keep Cargo home/config/credentials; use per-worktree target/build paths. Recent Cargo also supports `build.build-dir`; check the pinned version. |
| C/C++/Rust compiler cache | sccache configuration | Local cache under the development cache root; optional private S3 backend. It does not replace all Cargo intermediates. |
| Go | `go env GOCACHE GOMODCACHE` | Build cache and downloaded modules are separate; retain source, go.mod/go.sum and local replacements. |
| npm / pnpm | `npm config get cache`; `pnpm store path` | Keep lockfiles/config/patches; central content store is replaceable. pnpm's macOS default is outside Library/Caches, commonly `~/Library/pnpm/store`. |
| Python | `python3 -m pip cache dir`; `uv cache dir` | Keep pyproject/lockfiles and editable sources; move caches using supported options. uv may use `~/.cache/uv` on macOS. |
| Gradle/JVM | `GRADLE_USER_HOME` (default `~/.gradle`); project `.gradle` and `build` | Separate verified caches/downloaded distributions from `gradle.properties`, `init.d`, wrapper files and build scripts. User Home is mixed durable state and cache. |
| Maven | Effective `settings.localRepository`; default `~/.m2/repository` | The local repository mixes downloads with locally installed unpublished artifacts. Preserve those artifacts and settings/credentials before excluding it. |
| SDKMAN | `SDKMAN_DIR`, `.sdkmanrc`, `sdk current`; supported `sdk flush` commands | Download archives/temp data are cache candidates. Keep version pins/config and account for locally registered SDKs; do not treat all of `.sdkman` as a cache. |
| .NET/NuGet | `dotnet nuget locals all --list` | Separate downloaded global packages/HTTP cache from NuGet config/credentials and project source. |
| Bazel | `bazel info output_base` and repository config | Separate output base/disk cache; remote caching uses Bazel's supported backend/protocol, not a generic assumption that every tool writes to S3. |
| Git LFS | `git lfs env`, repository attributes | Authoritative binary assets belong here when appropriate; LFS is not a build cache. |

Recommended cache root: `~/Library/Caches/dev/<tool>/<repo-id>/<worktree-id>` on macOS;
`${XDG_CACHE_HOME:-~/.cache}/dev/...` on Linux. Prefer explicit per-project/per-launch
configuration over one global `CARGO_TARGET_DIR` shared by unrelated concurrent builds.
Don't blindly move live caches or symlink entire tool homes. Compiler/package caches
may need pins, credentials, architecture and compiler flags to reproduce correctly.

S3 caches can hold proprietary compiler outputs. Configure them only for an approved
account, private bucket, scoped credentials and compatible trust domains. Use OS,
architecture, compiler/toolchain and project namespaces, bounded size/retention and
a local fallback. A cache miss or an emptied cache must not lose authoritative work.

## Standard locations

| Location | Purpose | Backup treatment |
| --- | --- | --- |
| `~/src/<owner>/<repo>` | Primary repositories and shared Git metadata | Protect local-only state; keep independent Git/LFS recovery copies as required. |
| `<primary-repo>/.worktrees/<type>/<summary>` | Manual agent/human worktrees | Included until the clean/remote/LFS gate passes; never assumed disposable just by location. |
| `<primary-repo>/.worktrees` | Preferred named-worktree root shared by the helper and fork | Use the verified fork named-worktree feature; preserve native managed roots until explicitly migrated. |
| `~/.codex/worktrees`, `<repo>/.claude/worktrees` | Existing native roots | Inventory and protect until every relevant checkout passes the durability gate. |
| `~/Documents/session-scratchpad/<identifier>` | Handoff/recovery evidence outside Git | Back up or explicitly attach to a durable owner system; a chat mention is not a backup. |
| `~/Library/Caches/dev`, `$TMPDIR` | Generated caches / scratch | Exclude only reproducible contents, with the production backup policy tested. |

The `project-worktree` helper creates a conventional branch and stable repo-local checkout path.
An explicit `PROJECT_WORKTREE_ROOT` selects a central root with owner/repository isolation.
The helper adds only `/.worktrees/` to the repository-local Git exclude file; this does not exclude it from backups.
It never pushes, commits, copies dirty files, moves existing worktrees or deletes them:

```sh
cd ~/src/owner/repository
project-worktree feat/example-change main
```

Codex defaults to detached managed worktrees; create/attach a conventional branch
before durable agent work. Its documented root is `$CODEX_HOME/worktrees`, and the
root can be changed in its Worktrees settings. Do not invent a config.toml key.
The downstream repo-local feature extends named mode to `.worktrees/<branch>` and
conventional slash-containing branches while retaining legacy `.codex/worktrees`
checkouts. It is not a modification to the closed-source Desktop worktree UI.
For a terminal workflow, create the checkout with the helper, then start Codex or
Claude in the returned directory. Claude's WorktreeCreate hook can choose another
root, but it replaces built-in creation and `.worktreeinclude` behavior; a tested
removal hook must also preserve dirty/unpushed state. No creation/removal hook is
installed by this guide, and existing app hooks are not replaced.

## Checkpoint and handoff contract

Load `~/agent-rules/git.md` and `~/agent-rules/source-durability.md` for execution.
The default cadence is after meaningful agent work, after completed checkpoint
commits, and before session end, compaction or handoff. Long-running dirty work
still needs local backup; a Git push cannot save changes between commits.

1. Inspect branch, status, ignored local inputs, identity and approved remote.
2. Stage only agent-owned paths. Preserve human edits and other tasks; never sweep
   secrets or unrelated dirty files into a checkpoint.
3. Commit a meaningful or explicitly unfinished checkpoint with a conventional
   message. Record tests and unfinished behavior; a checkpoint is not merge approval.
4. Push the named branch through normal protection/hooks. Verify the live remote
   branch resolves to the local SHA (for example `git ls-remote`), not just a stale
   local tracking ref. Do not bypass signing, hooks or company policy.
5. For repositories using LFS, verify object upload. Account for required ignored/untracked data.
6. Record repository, worktree path, branch, local SHA, verified remote SHA, test
   results, dirty/manual exceptions and next action. Authentication/network failures
   leave the checkpoint explicitly not remote-durable.

Do not remove a worktree or exclude it from protection merely because it has a
branch. Human edits, untracked files, stashes, ignored assets and LFS payloads can
still be local-only. Avoid automatic force-push, pruning, garbage collection, LFS
prune or historical LFS migration as part of a handoff.

## Git LFS and independent source recovery

Git LFS is optional and is not installed by the shared Brewfile. Install it separately
for repositories that use LFS. This dotfiles repository and the `project-worktree`
helper do not require it; the LFS-specific recovery checks below apply only to repositories using it.

LFS stores pointers in Git and payloads separately. Use it for authoritative binary
source assets that need versioning, not node_modules, target directories or compiler
caches. Normal pushes need functioning LFS hooks. A remote Git SHA alone doesn't
prove the payloads are recoverable: include an LFS-aware fresh-checkout/restore test.

An independent source archive must include Git refs and required LFS objects.
`git lfs fetch --all` is an archival/migration operation that may download a large
history; budget capacity and scope before running it. A Git bundle or mirror by
itself doesn't contain external LFS payloads. Worktrees share the primary Git
database, so a second checkout is not an independent backup. Protect local
configuration/credentials separately and keep approved remote/provider recovery
copies where branch deletion or remote loss would otherwise remove all history.

## Current rollout boundary

The guide, routing and helper are intended to apply on current/future machines.
Existing temporary worktrees are not moved or excluded automatically. Application
root settings, language cache migrations and S3 infrastructure require their own
tested configuration changes; no global cache redirection is enabled here.

Kopia is installed on the current Mac. The initial Documents pilot must use a new
repository path, keep Arq running, use a recoverable encryption credential outside
the repository, verify a snapshot, restore to a separate location and compare
contents/required metadata. A local preflight is not proof of offsite recovery.
Do not retire Arq or prune its history until the offsite restore is verified.
A new snapshot of local Documents does not migrate Arq-only historical files.
Review and independently preserve the missing-local history before retiring the
Arq plan that protects it; a successful pilot restore alone does not clear that gate.

The December 2026 Kopia 0.23.1 pilot completed a Documents baseline of 20,191 files
with zero reported errors. Three actual file paths restored through an empty cache
matched SHA256, permissions and exact modification times. This is sampled recovery
coverage, not a full-tree restore or a complete macOS metadata guarantee.
A separate synthetic restore probe lost both a Finder tag and a custom extended
attribute. ACLs and resource forks have not been verified. Keep Arq or another
verified metadata-preserving layer for affected data until the required metadata
has a tested recovery path; do not silently accept that loss during cutover.
A follow-up synthetic test archived a file with macOS `bsdtar --format pax
--acls --xattrs --mac-metadata`, backed up the archive through offsite Kopia and
restored it with a fresh cache. The archive hash and extracted contents, mode,
modification time, creation time, Finder tag and custom attribute matched. This
is evidence for an archive layer for selected metadata-sensitive data. A second
single-file offsite/fresh-cache archive probe also preserved an explicit allow
ACL and a synthetic resource fork, along with the other tested attributes. These
fixtures do not establish complete metadata coverage or deploy a Documents
archive process. Test the intended dataset, archive refresh and recovery process
before relying on that layer.
The repository encryption password also needs an independent password-manager
copy: persistence only in this Mac's Keychain is insufficient for machine-loss recovery.

## Primary references

- [Apple filesystem conventions](https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html)
- [CACHEDIR.TAG specification](https://bford.info/cachedir/spec.html)
- [Kopia ignore rules](https://kopia.io/docs/advanced/kopiaignore/)
- [Git worktrees](https://git-scm.com/docs/git-worktree)
- [Codex worktrees and supported root setting](https://learn.chatgpt.com/docs/environments/git-worktrees)
- [Claude WorktreeCreate/WorktreeRemove hooks](https://code.claude.com/docs/en/hooks#worktreecreate)
- [Cargo build/cache separation](https://doc.rust-lang.org/cargo/reference/build-cache.html)
- [sccache S3 storage](https://github.com/mozilla/sccache/blob/main/docs/S3.md)
- [Go cache settings](https://pkg.go.dev/cmd/go)
- [pnpm store settings](https://github.com/pnpm/pnpm/blob/main/pnpm/docs/settings/store.md)
- [pip cache discovery](https://pip.pypa.io/en/stable/topics/caching/)
- [uv storage](https://docs.astral.sh/uv/reference/storage/)
- [NuGet caches](https://learn.microsoft.com/en-us/nuget/consume-packages/managing-the-global-packages-and-cache-folders)
- [Bazel remote caching](https://bazel.build/remote/caching)
- [Git LFS fetch/archive semantics](https://github.com/git-lfs/git-lfs/blob/main/docs/man/git-lfs-fetch.adoc)

- [Gradle directories and mixed user state](https://docs.gradle.org/current/userguide/directory_layout.html)
- [Maven local and remote repositories](https://maven.apache.org/guides/introduction/introduction-to-repositories.html)
- [SDKMAN configuration, local SDKs and cache flushing](https://sdkman.io/usage/)

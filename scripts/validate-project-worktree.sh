#!/usr/bin/env bash
set -euo pipefail
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
helper="$repo_root/dot_local/bin/executable_project-worktree"
tmpdir="$(mktemp -d)"
tmpdir="$(cd "$tmpdir" && pwd -P)"
trap 'rm -rf "$tmpdir"' EXIT
fixture="$tmpdir/owner/project"
mkdir -p "$fixture"
git -C "$fixture" init --quiet
git -C "$fixture" config user.name Fixture
git -C "$fixture" config user.email fixture@example.invalid
git -C "$fixture" config commit.gpgsign false
printf 'tracked\n' > "$fixture/source.txt"
git -C "$fixture" add source.txt
git -C "$fixture" commit --quiet -m 'test: initialize fixture'
printf 'human edit\n' > "$fixture/human.txt"
unset PROJECT_WORKTREE_ROOT
first="$(cd "$fixture" && bash "$helper" feat/durable-checkpoint)"
test "$first" = "$fixture/.worktrees/feat/durable-checkpoint"
test "$(git -C "$first" branch --show-current)" = feat/durable-checkpoint
test "$(git -C "$fixture" status --porcelain)" = '?? human.txt'
test ! -e "$first/human.txt"
second="$(cd "$first" && bash "$helper" fix/follow-up)"
test "$second" = "$fixture/.worktrees/fix/follow-up"
if (cd "$fixture" && bash "$helper" feat/durable-checkpoint >/dev/null 2>&1); then
  echo 'duplicate worktree unexpectedly accepted' >&2; exit 1
fi
if (cd "$fixture" && bash "$helper" ../unsafe >/dev/null 2>&1); then
  echo 'unsafe name unexpectedly accepted' >&2; exit 1
fi
git -C "$fixture" worktree remove "$second"
second="$(cd "$fixture" && bash "$helper" fix/follow-up)"
test "$(git -C "$second" branch --show-current)" = fix/follow-up
export PROJECT_WORKTREE_ROOT="$tmpdir/central root"
third="$(cd "$fixture" && bash "$helper" chore/central-checkout)"
case "$third" in "$PROJECT_WORKTREE_ROOT/"*) ;; *) exit 1 ;; esac
test -f "$fixture/human.txt"
echo 'project worktree validation passed'

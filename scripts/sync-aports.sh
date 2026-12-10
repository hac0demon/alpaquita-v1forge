#!/bin/sh
set -eu

# Fast-forward the installed Alpaquita branch, replaying local custom aports
# on top. A backup branch is retained before any rebase.
APORTS_TREE=${APORTS_TREE:-/home/main/alpaquita/aports}
APORTS_UPSTREAM_REMOTE=${APORTS_UPSTREAM_REMOTE:-origin}
APORTS_UPSTREAM_BRANCH=${APORTS_UPSTREAM_BRANCH:-25-lts}

git -C "$APORTS_TREE" rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
	echo "Not a git checkout: $APORTS_TREE" >&2
	exit 1
}

if [ -n "$(git -C "$APORTS_TREE" status --porcelain --untracked-files=normal)" ]; then
	echo "Refusing to sync aports with uncommitted changes; commit or stash them first." >&2
	exit 1
fi

current=$(git -C "$APORTS_TREE" rev-parse HEAD)
git -C "$APORTS_TREE" fetch --prune "$APORTS_UPSTREAM_REMOTE" "$APORTS_UPSTREAM_BRANCH"
upstream=$(git -C "$APORTS_TREE" rev-parse FETCH_HEAD)

if git -C "$APORTS_TREE" merge-base --is-ancestor "$upstream" "$current"; then
	echo "Alpaquita $APORTS_UPSTREAM_BRANCH is already current."
	exit 0
fi

stamp=$(date -u +%Y%m%dT%H%M%SZ)
backup="v1forge/pre-sync-$stamp"
git -C "$APORTS_TREE" branch "$backup" "$current"
if ! git -C "$APORTS_TREE" rebase "$upstream"; then
	git -C "$APORTS_TREE" rebase --abort || true
	echo "Sync failed. The original checkout is preserved at $backup." >&2
	exit 1
fi

echo "Updated Alpaquita sources to $upstream; custom commits were replayed. Backup: $backup"

#!/usr/bin/env bash
# Regression checks for bin/notes-commit, in a throwaway repo that demands
# signing with a key that doesn't exist: a signed commit would fail outright.
# Run from anywhere: tests/notes-commit/run.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
NC="${NC:-$here/../../bin/notes-commit}"
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
git -C "$repo" init -q
git -C "$repo" config user.name test; git -C "$repo" config user.email test@example.com
git -C "$repo" config commit.gpgsign true
git -C "$repo" config gpg.format ssh
git -C "$repo" config user.signingkey /nonexistent/key.pub
mkdir -p "$repo/customers/acme"
echo one > "$repo/customers/acme/notes.md"; echo mine > "$repo/mine.md"
fail=0
ok() { echo "ok   $1"; }; bad() { echo "FAIL $1"; fail=1; }

NOTES_DIR="$repo" "$NC" "first" customers/acme/notes.md >/dev/null && ok "commits despite signing being required" || bad "commits despite signing being required"
[ "$(git -C "$repo" log --format=%G? -1)" = "N" ] && ok "commit is unsigned" || bad "commit is unsigned"
git -C "$repo" ls-files --error-unmatch mine.md >/dev/null 2>&1 && bad "other files left alone" || ok "other files left alone"
out=$(NOTES_DIR="$repo" "$NC" "again" customers/acme/notes.md)
[ "$out" = "notes-commit: nothing to commit" ] && ok "no change is not an error" || bad "no change is not an error"
[ "$(git -C "$repo" rev-list --count HEAD)" = 1 ] && ok "no empty commit" || bad "no empty commit"
echo two > "$repo/customers/acme/notes.md"; echo staged > "$repo/mine.md"; git -C "$repo" add mine.md
NOTES_DIR="$repo" "$NC" "update" "$repo/customers/acme/notes.md" >/dev/null && ok "absolute path inside the repo works" || bad "absolute path inside the repo works"
git -C "$repo" show --name-only --format= HEAD | grep -qx mine.md && bad "user's staged file not swept in" || ok "user's staged file not swept in"
NOTES_DIR="$repo" "$NC" "only message" >/dev/null 2>&1 && bad "refuses without paths" || ok "refuses without paths"
exit $fail

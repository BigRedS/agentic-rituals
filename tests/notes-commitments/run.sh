#!/usr/bin/env bash
# Regression checks for bin/notes-commitments, against fixture notes.md files.
# Run from anywhere: tests/notes-commitments/run.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
NCM="${NCM:-$here/../../bin/notes-commitments}"
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
mkdir "$root/acme" "$root/globex" "$root/initech"

# acme: a mix of rows, plus a table in another section that must be ignored.
cat > "$root/acme/notes.md" <<'MD'
# Acme

## At a glance
- Health: Amber

## Commitments
| What | Who promised | To whom | When | Status |
| --- | --- | --- | --- | --- |
| Run the enablement session ([call 4:10](https://example.com/call?id=1)) **(yours)** | Matt | Lars | Jan | Open: not booked |
| Send the deck | Matt | Lars | Dec | Open |
| Tune review noise **(yours to follow up)** | Chris | Ben | Jun | Unknown |
| Migrate the orgs **(yours)** | Daniel | Tal | Oct | Probably done: all orgs visible |
| Fix the config **(yours)** | Daniel | Tal | Oct | Done ([thread](https://example.com/t)) |

## Contacts
| What | Who promised | To whom | When | Status |
| Not a commitments table **(yours)** | x | y | z | Open |
MD

# globex: prose before a padded table, and the marker in the Who column.
cat > "$root/globex/notes.md" <<'MD'
# Globex

## Commitments
Handover = [notes](https://example.com/notes).

| What                       | Who promised              | To whom | When | Status  |
| -------------------------- | ------------------------- | ------- | ---- | ------- |
| Agree the session content  | Daniel, Emily **(yours)** | Shir    | Dec  | Unknown |
MD

# initech: no notes.md at all.

out=$("$NCM" "$root")
fail=0
check() {  # <description> <jq expression that must print true>
    if [[ $(jq -r "$2" <<<"$out") == true ]]; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi
}
check "collected_at present" '.collected_at | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T")'
check "only yours, not done, Commitments section only" '.items | length == 3'
check "unmarked row left out" '[.items[] | select(.what | startswith("Send the deck"))] | length == 0'
check "done and probably-done rows left out" '[.items[] | select(.what | test("Migrate|Fix the config"))] | length == 0'
check "table in another section ignored" '[.items[] | select(.what | test("Not a commitments"))] | length == 0'
check "padded table after prose is read, marker in Who column" \
    '[.items[] | select(.account == "globex")][0] | .what == "Agree the session content" and .who == "Daniel, Emily **(yours)**"'
check "first URL in the row is the link" \
    '[.items[] | select(.what | startswith("Run the"))][0].link == "https://example.com/call?id=1"'
check "anchor is notes:<account>:<4 hex>" '.items | all(.anchor | test("^notes:[a-z0-9-]+:[0-9a-f]{4}$"))'

# The anchor must survive re-citing and a changed (yours) marker, but not rewording.
a1=$(jq -r '[.items[] | select(.what | startswith("Run the"))][0].anchor' <<<"$out")
sed -i.bak 's#(\[call 4:10\](https://example.com/call?id=1)) \*\*(yours)\*\*#([call 9:99](https://example.com/call?id=2)) **(yours to run)**#' "$root/acme/notes.md"
a2=$("$NCM" "$root" | jq -r '[.items[] | select(.what | startswith("Run the"))][0].anchor')
if [[ "$a1" == "$a2" ]]; then echo "ok   anchor survives re-citing"; else echo "FAIL anchor survives re-citing ($a1 vs $a2)"; fail=1; fi

empty=$("$NCM" "$root/initech")
if [[ $(jq -r '.items | length' <<<"$empty") == 0 ]]; then echo "ok   no notes files is an empty list"; else echo "FAIL no notes files is an empty list"; fail=1; fi
exit $fail

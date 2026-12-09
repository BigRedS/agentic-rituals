---
name: open-items
description: >
  Sweep Slack, and the user's open commitments that customer-context keeps
  in each customer's notes.md, for pending action items and write them to
  ~/notes/open-items.md, grouped by account and tagged with the people
  involved. Trigger phrases: "refresh open items", "update open
  items", "what's on my plate today". Reset phrases (overwrite unconditionally,
  losing ticks): "reset open items", "hard refresh open items". Conservative
  by default — under-reports rather than over-reports. Items ticked `[x]`
  persist across runs; unticked items are carried forward after their source
  ages out of the fetch window. Companion skill `daily-priorities` reads the
  file plus the calendar.
metadata:
  version: "3"
  scripts: ../bin/extract-done, ../bin/extract-open, ../bin/slack-candidates, ../bin/notes-commitments, ../bin/notes-commit
---

# Open items

This is the real skill with the employer-specific sources cut out. What is
left is the shape: a deterministic fetcher, an LLM classification step, an
anchor-based render that preserves ticks, and the rules that stop the model
from taking shortcuts. Step 2 uses `../bin/slack-candidates`; swap in your own fetcher if your sources differ, the rest holds.

Sweep Slack for anything the user owes a response on, is waiting on, or
committed to, and add the customer commitments `customer-context` has recorded. Write `~/notes/open-items.md`, overwriting each run — but
preserve any item the user has ticked `[x]`, and carry forward any unticked
item whose source has aged out of the window. Same source state plus the same
prior file produces the same file.

**Core principle: conservative.** If in doubt whether something is an open
item, skip it. A skill that under-reports keeps its signal; one that
over-reports becomes just another notification the user ignores. False
negatives are cheap (they show up next run once source state changes); false
positives destroy the ritual.

**Always re-fetch. Never short-circuit.** Every invocation performs the full
sweep, no matter how recent the existing file is. The skill is stateless with
respect to prior runs except for `[x]` anchors and carried items, both read
through scripts. Idempotence is emergent (same source state → same file), not
gated.

**Forbidden shortcuts** — these have all happened in previous runs and are
all wrong:

1. **"No change in source state, skipping."** There is no state check. Every
   run refetches.
2. **"File is recent, skipping the fetch."** File recency is irrelevant.
3. **Restoring the file from git history.** If the file is missing, the user
   deleted it or this is a first run. Regenerate from the fetchers.
4. **Reading the existing file as a source of truth.** Its ONLY roles are
   providing `[x]` anchors via `extract-done` and carry-forward candidates via
   `extract-open`. The structure is defined by this file; the content comes
   from fresh fetches.
5. **Using an MCP tool for the sweep.** Collection goes through the fetcher
   script, always. MCP is for one-off lookups (user ID → name) during shaping.
6. **Treating every DM the user didn't answer last as owed.** Most are the
   other person closing the conversation: an answer ("Nope"), an
   acknowledgement ("all good", "I'll let you know"), an FYI, or a promise
   to come back to the user. Those are skipped. Only a message that asks the
   user for something, or tells them something is waiting for them, becomes
   `owed-by-me`. Bots go in the fetcher's `slack-exclude` list, not through
   classification.

Keep this list. Every entry is something the model actually did; the list is
the cheapest fix for each.

**Reset invocations**: additionally `rm -f ~/notes/open-items.md` before
step 1, and skip the two extract calls.

**Verification.** The terminal summary MUST include the `collected_at`
timestamp from the fetcher's JSON verbatim. If you don't have one, you didn't
run the fetcher — go back and run it.

## Workflow

Run every script by its full path (`~/.claude/skills/bin/<script>`), never
`cd … && ../bin/…`, and write intermediate JSON under `~/tmp/rituals/`, never
`/tmp`. A scheduled run is headless, and permission rules match on command
text: anything that needs a prompt is refused. `bin/run-ritual` allows exactly
these scripts and that directory, and tells the run to spell `~` out as the
full home path, because a `~` in a redirect target doesn't match a rule.
`slack-candidates` takes several minutes: give it a 10-minute timeout.

### 1. Extract done state

```bash
~/.claude/skills/bin/extract-done > ~/tmp/rituals/open-items-done.json
```

JSON array of anchors from `[x]` items in the current file. Empty if the
file is missing.

### 1b. Extract still-open items

```bash
~/.claude/skills/bin/extract-open --slack-days 14 > ~/tmp/rituals/open-items-open.json
```

One object per unticked item: `{section, anchor, source, block,
carry_if_absent}`. The fetchers only see their window, so without this an
item vanished the morning it aged out, done or not. `carry_if_absent` encodes
the one case where absence means done: a Slack item still inside the window
that today's fetch didn't return was replied to, so it is `false` and drops.
Everything else is `true`. The script decides; don't second-guess per item.

### 2. Fetch candidates

```bash
~/.claude/skills/bin/slack-candidates 14 > ~/tmp/rituals/slack-candidates.json
```

`slack-candidates` emits (and any replacement fetcher must emit) two pre-filtered lists and a
`collected_at`:

```
{
  "user_id": "U<your-user-id>",
  "window_start": "2026-10-05",
  "collected_at": "2026-10-19T06:30:00Z",
  "inbound_unreplied": [ {channel_id, channel_name, author_id, ts, thread_ts?, text, permalink, context: [...]} ],
  "outbound_open":     [ {channel_id, channel_name, ts, thread_ts?, text, permalink, context: [...]} ]
}
```

`inbound_unreplied` = addressed to the user in the window, no reply from the
user since. `outbound_open` = from the user, no reply from either side since.
Bot and alert channels excluded at the fetcher. Each candidate carries up to
six messages of thread context so classification needs no further calls.

### 3. Classify each candidate

Three categories, or skip:

- **`owed-by-me`** — someone is blocked on the user. From `inbound_unreplied`:
  any DM where the last message isn't the user's and asks for something or is
  question-shaped; any @mention that asks for something; any thread whose
  latest inbound is question-shaped. Also any message telling the user that
  something is waiting for them to collect, accept, sign or act on: a
  delivered package, a pending invite, a document out for signature, a
  booking to confirm. The task is that action ("Collect the package from the
  front desk"). A note that something was done for them ("added you to the
  repo") is not waiting on them, and is skipped. Skip where the user reacted
  ✅ or 👀. Anchor on the inbound ts.
- **`follow-up`** — the user's last message was a holding reply or a
  commitment ("let me check", "I'll send", "on it"). From `outbound_open`.
  Anchor on the user's own ts.
- **`owed-to-me`** — the user asked and nobody replied, and the question is
  ≥ 24h old. From `outbound_open`. Anchor on the user's ts.

Mixed signals → prefer `owed-by-me`; the newer inbound is sharper. Nothing
fits cleanly → skip.

### 4. Customer commitments from notes.md

```bash
~/.claude/skills/bin/notes-commitments > ~/tmp/rituals/notes-commitments.json
```

`customer-context` finds the user's commitments in calls, captured email and
handover docs, which this skill never reads, and keeps them in the
`## Commitments` table of each customer's `notes.md`, marked **(yours)**. The
script returns the open ones, with an `anchor` and its own `collected_at`.
Read them through the script, never by opening `notes.md`.

Classify each as **`commitment`**, or skip:

- Keep rows marked `(yours)` or `(yours to …)`. Skip `(yours?)`: the sweep
  wasn't sure whose it is, and a wrong owner is a false positive.
- Skip a row whose status says someone else has taken it on, or that it's
  waiting on another commitment that isn't the user's.
- Task line: the commitment in the imperative, without links or the marker.
  `📅` only when `when` is a date someone agreed.
- Sub-bullet: `**commitment** · <to whom> · from notes` plus the `link`, then
  `— <status>`.
- Anchor: the script's `anchor`, verbatim. The account tag is the item's
  `account`, which is already a directory slug: no alias matching needed.

A commitment the sweep later records as done is marked Done or leaves
`notes.md`, so it drops off here without a tick (`extract-open` marks notes
items `carry_if_absent: false`).

### 4b. (Optional) meeting actions

If you have a meeting source with extracted next steps, add it here with its
own anchor scheme (`meeting:<id>:<4-hex of sha1(text)>`). Keep a step only
when it is attributable to the user: the text names them, or names nobody and
the user is the only person from your side on the call. A step naming a
colleague is theirs. This is where over-reporting creeps in.

### 5. Resolve the account tag

Match `channel_name`, then participant email domains, against the
`## Aliases` section of each `~/notes/customers/<account>/notes.md`. No match →
`uncategorised`. **Do not invent tags.** An honest `uncategorised` tells the
user which account needs an alias.

### 6. Render

Anchors: `slack:<channel_id>:<ts>`, `notes:<account>:<hash>`,
`meeting:<id>:<hash>`, `manual:<slug>`.
In the done set → `[x]`, else `[ ]`. In the done set but gone from the
source → drop (no ghost items). Then merge step 1b: anchor also fetched today
→ today's rendering wins; absent and `carry_if_absent: true` → keep the block
verbatim (recompute the age on Slack items); absent and `false` → drop.

Write with the Write tool, not `echo`/`printf` (an escaped `\n` once leaked
into the file). Header and footer timestamps come from one `date` call.

Then commit it, so every run is in the notes history:

```bash
~/.claude/skills/bin/notes-commit "open-items: <YYYY-MM-DD HH:MM>" open-items.md
```

`notes-commit` commits only the paths it's given, unsigned, so it never prompts
for a key and never picks up the user's own uncommitted edits.

### 7. Terminal summary

```
Open items refresh — <YYYY-MM-DD HH:MM>

  Fetched at: Slack <collected_at, verbatim>  ·  notes <collected_at, verbatim>
  N total  ·  K owed by me  ·  F follow-up  ·  J owed to me  ·  C commitments  ·  M meeting actions
  Accounts touched: <a>, <b> (+ <n> uncategorised)
  Done items preserved: <d>  (or "0 (reset)")
  Carried forward: <c>  ·  dropped as resolved: <r>

  File: ~/notes/open-items.md  ·  <notes-commit output line>
```

## Output format

The header and footer are fixed: `daily-priorities` parses the `Last run:` line,
and diffs between runs stay readable.

```
# Open items — <YYYY-MM-DD HH:MM>

<N> items  ·  <K> owed by me  ·  <F> follow-up  ·  <J> owed to me  ·  <C> commitments  ·  <M> meeting actions

## <account>

- [ ] <task>
  - **<type>** · <people> · <age or "from notes"> · [<where>](<link>) — <quote or status>
  <!-- <anchor> -->

---
Last run: <YYYY-MM-DD HH:MM> <timezone>
```

A full example is in the repo's `examples/sample/open-items.md`. Rules:

- **The checkbox line is the task itself**, imperative, plus `📅 YYYY-MM-DD`
  only when a date was actually agreed. Type, people, age, link and quote go
  on the indented sub-bullet; the anchor comment last. Obsidian Tasks shows
  only the checkbox line, so metadata on it hides the task.
- Sections alphabetical by tag; `uncategorised` last; within a section order
  by type (`owed-by-me` → `follow-up` → `owed-to-me` → `commitment` →
  `action`) then age.
- Age: `3h` under a day, `2d` under a week, `3w` beyond.
- Hand-added items need a `<!-- manual:<slug> -->` anchor to survive; an item
  with no anchor is dropped next run. Never invent `manual:` items.
- Zero items → header plus `_No open items._`.

## What this skill does NOT do

Doesn't reply, react, or post. Doesn't edit `notes.md` or `pulse.md`, and commits only
`open-items.md`. Doesn't decide what
to do with each item — that's `daily-priorities`.

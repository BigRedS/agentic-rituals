---
name: customer-context
description: >
  Weekly customer sweep. Gathers what every connected source says about each of the user's
  customer accounts, cross-checks it, rebuilds the customer's notes.md as the current picture
  (health, commitments, next steps, questions, commercials, people), adds a few sentences to
  pulse.md saying what changed, and commits both. Runs for one customer or the whole roster.
  Trigger phrases: "sweep my customers", "update my customer notes", "refresh my accounts",
  "what's new with <customer>", "catch me up on <customer>", "I'm taking over <customer>".
metadata:
  version: "2"
  last_reviewed: "2026-12-09"
  scripts: ../bin/notes-commit
---

# Customer context (sweep)

Gather, cross-check, write. For each customer: read every source, rebuild `notes.md` so it says
what is true now, add a short entry to `pulse.md` saying what changed since last time, and
commit. It runs unattended, so `notes.md` is always current without the user approving anything;
git holds the earlier versions.

Follow `~/notes/AGENTS.md` for file layout and section order. What goes in each section, and how
long the file should be, is in [references/notes-sections.md](references/notes-sections.md). How
to query each source here, and what was learned running it, is in
[references/local-additions.md](references/local-additions.md) (start one from
`references/local-additions.example.md`; without it, ask the user how to reach each source).
**Precedence:** for how to get the data (queries, channels, tool quirks), local additions win; for
what counts as true and what goes where, this file and notes-sections win.

**Forbidden shortcuts** (each one has happened):

1. Don't reuse the previous `notes.md` as a source. Gather everything again. The previous file is
   for continuity only: its aliases and identifiers, its commitment wording, the user's
   `## Notes` section, and seeing what changed.
2. Don't skip a source because "nothing will have changed". Every run reads every source.
3. Don't fill a gap from guesswork. A source that isn't connected is recorded as unavailable.
4. Don't quote a tool's summary as fact. AI summaries of calls and emails are leads: quote the
   transcript, the message or the record.
5. Don't cite a call link for something that came from an email, or vice versa.
6. Don't create a customer directory.
7. Don't treat an empty search as "nothing exists" without checking the source works (see local
   additions for which searches fail silently).
8. Don't reword a commitment that carries over. `open-items` tracks the user's commitments by a
   hash of the What text, so rewording loses the user's tick.

## Modes

- **One customer** (`customer-context <name>`): steps 0, 2, 3, 4, 5 and 6 for that customer.
- **Roster** (no name): steps 0 and 1, then steps 2 to 5 for each customer, then one combined
  step 6. Each customer takes dozens of tool calls, so run each in its own subagent, a few at a
  time, giving it the customer's directory, name, and the user's role from step 1. A subagent
  can't ask the user: where a step says to ask, it picks the clear match and lists the ambiguity
  in its report. Subagents write their own files; the parent commits once at the end.

## 0. Check connections

Run the connection checks in local additions before anything else, so the user can fix them now
rather than after the other sources are gathered. On a failure, show the message and ask whether
to fix it and rerun, or carry on and record that source as unavailable.

## 1. Build the roster (roster mode only)

1. CRM: every account where a person field names the user (query in local additions). The field
   that matched is the user's role on that account.
2. `~/notes/customers/roster.yaml`: add its `add:` entries with their `reason`, drop its
   `exclude:` entries. An `add:` whose `until` has passed (a date, or `salesforce-updated` once
   the CRM names the user) can come out: say so.
3. Suggest additions the user hasn't made: assignment messages and handover meetings from the last
   month (where to look: local additions). Suggest; don't edit `roster.yaml`.
4. A roster customer with no directory is skipped and listed in the summary for the user to
   create.

Show the roster (customer, role or reason, directory) and confirm before running. A scheduled run
skips the confirmation and sweeps the roster as built.

## 2. Resolve the customer

If `notes.md` has `## Identifiers` and `## Aliases`, start from them: use the IDs and channels
recorded there, and search again only for sources marked missing. Still check chat for new
channels, which appear mid-account.

Otherwise this is a first run. Find the customer in each source and show the user the mapping
before fetching anything; if a source has several plausible matches, ask.

The same customer goes by different names in different places: a legal name in the CRM, a brand
in chat, a holding company on invoices, an org slug in the product. Keep a running list of every
name you find, search each new name in the sources already tried, and record them all as aliases.
Note look-alike names that belong to other companies, so downstream matching avoids them.

## 3. Gather

Collect facts with their source links. Don't conclude yet. How to query each kind of source is in
local additions.

- **Local files**: everything in the customer's directory except `notes.md` and `pulse.md`.
  `calls/` transcripts often cover calls the recorder missed; treat them like recorded
  transcripts and cite by path and timestamp. Other files are the user's own notes: their open
  questions and plans count too, cited by path.
- **CRM**: account, opportunities with line items, contacts, next steps.
- **Call recordings and captured email**: call list, transcripts of the latest calls, email
  threads.
- **Chat**: the shared channel, the internal channel and its threads, workspace search, bot
  channels.
- **Support tickets**.
- **Calendar and mail**: the user's own, so they show what the user is invited to.
- **Docs**: ones linked from the internal channel, CRM, calls or calendar events: handover docs,
  account plans, meeting notes. Treat each as a snapshot as of its date; placeholders not yet
  filled in are questions, not facts.
- **Issue tracker and wiki**.
- **Usage and health tool**.

### What the account type changes

- **Monthly or self-serve**: there may be no opportunity and no renewal date. The commercial
  picture comes from billing records and the usage tool. An "ARR" on a monthly plan is a run rate,
  so an annual quote at a discount can mean less revenue: say so.
- **Prospect, not yet signed**: no usage data exists. Say so in one line rather than padding, and
  describe the deal instead: stage, slipped dates, objections, closing steps.
- **Trialled one tier, bought a lower one**: record both. Features of the trial tier that weren't
  bought are a risk if anyone presents them as included.
- **Bought through a cloud marketplace**: billing records come from several systems and disagree.

### What the assignment type changes

The user's role, and whose commitments become theirs, depend on how they came to the account:

- **Handover from someone in the same role** (a handover meeting, or the user says so): the
  outgoing owner's commitments become the user's. Questions for that person go first, aimed at the
  handover meeting.
- **Sales-to-post-sale handover**: the AE and pre-sales are the source of context. Their open
  commitments are tracked as theirs, not inherited.
- **Interim cover passing on**: an assignment message names someone who covered in the meantime.
  Their open commitments become the user's.
- **Fresh assignment**: the assignment message and the CRM role field are the evidence. Nothing is
  inherited, but check whether pre-sales left open promises the user's role now carries out.

Also check whether the user has been introduced: are they in the shared channel, on any customer
meeting, in any email to the customer?

## 4. Cross-check

- For each commitment, in the previous `notes.md` or found this run, look for evidence it was
  done (a reply, a follow-up, a later call). Undone or unknown commitments are the most important
  output.
- Where sources disagree (seats, ARR, acceptance, dates, plan names, whether a deal is lost), keep
  each with its source instead of picking one, when acting on the wrong one would go wrong.
- Compare the renewal or term-end date with the renewal opportunity's close date, and state the
  gap rather than assuming a convention.
- Note who on the customer side has gone quiet, and whether the account depends on one person.
- Mark commitments the user made, or that their role carries out, as **(yours)**; **(yours?)**
  when sources disagree on whose it is.

## 5. Write

1. **Read the previous `notes.md`** before replacing it, for the comparison in 3 below.
2. **`notes.md`**: write the whole file from what this run gathered, following
   [references/notes-sections.md](references/notes-sections.md), in the section order in
   `~/notes/AGENTS.md`. Carry over from the previous file:
   - every alias (add new ones, never remove one) and every identifier (fill in missing ones; if a
     source now disagrees with a recorded one, keep it and flag it under Questions);
   - each open commitment's What text, word for word, updating only its other columns;
   - the `## Notes` section exactly as it was. Anyone may add to it, so it isn't this skill's to
     rewrite.
3. **`pulse.md`**: add one entry at the top saying what changed, in the format in
   [references/pulse-entry.md](references/pulse-entry.md). Create the file if it doesn't exist.
   Never edit earlier entries.
4. **Commit** the customer's two files (in roster mode, the parent commits every swept customer's
   files in one go at the end):

   ```bash
   ~/.claude/skills/bin/notes-commit "customer-context: <customer or "roster"> <YYYY-MM-DD>" customers/<slug>/notes.md customers/<slug>/pulse.md
   ```

   `notes-commit` commits only the paths it's given, unsigned, so it never prompts for a key and
   never picks up the user's own uncommitted edits.

## 6. Terminal summary

```
customer-context — <date> — <N> customers swept (<M> skipped)

<Customer>  Health <colour> (<was colour>)
  <the pulse entry's first sentence: what changed>
...

Skipped: <customer> — <reason: no directory / failed / excluded>
Roster: <suggested roster.yaml changes, or "no change">
Unavailable: <source> (<customers affected>)
Committed: <notes-commit output line>

 Findings:
   [Y] <customer>: <one-line finding>                              (~<impact>)
   [C] <customer>: <one-line finding>                              (~<impact>)
```

Findings legend, by who acts: `[Y]` the user, `[C]` the CSM, `[A]` the AE, `[?]` a question
nobody's source answers. One line each, at most 100 characters, impact last as `~` plus an
estimate (revenue, renewal date, number of people blocked), ordered by impact across all
customers, capped at 8 lines with `+ N more in the notes`. A run with nothing to act on emits
`Findings: none`.

One customer: the same, followed by that customer's open commitments marked **(yours)**.

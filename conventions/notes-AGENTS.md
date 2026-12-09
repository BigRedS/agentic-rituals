# ~/notes — conventions for agents

Every skill that reads or writes this tree follows this file. `bin/link-skills` symlinks it to `~/notes/AGENTS.md`
from the skills repo's `conventions/notes-AGENTS.md`; edit it there.

## Directory layout

- One directory per customer under `~/notes/customers/<slug>/`. The slug is lowercased and
  hyphenated (`acme`, `globex-corp`) and is what every account-scoped skill takes as its argument.
- Skills don't create customer directories. When one is needed, the skill says so and stops for
  that account; the user creates it.
- The tree is an Obsidian vault. To-do lists use the Tasks plugin format (below).
- `~/notes` is a git repo. History and undo are git's job, not any skill's.
- Skills commit what they write, with `~/.claude/skills/bin/notes-commit`: unsigned, so an
  unattended run never waits on a key, and only the paths they wrote.

## Per-customer files

- `notes.md`: what is currently true. Rebuilt by `customer-context` on every sweep, so it's always
  current; its earlier versions are in git.
- `pulse.md`: the changelog. `customer-context` adds a few sentences per sweep saying what
  changed, newest first, and never edits earlier entries.
- `calls/`: call transcripts the user saved. Read-only for skills.
- Anything else is the user's own notes, in files of any name. Skills read it as a source, cite it
  by path, and never write it.

## The roster

`~/notes/customers/roster.yaml` is edited by the user only. The roster is every CRM account where
the user holds a role, plus its `add:` entries, minus its `exclude:` entries. An `add:` entry has a
`reason` and an optional `until` (a date, or `salesforce-updated`).

## `notes.md` shape

Every section is optional: an absent section means "not developed yet", never "known to be empty".
Every section is a top-level `##`, so a consumer can grep for one without knowing what nests under
it. Sections appear in the order of the table below: what the user opens the file for first, the
lookup sections last.

`customer-context` writes every section except `## Notes`, on every sweep. Other skills read the
file and trust it. A skill that spots a discrepancy surfaces it and stops; it never silently
fixes. What goes in each section is in `customer-context/references/notes-sections.md`.

| Section | Written by |
|---|---|
| `## At a glance` | `customer-context` |
| `## Commitments` | `customer-context` |
| `## Next 30 days` | `customer-context` |
| `## Questions` | `customer-context` |
| `## Upcoming` | `customer-context` |
| `## Commercial` | `customer-context` |
| `## Adoption` | `customer-context` |
| `## Contacts` | `customer-context` |
| `## Projects` | `customer-context` |
| `## Open issues & risks` | `customer-context` |
| `## Environment` | `customer-context` |
| `## How to work with them` | `customer-context` |
| `## Decisions & constraints` | `customer-context` |
| `## Reference` | `customer-context` |
| `## Notes` | anyone, per Hygiene; `customer-context` copies it unchanged |
| `## Aliases` | `customer-context`, add-only; anyone may add, per Hygiene |
| `## Identifiers` | `customer-context` |

**`## Aliases`**: every name the customer goes by, one per line: account and legal names, brands,
domains, Slack channel names, billing and org names, nicknames, old or mistaken names. This is what
maps a Slack channel, an email domain or a meeting title to a directory, so every skill that tags
things by account depends on it. Names are never removed. Look-alike names that must not match go
on a final line starting `Not to be confused with:`.

**`## Identifiers`**: the IDs each source knows the customer by (CRM account, call recorder account,
Slack channel IDs, billing customer, usage-tool customer). Filled when missing; a disagreement with
the source is flagged, not overwritten.

**`## Upcoming`**: dated events from the next 60 days: sessions, check-ins, renewal and billing
dates, customer absences.

**`## Adoption`**: what the customer is trying to achieve, in their order; agreed targets; and the
current figures (seats, activity, blocked reviews and why, acceptance), each with its source and
date.

**`## Projects`**: multi-week workstreams, one `###` each, with a status from a closed set
(`Active` · `Blocked` · `Not started` · `Paused` · `Done` · `Dropped` · `Unknown`). `Unknown` is a
question for a human and shouldn't survive many sweeps.

**`## Commitments`**: promises made to or by the customer, by anyone, with who, when and status.
The user's own are marked **(yours)**, and `open-items` reads them from here into the to-do list
(`bin/notes-commitments`). A commitment's What text stays word for word from sweep to sweep,
because `open-items` tracks it by a hash of that text.

**`## Next 30 days`**: a short list of suggested actions, most urgent first, as plain bullets, not
checkboxes. It's advice, not the to-do list: anything the user takes on goes into `open-items.md`.

**`## Decisions & constraints`**: decisions that bind future work, one dated line each. Not a
meeting log. Lines leave only when falsified.

**`## Notes`**: the catch-all, for facts learned in passing by anyone. The sweep copies it
unchanged and may repeat a fact from it in the section it belongs to.

## Hygiene

If, during any task, you learn or verify a customer fact not already in its `notes.md`, add it to
`## Notes` (or an alias to `## Aliases`) without being asked, and say so in one line
(`→ added alias "Globex" to ~/notes/customers/globex-corp/notes.md`). If a new fact contradicts an
existing note, flag it and ask. Don't capture ephemeral state or individual conversations; link,
don't copy.

You will almost never be asked to change an external system. If you think you are, ask "are you
sure?" and do only what was requested.

## To-do lists

Any list of things for the user to do that gets written to this tree is queryable by Obsidian
Tasks:

1. Every action is its own `- [ ]` line.
2. The task is the single line: dates, tags and priority sit on it. Context and links go on an
   indented sub-bullet.
3. Dates use the Tasks signifiers, always `YYYY-MM-DD`: due `📅`, scheduled `⏳`, done `✅`. Only
   attach a date the user actually committed to.
4. Tag rather than invent checkbox states: `#waiting`, `#verify`.
5. Group under `##` headings by customer. Never repeat a task in a summary section.
6. `open-items.md` is generated and rewritten each morning. Anything carved out of it belongs in a
   separate file.

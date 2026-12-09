# What goes in each section of notes.md

The order is in `~/notes/AGENTS.md`. Every bullet ends with its source link. A section with
nothing to say is left out, not filled with "nothing found".

**Length: about 900 words**, not counting Upcoming, Aliases and Identifiers, so a reader gets
the account in a few minutes. Tables and links count heavily in a word count; a long file is
fine when it's long because there's more to know, not because things are said twice. `notes.md`
keeps what changes a decision; the sources keep the rest. To get there:
- Commitments: open ones and the user's first. Leave out closed ones once they're a couple of
  weeks old, and commitments with nothing left for anyone to do.
- Disagreements between sources: keep one where acting on the wrong number would go wrong (price,
  seats on the next invoice, renewal date), as a line with both figures and their sources. Leave
  the others out.
- One fact once: in the section that owns it, not repeated in At a glance or Next 30 days.
- Short quotes only where the customer's own words matter.

**`## At a glance`** (3 to 6 lines)
- `Health: <Green|Amber|Red> - <why>.` For a prospect: `Deal risk: <colour> - <why>.`
- `The one thing not to get wrong: <...>.`
- Sentiment in one line, with the dated quote behind it.
- On a handover: `Taking over as <role> from <outgoing owner>; handover meeting <date, link>.`

**`## Commercial`**
Plan, seats, current ARR (and whether it's a monthly run rate), renewal amount and date with the
percentage change, discounts and whether they recur, competitor in the deal, trialled-vs-bought
tier, pricing-model changes in play, marketplace or other non-standard purchase. Where sources
disagree on seats or ARR in a way that matters, both figures with their sources.

**`## Adoption`**
What the customer is trying to achieve, in their order and their own words where possible; any
agreed targets; and the current figures from this run (seats assigned of
bought, activity, blocked reviews and the main reason, acceptance), each with source and date. For
a prospect, one line saying there's no usage yet.

**`## Contacts`**
| Name | Role | Stance | Notes |
Customer side first (champion, budget owner, technical lead, legal/security), then ours (AE, CSM,
FE, previous owners and when they handed over). Always include the user, with their role, how they
came to the account, and whether they've been introduced.

**`## Commitments`**
| What | Who promised | To whom | When | Status |
Open and Unknown commitments, plus Done ones for a few weeks after they close. Status is Done
(with evidence), Open, or Unknown. **(yours)** on the user's: they made it, or their role carries
it out. The to-do itself lives in `open-items.md`.

**`## Projects`**
Multi-week workstreams, one `###` each, with a status from the closed set in `~/notes/AGENTS.md`.

**`## Open issues & risks`**
Unresolved technical or product questions with their owner, then risks: price changes the customer
may not expect, past incidents, sensitivities, single-person dependency, and anything said in the
internal channel that must not be repeated to the customer (mark those as internal).

**`## Environment`**
Git platform, hosting region, SSO, integrations, plan-gated features they use or asked about,
notable configuration.

**`## How to work with them`**
Preferred channels, time zones, who to go through, meeting habits, what has and hasn't worked.

**`## Decisions & constraints`**
Decisions that bind future work, one dated line each.

**`## Questions`**
What no source answers, and who could answer each. On a handover, questions for the outgoing owner
first, as a list to take into the handover meeting.

**`## Next 30 days`**
Suggested actions for the user, most urgent first, as plain bullets. At most six.

**`## Reference`**
Links worth keeping: account plan, handover docs, value reports, key calls.

**`## Upcoming`, `## Aliases`, `## Identifiers`, `## Notes`**
See `~/notes/AGENTS.md`. Aliases and identifiers carry over and only grow; `## Notes` is copied
unchanged.

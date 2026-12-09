# pulse.md entry format

`pulse.md` is the customer's changelog: one short entry per sweep, newest first, saying what
changed since the previous sweep. `notes.md` is the current picture; git holds its earlier
versions. Earlier entries are never edited.

```markdown
## <YYYY-MM-DD>

<Two to five sentences, each change once, with a link where there is one.>
```

Write it by comparing the new `notes.md` with the previous one. Lead with what matters most to
the user. In order of priority:

- Health moving between colours, and why; a new "one thing not to get wrong".
- Commitments: new, done, slipped, or newly the user's.
- Commercial changes: price, seats, renewal date, an opportunity's stage, a pricing-model change.
- People: someone new, someone gone quiet or gone, a changed owner on our side.
- Issues opened or resolved, and meetings booked or held.
- A source that has newly become unavailable, or is back.

Leave out changes of wording, re-citations and reshuffles: only what changed in substance. A week
with nothing new gets the entry `No change.` so the log still shows the customer was swept.

Example:

```markdown
## 2026-12-15

Health unchanged (Amber). Handover meeting held: Daniel confirmed he never spoke to Swap directly
([calendar](https://example.com)). The renewal opp moved to 2027-04-01. Graham's discount push is
confirmed dead ([thread](https://example.com)); verbosity tuning is done ([Ivan](https://example.com)).
```

On a first entry, say it's the first and what the notes were built from.

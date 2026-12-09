# Setup

The readme describes the wider process and the thoughts behind it, this document describes how to
get cracking with it.

## Install the skills and scripts

`bin/link-skills` symlinks every skill directory, and `bin/`, into `~/.claude/skills/`, and the
notes contract (`conventions/notes-AGENTS.md`) to `~/notes/AGENTS.md`. Edits in the repo take
effect straight away:

```
bin/link-skills --dry-run    # what it would do
bin/link-skills
```

It won't replace a real file or directory already at a target; move yours aside first.

`open-items` already points at `~/.claude/skills/bin/slack-candidates`. To use a different
fetcher, replace it in `open-items/SKILL.md` (the `scripts:` line and step 2). It must emit the
contract described in step 2.

## Slack auth for `slack-candidates`

The fetcher needs a Slack user token, because `search.messages` refuses bot tokens. There are two
ways to get one:

### Ideally create a slack app

You'll likely need admin permission to allow this.

Create an app at <https://api.slack.com/apps>, add these user scopes, and
install it to the workspace: `search:read`, `channels:history`,
`groups:history`, `im:history`, `mpim:history`. 

You get an `xoxp-` token, put this in `~/.config/agentic-rituals/slack-token` or export it in
`$SLACK_TOKEN`

### Less ideally, copy secrets out of the browser session

If you can't install an app you can grab the credentials from your browser.

Log in to your slack workspace from your browser. You need a token and a cookie:

- Token `xoxc-…`
  - Firefox: Dev Tools -> Storage ->  Local Storage -> `https://app.slack.com` -> key
    `localConfig_v2` -> `teams`, find a `token`
  - Chrome: The local storage is at Dev Tools -> Application -> Local Storage.

- Cookie `xoxd-…`: 
  - Firefox: Dev Tools -> Storage -> Cookies -> `.slack.com` -> cookie named `d`
  - Chrome: Dev Tools -> Application -> Cookies

The session ends when you log out of Slack or Slack rotates it, at which point these tokens and
cookies stop working and need re-copying.

For this method you need both an `xoxc-` token and an `xoxd` cookie.

Put the `xoxc-` token in `~/.config/agentic-rituals/slack-token` or export it in `$SLACK_TOKEN`

Put the `xoxd-` cookie in `~/.config/agentic-rituals/slack-cookie` or export it in `$SLACK_COOKIE`

### Testing auth

```
~/.claude/skills/bin/slack-candidates 14 | jq '{user_id, collected_at,
  inbound: (.inbound_unreplied|length), outbound: (.outbound_open|length)}'
```

Non-zero exit with a Slack error name means the token or cookie is wrong or
expired.

## Slack Config

You can optionally list bot and alert channel names, one per line, in
`~/.config/agentic-rituals/slack-exclude` to have the fetcher script ignore them.

Slack names a DM channel after the other person's user ID, so a bot that DMs you (Calendly,
Google Drive, an internal assistant) is excluded by listing its user ID (`U0…`), not its display
name. The IDs show up as the `channel_name` of those candidates in the fetcher's output.

## Customer notes (`customer-context`)

The weekly sweep needs to know how to reach your CRM, call recorder, chat and so on. Copy
`customer-context/references/local-additions.example.md` to `local-additions.md` beside it and fill
it in; keep that file out of any public copy. Accounts you hold a CRM role on are found
automatically; add or exclude others in `~/notes/customers/roster.yaml` (format in
`customer-context/references/roster.example.yaml`). Each customer needs a directory under
`~/notes/customers/`, which you create.

## Scheduled runs

`bin/run-ritual <job>` runs one skill headless, and `bin/install-schedules` installs each
`launchd/<job>.plist.template` as a launchd agent (macOS). `open-items` runs weekdays at 06:30;
launchd runs a missed slot when the Mac wakes.

A launchd job can't use your interactive login, so it needs a long-lived token. Run this in a
terminal of its own, since it prints the token:

```
claude setup-token
```

and save the token where only you can read it:

```
pbpaste > ~/.config/agentic-rituals/claude-oauth-token
chmod 600 ~/.config/agentic-rituals/claude-oauth-token
```

Then install the schedules, and trigger a run to check it:

```
bin/install-schedules
launchctl kickstart gui/$(id -u)/local.rituals.open-items
tail -f ~/Library/Logs/agentic-rituals/open-items.log
```

A headless run refuses anything that would need a permission prompt, so `bin/run-ritual` gives
each job an allow-list of exactly what it uses. Its header comment has the rules that took some
finding: write rules are `Edit(...)`, a shell redirect counts as a write, and redirect targets
must be spelled out in full.

Skills that write `~/notes` commit their own output with `bin/notes-commit`, unsigned (a
scheduled run can't type a passphrase) and only the paths they wrote.

## Keeping a private copy

If, like me, you keep employer-specific skills and references in a private copy of this repo:

- Add this repo as a second remote, `upstream`, and disable pushing to it:
  `git remote set-url --push upstream DISABLED`.
- List the private paths in `conventions/private-paths`, and link the hook that enforces the
  split: `ln -s ../../hooks/split-check .git/hooks/pre-commit`. It refuses a commit that touches
  both private and generic paths.
- `bin/upstream-candidates` lists the commits that can come back here. Cherry-pick them, run
  `bin/scrub-check` with your list of private words, and push from this repo.
- `git fetch upstream && git merge upstream/main` brings generic changes down.

# HEADKNOCKA-REPORTS

In-game reports for [FasterMP](https://github.com/traidy2222/FasterMP) servers. Each report is a live chat
between the player, anyone staff add to it, and staff, with a timeline of everything done to it.

Works on any FasterMP server, with any framework or none. With
[HEADKNOCKA-BRAXIS](https://github.com/GuttaPaidInFull/HEADKNOCKA-BRAXIS) it uses Braxis's staff ranks, its
player actions run through Braxis (same checks, same staff log), and Braxis's Reports tab shows these reports.

![A report, staff view](docs/report.png)

| Staff overview | New report (players) |
|---|---|
| ![Overview](docs/overview.png) | ![New report](docs/new-report.png) |

## What you need

- A FasterMP server. That's all: no framework, no database, no changes to FasterMP itself. It only uses
  FasterMP's documented script API and NUI calls.
- Optional: HEADKNOCKA-BRAXIS (staff ranks, and the Spectate, Freeze, Heal, Revive, Send back buttons).

## What it does

**Players** (`/report`)
- Quick-report buttons ("Report a player", "Found a bug", "I need help", ...) or their own title, and an optional first message.
- A live chat with staff in each report, with replies. Hide the menu with J: a small banner counts new messages; J or `/report` brings it back.
- Their open reports, and a History page of solved ones.
- They see whether staff are on duty, and are told when the first one comes on.
- `/report <title>` makes a report without opening the menu.

**Staff** (`/reports`)
- Overview: Active, Unclaimed, Mine, Solved and All, with search by name, title, tag or #id.
- States: New, In progress, Solved. Opening a report joins it (the player is told) and makes it In progress.
- Chat with replies; hide a message from players. A Timeline of every action.
- Change the title, set a tag (RDM, VDM, Fail RP, Bug, Refund, Exploit, Help: your own in the config).
- Players: the author, who it's about, players staff added, and everyone within 25 m when it was made. Click one for
  Go to, Bring, Send back, Spectate, Freeze, Heal, Revive. Add any online player to a report, or remove one.
- Go to where the report was made.
- Report duty on or off (`/reportduty` or the switch): off-duty staff aren't pinged.
- Staff chat, kept for a day. Statistics per staff member: solved, in progress, fastest, average and slowest time.
- A toast and a soft ping for new reports, and a count when they join.
- Optional Discord webhook: new reports, and the whole chat when one is solved.

Every action is checked on the server: who may do it, how often, and how long the text is.

Without Braxis, Go to and Bring still work; the other player actions need it.

## Install

1. Put the `HEADKNOCKA-REPORTS` folder in your server's `resources` folder. It starts on its own.
2. Staff are your server admins (`admins.txt`). With HEADKNOCKA-BRAXIS, also everyone with the Braxis
   permission `reports.handle` (helper rank and up by default).
3. Optional: a Discord webhook in `config.luau`, and in `server.toml`:
   ```toml
   [network.resources]
   HEADKNOCKA-REPORTS = ["discord.com:443"]
   ```

Updating from 1.0: just replace the folder. Old reports are kept and converted.

## Settings (`config.luau`)

| Setting | Default | What it does |
|---|---|---|
| `command`, `staffCommand`, `dutyCommand` | `report`, `reports`, `reportduty` | The commands |
| `quick` | 5 buttons | Quick reports; `player = true` asks which player |
| `tags` | 7 tags | Tags staff can set, with colours |
| `cooldown` | `30` | Seconds between two new reports of one player |
| `maxOpen` | `3` | Unsolved reports one player may have |
| `minTitle`, `maxTitle`, `maxText`, `maxMessages` | `3`, `80`, `600`, `200` | Text limits |
| `blockedWords` | `{}` | Words a title or message may not hold |
| `areaRadius` | `25` | Metres for "nearby when made" |
| `historyDays` | `14` | How far back History and Statistics look |
| `deleteSolvedAfterDays` | `30` | Solved reports older than this are deleted (0 keeps them) |
| `keep` | `1000` | Reports kept at most |
| `staffChatHours` | `24` | How long staff chat is kept |
| `braxisPerm` | `reports.handle` | The Braxis permission that makes someone staff here |
| `extraStaff` | `nil` | Your own check: `function(id) return true end` |
| `dutyOnJoin` | `true` | Staff start on duty |
| `showStaffNames` | `true` | `false`: players see "Staff" instead of names |
| `announceFirstStaff` | `true` | Tell players when the first staff member comes on duty |
| `noStaffText`, `firstMessage` | | What players read with no staff on, and an automatic first message |
| `webhook` | `""` | Discord webhook URL |
| `staffSound`, `hideKey` | `true`, `j` | The staff ping, and the key that brings a hidden menu back |
| `Config.text` | | Every message players read |

## For other resources

Server side:

```lua
-- open a report from your own script, e.g. an anticheat (src 0 = "System"); returns its id
local id = call("HEADKNOCKA-REPORTS", "create", 0, "Anticheat: speed", "Moved 400 m in one second")
call("HEADKNOCKA-REPORTS", "note", id, "Kicked automatically.") -- a system line in the report's chat
call("HEADKNOCKA-REPORTS", "detail", id)                 -- a report as staff see it
call("HEADKNOCKA-REPORTS", "staffDo", src, "msg", { id = id, text = "On my way" }) -- or "state", "tag", "title" ...
call("HEADKNOCKA-REPORTS", "counts")             -- {new = 2, progress = 1, ...}
call("HEADKNOCKA-REPORTS", "list", "active")     -- "active", "unclaimed", "solved" or "all": newest first
call("HEADKNOCKA-REPORTS", "open", src, "staff") -- open the menu for src ("player" or "staff")
```

## Licence and credits

GPL-3.0-or-later (see LICENSE): free to use, change and share; shared changes stay open. Made by HEADKNOCKA
Scripts for Euphoric RP. Fonts: Figtree and Saira Condensed (SIL Open Font License). Icons drawn for this resource.

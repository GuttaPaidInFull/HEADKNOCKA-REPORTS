# HEADKNOCKA-REPORTS

An in-game report menu for [FasterMP](https://github.com/traidy2222/FasterMP) servers. Players send reports from a
clean menu, staff get them straight away and handle them in game: claim, answer, go to, bring, close.

Works on any FasterMP server, with any framework or none. With HEADKNOCKA-BRAXIS it uses Braxis's staff ranks and
gets a Reports tab in the panel.

## What it does

**Players** (`/report`)
- Pick what it's about: a player, a bug, help, something else. For a player report, pick them from the list.
- Write what happened. Where they stand is sent with it.
- "My reports" shows each report's status and staff's answers, and they can answer back.
- `/report <text>` sends a quick report without opening the menu.
- At most one report a minute and 3 open at once (both configurable).

**Staff** (`/reports`)
- A toast and a soft ping the moment a report comes in, and a count when they join.
- Open, Closed and All lists. Each report shows who sent it, who it's about, and whether they're online.
- Claim, answer (the player sees it in their menu and gets a notice), close with a note, reopen.
- Go to the reporter, bring the reporter, go to the reported player, or go to where the report was sent.
- Optional Discord webhook for new and closed reports.

Every action is checked on the server: who may do it, how often, and how long the text is.

## Install

1. Put the `HEADKNOCKA-REPORTS` folder in your server's `resources` folder. It starts on its own.
2. Staff are your server admins (`admins.txt`). With HEADKNOCKA-BRAXIS, also everyone with the Braxis
   permission `reports.handle` (the helper rank and up by default).
3. Optional: a Discord webhook in `config.luau` (`webhook = "https://discord.com/api/webhooks/..."`), and in
   `server.toml`:
   ```toml
   [network.resources]
   HEADKNOCKA-REPORTS = ["discord.com:443"]
   ```

## Settings (`config.luau`)

| Setting | Default | What it does |
|---|---|---|
| `command`, `staffCommand` | `report`, `reports` | The two commands |
| `categories` | 4 kinds | What a player picks from; `player = true` asks which player |
| `cooldown` | `60` | Seconds between two reports of one player |
| `maxOpen` | `3` | Open reports one player may have |
| `minText`, `maxText` | `10`, `600` | Shortest report, longest report or answer |
| `keep` | `500` | Reports kept in `store.json` (closed ones go first) |
| `braxisPerm` | `reports.handle` | The Braxis permission that makes someone staff here |
| `extraStaff` | `nil` | Your own check: `function(id) return true end` |
| `webhook` | `""` | Discord webhook URL |
| `staffSound` | `true` | The ping for staff |
| `Config.text` | | Every message players read |

## For other resources

Server side:

```lua
call("HEADKNOCKA-REPORTS", "counts")              -- {open = 2, claimed = 1}
call("HEADKNOCKA-REPORTS", "list", "open")        -- "open", "closed" or "all": the reports, newest first
call("HEADKNOCKA-REPORTS", "act", src, "claim", {id = 4})  -- as staff member src: claim, reply, close, reopen, goto, bring, place
call("HEADKNOCKA-REPORTS", "open", src, "staff")  -- open the menu for src ("player" or "staff")
```

## Licence and credits

GPL-3.0-or-later (see LICENSE): free to use, change and share; shared changes stay open. Made by HEADKNOCKA Scripts for Euphoric RP. Fonts: Figtree and Saira Condensed (SIL Open Font License).

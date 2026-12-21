# Changelog

## 2.1.0
- `detail` and `staffDo` for other resources: HEADKNOCKA-BRAXIS 1.4's Reports tab lists, answers and solves these reports inside its own panel.

## 2.0.0

A new panel and a lot more to it.
- New look: sidebar, overview table, report view with chat and side panel. Sized for any screen (1.0's could squash into a strip in game).
- Reports are live chats: replies, staff can hide a message from players, a timeline of every action.
- States New, In progress, Solved. Opening a report joins it and tells the player.
- Titles, quick-report buttons, tags, search, filters (Active, Unclaimed, Mine, Solved, All).
- Players: add any online player to a report or remove one; everyone within 25 m when it was made is listed.
- Player actions through HEADKNOCKA-BRAXIS: Go to, Bring, Send back, Spectate, Freeze, Heal, Revive.
- Report duty (`/reportduty`), staff chat, statistics per staff member, history.
- Hide key (J) with a banner that counts new messages.
- Discord: the whole chat when a report is solved. Solved reports are deleted after 30 days (configurable).
- For other resources: `create` (open a report from a script, e.g. an anticheat) and `note`.
- 1.0 reports are converted on start. `act` for other resources is gone (use the panel).

## 1.0.0

First release.
- `/report`: the report menu. Kinds of report, pick a player, your reports with staff's answers, quick `/report <text>`.
- `/reports`: the staff view. Claim, answer, close with a note, reopen; go to or bring the reporter, go to the reported player or where the report was sent.
- Toast and ping for staff on new reports, and a count when they join.
- Cooldown, open-report limit and text limits, all checked on the server.
- Optional Discord webhook.
- HEADKNOCKA-BRAXIS: its ranks decide who is staff (`reports.handle`), and it gets a Reports tab.

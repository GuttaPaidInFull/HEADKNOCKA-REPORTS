-- HEADKNOCKA-REPORTS settings. `restart HEADKNOCKA-REPORTS` after a change.

Config = {
	command = "report", -- players: /report opens the menu (/report <text> sends one straight away)
	staffCommand = "reports", -- staff: /reports opens the staff overview
	dutyCommand = "reportduty", -- staff: turn report duty on or off (also in the menu)

	-- The buttons on the "New report" page. Each makes a report with that title at once;
	-- `player = true` asks which player it is about first.
	quick = {
		{ label = "Report a player", title = "Player report", player = true },
		{ label = "Found a bug", title = "Found a bug" },
		{ label = "I need help", title = "Needs help" },
		{ label = "Stuck", title = "Stuck somewhere" },
		{ label = "Refund", title = "Refund request" },
	},

	-- Tags staff can put on a report, with their colour.
	tags = {
		{ id = "rdm", label = "RDM", color = "#ff5a6e" },
		{ id = "vdm", label = "VDM", color = "#ff8a4c" },
		{ id = "fail", label = "Fail RP", color = "#ffb547" },
		{ id = "bug", label = "Bug", color = "#38ccff" },
		{ id = "refund", label = "Refund", color = "#3ddc97" },
		{ id = "exploit", label = "Exploit", color = "#b38cff" },
		{ id = "help", label = "Help", color = "#9aa0ae" },
	},

	cooldown = 30, -- seconds between two new reports from one player
	maxOpen = 3, -- unsolved reports one player may have at once
	minTitle = 3, -- shortest title, in characters
	maxTitle = 80,
	maxText = 600, -- longest message
	maxMessages = 200, -- messages in one report
	blockedWords = {}, -- words a title or message may not hold, e.g. { "badword" }

	areaRadius = 25, -- players this close (metres) when a report is made are kept as "players nearby"
	historyDays = 14, -- the History and Statistics pages look this far back
	deleteSolvedAfterDays = 30, -- solved reports older than this are deleted (0 keeps them)
	keep = 1000, -- reports kept at most (solved ones are dropped first)
	staffChatHours = 24, -- staff chat messages are kept this long

	-- Who is staff: FasterMP's server admins (admins.txt) always. With HEADKNOCKA-BRAXIS running, also
	-- everyone Braxis gives this permission (its ranks). Add your own check in `extraStaff` if you like:
	-- function(id) return true or false end.
	braxisPerm = "reports.handle",
	extraStaff = nil,

	-- Staff start on duty when they join. Off-duty staff aren't pinged and don't see staff chat.
	dutyOnJoin = true,
	showStaffNames = true, -- false: players see "Staff" instead of the staff member's name
	announceFirstStaff = true, -- tell players when the first staff member comes on duty
	noStaffText = "No staff are on duty right now. Your report is saved; you can also ask on our Discord.",
	firstMessage = nil, -- e.g. "Thanks! A staff member will be with you soon." posted in every new report

	-- A Discord webhook for new reports and a transcript when one is solved ("" for none). The server
	-- needs [network.resources] HEADKNOCKA-REPORTS = ["discord.com:443"] in server.toml.
	webhook = "",

	staffSound = true, -- a soft ping for staff when a report comes in
	hideKey = "j", -- with a report hidden, this key brings the menu back (also /report)
}

-- What players read. {words in braces} are filled in.
Config.text = {
	sent = "Report #{id} sent. Staff will look at it soon.",
	cooldown = "Wait {s} s before making another report.",
	tooMany = "You have {n} unsolved reports already: wait for staff to answer them.",
	tooShort = "Give it a title of at least {n} characters.",
	blocked = "That has a word that isn't allowed.",
	joined = "{staff} joined your report #{id}.",
	message = "New message in report #{id} from {name}.",
	solved = "Your report #{id} was solved by {staff}.",
	added = "You were added to report #{id}: open /report to see it.",
	removed = "You were removed from report #{id}.",
	newReport = "New report #{id} from {name}: {title}",
	firstStaff = "{staff} is on duty and ready to take your reports.",
	pending = "You have {n} unsolved report(s): /report",
	staffPending = "{n} report(s) waiting: /reports",
	dutyOn = "Report duty on.",
	dutyOff = "Report duty off: you won't be pinged.",
	notStaff = "That's for staff.",
}

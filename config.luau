-- HEADKNOCKA-REPORTS settings. `restart HEADKNOCKA-REPORTS` after a change.

Config = {
	command = "report", -- players: /report opens the menu (/report <text> sends one straight away)
	staffCommand = "reports", -- staff: /reports opens the staff view

	-- Kinds of report a player picks from. `player = true` asks which player it is about.
	categories = {
		{ id = "player", label = "Report a player", player = true },
		{ id = "bug", label = "Bug or glitch" },
		{ id = "help", label = "I need help" },
		{ id = "other", label = "Something else" },
	},

	cooldown = 60, -- seconds between two reports of one player
	maxOpen = 3, -- open reports one player may have at once
	minText = 10, -- shortest report, in characters
	maxText = 600, -- longest report or reply
	keep = 500, -- reports kept (closed ones are dropped first)

	-- Who is staff: FasterMP's server admins (admins.txt) always. With HEADKNOCKA-BRAXIS running, also
	-- everyone Braxis gives this permission (its ranks). Add your own check in `extraStaff` if you like:
	-- function(id) return true or false end.
	braxisPerm = "reports.handle",
	extraStaff = nil,

	-- A Discord webhook for new reports and closes ("" for none). The server needs
	-- [network.resources] HEADKNOCKA-REPORTS = ["discord.com:443"] in server.toml.
	webhook = "",

	staffSound = true, -- a soft ping for staff when a report comes in
}

-- What players read. {words in braces} are filled in.
Config.text = {
	sent = "Report #{id} sent. Staff will look at it soon.",
	cooldown = "Wait {s} s before sending another report.",
	tooMany = "You have {n} open reports already: wait for staff to answer them.",
	tooShort = "Tell staff a little more: at least {n} characters.",
	claimed = "{staff} is looking at your report #{id}.",
	replied = "{staff} answered your report #{id}: open /report to read it.",
	closed = "Your report #{id} was closed by {staff}.",
	newReport = "New report #{id} from {name}: {text}",
	notStaff = "That's for staff.",
}

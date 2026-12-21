-- HEADKNOCKA-REPORTS (client) 2.0.0: the report menu (html/), notices, staff teleports, and the
-- hidden state: the menu tucked away with a small banner, brought back with Config.hideKey or /report.

local mode = "closed" -- closed, open, hidden
local rseq = 0

local function send(action, data)
	pcall(SendNUIMessage, { action = action, data = data })
end

-- A page can hold the screen and still lose the keyboard: while the menu is up this side reads the
-- keys too and hands them to the page, which only uses them when the browser didn't get them.
local typing = false
local function setTyping(on)
	if typing == on then return end
	typing = on
	pcall(SetNuiFocusKeepInput, on)
	pcall(input.capture, on)
	pcall(input.text, on)
end

local function focus(on)
	SetNuiFocus(on, on)
	setTyping(on)
end

local function show()
	mode = "open"
	focus(true)
	send("show")
end

local function close()
	if mode == "closed" then return end
	mode = "closed"
	focus(false)
	send("close")
	net.emit("hkr:do", "closed", {}, 0)
end

net.on("hkr:open", function(d)
	if type(d) ~= "table" then return end
	if mode == "hidden" then return show() end -- /report while tucked away: bring it back as it was
	mode = "open"
	focus(true)
	send("open", d)
end)

net.on("hkr:done", function(rid, ok, why, data)
	send("done", { rid = rid, ok = ok == true, why = why, data = data })
end)

for _, name in { "report", "gone", "counts", "listChanged", "staffChat" } do
	net.on("hkr:" .. name, function(d)
		send(name, d)
	end)
end

net.on("hkr:toast", function(t)
	if type(t) ~= "table" then return end
	if mode ~= "open" then
		local text = (t.title and (t.title .. ": ") or "") .. tostring(t.text or "")
		if not pcall(ui.notify, text, 6000) then print("[reports] " .. text) end
	end
	send("toast", t)
end)

net.on("hkr:ping", function()
	send("ping")
end)

-- Staff: go to someone, or to where a report was made.
net.on("hkr:tp", function(pos)
	if type(pos) ~= "table" or not tonumber(pos.x) then return end
	if mode == "open" then
		mode = "hidden"
		focus(false)
		send("hide")
	end
	pcall(teleport.to, pos.x, pos.y, pos.z, true, { direct = true })
end)

RegisterNUICallback("do", function(d, cb)
	if type(d) == "table" and type(d.op) == "string" then
		rseq += 1
		net.emit("hkr:do", d.op, d.a, d.rid or rseq)
	end
	cb({ ok = true })
end)

RegisterNUICallback("close", function(_, cb)
	close()
	cb({ ok = true })
end)

RegisterNUICallback("hide", function(_, cb)
	if mode == "open" then
		mode = "hidden"
		focus(false)
		send("hide")
	end
	cb({ ok = true })
end)

local HANDED = { "left", "right", "home", "end", "delete" }
local hideKey = string.lower(tostring(Config.hideKey or "j"))
on("tick", function()
	if mode == "hidden" then
		local ok, down = pcall(input.pressed, hideKey)
		if ok and down then show() end
		return
	end
	if not (mode == "open" and typing) then return end
	local text, keys = input.typed(), {}
	for _, k in HANDED do
		if input.has_key(k) and input.pressed(k) then table.insert(keys, k) end
	end
	if text ~= "" or #keys > 0 then send("typed", { text = text, keys = keys }) end
end)

on("resource_stopping", function()
	if mode ~= "closed" then
		mode = "closed"
		focus(false)
	end
end)

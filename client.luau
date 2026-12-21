-- HEADKNOCKA-REPORTS (client) 1.0.0: the report menu (html/), notices, and staff teleports.

local isOpen = false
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

local function show(view)
	isOpen = true
	SetNuiFocus(true, true)
	setTyping(true)
	send("open", view)
end

local function hide()
	if not isOpen then return end
	isOpen = false
	SetNuiFocus(false, false)
	setTyping(false)
	send("close")
end

net.on("hkr:open", function(view)
	show(view == "staff" and "staff" or "player")
end)

net.on("hkr:state", function(s)
	if type(s) == "table" then send("state", s) end
end)

net.on("hkr:counts", function(c)
	if type(c) == "table" then send("counts", c) end
end)

net.on("hkr:done", function(rid, ok, why)
	send("done", { rid = rid, ok = ok == true, why = why })
end)

net.on("hkr:toast", function(t)
	if type(t) ~= "table" then return end
	local text = (t.title and (t.title .. ": ") or "") .. tostring(t.text or "")
	if not pcall(ui.notify, text, 6000) then print("[reports] " .. text) end
	send("toast", t)
end)

net.on("hkr:ping", function()
	send("ping")
end)

-- Staff: go to someone, bring someone, go to where a report was made.
net.on("hkr:tp", function(pos)
	if type(pos) ~= "table" or not tonumber(pos.x) then return end
	hide()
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
	hide()
	cb({ ok = true })
end)

local HANDED = { "left", "right", "home", "end", "delete" }
on("tick", function()
	if not (isOpen and typing) then return end
	local text, keys = input.typed(), {}
	for _, k in HANDED do
		if input.has_key(k) and input.pressed(k) then table.insert(keys, k) end
	end
	if text ~= "" or #keys > 0 then send("typed", { text = text, keys = keys }) end
end)

on("resource_stopping", function()
	hide()
end)

-- HEADKNOCKA-REPORTS (server) 1.0.0: reports from players to staff, kept in store.json.
-- Players: /report. Staff: /reports, or HEADKNOCKA-BRAXIS's Reports tab (provide("list") / provide("act")).
-- Everything a game sends is checked here: who may do it, how often, how long.

local T = Config.text
local function say(key, values)
	return ((T[key] or key):gsub("{(%w+)}", function(k)
		local v = values and values[k]
		return v ~= nil and tostring(v) or ""
	end))
end

---------------------------------------------------------------------------
-- Store
---------------------------------------------------------------------------
local reports = store.get("reports") or {} -- list, oldest first
local nextId = store.get("nextId") or (#reports + 1)
local dirty = false

local function save()
	if dirty then return end
	dirty = true
	set_timeout(500, function()
		dirty = false
		-- keep the newest `keep`, closed ones dropped first
		while #reports > Config.keep do
			local drop = 1
			for i, r in reports do
				if r.status == "closed" then drop = i break end
			end
			table.remove(reports, drop)
		end
		store.set("reports", reports)
		store.set("nextId", nextId)
	end)
end

local function find(id)
	id = tonumber(id)
	for _, r in reports do
		if r.id == id then return r end
	end
	return nil
end

---------------------------------------------------------------------------
-- Who is who
---------------------------------------------------------------------------
local function who(src)
	local p = player(src)
	if not p then return nil end
	return { id = p.id, name = p.name, key = p.key }
end

local function isStaff(src)
	if type(src) ~= "number" or src <= 0 then return false end
	if is_admin(src) == true then return true end
	local ok, yes = pcall(call, "HEADKNOCKA-BRAXIS", "can", src, Config.braxisPerm)
	if ok and yes == true then return true end
	if type(Config.extraStaff) == "function" then
		local ok2, yes2 = pcall(Config.extraStaff, src)
		if ok2 and yes2 == true then return true end
	end
	return false
end

local function staffOnline()
	local out = {}
	for _, p in players() do
		if isStaff(p.id) then table.insert(out, p.id) end
	end
	return out
end

-- The player online now with this key (reports outlive reconnects), or nil.
local function onlineByKey(key)
	if not key then return nil end
	for _, p in players() do
		if p.key == key then return p.id end
	end
	return nil
end

local function clean(text, max)
	if type(text) ~= "string" then return "" end
	text = text:gsub("[%c]", " "):gsub("%s+", " ")
	text = text:match("^%s*(.-)%s*$") or ""
	if #text > max then text = text:sub(1, max) end
	return text
end

---------------------------------------------------------------------------
-- Views: what a game is shown
---------------------------------------------------------------------------
local function open(r)
	return r.status ~= "closed"
end

local function forPlayer(r)
	return {
		id = r.id, at = r.at, cat = r.cat, text = r.text, status = r.status,
		staff = r.staff and r.staff.name or nil, target = r.target and r.target.name or nil,
		msgs = r.msgs, note = r.note,
	}
end

local function forStaff(r)
	local v = forPlayer(r)
	v.by = r.by and { name = r.by.name, online = onlineByKey(r.by.key) } or nil
	v.target = r.target and { name = r.target.name, online = onlineByKey(r.target.key) } or nil
	v.pos = r.pos
	v.claimedBy = r.staff and r.staff.name or nil
	return v
end

local function counts()
	local o, c = 0, 0
	for _, r in reports do
		if r.status == "open" then o += 1 elseif r.status == "claimed" then c += 1 end
	end
	return { open = o, claimed = c }
end

local function mine(src)
	local me = who(src)
	local out = {}
	if not me then return out end
	for i = #reports, 1, -1 do
		local r = reports[i]
		if r.by and r.by.key == me.key then
			table.insert(out, forPlayer(r))
			if #out >= 15 then break end
		end
	end
	return out
end

local function staffList(filter)
	local out = {}
	for i = #reports, 1, -1 do
		local r = reports[i]
		if filter == "all" or (filter == "closed" and r.status == "closed") or (filter ~= "closed" and filter ~= "all" and open(r)) then
			table.insert(out, forStaff(r))
			if #out >= 100 then break end
		end
	end
	return out
end

local function playerList(src)
	local out = {}
	for _, p in players() do
		if p.id ~= src then table.insert(out, { id = p.id, name = p.name }) end
	end
	table.sort(out, function(a, b) return a.id < b.id end)
	return out
end

local function cats()
	local out = {}
	for _, c in Config.categories do
		table.insert(out, { id = c.id, label = c.label, player = c.player == true })
	end
	return out
end

local function sendState(src, view)
	local staff = isStaff(src)
	net.emit(src, "hkr:state", {
		view = view, staff = staff, cats = cats(), players = playerList(src), mine = mine(src),
		list = staff and view == "staff" and staffList("open") or nil, counts = staff and counts() or nil,
		minText = Config.minText, maxText = Config.maxText,
	})
end

local function pushStaff()
	local c = counts()
	for _, id in staffOnline() do
		net.emit(id, "hkr:counts", c)
	end
end

local function toast(src, title, text, kind)
	if src then net.emit(src, "hkr:toast", { title = title, text = text, kind = kind or "info" }) end
end

---------------------------------------------------------------------------
-- Discord
---------------------------------------------------------------------------
local function discord(title, r, colour)
	if type(Config.webhook) ~= "string" or Config.webhook == "" then return end
	local fields = {
		{ name = "From", value = r.by and r.by.name or "?", inline = true },
		{ name = "Kind", value = r.cat, inline = true },
	}
	if r.target then table.insert(fields, { name = "About", value = r.target.name, inline = true }) end
	if r.staff then table.insert(fields, { name = "Staff", value = r.staff.name, inline = true }) end
	local body = json.encode({
		username = "Reports",
		embeds = { { title = title, description = (r.note and (r.text .. "\n\n**Note:** " .. r.note)) or r.text, color = colour, fields = fields } },
	})
	pcall(http.request, { url = Config.webhook, method = "POST", headers = { ["Content-Type"] = "application/json" }, body = body }, function() end)
end

---------------------------------------------------------------------------
-- Actions
---------------------------------------------------------------------------
local last = {} -- src -> os.time of their last report

local function submit(src, a)
	local me = who(src)
	if not me or type(a) ~= "table" then return false end
	local now = os.time()
	if last[src] and now - last[src] < Config.cooldown then
		return false, say("cooldown", { s = Config.cooldown - (now - last[src]) })
	end
	local openOnes = 0
	for _, r in reports do
		if r.by and r.by.key == me.key and open(r) then openOnes += 1 end
	end
	if openOnes >= Config.maxOpen then return false, say("tooMany", { n = openOnes }) end
	local cat = nil
	for _, c in Config.categories do
		if c.id == a.cat then cat = c end
	end
	cat = cat or Config.categories[#Config.categories]
	local text = clean(a.text, Config.maxText)
	if #text < Config.minText then return false, say("tooShort", { n = Config.minText }) end
	local target = nil
	if cat.player and tonumber(a.target) and tonumber(a.target) ~= src then
		target = who(tonumber(a.target))
	end
	local p = player(src)
	local r = {
		id = nextId, at = now, by = me, cat = cat.label, text = text, target = target,
		pos = p and p.pos and { x = p.pos.x, y = p.pos.y, z = p.pos.z } or nil,
		status = "open", msgs = {},
	}
	nextId += 1
	last[src] = now
	table.insert(reports, r)
	save()
	print(("[reports] #%d from %s (%s): %s"):format(r.id, me.name, cat.label, text))
	for _, id in staffOnline() do
		toast(id, "Report #" .. r.id, say("newReport", { id = r.id, name = me.name, text = text:sub(1, 80) }), "report")
		if Config.staffSound then net.emit(id, "hkr:ping") end
	end
	pushStaff()
	discord("New report #" .. r.id, r, 15158332)
	return true, say("sent", { id = r.id })
end

-- A staff action, as `src`. `op`: claim, reply, close, reopen, goto, bring, place.
local function act(src, op, a)
	if not isStaff(src) then return false, T.notStaff end
	a = type(a) == "table" and a or {}
	local r = find(a.id)
	if not r then return false, "No such report." end
	local me = who(src)
	local reporter = onlineByKey(r.by and r.by.key)
	if op == "claim" then
		r.status = r.status == "closed" and "closed" or "claimed"
		r.staff = { name = me.name, key = me.key }
		toast(reporter, "Report #" .. r.id, say("claimed", { staff = me.name, id = r.id }))
	elseif op == "reply" then
		local text = clean(a.text, Config.maxText)
		if text == "" then return false, "Write something first." end
		table.insert(r.msgs, { from = "staff", name = me.name, text = text, at = os.time() })
		if r.status == "open" then
			r.status = "claimed"
			r.staff = r.staff or { name = me.name, key = me.key }
		end
		toast(reporter, "Report #" .. r.id, say("replied", { staff = me.name, id = r.id }), "reply")
	elseif op == "close" then
		r.status = "closed"
		r.note = clean(a.note, Config.maxText)
		if r.note == "" then r.note = nil end
		r.staff = r.staff or { name = me.name, key = me.key }
		r.closedAt = os.time()
		toast(reporter, "Report #" .. r.id, say("closed", { staff = me.name, id = r.id }))
		discord("Report #" .. r.id .. " closed", r, 3066993)
	elseif op == "reopen" then
		r.status = "claimed"
		r.note = nil
	elseif op == "goto" or op == "bring" then
		local key = (a.who == "target" and r.target and r.target.key) or (r.by and r.by.key)
		local them = onlineByKey(key)
		if not them then return false, "They aren't online." end
		local pt, pme = player(them), player(src)
		if op == "goto" then
			if not (pt and pt.pos) then return false, "Their position isn't known yet." end
			net.emit(src, "hkr:tp", pt.pos)
		else
			if not (pme and pme.pos) then return false, "Your position isn't known yet." end
			net.emit(them, "hkr:tp", pme.pos)
		end
	elseif op == "place" then
		if not r.pos then return false, "No place was kept for this report." end
		net.emit(src, "hkr:tp", r.pos)
	else
		return false, "Unknown action."
	end
	print(("[reports] %s: %s #%d"):format(me.name, op, r.id))
	save()
	pushStaff()
	return true
end

-- A reporter's own reply on their open report.
local function playerReply(src, a)
	local me = who(src)
	local r = me and type(a) == "table" and find(a.id)
	if not r or not r.by or r.by.key ~= me.key then return false, "No such report." end
	if not open(r) then return false, "That report is closed." end
	local text = clean(a.text, Config.maxText)
	if text == "" then return false, "Write something first." end
	if #r.msgs >= 60 then return false, "This report is long enough: make a new one." end
	table.insert(r.msgs, { from = "player", name = me.name, text = text, at = os.time() })
	save()
	local staff = r.staff and onlineByKey(r.staff.key)
	if staff then toast(staff, "Report #" .. r.id, me.name .. " answered: " .. text:sub(1, 80), "reply") end
	return true
end

---------------------------------------------------------------------------
-- Games
---------------------------------------------------------------------------
net.limit("hkr:do", 12, 5000)
net.on("hkr:do", function(src, op, a, rid)
	if type(op) ~= "string" then return end
	local ok, res, why = pcall(function()
		if op == "submit" then return submit(src, a)
		elseif op == "preply" then return playerReply(src, a)
		elseif op == "state" then return true, nil
		elseif op == "list" then
			if not isStaff(src) then return false, T.notStaff end
			local f = type(a) == "table" and a.filter or "open"
			return true, { list = staffList(f), counts = counts() }
		else return act(src, op, a) end
	end)
	if not ok then
		print("[reports] " .. op .. " failed: " .. tostring(res))
		res, why = false, "That didn't work. It's in the server log."
	end
	net.emit(src, "hkr:done", rid, res == true, why)
	if op ~= "list" then sendState(src, (type(a) == "table" and a.view) or "player") end
end)

register_command(Config.command, function(src, args)
	if src == 0 then return end
	local text = table.concat(args or {}, " ")
	if #text >= Config.minText then
		local ok, why = submit(src, { cat = "other", text = text })
		toast(src, ok and "Report sent" or "Report", why, ok and "ok" or "warn")
		return
	end
	sendState(src, "player")
	net.emit(src, "hkr:open", "player")
end, { help = "Report a player, a bug, or ask staff for help", usage = "/" .. Config.command .. " [text]" })

register_command(Config.staffCommand, function(src)
	if src == 0 then return end
	if not isStaff(src) then return toast(src, "Reports", T.notStaff, "warn") end
	sendState(src, "staff")
	net.emit(src, "hkr:open", "staff")
end, { help = "Staff: the report list", usage = "/" .. Config.staffCommand })

-- Staff joining see what's waiting.
on("player_joined", function(p)
	set_timeout(8000, function()
		if p and player(p.id) and isStaff(p.id) then
			local c = counts()
			if c.open > 0 then toast(p.id, "Reports", c.open .. " open report" .. (c.open == 1 and "" or "s") .. ": /" .. Config.staffCommand, "report") end
			net.emit(p.id, "hkr:counts", c)
		end
	end)
end)

on("player_left", function(p)
	if p then last[p.id] = nil end
end)

---------------------------------------------------------------------------
-- For other resources (HEADKNOCKA-BRAXIS's Reports tab)
---------------------------------------------------------------------------
provide("list", function(filter) return staffList(filter or "open") end)
provide("counts", function() return counts() end)
provide("act", function(src, op, a) return act(tonumber(src) or -1, tostring(op), a) end)
provide("open", function(src, view)
	sendState(src, view == "staff" and "staff" or "player")
	net.emit(src, "hkr:open", view == "staff" and "staff" or "player")
end)

print(("[reports] ready: %d kept, /%s and /%s"):format(#reports, Config.command, Config.staffCommand))

-- HEADKNOCKA-REPORTS (server) 2.0.0: reports from players to staff, kept in store.json.
-- Players: /report. Staff: /reports, or HEADKNOCKA-BRAXIS's Reports tab.
-- A report is a chat between its author, the players added to it and staff, with a timeline of
-- everything done to it. Everything a game sends is checked here: who may do it, how often, how long.

local T = Config.text
local function say(key, values)
	return ((T[key] or key):gsub("{(%w+)}", function(k)
		local v = values and values[k]
		return v ~= nil and tostring(v) or ""
	end))
end

local DAY = 86400

---------------------------------------------------------------------------
-- Store
---------------------------------------------------------------------------
local reports = store.get("reports") or {} -- list, oldest first
local nextId = store.get("nextId") or (#reports + 1)
local staffChat = store.get("staffChat") or {} -- {at, name, text}, oldest first
local dirty = false

-- 1.0 kept `status` (open, claimed, closed), `text` and `staff`: turn them into 2.0's shape once.
for _, r in reports do
	if r.state == nil then
		r.state = (r.status == "closed" and "solved") or (r.status == "claimed" and "progress") or "new"
		r.title = r.title or r.cat or "Report"
		local msgs = {}
		if type(r.text) == "string" and r.text ~= "" then
			table.insert(msgs, { id = 1, from = "player", name = r.by and r.by.name or "?", key = r.by and r.by.key, text = r.text, at = r.at })
		end
		for _, m in r.msgs or {} do
			table.insert(msgs, { id = #msgs + 1, from = m.from, name = m.name, text = m.text, at = m.at })
		end
		if r.note then
			table.insert(msgs, { id = #msgs + 1, from = "system", name = "System", text = "Closing note: " .. r.note, at = r.closedAt or r.at })
		end
		r.msgs = msgs
		r.nextMsg = #msgs + 1
		r.staff = r.staff and { r.staff } or {}
		if r.state == "solved" then
			r.solvedBy = r.staff[1]
			r.solvedAt = r.closedAt or r.at
		end
		r.members, r.area, r.log = {}, {}, { { at = r.at, kind = "create", by = r.by and r.by.name or "?" } }
		r.status, r.text, r.note, r.closedAt = nil, nil, nil, nil
	end
end

local function save()
	if dirty then return end
	dirty = true
	set_timeout(500, function()
		dirty = false
		while #reports > Config.keep do
			local drop = 1
			for i, r in reports do
				if r.state == "solved" then drop = i break end
			end
			table.remove(reports, drop)
		end
		store.set("reports", reports)
		store.set("nextId", nextId)
		store.set("staffChat", staffChat)
	end)
end

local function find(id)
	id = tonumber(id)
	for _, r in reports do
		if r.id == id then return r end
	end
	return nil
end

local function tidy()
	local now = os.time()
	local days = tonumber(Config.deleteSolvedAfterDays) or 0
	if days > 0 then
		local kept = {}
		for _, r in reports do
			if not (r.state == "solved" and (r.solvedAt or r.at) < now - days * DAY) then table.insert(kept, r) end
		end
		if #kept ~= #reports then reports = kept save() end
	end
	local cut = now - (tonumber(Config.staffChatHours) or 24) * 3600
	while #staffChat > 0 and (staffChat[1].at < cut or #staffChat > 200) do
		table.remove(staffChat, 1)
	end
end

---------------------------------------------------------------------------
-- Who is who
---------------------------------------------------------------------------
local function who(src)
	local p = player(src)
	if not p then return nil end
	return { name = p.name, key = p.key }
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

local duty = {} -- src -> false when off duty
local function onDuty(src)
	return duty[src] ~= false and isStaff(src)
end

local function staffOnDuty()
	local out = {}
	for _, p in players() do
		if onDuty(p.id) then table.insert(out, p.id) end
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

local function blocked(text)
	local low = string.lower(text)
	for _, w in Config.blockedWords or {} do
		if w ~= "" and string.find(low, string.lower(w), 1, true) then return true end
	end
	return false
end

local function has(list, key)
	for i, p in list or {} do
		if p.key == key then return i end
	end
	return nil
end

local function involved(r, key)
	return key ~= nil and ((r.by and r.by.key == key) or has(r.members, key) ~= nil)
end

local function tagOf(id)
	for _, t in Config.tags do
		if t.id == id then return t end
	end
	return nil
end

---------------------------------------------------------------------------
-- What a game is shown
---------------------------------------------------------------------------
local function person(p, staff)
	if not p then return nil end
	local v = { name = p.name, online = onlineByKey(p.key) }
	if not staff then v.online = v.online ~= nil end
	return v
end

local function people(list, staff)
	local out = {}
	for _, p in list or {} do table.insert(out, person(p, staff)) end
	return out
end

local function staffName(name, staff)
	if staff or Config.showStaffNames ~= false then return name end
	return "Staff"
end

local function summary(r, staff)
	local last = r.msgs[#r.msgs]
	local names = {}
	for _, s in r.staff or {} do table.insert(names, staffName(s.name, staff)) end
	return {
		id = r.id, at = r.at, title = r.title, state = r.state, tag = r.tag,
		by = person(r.by, staff), staff = names, msgs = #r.msgs,
		lastAt = last and last.at or r.at, solvedAt = r.solvedAt,
		solvedBy = r.solvedBy and staffName(r.solvedBy.name, staff) or nil,
	}
end

local function detail(r, staff)
	local v = summary(r, staff)
	v.target = person(r.target, staff)
	v.members = people(r.members, staff)
	v.staffPeople = {}
	for _, s in r.staff or {} do table.insert(v.staffPeople, { name = staffName(s.name, staff), online = staff and onlineByKey(s.key) or nil }) end
	local msgs = {}
	for i = math.max(1, #r.msgs - Config.maxMessages + 1), #r.msgs do
		local m = r.msgs[i]
		if staff or not m.hidden then
			table.insert(msgs, {
				id = m.id, from = m.from, at = m.at, text = m.text, hidden = m.hidden or nil, reply = m.reply,
				name = m.from == "staff" and staffName(m.name, staff) or m.name,
			})
		end
	end
	v.chat = msgs
	if staff then
		v.area = people(r.area, true)
		v.log = r.log
		v.pos = r.pos ~= nil
	end
	return v
end

local function counts()
	local n, p = 0, 0
	for _, r in reports do
		if r.state == "new" then n += 1 elseif r.state == "progress" then p += 1 end
	end
	return { new = n, progress = p, open = n, claimed = p } -- open/claimed: 1.x names, for Braxis
end

local function matches(r, q)
	if q == nil or q == "" then return true end
	q = string.lower(q)
	local hay = string.lower(table.concat({ tostring(r.id), r.title or "", r.by and r.by.name or "", r.tag and (tagOf(r.tag) or {}).label or "", r.target and r.target.name or "" }, " "))
	return string.find(hay, q, 1, true) ~= nil
end

local function staffList(filter, q, src)
	local out = {}
	local me = src and who(src)
	for i = #reports, 1, -1 do
		local r = reports[i]
		local yes
		if filter == "solved" then yes = r.state == "solved"
		elseif filter == "unclaimed" then yes = r.state == "new"
		elseif filter == "mine" then yes = r.state ~= "solved" and me ~= nil and has(r.staff, me.key) ~= nil
		elseif filter == "all" then yes = true
		else yes = r.state ~= "solved" end
		if yes and matches(r, q) then
			table.insert(out, summary(r, true))
			if #out >= 150 then break end
		end
	end
	return out
end

local function mine(src)
	local me = who(src)
	local out = {}
	if not me then return out end
	for i = #reports, 1, -1 do
		local r = reports[i]
		if involved(r, me.key) and r.state ~= "solved" then table.insert(out, summary(r, false)) end
	end
	return out
end

local function history(src, q)
	local staff = isStaff(src)
	local me = who(src)
	local cut = os.time() - Config.historyDays * DAY
	local out = {}
	for i = #reports, 1, -1 do
		local r = reports[i]
		if r.state == "solved" and (r.solvedAt or r.at) >= cut and (staff or (me and involved(r, me.key))) and matches(r, q) then
			table.insert(out, summary(r, staff))
			if #out >= 150 then break end
		end
	end
	return out
end

local function stats()
	local cut = os.time() - Config.historyDays * DAY
	local by = {}
	local order = {}
	local function row(s)
		if not by[s.key] then
			by[s.key] = { name = s.name, solved = 0, progress = 0, times = {} }
			table.insert(order, s.key)
		end
		return by[s.key]
	end
	local all = { name = "All staff", solved = 0, progress = 0, times = {} }
	for _, r in reports do
		if r.at >= cut or (r.solvedAt and r.solvedAt >= cut) then
			if r.state == "solved" and r.solvedBy and r.solvedBy.key then
				local x = row(r.solvedBy)
				x.solved += 1
				table.insert(x.times, (r.solvedAt or r.at) - r.at)
				all.solved += 1
				table.insert(all.times, (r.solvedAt or r.at) - r.at)
			elseif r.state == "progress" then
				all.progress += 1
				for _, s in r.staff or {} do
					if s.key then row(s).progress += 1 end
				end
			end
		end
	end
	local function finish(x)
		local lo, hi, sum = nil, nil, 0
		for _, t in x.times do
			lo = lo and math.min(lo, t) or t
			hi = hi and math.max(hi, t) or t
			sum += t
		end
		return { name = x.name, solved = x.solved, progress = x.progress, fastest = lo, slowest = hi, average = #x.times > 0 and math.floor(sum / #x.times) or nil }
	end
	local out = { finish(all) }
	for _, k in order do table.insert(out, finish(by[k])) end
	table.sort(out, function(a, b)
		if a.name == "All staff" then return true end
		if b.name == "All staff" then return false end
		return a.solved > b.solved
	end)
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

local function home(src)
	local staff = isStaff(src)
	local quick = {}
	for i, q in Config.quick do table.insert(quick, { i = i, label = q.label, player = q.player == true }) end
	return {
		me = who(src) and who(src).name, staff = staff, duty = staff and duty[src] ~= false or nil,
		quick = quick, tags = Config.tags, mine = mine(src), players = playerList(src),
		staffOn = #staffOnDuty(), counts = staff and counts() or nil,
		limits = { minTitle = Config.minTitle, maxTitle = Config.maxTitle, maxText = Config.maxText },
		hideKey = Config.hideKey, historyDays = Config.historyDays,
	}
end

---------------------------------------------------------------------------
-- Telling games
---------------------------------------------------------------------------
local watching = {} -- src -> report id the menu shows

local function toast(src, title, text, kind)
	if src then net.emit(src, "hkr:toast", { title = title, text = text, kind = kind or "info" }) end
end

local function pushCounts()
	local c = counts()
	for _, id in staffOnDuty() do net.emit(id, "hkr:counts", c) end
end

-- Everyone who has this report open gets it again; everyone in it who doesn't, gets `note` (if any).
local function changed(r, note, except)
	local keys = {}
	if r.by then keys[r.by.key] = true end
	for _, m in r.members or {} do keys[m.key] = true end
	for _, p in players() do
		local open = watching[p.id] == r.id
		local staff = isStaff(p.id)
		if open and (staff or keys[p.key]) then
			net.emit(p.id, "hkr:report", detail(r, staff))
		elseif note and p.id ~= except and (keys[p.key] or (staff and has(r.staff, p.key) and duty[p.id] ~= false)) then
			toast(p.id, "Report #" .. r.id, note, "msg")
		end
	end
	pushCounts()
	for _, id in staffOnDuty() do net.emit(id, "hkr:listChanged") end
	save()
end

local function log(r, kind, by, detail)
	table.insert(r.log, { at = os.time(), kind = kind, by = by, detail = detail })
	while #r.log > 300 do table.remove(r.log, 1) end
end

local function system(r, text)
	table.insert(r.msgs, { id = r.nextMsg, from = "system", name = "System", text = text, at = os.time() })
	r.nextMsg += 1
end

---------------------------------------------------------------------------
-- Discord
---------------------------------------------------------------------------
local function discord(title, r, colour, withChat)
	if type(Config.webhook) ~= "string" or Config.webhook == "" then return end
	local fields = { { name = "From", value = r.by and r.by.name or "?", inline = true } }
	if r.target then table.insert(fields, { name = "About", value = r.target.name, inline = true }) end
	if r.tag and tagOf(r.tag) then table.insert(fields, { name = "Tag", value = tagOf(r.tag).label, inline = true }) end
	if r.solvedBy then table.insert(fields, { name = "Solved by", value = r.solvedBy.name, inline = true }) end
	local desc = r.title
	if withChat then
		local lines = {}
		for _, m in r.msgs do
			table.insert(lines, ("[%s] %s%s: %s"):format(os.date("!%H:%M", m.at), m.name, m.hidden and " (hidden)" or "", m.text))
		end
		desc = r.title .. "\n```\n" .. table.concat(lines, "\n"):sub(-3800) .. "\n```"
	elseif r.msgs[1] then
		desc = r.title .. "\n\n" .. r.msgs[1].text
	end
	local body = json.encode({ username = "Reports", embeds = { { title = title, description = desc, color = colour, fields = fields } } })
	pcall(http.request, { url = Config.webhook, method = "POST", headers = { ["Content-Type"] = "application/json" }, body = body }, function() end)
end

---------------------------------------------------------------------------
-- Player actions
---------------------------------------------------------------------------
local last = {} -- src -> os.time of their last new report

local function create(src, a)
	local me = who(src)
	if not me or type(a) ~= "table" then return false end
	local now = os.time()
	if last[src] and now - last[src] < Config.cooldown then
		return false, say("cooldown", { s = Config.cooldown - (now - last[src]) })
	end
	local openOnes = 0
	for _, r in reports do
		if r.by and r.by.key == me.key and r.state ~= "solved" then openOnes += 1 end
	end
	if openOnes >= Config.maxOpen then return false, say("tooMany", { n = openOnes }) end
	local q = Config.quick[tonumber(a.quick) or 0]
	local title = clean(q and q.title or a.title, Config.maxTitle)
	if #title < Config.minTitle then return false, say("tooShort", { n = Config.minTitle }) end
	local text = clean(a.text, Config.maxText)
	if blocked(title) or blocked(text) then return false, T.blocked end
	local target = nil
	local t = tonumber(a.target)
	if t and t ~= src and player(t) then target = who(t) end
	local p = player(src)
	local pos = p and p.pos and { x = p.pos.x, y = p.pos.y, z = p.pos.z } or nil
	local area = {}
	if pos then
		for _, o in players() do
			if o.id ~= src and o.pos then
				local dx, dy, dz = o.pos.x - pos.x, o.pos.y - pos.y, o.pos.z - pos.z
				if dx * dx + dy * dy + dz * dz <= Config.areaRadius * Config.areaRadius then
					table.insert(area, { name = o.name, key = o.key })
				end
			end
		end
	end
	local r = {
		id = nextId, at = now, by = me, title = title, target = target, pos = pos, state = "new",
		staff = {}, members = {}, area = area, msgs = {}, nextMsg = 1, log = {},
	}
	nextId += 1
	last[src] = now
	log(r, "create", me.name)
	if text ~= "" then
		table.insert(r.msgs, { id = r.nextMsg, from = "player", name = me.name, key = me.key, text = text, at = now })
		r.nextMsg += 1
	end
	if type(Config.firstMessage) == "string" and Config.firstMessage ~= "" then system(r, Config.firstMessage) end
	table.insert(reports, r)
	save()
	print(("[reports] #%d from %s: %s"):format(r.id, me.name, title))
	local on = staffOnDuty()
	for _, id in on do
		toast(id, "Report #" .. r.id, say("newReport", { id = r.id, name = me.name, title = title }), "report")
		if Config.staffSound then net.emit(id, "hkr:ping") end
	end
	if #on == 0 and Config.noStaffText then toast(src, "Reports", Config.noStaffText, "warn") end
	pushCounts()
	for _, id in on do net.emit(id, "hkr:listChanged") end
	discord("New report #" .. r.id, r, 15158332, false)
	return true, say("sent", { id = r.id }), { id = r.id }
end

local function canSee(src, r)
	if isStaff(src) then return true end
	local me = who(src)
	return me ~= nil and involved(r, me.key)
end

-- Staff opening a report join it: they are listed, the author is told, a new report becomes "in progress".
local function enter(src, r)
	local me = who(src)
	if not me or has(r.staff, me.key) then return end
	table.insert(r.staff, me)
	log(r, "enter", me.name)
	if r.state == "new" then
		r.state = "progress"
		log(r, "state", me.name, "progress")
	end
	local author = r.by and onlineByKey(r.by.key)
	if author and watching[author] ~= r.id then
		toast(author, "Report #" .. r.id, say("joined", { staff = staffName(me.name, false), id = r.id }), "msg")
	end
end

local function message(src, a)
	local r = type(a) == "table" and find(a.id)
	if not r or not canSee(src, r) then return false, "No such report." end
	if r.state == "solved" then return false, "That report is solved." end
	local staff = isStaff(src)
	local text = clean(a.text, Config.maxText)
	if text == "" then return false, "Write something first." end
	if blocked(text) then return false, T.blocked end
	if #r.msgs >= Config.maxMessages then return false, "This report is full: make a new one." end
	local me = who(src)
	if staff then enter(src, r) end
	local reply = tonumber(a.reply)
	local m = { id = r.nextMsg, from = staff and "staff" or "player", name = me.name, key = me.key, text = text, at = os.time() }
	for _, x in r.msgs do
		if x.id == reply then m.reply = { id = x.id, name = x.from == "staff" and x.name or x.name, text = x.text:sub(1, 80) } end
	end
	table.insert(r.msgs, m)
	r.nextMsg += 1
	changed(r, say("message", { id = r.id, name = staff and staffName(me.name, false) or me.name }), src)
	return true
end

---------------------------------------------------------------------------
-- Staff actions
---------------------------------------------------------------------------
-- Through HEADKNOCKA-BRAXIS when it runs (its checks, its staff log); a few work without it.
local BRAXIS = {
	goto = "players.goto", bring = "players.bring", sendback = "players.return", freeze = "players.freeze",
	heal = "players.heal", revive = "players.revive", spectate = "tools.spectate",
}
local LABEL = {
	goto = "went to", bring = "brought", sendback = "sent back", freeze = "froze/unfroze", heal = "healed",
	revive = "revived", spectate = "spectated", place = "went to where it was made",
}

local function playerAct(src, r, action, target)
	local me = who(src)
	if action == "place" then
		if not r.pos then return false, "No place was kept for this report." end
		net.emit(src, "hkr:tp", r.pos)
		log(r, "act", me.name, LABEL.place)
		return true
	end
	if not BRAXIS[action] then return false, "Unknown action." end
	target = tonumber(target)
	local p = target and player(target)
	if not p then return false, "They aren't online." end
	local okb, ran, why = pcall(call, "HEADKNOCKA-BRAXIS", "run", src, BRAXIS[action], { target = target })
	if okb and ran ~= nil then
		if ran ~= true then return false, why or "Braxis said no." end
	else
		-- No Braxis: only moving works here.
		local pme = player(src)
		if action == "goto" then
			if not p.pos then return false, "Their position isn't known yet." end
			net.emit(src, "hkr:tp", p.pos)
		elseif action == "bring" then
			if not (pme and pme.pos) then return false, "Your position isn't known yet." end
			net.emit(target, "hkr:tp", pme.pos)
		else
			return false, "That needs HEADKNOCKA-BRAXIS."
		end
	end
	log(r, "act", me.name, LABEL[action] .. " " .. p.name)
	return true
end

local function staffAct(src, op, a)
	if not isStaff(src) then return false, T.notStaff end
	a = type(a) == "table" and a or {}
	local r = find(a.id)
	if not r then return false, "No such report." end
	local me = who(src)
	local note = nil
	if op == "title" then
		local title = clean(a.title, Config.maxTitle)
		if #title < Config.minTitle then return false, say("tooShort", { n = Config.minTitle }) end
		r.title = title
		log(r, "title", me.name, title)
	elseif op == "tag" then
		local t = a.tag ~= nil and a.tag ~= "" and tagOf(a.tag) or nil
		if a.tag ~= nil and a.tag ~= "" and not t then return false, "No such tag." end
		r.tag = t and t.id or nil
		log(r, t and "tag" or "untag", me.name, t and t.label or nil)
	elseif op == "state" then
		local s = a.state
		if s ~= "new" and s ~= "progress" and s ~= "solved" then return false, "Unknown state." end
		if s == r.state then return true end
		enter(src, r)
		r.state = s
		log(r, "state", me.name, s)
		if s == "solved" then
			r.solvedBy, r.solvedAt = me, os.time()
			system(r, "Solved by " .. staffName(me.name, false) .. ".")
			note = say("solved", { id = r.id, staff = staffName(me.name, false) })
			discord("Report #" .. r.id .. " solved", r, 3066993, true)
		else
			r.solvedBy, r.solvedAt = nil, nil
		end
	elseif op == "hidemsg" then
		local mid = tonumber(a.mid)
		local found = false
		for _, m in r.msgs do
			if m.id == mid then
				m.hidden = a.hidden == true or nil
				found = true
			end
		end
		if not found then return false, "No such message." end
		log(r, a.hidden and "hide" or "show", me.name, "#" .. tostring(mid))
	elseif op == "add" then
		local t = tonumber(a.player)
		local p = t and who(t)
		if not p then return false, "They aren't online." end
		if (r.by and r.by.key == p.key) or has(r.members, p.key) then return false, "Already in this report." end
		table.insert(r.members, p)
		log(r, "add", me.name, p.name)
		system(r, p.name .. " was added to the report.")
		toast(t, "Report #" .. r.id, say("added", { id = r.id }), "msg")
	elseif op == "kick" then
		local i = tonumber(a.index)
		local p = i and r.members[i]
		if not p then return false, "They aren't in this report." end
		table.remove(r.members, i)
		log(r, "kick", me.name, p.name)
		system(r, p.name .. " was removed from the report.")
		local on = onlineByKey(p.key)
		if on then
			toast(on, "Report #" .. r.id, say("removed", { id = r.id }), "warn")
			if watching[on] == r.id then watching[on] = nil net.emit(on, "hkr:gone", r.id) end
		end
	elseif op == "act" then
		local ok, why = playerAct(src, r, tostring(a.action), a.target)
		if not ok then return false, why end
		save()
		net.emit(src, "hkr:report", detail(r, true))
		return true
	else
		return false, "Unknown action."
	end
	changed(r, note, src)
	return true
end

local function setDuty(src, on)
	if not isStaff(src) then return false, T.notStaff end
	local before = #staffOnDuty()
	duty[src] = on and true or false
	if on and before == 0 and Config.announceFirstStaff then
		local me = who(src)
		for _, p in players() do
			if not isStaff(p.id) then toast(p.id, "Reports", say("firstStaff", { staff = staffName(me and me.name or "Staff", false) }), "ok") end
		end
	end
	if on then net.emit(src, "hkr:counts", counts()) end
	return true, on and T.dutyOn or T.dutyOff
end

local function staffSay(src, text)
	if not onDuty(src) then return false, "Go on duty to use staff chat." end
	text = clean(text, Config.maxText)
	if text == "" then return false, "Write something first." end
	local me = who(src)
	local m = { at = os.time(), name = me and me.name or "?", text = text }
	table.insert(staffChat, m)
	tidy()
	save()
	for _, id in staffOnDuty() do net.emit(id, "hkr:staffChat", m) end
	return true
end

---------------------------------------------------------------------------
-- Games
---------------------------------------------------------------------------
local function handle(src, op, a)
	a = type(a) == "table" and a or {}
	if op == "home" then
		watching[src] = nil
		return true, nil, home(src)
	elseif op == "closed" then
		watching[src] = nil
		return true
	elseif op == "create" then
		return create(src, a)
	elseif op == "open" then
		local r = find(a.id)
		if not r or not canSee(src, r) then return false, "No such report." end
		watching[src] = r.id
		local staff = isStaff(src)
		if staff and r.state ~= "solved" and a.join == true then
			enter(src, r)
			changed(r, nil, src)
		end
		return true, nil, detail(r, staff)
	elseif op == "msg" then
		return message(src, a)
	elseif op == "history" then
		return true, nil, history(src, a.q)
	end
	-- staff from here
	if not isStaff(src) then return false, T.notStaff end
	if op == "list" then
		return true, nil, { list = staffList(a.filter, a.q, src), counts = counts() }
	elseif op == "stats" then
		return true, nil, stats()
	elseif op == "staffChat" then
		if not onDuty(src) then return true, nil, { off = true, msgs = {} } end
		tidy()
		return true, nil, { msgs = staffChat }
	elseif op == "staffSay" then
		return staffSay(src, a.text)
	elseif op == "duty" then
		return setDuty(src, a.on == true)
	end
	return staffAct(src, op, a)
end

net.limit("hkr:do", 25, 5000)
net.on("hkr:do", function(src, op, a, rid)
	if type(op) ~= "string" then return end
	local ok, res, why, data = pcall(handle, src, op, a)
	if not ok then
		print("[reports] " .. op .. " failed: " .. tostring(res))
		res, why, data = false, "That didn't work. It's in the server log.", nil
	end
	net.emit(src, "hkr:done", rid, res == true, why, data)
end)

local function openFor(src, view)
	net.emit(src, "hkr:open", { view = view, home = home(src) })
end

register_command(Config.command, function(src, args)
	if src == 0 then return end
	local text = table.concat(args or {}, " ")
	if #text >= Config.minTitle then
		local ok, why = create(src, { title = text })
		toast(src, ok and "Report sent" or "Report", why, ok and "ok" or "warn")
		return
	end
	openFor(src, "player")
end, { help = "Report a player, a bug, or ask staff for help", usage = "/" .. Config.command .. " [title]" })

register_command(Config.staffCommand, function(src)
	if src == 0 then return end
	if not isStaff(src) then return toast(src, "Reports", T.notStaff, "warn") end
	openFor(src, "staff")
end, { help = "Staff: the report overview", usage = "/" .. Config.staffCommand })

register_command(Config.dutyCommand, function(src)
	if src == 0 then return end
	local ok, why = setDuty(src, duty[src] == false)
	toast(src, "Reports", why, ok and "ok" or "warn")
end, { help = "Staff: report duty on or off", usage = "/" .. Config.dutyCommand })

on("player_joined", function(p)
	set_timeout(8000, function()
		if not (p and player(p.id)) then return end
		if isStaff(p.id) then
			duty[p.id] = Config.dutyOnJoin ~= false
			if duty[p.id] then
				setDuty(p.id, true)
				local c = counts()
				if c.new + c.progress > 0 then toast(p.id, "Reports", say("staffPending", { n = c.new + c.progress }), "report") end
			end
		else
			local n = #mine(p.id)
			if n > 0 then toast(p.id, "Reports", say("pending", { n = n }), "info") end
		end
	end)
end)

on("player_left", function(p)
	if p then
		last[p.id], watching[p.id], duty[p.id] = nil, nil, nil
	end
end)

tidy()
local function hourly()
	tidy()
	set_timeout(3600 * 1000, hourly)
end
set_timeout(3600 * 1000, hourly)

---------------------------------------------------------------------------
-- For other resources (HEADKNOCKA-BRAXIS's Reports tab)
---------------------------------------------------------------------------
provide("list", function(filter) return staffList(filter or "active") end)
provide("counts", function() return counts() end)
-- For a staff panel that shows these reports itself (HEADKNOCKA-BRAXIS's Reports tab).
provide("detail", function(id)
	local r = find(id)
	return r and detail(r, true) or nil
end)
-- A staff action as staff member `src`: "msg" {id, text} or any of the panel's ("state", "tag", "title", ...).
provide("staffDo", function(src, op, a)
	src = tonumber(src)
	if not src or not isStaff(src) then return false, T.notStaff end
	a = type(a) == "table" and a or {}
	if op == "msg" then return message(src, a) end
	return staffAct(src, tostring(op), a)
end)

-- Make a report from another resource, e.g. an anticheat: as player `src` (or 0 for the server, shown as
-- "System"). Skips the player's cooldown and limits. Returns the new report's id, or nil and why.
provide("create", function(src, title, text)
	src = tonumber(src) or 0
	title = clean(title, Config.maxTitle)
	if #title < 1 then return nil, "no title" end
	local me = src > 0 and who(src) or { name = "System", key = "system" }
	if not me then return nil, "no such player" end
	local now = os.time()
	local r = { id = nextId, at = now, by = me, title = title, state = "new", staff = {}, members = {}, area = {}, msgs = {}, nextMsg = 1, log = {} }
	nextId += 1
	log(r, "create", me.name)
	text = clean(text, Config.maxText)
	if text ~= "" then
		table.insert(r.msgs, { id = 1, from = src > 0 and "player" or "system", name = me.name, key = me.key, text = text, at = now })
		r.nextMsg = 2
	end
	table.insert(reports, r)
	for _, id in staffOnDuty() do
		toast(id, "Report #" .. r.id, say("newReport", { id = r.id, name = me.name, title = title }), "report")
		if Config.staffSound then net.emit(id, "hkr:ping") end
	end
	changed(r)
	return r.id
end)

-- Add a line from the system to a report (shown to everyone in it).
provide("note", function(id, text)
	local r = find(id)
	text = clean(text, Config.maxText)
	if not r or text == "" then return false end
	system(r, text)
	changed(r)
	return true
end)

provide("open", function(src, view)
	src = tonumber(src)
	if src then openFor(src, view == "staff" and "staff" or "player") end
end)

print(("[reports] ready: %d kept, /%s and /%s"):format(#reports, Config.command, Config.staffCommand))

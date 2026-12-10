-- SPDX-License-Identifier: MPL-2.0
-- Opt-in, session-only observation. No casts, hooks, timers or target queries.
-- Separately enabled output controllers may act only on readable own events.
local _, addon = ...
local event = "UNIT_SPELLCAST_SUCCEEDED"
local active, frame = false, nil
local accepted, protected, invalid, foreign = 0, 0, 0, 0
local recent = {}
local limit = 12
local unique, order, overflow = {}, {}, 0
local uniqueLimit = 64

local function clear()
    if addon.CancelChatProbe then addon.CancelChatProbe() end
    if addon.CancelRPOutput then addon.CancelRPOutput() end
    accepted, protected, invalid, foreign = 0, 0, 0, 0
    recent = {}
    unique, order, overflow = {}, {}, 0
end

local function observe(_, receivedEvent, unit, _, spellID)
    if not active or receivedEvent ~= event then return end
    -- Fail closed if the guard is missing. Never inspect a secret unit/ID.
    -- castGUID and all trailing event arguments are intentionally ignored.
    if type(issecretvalue) ~= "function" then
        if addon.CancelRPOutput then addon.CancelRPOutput() end
        return
    end
    if issecretvalue(unit) then
        if addon.DiscardRPOutputPending then addon.DiscardRPOutputPending() end
        protected = protected + 1
        return
    end
    if type(unit) ~= "string" then
        if addon.DiscardRPOutputPending then addon.DiscardRPOutputPending() end
        invalid = invalid + 1; return
    end
    if unit ~= "player" then foreign = foreign + 1; return end
    if issecretvalue(spellID) then
        if addon.DiscardRPOutputPending then addon.DiscardRPOutputPending() end
        protected = protected + 1
        return
    end
    if type(spellID) ~= "number" or spellID ~= spellID
        or spellID <= 0 or spellID == math.huge or spellID % 1 ~= 0 then
        if addon.DiscardRPOutputPending then addon.DiscardRPOutputPending() end
        invalid = invalid + 1
        return
    end
    accepted = accepted + 1
    if #recent >= limit then table.remove(recent, 1) end
    recent[#recent + 1] = spellID
    if unique[spellID] then unique[spellID] = unique[spellID] + 1
    elseif #order < uniqueLimit then
        order[#order+1] = spellID
        unique[spellID] = 1
    else overflow = overflow + 1 end
    if addon.OnChatProbeSpell then addon.OnChatProbeSpell() end
    if addon.OnRPOutputSpell then addon.OnRPOutputSpell(spellID) end
end

local function stop()
    active = false
    if addon.CancelChatProbe then addon.CancelChatProbe() end
    if addon.CancelRPOutput then addon.CancelRPOutput() end
    if frame then
        frame:UnregisterEvent(event)
        frame:SetScript("OnEvent", nil)
    end
end

local function start()
    if active then addon.Notify("Spellprobe: bereits aktiv."); return end
    if type(issecretvalue) ~= "function" or type(CreateFrame) ~= "function" then
        addon.Notify("Spellprobe: sichere Beobachtung nicht verfuegbar (API fehlt).")
        return
    end
    if not frame then frame = CreateFrame("Frame") end
    if type(frame.RegisterEvent) ~= "function" or type(frame.UnregisterEvent) ~= "function"
        or type(frame.SetScript) ~= "function" then
        addon.Notify("Spellprobe: Event-API nicht verfuegbar.")
        return
    end
    -- pcall reports an ordinary registration error, not a bypass of restrictions.
    local ok, result = pcall(frame.RegisterEvent, frame, event)
    if not ok or result == false then
        stop()
        addon.Notify("Spellprobe: Event-Registrierung abgelehnt.")
        return
    end
    clear()
    frame:SetScript("OnEvent", observe)
    active = true
    addon.Notify("Spellprobe: an (nur diese Sitzung, kein RP-Chat).")
end

local function status()
    addon.Notify("Spellprobe: " .. (active and "an" or "aus") ..
        " | Lesbar: " .. accepted .. " | Geschuetzt: " .. protected ..
        " | Ungueltig: " .. invalid .. " | Andere Units: " .. foreign)
    local ids = {}
    for i, id in ipairs(recent) do ids[i] = tostring(id) end
    addon.Notify("Letzte Zauber-IDs (max. 12): " ..
        (#ids > 0 and table.concat(ids, ", ") or "keine"))
end

local function list(unknownOnly)
    local shown=0
    for _,id in ipairs(order) do
        local line,kind=addon.DescribeSpell(id)
        if not unknownOnly or kind=="unknown" or kind=="other_class" then
            addon.Notify(line.." | Anzahl: "..unique[id])
            shown=shown+1
        end
    end
    addon.Notify("Spellprobe: "..shown.." verschiedene IDs angezeigt | Limit: 64 | Weitere Ereignisse: "..overflow)
end

function addon.IsSpellProbeActive() return active end

function addon.HandleSpellProbe(argument)
    local cmd = (argument or ""):lower()
    if cmd == "on" then start()
    elseif cmd == "off" then
        if active then stop() end
        addon.Notify("Spellprobe: aus. Statistik bleibt bis clear oder Neustart lesbar.")
    elseif cmd == "last" then
        if #recent==0 then addon.Notify("Spellprobe: keine Zauber-ID beobachtet.")
        else addon.Notify(addon.DescribeSpell(recent[#recent])) end
    elseif cmd == "dispatch" or cmd == "preview"
        or cmd:match("^dispatch%s+%d+$") or cmd:match("^preview%s+%d+$") then
        local manualID=cmd:match("^%a+%s+(%d+)$")
        local id=manualID and tonumber(manualID) or recent[#recent]
        if not id then addon.Notify("Spellprobe: keine Zauber-ID beobachtet.")
        else addon.DescribeDispatch(id,cmd:sub(1,7)=="preview",manualID~=nil) end
    elseif cmd == "list" then list(false)
    elseif cmd == "unknown" then list(true)
    elseif cmd == "registry" then
        for _,row in ipairs(addon.GetSpellRegistryCounts()) do
            addon.Notify(row.class..": "..row.keys.." Schluessel / "..row.ids.." IDs")
        end
    elseif cmd:match("^resolve%s+%d+$") then
        local id=tonumber(cmd:match("^resolve%s+(%d+)$"))
        addon.Notify(addon.DescribeSpell(id))
    elseif cmd == "clear" then clear(); status()
    elseif cmd == "" or cmd == "status" then status()
    else addon.Notify("Benutzung: /rc spellprobe on|off|status|clear|last|list|unknown|registry|resolve ID|dispatch [ID]|preview [ID]") end
end

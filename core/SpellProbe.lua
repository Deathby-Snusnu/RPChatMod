-- SPDX-License-Identifier: MPL-2.0
-- Opt-in, session-only observation. No casts, chat sends, hooks, timers,
-- target queries, protected-value conversion or automatic RP output.
local _, addon = ...
local event = "UNIT_SPELLCAST_SUCCEEDED"
local active, frame = false, nil
local accepted, protected, invalid, foreign = 0, 0, 0, 0
local recent = {}
local limit = 12

local function clear()
    accepted, protected, invalid, foreign = 0, 0, 0, 0
    recent = {}
end

local function observe(_, receivedEvent, unit, _, spellID)
    if not active or receivedEvent ~= event then return end
    -- Fail closed if the guard is missing. Never inspect a secret unit/ID.
    -- castGUID and all trailing event arguments are intentionally ignored.
    if type(issecretvalue) ~= "function" then return end
    if issecretvalue(unit) then
        protected = protected + 1
        return
    end
    if type(unit) ~= "string" then invalid = invalid + 1; return end
    if unit ~= "player" then foreign = foreign + 1; return end
    if issecretvalue(spellID) then
        protected = protected + 1
        return
    end
    if type(spellID) ~= "number" or spellID ~= spellID
        or spellID <= 0 or spellID == math.huge or spellID % 1 ~= 0 then
        invalid = invalid + 1
        return
    end
    accepted = accepted + 1
    if #recent >= limit then table.remove(recent, 1) end
    recent[#recent + 1] = spellID
end

local function stop()
    active = false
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

function addon.HandleSpellProbe(argument)
    local cmd = (argument or ""):lower()
    if cmd == "on" then start()
    elseif cmd == "off" then
        if active then stop() end
        addon.Notify("Spellprobe: aus. Statistik bleibt bis clear oder Neustart lesbar.")
    elseif cmd == "clear" then clear(); status()
    elseif cmd == "" or cmd == "status" then status()
    else addon.Notify("Benutzung: /rc spellprobe on|off|status|clear") end
end

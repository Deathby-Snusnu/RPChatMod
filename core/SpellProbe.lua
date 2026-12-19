-- SPDX-License-Identifier: MPL-2.0
-- Opt-in, session-only observation. No casts, chat sends, hooks, timers,
-- target queries, protected-value conversion or automatic RP output.
local _, addon = ...
local L = addon.Console.L
local event = "UNIT_SPELLCAST_SUCCEEDED"
local active, frame = false, nil
local accepted, protected, invalid, foreign = 0, 0, 0, 0
local recent = {}
local limit = 12
local unique, order, overflow = {}, {}, 0
local uniqueLimit = 64

local function clear()
    if addon.CancelChatProbe then addon.CancelChatProbe() end
    accepted, protected, invalid, foreign = 0, 0, 0, 0
    recent = {}
    unique, order, overflow = {}, {}, 0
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
    if unique[spellID] then unique[spellID] = unique[spellID] + 1
    elseif #order < uniqueLimit then
        order[#order+1] = spellID
        unique[spellID] = 1
    else overflow = overflow + 1 end
    if addon.OnChatProbeSpell then addon.OnChatProbeSpell() end
end

local function stop()
    active = false
    if addon.CancelChatProbe then addon.CancelChatProbe() end
    if frame then
        frame:UnregisterEvent(event)
        frame:SetScript("OnEvent", nil)
    end
end

local function start()
    if active then addon.Notify(L("Spellprobe: bereits aktiv.", "Spellprobe: already active.", "Spellprobe : déjà actif.")); return end
    if type(issecretvalue) ~= "function" or type(CreateFrame) ~= "function" then
        addon.Notify(L("Spellprobe: sichere Beobachtung nicht verfügbar (API fehlt).", "Spellprobe: safe observation unavailable (missing API).", "Spellprobe : observation sûre indisponible (API absente)."))
        return
    end
    if not frame then frame = CreateFrame("Frame") end
    if type(frame.RegisterEvent) ~= "function" or type(frame.UnregisterEvent) ~= "function"
        or type(frame.SetScript) ~= "function" then
        addon.Notify(L("Spellprobe: Event-API nicht verfügbar.", "Spellprobe: event API unavailable.", "Spellprobe : API d’événements indisponible."))
        return
    end
    -- pcall reports an ordinary registration error, not a bypass of restrictions.
    local ok, result = pcall(frame.RegisterEvent, frame, event)
    if not ok or result == false then
        stop()
        addon.Notify(L("Spellprobe: Event-Registrierung abgelehnt.", "Spellprobe: event registration rejected.", "Spellprobe : inscription à l’événement refusée."))
        return
    end
    clear()
    frame:SetScript("OnEvent", observe)
    active = true
    addon.Notify(L("Spellprobe: an (nur diese Sitzung, kein RP-Chat).", "Spellprobe: on (this session only, no RP chat).", "Spellprobe : actif (session actuelle uniquement, pas de chat RP)."))
end

local function status()
    addon.Notify(L("Spellprobe: ", "Spellprobe: ", "Spellprobe : ") .. (active and L("an", "on", "actif") or L("aus", "off", "inactif")) ..
        L(" | Lesbar: ", " | Readable: ", " | Lisible : ") .. accepted .. L(" | Geschützt: ", " | Protected: ", " | Protégé : ") .. protected ..
        L(" | Ungültig: ", " | Invalid: ", " | Invalide : ") .. invalid .. L(" | Andere Units: ", " | Other units: ", " | Autres unités : ") .. foreign)
    local ids = {}
    for i, id in ipairs(recent) do ids[i] = tostring(id) end
    addon.Notify(L("Letzte Zauber-IDs (max. 12): ", "Recent spell IDs (max. 12): ", "Derniers ID de sorts (max. 12) : ") ..
        (#ids > 0 and table.concat(ids, ", ") or L("keine", "none", "aucun")))
end

local function list(unknownOnly)
    local shown=0
    for _,id in ipairs(order) do
        local line,kind=addon.DescribeSpell(id)
        if not unknownOnly or kind=="unknown" or kind=="other_class" then
            addon.Notify(line..L(" | Anzahl: ", " | Count: ", " | Nombre : ")..unique[id])
            shown=shown+1
        end
    end
    addon.Notify(L("Spellprobe: ", "Spellprobe: ", "Spellprobe : ")..shown..L(" verschiedene IDs angezeigt | Limit: 64 | Weitere Ereignisse: ", " unique IDs shown | Limit: 64 | Further events: ", " ID distincts affichés | Limite : 64 | Autres événements : ")..overflow)
end

function addon.IsSpellProbeActive() return active end

function addon.HandleSpellProbe(argument)
    local cmd = (argument or ""):lower()
    if cmd == "on" then start()
    elseif cmd == "off" then
        if active then stop() end
        addon.Notify(L("Spellprobe: aus. Statistik bleibt bis clear oder Neustart lesbar.", "Spellprobe: off. Statistics remain until clear or restart.", "Spellprobe : inactif. Statistiques conservées jusqu’à clear ou redémarrage."))
    elseif cmd == "last" then
        if #recent==0 then addon.Notify(L("Spellprobe: keine Zauber-ID beobachtet.", "Spellprobe: no spell ID observed.", "Spellprobe : aucun ID de sort observé."))
        else addon.Notify(addon.DescribeSpell(recent[#recent])) end
    elseif cmd == "dispatch" or cmd == "preview"
        or cmd:match("^dispatch%s+%d+$") or cmd:match("^preview%s+%d+$") then
        local manualID=cmd:match("^%a+%s+(%d+)$")
        local id=manualID and tonumber(manualID) or recent[#recent]
        if not id then addon.Notify(L("Spellprobe: keine Zauber-ID beobachtet.", "Spellprobe: no spell ID observed.", "Spellprobe : aucun ID de sort observé."))
        else addon.DescribeDispatch(id,cmd:sub(1,7)=="preview",manualID~=nil) end
    elseif cmd == "list" then list(false)
    elseif cmd == "unknown" then list(true)
    elseif cmd == "registry" then
        for _,row in ipairs(addon.GetSpellRegistryCounts()) do
            addon.Notify(row.class..": "..row.keys..L(" Schlüssel / ", " keys / ", " clés / ")..row.ids.." IDs")
        end
    elseif cmd:match("^resolve%s+%d+$") then
        local id=tonumber(cmd:match("^resolve%s+(%d+)$"))
        addon.Notify(addon.DescribeSpell(id))
    elseif cmd == "clear" then clear(); status()
    elseif cmd == "" or cmd == "status" then status()
    else addon.Notify(L("Benutzung: /rc spellprobe on|off|status|clear|last|list|unknown|registry|resolve ID|dispatch [ID]|preview [ID]", "Usage: /rc spellprobe on|off|status|clear|last|list|unknown|registry|resolve ID|dispatch [ID]|preview [ID]", "Utilisation : /rc spellprobe on|off|status|clear|last|list|unknown|registry|resolve ID|dispatch [ID]|preview [ID]")) end
end

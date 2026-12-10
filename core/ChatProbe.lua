-- SPDX-License-Identifier: MPL-2.0
-- Explicit one-shot diagnostic, not a production RP sender.
local _, addon = ...
local armed, last, lastAttempt
local groupChannels={PARTY=true,RAID=true,INSTANCE_CHAT=true}
local manualChannels={SAY=true,YELL=true,EMOTE=true,PARTY=true,RAID=true,INSTANCE_CHAT=true}
local function read(fn,...)
    if type(issecretvalue)~="function" or type(fn)~="function" then return nil end
    local ok,v=pcall(fn,...)
    if ok and not issecretvalue(v) then return v end
end
local function clock()
    local t=read(GetTime)
    if type(t)=="number" and t>=0 and t<math.huge then return t end
end
local function dungeon()
    if type(issecretvalue)~="function" or type(IsInInstance)~="function" then return false end
    local ok,inside,kind=pcall(IsInInstance)
    if not ok or issecretvalue(inside) or issecretvalue(kind) then return false end
    return inside==true and kind=="party"
end
local function check(channel,automatic)
    if type(C_ChatInfo)~="table" or type(C_ChatInfo.SendChatMessage)~="function" then return "Chat-API fehlt" end
    if read(C_ChatInfo.InChatMessagingLockdown)~=false then return "Chat-Lockdown oder Status unbekannt" end
    if automatic and channel=="SAY" and not dungeon() then return "SAY-Automatik nur in lesbarer Fuenfspielerinstanz" end
    if automatic and channel~="SAY" and not groupChannels[channel] then return "Automatik nur in Gruppenkanälen oder SAY in Dungeon" end
    if automatic and (read(UnitAffectingCombat,"player")~=false or read(InCombatLockdown)~=false) then
        return "Kampf oder Kampfstatus unbekannt"
    end
    if automatic and channel=="SAY" then
        -- Require an agreed dungeon group, not a solo or public-world test.
        local count=read(GetNumGroupMembers)
        if read(IsInGroup)~=true or read(IsInRaid)~=false or type(count)~="number"
            or count<2 or count>5 or count%1~=0 then return "Dungeon-Gruppe nicht eindeutig" end
        return nil,count
    end
    if groupChannels[channel] then
        local party=read(IsInGroup)
        local raid=read(IsInRaid)
        local instance
        if type(LE_PARTY_CATEGORY_INSTANCE)=="number" then instance=read(IsInGroup,LE_PARTY_CATEGORY_INSTANCE) end
        if party~=true or type(raid)~="boolean" or type(instance)~="boolean" then return "Gruppe nicht eindeutig verfuegbar" end
        if channel=="INSTANCE_CHAT" and not instance or channel=="RAID" and (not raid or instance)
            or channel=="PARTY" and (raid or instance) then return "Gewaehlter Gruppenkanal nicht verfuegbar" end
        local count=read(GetNumGroupMembers)
        if type(count)~="number" or count<2 or count>40 or count%1~=0 then return "Gruppengroesse nicht eindeutig" end
        return nil,count
    end
end
local function expire()
    if not armed then return end
    local t=clock()
    if not t or t<armed.start or t>=armed.deadline then
        armed=nil
        last="Abgelaufen oder Uhr nicht verfuegbar; kein Versand"
    end
end
function addon.CancelChatProbe()
    if armed then armed=nil; last="Abgebrochen; kein Versand" end
end
local function send(channel,automatic,expectedCount)
    local reason,count=check(channel,automatic)
    if reason then last=reason.."; kein Versand"; return end
    if expectedCount and expectedCount~=count then last="Gruppengroesse geaendert; kein Versand"; return end
    local t=clock()
    if not t or lastAttempt and (t<lastAttempt or t-lastAttempt<5) then
        last="Uhr oder Testabstand (5s); kein Versand"; return
    end
    lastAttempt=t
    -- Fixed, clearly labelled OOC test; no user, spell, target or secret data.
    -- pcall reports Lua errors only; the client may independently block delivery.
    local message=channel=="EMOTE" and "testet einmalig die RPChatMod-Ausgabe (OOC)." or "[RPChatMod OOC] Einmaliger Chat-Test."
    local ok=pcall(C_ChatInfo.SendChatMessage,message,channel)
    last=(automatic and "Event" or "Manuell").." / "..channel..
        (ok and ": API-Aufruf beendet; Zustellung NICHT bestaetigt" or ": API-Fehler; kein Wiederholungsversuch")
end
function addon.OnChatProbeSpell()
    if not armed then return end
    expire()
    if not armed then return end
    local attempt=armed
    armed=nil -- consume before any API call; never retry or fallback
    send(attempt.channel,true,attempt.count)
end
function addon.HandleChatProbe(argument)
    local cmd=(argument or ""):lower()
    expire()
    if cmd=="" or cmd=="status" then
        addon.Notify("Chatprobe: "..(armed and ("bereit: "..armed.channel) or "aus"))
        addon.Notify("Letzter Test: "..(last or "keiner"))
        return
    elseif cmd=="off" then
        addon.CancelChatProbe()
        addon.Notify("Chatprobe: aus")
        return
    end
    local action,channel=cmd:match("^(%a+)%s+(%a+_?%a*)%s+confirm$")
    channel=channel and channel:upper()
    if (action=="send" or action=="arm") and addon.IsRPOutputActive and addon.IsRPOutputActive() then
        addon.Notify("Chatprobe: zuerst /rc output off"); return
    end
    if action=="send" and manualChannels[channel] then
        addon.CancelChatProbe()
        send(channel,false)
        addon.Notify("Chatprobe: "..last)
        return
    elseif action=="arm" and (groupChannels[channel] or channel=="SAY") then
        if armed then addon.Notify("Chatprobe: bereits bereit; zuerst off"); return end
        if type(addon.IsSpellProbeActive)~="function" or not addon.IsSpellProbeActive() then
            addon.Notify("Chatprobe: zuerst /rc spellprobe on"); return
        end
        local reason,count=check(channel,true)
        local t=clock()
        if reason or not t then addon.Notify("Chatprobe: "..(reason or "Uhr nicht verfuegbar")); return end
        if lastAttempt and (t<lastAttempt or t-lastAttempt<5) then addon.Notify("Chatprobe: Testabstand 5s"); return end
        armed={channel=channel,start=t,deadline=t+15,count=count}
        addon.Notify("Chatprobe: EIN Test in "..channel.." beim naechsten lesbaren eigenen Zauber, 15s, nur ausserhalb Kampf.")
        return
    end
    addon.Notify("Benutzung: /rc chatprobe status|off|send KANAL confirm|arm PARTY/RAID/INSTANCE_CHAT/SAY(Dungeon) confirm")
end

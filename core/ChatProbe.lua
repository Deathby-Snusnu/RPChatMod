-- SPDX-License-Identifier: MPL-2.0
-- Explicit one-shot diagnostic, not a production RP sender.
local _, addon = ...
local L = addon.Console.L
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
local function check(channel,automatic)
    if type(C_ChatInfo)~="table" or type(C_ChatInfo.SendChatMessage)~="function" then return L("Chat-API fehlt", "Chat API unavailable", "API de chat indisponible") end
    if read(C_ChatInfo.InChatMessagingLockdown)~=false then return L("Chat-Lockdown oder Status unbekannt", "Chat lockdown or status unknown", "Chat verrouillé ou état inconnu") end
    if automatic and not groupChannels[channel] then return L("Automatik nur in Gruppenkanälen", "Automatic test only in group channels", "Test automatique réservé aux canaux de groupe") end
    if automatic and (read(UnitAffectingCombat,"player")~=false or read(InCombatLockdown)~=false) then
        return L("Kampf oder Kampfstatus unbekannt", "In combat or combat status unknown", "En combat ou état de combat inconnu")
    end
    if groupChannels[channel] then
        local party=read(IsInGroup)
        local raid=read(IsInRaid)
        local instance
        if type(LE_PARTY_CATEGORY_INSTANCE)=="number" then instance=read(IsInGroup,LE_PARTY_CATEGORY_INSTANCE) end
        if party~=true or type(raid)~="boolean" or type(instance)~="boolean" then return L("Gruppe nicht eindeutig verfügbar", "Group availability uncertain", "Disponibilité du groupe incertaine") end
        if channel=="INSTANCE_CHAT" and not instance or channel=="RAID" and (not raid or instance)
            or channel=="PARTY" and (raid or instance) then return L("Gewählter Gruppenkanal nicht verfügbar", "Selected group channel unavailable", "Canal de groupe choisi indisponible") end
        local count=read(GetNumGroupMembers)
        if type(count)~="number" or count<2 or count>40 or count%1~=0 then return L("Gruppengröße nicht eindeutig", "Group size uncertain", "Taille du groupe incertaine") end
        return nil,count
    end
end
local function expire()
    if not armed then return end
    local t=clock()
    if not t or t<armed.start or t>=armed.deadline then
        armed=nil
        last=L("Abgelaufen oder Uhr nicht verfügbar; kein Versand", "Expired or clock unavailable; nothing sent", "Expiré ou horloge indisponible ; aucun envoi")
    end
end
function addon.CancelChatProbe()
    if armed then armed=nil; last=L("Abgebrochen; kein Versand", "Cancelled; nothing sent", "Annulé ; aucun envoi") end
end
local function send(channel,automatic,expectedCount)
    local reason,count=check(channel,automatic)
    if reason then last=reason..L("; kein Versand", "; nothing sent", " ; aucun envoi"); return end
    if expectedCount and expectedCount~=count then last=L("Gruppengröße geändert; kein Versand", "Group size changed; nothing sent", "Taille du groupe modifiée ; aucun envoi"); return end
    local t=clock()
    if not t or lastAttempt and (t<lastAttempt or t-lastAttempt<5) then
        last=L("Uhr oder Testabstand (5s); kein Versand", "Clock or 5s test interval; nothing sent", "Horloge ou intervalle de 5 s ; aucun envoi"); return
    end
    lastAttempt=t
    -- Fixed, clearly labelled OOC test; no user, spell, target or secret data.
    -- pcall reports Lua errors only; the client may independently block delivery.
    local message=channel=="EMOTE" and "testet einmalig die RPChatMod-Ausgabe (OOC)." or "[RPChatMod OOC] Einmaliger Chat-Test."
    local ok=pcall(C_ChatInfo.SendChatMessage,message,channel)
    last=(automatic and L("Event", "Event", "Événement") or L("Manuell", "Manual", "Manuel")).." / "..channel..
        (ok and L(": API-Aufruf beendet; Zustellung NICHT bestätigt", ": API call completed; delivery NOT confirmed", " : appel API terminé ; livraison NON confirmée") or L(": API-Fehler; kein Wiederholungsversuch", ": API error; no retry", " : erreur API ; aucun nouvel essai"))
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
        addon.Notify(L("Chatprobe: ", "Chatprobe: ", "Chatprobe : ")..(armed and (L("bereit: ", "armed: ", "armé : ")..armed.channel) or L("aus", "off", "inactif")))
        addon.Notify(L("Letzter Test: ", "Last test: ", "Dernier test : ")..(last or L("keiner", "none", "aucun")))
        return
    elseif cmd=="off" then
        addon.CancelChatProbe()
        addon.Notify(L("Chatprobe: aus", "Chatprobe: off", "Chatprobe : inactif"))
        return
    end
    local action,channel=cmd:match("^(%a+)%s+(%a+_?%a*)%s+confirm$")
    channel=channel and channel:upper()
    if action=="send" and manualChannels[channel] then
        addon.CancelChatProbe()
        send(channel,false)
        addon.Notify(L("Chatprobe: ", "Chatprobe: ", "Chatprobe : ")..last)
        return
    elseif action=="arm" and groupChannels[channel] then
        if armed then addon.Notify(L("Chatprobe: bereits bereit; zuerst off", "Chatprobe: already armed; use off first", "Chatprobe : déjà armé ; utilisez off d’abord")); return end
        if type(addon.IsSpellProbeActive)~="function" or not addon.IsSpellProbeActive() then
            addon.Notify(L("Chatprobe: zuerst /rc spellprobe on", "Chatprobe: use /rc spellprobe on first", "Chatprobe : utilisez d’abord /rc spellprobe on")); return
        end
        local reason,count=check(channel,true)
        local t=clock()
        if reason or not t then addon.Notify(L("Chatprobe: ", "Chatprobe: ", "Chatprobe : ")..(reason or L("Uhr nicht verfügbar", "Clock unavailable", "Horloge indisponible"))); return end
        if lastAttempt and (t<lastAttempt or t-lastAttempt<5) then addon.Notify(L("Chatprobe: Testabstand 5s", "Chatprobe: 5s between tests", "Chatprobe : 5 s entre les tests")); return end
        armed={channel=channel,start=t,deadline=t+15,count=count}
        addon.Notify(L("Chatprobe: EIN Test in ", "Chatprobe: ONE test in ", "Chatprobe : UN test dans ")..channel..L(" beim nächsten lesbaren eigenen Zauber, 15s, nur außerhalb Kampf.", " on the next readable player spell, 15s, out of combat only.", " au prochain sort lisible du personnage, 15 s, hors combat uniquement."))
        return
    end
    addon.Notify(L("Benutzung: /rc chatprobe status|off|send KANAL confirm|arm PARTY/RAID/INSTANCE_CHAT confirm", "Usage: /rc chatprobe status|off|send CHANNEL confirm|arm PARTY/RAID/INSTANCE_CHAT confirm", "Utilisation : /rc chatprobe status|off|send CANAL confirm|arm PARTY/RAID/INSTANCE_CHAT confirm"))
end

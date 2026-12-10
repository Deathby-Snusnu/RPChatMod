-- SPDX-License-Identifier: MPL-2.0
-- Opt-in, bounded output experiment. No new events, timers or persistent settings.
local _, addon = ...
local mode,pending,session,lastAttempt,last = "off",nil,nil,nil,"kein Versuch"
local function read(fn,...)
    if type(issecretvalue)~="function" or type(fn)~="function" then return nil,false end
    local ok,v=pcall(fn,...)
    if ok and not issecretvalue(v) then return v,true end
    return nil,false
end
local function clock()
    local t=read(GetTime)
    if type(t)=="number" and t>=0 and t<math.huge then return t end
end
local function stop(reason)
    mode,pending,session="off",nil,nil
    last=reason or "deaktiviert"
end
function addon.CancelRPOutput() stop("deaktiviert") end
function addon.DiscardRPOutputPending() pending=nil end
function addon.IsRPOutputActive() return mode~="off" end
local function safeState()
    if type(C_ChatInfo)~="table" or type(C_ChatInfo.SendChatMessage)~="function"
        or read(C_ChatInfo.InChatMessagingLockdown)~=false then return false end
    -- First experiment is deliberately out of combat even for manual speech.
    return read(UnitAffectingCombat,"player")==false and read(InCombatLockdown)==false
end
local function groupChannel()
    local group=read(IsInGroup)
    local raid=read(IsInRaid)
    local instance
    if type(LE_PARTY_CATEGORY_INSTANCE)=="number" then instance=read(IsInGroup,LE_PARTY_CATEGORY_INSTANCE) end
    if type(group)~="boolean" or type(raid)~="boolean" or type(instance)~="boolean" then return nil,false end
    if instance then return "INSTANCE_CHAT",true end
    if raid then return "RAID",true end
    if group then return "PARTY",true end
    return nil,true
end
local function roster()
    if groupChannel()~="PARTY" then return nil end
    local count=read(GetNumGroupMembers)
    if type(count)~="number" or count<2 or count>5 or count%1~=0 then return nil end
    local ids={}
    for i=1,count-1 do
        local id=read(UnitGUID,"party"..i)
        if type(id)~="string" or id=="" then return nil end
        ids[#ids+1]=id
    end
    table.sort(ids)
    return table.concat(ids,";")
end
local function expire(t)
    if pending and (not t or t<pending.time or t-pending.time>=5) then pending=nil end
    if session and (not t or t<session.start or t-session.start>=300) then stop("PARTY-Freigabe abgelaufen") end
end
local function destination(config,kind)
    if kind=="EMOTE" then return "EMOTE" end
    if config=="SAY" or config=="YELL" or config=="EMOTE" then return config end
    local group,known=groupChannel()
    if not known then return nil end
    if config=="AUTO" then return group or "SAY" end
    if config=="GROUP" then return group end
    if config==group then return group end
end
local function attempt(id,automatic,t)
    if not safeState() then
        if automatic then stop("Lockdown/Kampf/API; PARTY deaktiviert") else last="Lockdown/Kampf/API; kein Versand" end
        return
    end
    if automatic and (not session or roster()~=session.roster) then stop("Gruppe geaendert oder nicht lesbar"); return end
    if lastAttempt and (t<lastAttempt or t-lastAttempt<5) then last="Mindestabstand 5s"; return end
    local resolved=addon.ResolveDispatch(id,true)
    if resolved.status~="ready" then last="Keine bereite Klassen-Zuordnung"; return end
    local module=_G[resolved.addon]
    local db=module.db
    local chance,cooldown=db.textChance,db.cooldown
    if issecretvalue(chance) or issecretvalue(cooldown) or type(chance)~="number"
        or not(chance>=0 and chance<=100) or type(cooldown)~="number"
        or not(cooldown>=0 and cooldown<=3600) then last="Ungueltige Klasseneinstellungen"; return end
    if automatic and cooldown<5 then last="PARTY-Automatik erfordert Klassen-Cooldown >=5s"; return end
    if type(module.StartCooldown)~="function" or read(module.CooldownReady)~=true then last="Klassen-Cooldown"; return end
    if chance==0 or math.random(100)>chance then last="Textchance"; return end
    local result=addon.PreviewSpell(id,true)
    if result.status~="preview" then last="Kein geeigneter zielneutraler Text"; return end
    local config=db.chatChannel
    if issecretvalue(config) or type(config)~="string" then last="Kanal nicht lesbar"; return end
    local channel=destination(config,result.kind)
    if automatic and (channel~="PARTY" or result.kind~="SPEECH") then last="Keine PARTY-Sprache (Emote/Kanal uebersprungen)"; return end
    if not channel then last="Kanal nicht verfuegbar"; return end
    local language
    if channel=="SAY" or channel=="YELL" then
        local ok
        language,ok=read(addon.GetChatLanguageID,channel)
        if not ok or language~=nil and type(language)~="number" then last="Sprache nicht lesbar"; return end
    end
    -- Recheck after text selection; never redirect or retry.
    if not safeState() or automatic and roster()~=session.roster then
        if automatic then stop("Ausgabebedingungen geaendert") else last="Ausgabebedingungen geaendert" end
        return
    end
    -- Reserve shared class cooldown before attempting transport. API errors
    -- consume the slot too: conservative duplicate/spam prevention.
    if not pcall(module.StartCooldown) then last="Cooldown-API-Fehler"; return end
    lastAttempt=t
    if automatic then session.attempts=session.attempts+1 end
    local ok,value=pcall(C_ChatInfo.SendChatMessage,result.text,channel,language)
    if not ok or issecretvalue(value) or value==false then
        stop("Chat-API-Fehler; deaktiviert, kein Retry")
        return
    end
    last=channel..": API-Aufruf beendet; Zustellung nicht bestaetigt"
    if automatic and session.attempts>=10 then stop(last.." | Limit erreicht") end
end
function addon.OnRPOutputSpell(id)
    if mode=="off" then return end
    local t=clock()
    expire(t)
    pending=nil
    if not t or mode=="off" then return end
    if mode=="party" then
        -- Never call diagnostic spell-name APIs from the event.
        local ok=pcall(attempt,id,true,t)
        if not ok then stop("Ausgabe-Fehler; deaktiviert, kein Retry") end
    elseif mode=="manual" then pending={id=id,time=t} end
end
function addon.HandleRPSpeak(argument)
    if argument~="" then addon.Notify("Benutzung: /rc speak"); return end
    local t=clock()
    expire(t)
    if mode~="manual" or not pending then addon.Notify("RPOutput: kein frischer manueller Zauber"); return end
    local item=pending
    pending=nil
    local ok=pcall(attempt,item.id,false,t)
    if not ok then stop("Ausgabe-Fehler; deaktiviert, kein Retry") end
    addon.Notify("RPOutput: "..last)
end
function addon.HandleRPOutput(argument)
    local cmd=(argument or ""):lower()
    local t=clock()
    expire(t)
    if cmd=="" or cmd=="status" then
        addon.Notify("RPOutput: "..mode.." | vorgemerkt: "..(pending and "ja" or "nein")..
            (session and (" | Versuche: "..session.attempts.."/10") or ""))
        addon.Notify("Letzter Status: "..last)
    elseif cmd=="off" then stop(); addon.Notify("RPOutput: aus")
    elseif cmd=="manual" or cmd=="party confirm" then
        if not t or not addon.IsSpellProbeActive or not addon.IsSpellProbeActive() then
            addon.Notify("RPOutput: zuerst /rc spellprobe on"); return
        end
        local fingerprint
        if cmd=="party confirm" then
            fingerprint=roster()
            if not safeState() or not fingerprint then addon.Notify("RPOutput: stabile lesbare PARTY ausserhalb Kampf erforderlich"); return end
        end
        if addon.CancelChatProbe then addon.CancelChatProbe() end
        stop()
        if fingerprint then
            mode="party"; session={start=t,roster=fingerprint,attempts=0}
            addon.Notify("RPOutput: PARTY fuer 5 Minuten/max. 10 Versuche. Klassenkanal PARTY/AUTO, Cooldown >=5s. Alte RP-Makros nicht parallel nutzen.")
        else
            mode="manual"
            addon.Notify("RPOutput: manuell. Naechsten Zauber wirken, /rc speak innerhalb 5s.")
        end
    else addon.Notify("Benutzung: /rc output off|status|manual|party confirm") end
end

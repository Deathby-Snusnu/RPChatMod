-- SPDX-License-Identifier: MPL-2.0
local function loadModule(path,e,a)
    local chunk
    if setfenv then chunk=assert(loadfile(path)); setfenv(chunk,e)
    else chunk=assert(loadfile(path,"t",e)) end
    chunk("RPChatMod",a)
end
local s={t=100,group=false,combat=false,locked=false,sends={},notices={},guid="member1",cooldown=0}
local e=setmetatable({},{__index=_G}); e._G=e
local secret={}
e.issecretvalue=function(v) return rawequal(v,secret) end
e.GetTime=function() return s.t end
e.IsInGroup=function(cat) return not cat and s.group or false end
e.IsInRaid=function() return false end
e.LE_PARTY_CATEGORY_INSTANCE=2
e.GetNumGroupMembers=function() return 2 end
e.UnitGUID=function(unit) assert(unit=="party1"); return s.guid end
e.UnitAffectingCombat=function() return s.combat end
e.InCombatLockdown=function() return s.combat end
e.UnitClass=function() return "Mage","MAGE" end
e.UnitRace=function(unit) assert(unit=="player"); return "Gnome","Gnome" end
e.C_Spell={GetSpellName=function() error("name API must not be used by output") end}
e.UnitName=function() error("target lookup") end
e.math=setmetatable({random=function() return 1 end},{__index=math})
e.C_ChatInfo={InChatMessagingLockdown=function() return s.locked end,
    SendChatMessage=function(line,channel,lang)
        s.sends[#s.sends+1]={line,channel,lang}
        if s.fail then error("chat failure") end
    end}
e.CreateFrame=function()
    return {RegisterEvent=function(_,ev) assert(ev=="UNIT_SPELLCAST_SUCCEEDED") end,
        UnregisterEvent=function() end,SetScript=function(_,_,fn) s.cb=fn end}
end
local app={ready=true,db={},Notify=function(msg) s.notices[#s.notices+1]=msg end,
    GetChatLanguageID=function() return 13 end}
local mage={ready=true,db={outputLanguage="deDE",textChance=100,cooldown=10,chatChannel="AUTO",
    racialTextChance=0,personalTexts={FIREBALL={"Feuer!"}}},
    CooldownReady=function() return s.t>=s.cooldown end,
    StartCooldown=function() s.cooldown=s.t+10 end}
e.MagierRP=mage
for _,p in ipairs({"SpellRegistry","SpellResolver","RPDispatcher","ChatProbe","RPOutputController","SpellProbe","Commands"}) do loadModule("core/"..p..".lua",e,app) end
local function cmd(c) app.HandleCommand(c) end
local function cast(id,unit) s.cb(nil,"UNIT_SPELLCAST_SUCCEEDED",unit or "player",secret,id) end
cmd("spellprobe on"); cast(133); cmd("speak"); assert(#s.sends==0)
cmd("output manual"); cmd("speak"); assert(#s.sends==0)
cast(133); assert(#s.sends==0); cmd("speak"); cmd("speak")
assert(#s.sends==1 and s.sends[1][1]=="Feuer!" and s.sends[1][2]=="SAY" and s.sends[1][3]==13)
s.t=106; cast(133); cmd("speak"); assert(#s.sends==1)
s.t=111; cast(133); s.t=116; cmd("speak"); assert(#s.sends==1)
cast(133); cast(999999); cmd("speak"); assert(#s.sends==1)
cast(133); cast(secret); cmd("speak"); assert(#s.sends==1,"secret spell invalidates pending")
cast(133); cast(133,secret); cmd("speak"); assert(#s.sends==1,"secret unit invalidates pending")
cast(133); cast(0); cmd("speak"); assert(#s.sends==1,"invalid ID invalidates pending")
cast(133); cmd("spellprobe clear"); cmd("speak"); assert(#s.sends==1)
cmd("output manual"); mage.db.personalTexts.FIREBALL={"*winkt.*"}
cast(133); cmd("speak"); assert(#s.sends==2 and s.sends[2][2]=="EMOTE")
s.t=130; cmd("output party confirm"); cast(133); assert(#s.sends==2)
s.group=true; cmd("output party confirm"); cast(133); assert(#s.sends==2) -- emote never auto
mage.db.personalTexts.FIREBALL={"Feuer!"}
cast(133); assert(#s.sends==3 and s.sends[3][2]=="PARTY" and s.sends[3][3]==nil)
cast(133); cmd("speak"); assert(#s.sends==3)
s.t=141; mage.db.textChance=0; cast(133); assert(#s.sends==3)
mage.db.textChance=100; mage.db.chatChannel="SAY"; cast(133); assert(#s.sends==3)
mage.db.chatChannel="AUTO"; s.combat=true; cast(133); s.combat=false; cast(133); assert(#s.sends==3)
cmd("output party confirm"); s.guid="different"; cast(133); assert(#s.sends==3)
cmd("output party confirm"); s.locked=true; cast(133); s.locked=false; cast(133); assert(#s.sends==3)
cmd("output party confirm"); s.t=441; cast(133); assert(#s.sends==3)
cmd("output party confirm"); for i=1,10 do s.t=s.t+11; cast(133) end
assert(#s.sends==13); s.t=s.t+11; cast(133); assert(#s.sends==13)
cmd("output party confirm"); s.fail=true; cast(133); s.fail=false; s.t=s.t+11; cast(133); assert(#s.sends==14)
cmd("output party confirm"); cmd("spellprobe off"); cmd("spellprobe on"); cast(133); assert(#s.sends==14)
cmd("output manual"); cast(133); cmd("output off"); cmd("speak"); assert(#s.sends==14)
print("RPOutputController manual and bounded PARTY contracts passed")

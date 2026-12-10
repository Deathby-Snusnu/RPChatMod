-- SPDX-License-Identifier: MPL-2.0
local function loadModule(path,env,addon)
    local chunk
    if setfenv then chunk=assert(loadfile(path)); setfenv(chunk,env)
    else chunk=assert(loadfile(path,"t",env)) end
    chunk("RPChatMod",addon)
end
local function client()
    local s={now=100,sends={},notices={},party=false,raid=false,instance=false,
        combat=false,locked=false,count=2}
    local secret={}
    local e=setmetatable({},{__index=_G}); e._G=e
    e.issecretvalue=function(v) return rawequal(v,secret) end
    e.GetTime=function() return s.now end
    e.IsInGroup=function(category) if category then return s.instance end return s.party end
    e.IsInRaid=function() return s.raid end
    e.LE_PARTY_CATEGORY_INSTANCE=2
    e.GetNumGroupMembers=function() return s.count end
    e.UnitAffectingCombat=function() return s.combat end
    e.InCombatLockdown=function() return s.combat end
    e.C_ChatInfo={InChatMessagingLockdown=function() return s.locked end,
        SendChatMessage=function(line,channel)
            s.sends[#s.sends+1]={line,channel}
            if s.fail then error("client error") end
        end}
    e.CreateFrame=function()
        return {RegisterEvent=function(_,event) assert(event=="UNIT_SPELLCAST_SUCCEEDED") end,
            UnregisterEvent=function() end,SetScript=function(_,_,fn) s.callback=fn end}
    end
    local a={ready=true,db={},Notify=function(msg) s.notices[#s.notices+1]=msg end}
    for _,p in ipairs({"ChatProbe","SpellProbe","Commands"}) do loadModule("core/"..p..".lua",e,a) end
    function s.cmd(cmd)
        s.notices={}
        a.HandleCommand(cmd)
        assert(#s.notices>0)
        return table.concat(s.notices,"\n")
    end
    function s.cast(unit,id) if s.callback then s.callback(nil,"UNIT_SPELLCAST_SUCCEEDED",unit,secret,id) end end
    s.env,s.secret=e,secret
    return s
end
local s=client()
assert(s.cmd("chatprobe status"):find("aus",1,true))
assert(s.cmd("chatprobe arm PARTY confirm"):find("spellprobe on",1,true))
s.cmd("spellprobe on")
s.cast("player",133)
assert(#s.sends==0)
s.cmd("chatprobe arm SAY confirm")
s.cmd("chatprobe send SAY")
s.cast("player",133)
assert(#s.sends==0)
assert(s.cmd("chatprobe send SAY confirm"):find("NICHT bestaetigt",1,true))
assert(#s.sends==1 and s.sends[1][2]=="SAY")
s.now=106
s.cmd("chatprobe send EMOTE confirm")
assert(#s.sends==2 and s.sends[2][2]=="EMOTE")
s.now=112
s.cmd("chatprobe arm PARTY confirm")
s.cast("player",133)
assert(#s.sends==2)
s.party=true
s.cmd("chatprobe arm PARTY confirm")
s.cast("pet",133); s.cast("player",s.secret)
assert(#s.sends==2)
s.cast("player",133); s.cast("player",133)
assert(#s.sends==3 and s.sends[3][2]=="PARTY")
assert(s.cmd("chatprobe status"):find("Event / PARTY",1,true))
s.now=118
s.cmd("chatprobe arm PARTY confirm")
s.now=133
s.cast("player",133)
assert(#s.sends==3)
s.cmd("chatprobe arm PARTY confirm")
s.combat=true; s.cast("player",133); s.combat=false
assert(#s.sends==3)
s.cmd("chatprobe arm PARTY confirm")
s.locked=true; s.cast("player",133); s.locked=false
assert(#s.sends==3)
s.cmd("chatprobe arm PARTY confirm")
s.count=3; s.cast("player",133); s.count=2
assert(#s.sends==3)
s.cmd("chatprobe arm PARTY confirm")
s.party=false; s.cast("player",133); s.party=true
assert(#s.sends==3)
s.cmd("chatprobe arm PARTY confirm")
s.cmd("spellprobe clear"); s.cast("player",133)
assert(#s.sends==3)
s.cmd("chatprobe arm PARTY confirm")
s.cmd("spellprobe off"); s.cmd("spellprobe on"); s.cast("player",133)
assert(#s.sends==3)
s.raid=true
s.cmd("chatprobe arm RAID confirm")
s.fail=true; s.cast("player",133); s.cast("player",133); s.fail=false
assert(#s.sends==4 and s.sends[4][2]=="RAID")
assert(s.cmd("chatprobe status"):find("API-Fehler",1,true))
s.now=139; s.instance=true
s.cmd("chatprobe arm INSTANCE_CHAT confirm")
s.cast("player",133)
assert(#s.sends==5 and s.sends[5][2]=="INSTANCE_CHAT")
s.now=145
s.locked=s.secret
s.cmd("chatprobe send SAY confirm")
assert(#s.sends==5)
s.locked=false
s.env.C_ChatInfo.InChatMessagingLockdown=nil
s.cmd("chatprobe send SAY confirm")
assert(#s.sends==5)
-- Event SAY: explicit one-shot inside five-player dungeon only.
local d=client()
d.party=true
d.env.IsInInstance=function() return d.inside,d.kind end
d.cmd("spellprobe on")
d.inside=false; d.kind="none"
assert(d.cmd("chatprobe arm SAY confirm"):find("Fuenfspielerinstanz",1,true))
d.cast("player",133)
assert(#d.sends==0)
d.inside=true; d.kind="raid"
d.cmd("chatprobe arm SAY confirm"); d.cast("player",133)
assert(#d.sends==0)
d.kind=d.secret
d.cmd("chatprobe arm SAY confirm"); d.cast("player",133)
assert(#d.sends==0)
d.kind="party"
d.cmd("chatprobe arm SAY confirm")
d.inside=false; d.cast("player",133)
d.inside=true; d.cast("player",133)
assert(#d.sends==0,"leaving dungeon consumes attempt without sending")
d.cmd("chatprobe arm SAY confirm"); d.combat=true
d.cast("player",133); d.combat=false
assert(#d.sends==0)
d.cmd("chatprobe arm SAY confirm"); d.locked=true
d.cast("player",133); d.locked=false
assert(#d.sends==0)
d.cmd("chatprobe arm SAY confirm"); d.count=3
d.cast("player",133); d.count=2
assert(#d.sends==0)
d.cmd("chatprobe arm SAY confirm"); d.now=115
d.cast("player",133)
assert(#d.sends==0)
d.cmd("chatprobe arm SAY confirm")
d.cast("pet",133); d.cast("player",d.secret)
assert(#d.sends==0)
d.cast("player",133); d.cast("player",133)
assert(#d.sends==1 and d.sends[1][2]=="SAY")
assert(d.cmd("chatprobe status"):find("Event / SAY",1,true))
d.now=121; d.env.IsInInstance=nil
d.cmd("chatprobe arm SAY confirm"); d.cast("player",133)
assert(#d.sends==1)
print("ChatProbe one-shot and channel guards passed")

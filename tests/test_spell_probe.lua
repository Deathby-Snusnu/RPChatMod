-- SPDX-License-Identifier: MPL-2.0
-- Actual probe and slash dispatch; no WoW client or chat transport.
local function loadModule(path, env, addon)
    local chunk
    if setfenv then
        chunk=assert(loadfile(path))
        setfenv(chunk,env)
    else
        chunk=assert(loadfile(path,"t",env))
    end
    chunk("RPChatMod",addon)
end
local function newClient(locale)
    local state={messages={},frames=0,register=0,unregister=0,forbidden=0}
    local secret=setmetatable({},{
        __tostring=function() error("secret tostring") end,
        __index=function() error("secret indexing") end,
        __eq=function() error("secret comparison") end,
    })
    local env=setmetatable({}, {__index=_G})
    env._G=env
    env.GetLocale=function() return locale or "deDE" end
    env.issecretvalue=function(v) return rawequal(v,secret) end
    local function forbidden()
        state.forbidden=state.forbidden+1
        error("forbidden chat, emote or timer")
    end
    env.C_ChatInfo={SendChatMessage=forbidden,SendAddonMessage=forbidden}
    env.SendChatMessage=forbidden
    env.DoEmote=forbidden
    env.C_Timer={After=forbidden}
    env.CreateFrame=function()
        state.frames=state.frames+1
        return {
            RegisterEvent=function(_,ev)
                assert(ev=="UNIT_SPELLCAST_SUCCEEDED")
                state.register=state.register+1
                if state.reject then error("event unavailable") end
                state.registered=true
            end,
            UnregisterEvent=function(_,ev)
                assert(ev=="UNIT_SPELLCAST_SUCCEEDED")
                state.unregister=state.unregister+1
                state.registered=false
            end,
            SetScript=function(_,kind,fn)
                assert(kind=="OnEvent")
                state.callback=fn
            end,
        }
    end
    local addon={ready=true,db={spellProbeEnabled=true},
        Notify=function(s) state.messages[#state.messages+1]=s end,
        DoEmote=forbidden,TryText=forbidden,SendText=forbidden}
    loadModule("core/Console.lua",env,addon)
    loadModule("core/SpellRegistry.lua",env,addon)
    loadModule("core/SpellResolver.lua",env,addon)
    loadModule("core/RPDispatcher.lua",env,addon)
    loadModule("core/SpellProbe.lua",env,addon)
    loadModule("core/Commands.lua",env,addon)
    function state.command(s)
        state.messages={}
        addon.HandleCommand("spellprobe "..s)
        assert(#state.messages>0)
        return table.concat(state.messages,"\n")
    end
    function state.cast(unit,id)
        assert(state.callback)
        state.callback(nil,"UNIT_SPELLCAST_SUCCEEDED",unit,secret,id,secret)
    end
    env.UnitClass=function() return "Mage","MAGE" end
    env.C_Spell={GetSpellName=function(id)
        state.nameCalls=(state.nameCalls or 0)+1
        if id==133 then return "Feuerball" end
        if id==999 then return secret end
        if id==998 then error("API restricted") end
        return nil
    end}
    state.env,state.secret,state.addon=env,secret,addon
    return state
end
local s=newClient()
assert(s.frames==0 and s.register==0,"no default registration even with stale DB flag")
assert(s.command("status"):find("aus",1,true))
assert(s.frames==0)
s.addon.ready=false
assert(s.command("on"):find("PLAYER_LOGIN",1,true))
assert(s.frames==0)
s.addon.ready=true
s.command("on")
assert(s.frames==1 and s.register==1 and s.registered)
s.command("on")
assert(s.register==1,"idempotent start")
local messagesBefore=#s.messages
s.cast("player",133)
s.cast("player",s.secret)
s.cast(s.secret,133)
s.cast("target",133)
s.cast("player",nil)
s.cast("player",-1)
s.cast("player",1.5)
s.cast("player",math.huge)
s.cast("player",0/0)
s.cast("player","133")
assert(#s.messages==messagesBefore,"no local or public output from events")
assert(s.nameCalls==nil,"no client name lookups from event")
assert(s.command("last"):find("MagierRP:FIREBALL",1,true))
assert(s.command("last"):find("Feuerball",1,true))
assert(s.command("last"):find("Rang 1",1,true))
assert(s.command("resolve 143"):find("MagierRP:FIREBALL",1,true))
assert(s.command("resolve 143"):find("Rang 2",1,true))
assert(s.command("resolve 635"):find("Andere/unklare Klasse: PALADIN",1,true))
assert(s.command("resolve 7731"):find("Beruf/Aktivität: FISHING",1,true))
assert(s.command("resolve 999"):find("Name nicht verfügbar",1,true))
assert(s.command("resolve 998"):find("Nicht zugeordnet",1,true))
assert(s.command("registry"):find("PRIEST:",1,true))
local out=s.command("status")
assert(out:find("Lesbar: 1",1,true))
assert(out:find("Geschützt: 2",1,true))
assert(out:find("Ungültig: 6",1,true))
assert(out:find("Andere Units: 1",1,true))
assert(out:find("max. 12): 133",1,true))
for i=1,14 do s.cast("player",2000+i) end
out=s.command("status")
assert(out:find("Lesbar: 15",1,true))
assert(out:find("max. 12): 2003, 2004",1,true))
assert(not out:find("2002",1,true))
local stale=s.callback
s.command("off")
assert(not s.registered and s.callback==nil and s.unregister==1)
stale(nil,"UNIT_SPELLCAST_SUCCEEDED","player",s.secret,999)
assert(s.command("status"):find("Lesbar: 15",1,true))
s.command("off")
assert(s.unregister==1)
assert(s.command("clear"):find("Lesbar: 0",1,true))
assert(s.command("status"):find("keine",1,true))
s.command("on")
assert(s.register==2 and s.frames==1)
s.cast("player",17)
assert(s.command("status"):find("Lesbar: 1",1,true))
s.command("off")
assert(s.forbidden==0)
local noAPI=newClient()
noAPI.env.issecretvalue=false
assert(noAPI.command("on"):find("API fehlt",1,true))
assert(noAPI.frames==0 and noAPI.register==0)
local denied=newClient()
denied.reject=true
assert(denied.command("on"):find("abgelehnt",1,true))
assert(not denied.registered and denied.callback==nil)
assert(denied.command("status"):find("aus",1,true))
assert(denied.forbidden==0 and noAPI.forbidden==0)
local history=newClient()
history.command("on")
history.cast("player",1460)
history.cast("player",1460)
history.cast("player",2580)
history.cast("player",999)
assert(history.command("list"):find("MagierRP:ARCANE_INTELLECT | Anzahl: 2",1,true))
assert(history.command("list"):find("Beruf/Aktivität: FIND_MINERALS",1,true))
local unknown=history.command("unknown")
assert(unknown:find("999",1,true) and not unknown:find("1460",1,true) and not unknown:find("2580",1,true))
for i=1,70 do history.cast("player",900000+i) end
assert(history.command("list"):find("Limit: 64 | Weitere Ereignisse: 9",1,true))
history.command("off")
assert(history.command("unknown"):find("999",1,true))
history.command("clear")
assert(history.command("list"):find("0 verschiedene IDs",1,true))
assert(history.forbidden==0)
-- No secret conversion even when the name table/field itself is protected.
local a=history.addon
history.env.C_Spell={GetSpellInfo=function() return history.secret end}
assert(a.ResolveSpell(133).key=="FIREBALL" and a.ResolveSpell(133).name==nil)
history.env.C_Spell={GetSpellInfo=function() return {name=history.secret} end}
assert(a.ResolveSpell(133).name==nil)
assert(a.ResolveSpell(history.secret).status=="invalid")
history.env.UnitClass=function() return "Mage",history.secret end
assert(a.ResolveSpell(133).status=="other_class")
history.env.issecretvalue=false
assert(a.ResolveSpell(133).status=="invalid")
-- Reproduce the maintainer's live warlock sample. Racial/profession entries
-- are classification metadata only and never provide class routing keys.
local live=newClient()
live.env.UnitClass=function() return "Warlock","WARLOCK" end
live.env.C_Spell={GetSpellName=function(id)
    return ({[1454]="Aderlass",[697]="Leerwandler beschwören",[755]="Lebenslinie",
        [2383]="Kräutersuche",[20589]="Entfesselungskünstler"})[id]
end}
live.command("on")
for _,id in ipairs({1454,1454,697,755,2383,20589}) do live.cast("player",id) end
local listing=live.command("list")
assert(listing:find("HexerRP:LIFE_TAP | Anzahl: 2",1,true))
assert(listing:find("HexerRP:SUMMON_VOIDWALKER",1,true))
assert(listing:find("Rang 1 | HexerRP:LIFE_FUNNEL",1,true))
assert(listing:find("Beruf/Aktivität: FIND_HERBS",1,true))
assert(listing:find("Volksfähigkeit: ESCAPE_ARTIST",1,true))
assert(live.command("unknown"):find("0 verschiedene IDs",1,true))
for rank,id in ipairs({755,3698,3699,3700,11693,11694,11695}) do
    local r=live.addon.ResolveSpell(id)
    assert(r.status=="mapped" and r.addon=="HexerRP" and r.key=="LIFE_FUNNEL" and r.rank==rank)
end
for _,id in ipairs({2383,20589}) do
    local r=live.addon.ResolveSpell(id)
    assert(r.addon==nil and r.key==nil)
end
live.env.UnitClass=function() return "Mage","MAGE" end
assert(live.addon.ResolveSpell(697).status=="other_class")
assert(live.addon.ResolveSpell(755).status=="other_class")
assert(live.addon.ResolveSpell(20589).status=="racial")
live.command("off")
assert(live.forbidden==0)
-- Dispatcher: actual slash commands; class action APIs fail if called.
local d=newClient()
local function forbiddenAction() error("dispatcher invoked class action or target API") end
d.env.UnitName=forbiddenAction
d.env.UnitExists=forbiddenAction
d.env.UnitCanAttack=forbiddenAction
d.env.UnitCanAssist=forbiddenAction
d.env.UnitRace=function(unit) assert(unit=="player"); return "Gnom","Gnome" end
d.env.math=setmetatable({random=function() return 1 end},{__index=math})
assert(d.command("dispatch"):find("keine Zauber-ID",1,true))
assert(d.command("dispatch 133"):find("nicht geladen",1,true))
assert(d.command("dispatch 133"):find("Manuelle ID",1,true))
local m={ready=false,db={outputLanguage="enUS",musicEnabled=true,musicChance=100,
    racialTextChance=100,textChance=0,personalTexts={FIREBALL={ziel={"Wrong %s"},gruppe={"*adjusts goggles.*"}}}},
    TryText=forbiddenAction,BuildText=forbiddenAction,SendText=forbiddenAction,
    StartCooldown=forbiddenAction,FlushPendingAmbient=forbiddenAction,CooldownReady=forbiddenAction,
    ChooseMusicText=forbiddenAction,
    localeData={enUS={texts={FIREBALL={gruppe={"Standard"}}},racial={GNOME={FIREBALL={"Racial"}}}},
        deDE={texts={FIREBALL={gruppe={"Fallback"}}}}},
    musicRP={enUS={FIREBALL={"Music"}}}}
d.env.MagierRP=m
assert(d.command("dispatch 133"):find("noch nicht bereit",1,true))
m.ready=true
d.command("on")
d.cast("player",133)
assert(d.command("dispatch"):find("MagierRP:FIREBALL | Klassen-Addon bereit",1,true))
assert(d.command("preview"):find("Vorschau [EMOTE]: adjusts goggles.",1,true))
assert(d.command("preview"):find("personal",1,true))
assert(m.db.textChance==0 and m.db.personalTexts.FIREBALL.gruppe[1]=="*adjusts goggles.*")
m.db.personalTextsByLocale={enUS={FIREBALL={"Personal English"}},deDE={FIREBALL={"Personal German"}}}
assert(d.command("preview"):find("Personal English",1,true))
m.db.personalTextsByLocale.enUS.FIREBALL={"%s"}
assert(d.command("preview"):find("adjusts goggles.",1,true))
m.db.personalTextsByLocale=nil

m.db.personalTexts.FIREBALL={ziel={"Wrong target"}}
assert(d.command("preview"):find("Vorschau [SPEECH]: Music",1,true))
m.db.musicEnabled=false
assert(d.command("preview"):find("Vorschau [SPEECH]: Racial",1,true))
m.db.racialTextChance=0
assert(d.command("preview"):find("Vorschau [SPEECH]: Standard",1,true))
m.localeData.enUS.texts.FIREBALL.gruppe={"%s","%p","%d","|Hbad","/say bad","*broken",
    string.rep("x",256),"\n",d.secret}
assert(d.command("preview"):find("Vorschau [SPEECH]: Fallback",1,true))
m.localeData.deDE.texts.FIREBALL.gruppe={"%p"}
assert(d.command("preview"):find("Kein geeigneter zielneutraler Text",1,true))
m.db.personalTexts.FIREBALL={"100%% warm!"}
assert(d.command("preview"):find("100% warm!",1,true))
d.cast("player",2383)
assert(d.command("preview"):find("Berufsaktivität",1,true))
d.cast("player",20589)
assert(d.command("preview"):find("Volksfähigkeit",1,true))
d.cast("player",635)
assert(d.command("preview"):find("Andere/unklare Klasse",1,true))
d.cast("player",999)
assert(d.command("preview"):find("Nicht zugeordnet",1,true))
d.command("off")
assert(d.command("preview"):find("Nicht zugeordnet",1,true))
d.command("clear")
assert(d.command("preview"):find("keine Zauber-ID",1,true))
assert(d.forbidden==0)
assert(d.addon.ResolveDispatch(d.secret).status=="invalid")

d.env.UnitClass=function() return "Paladin","PALADIN" end
d.env.PaladinRP={ready=true,db={outputLanguage="enUS",racialTextChance=0},
    TryText=forbiddenAction,BuildText=forbiddenAction,SendText=forbiddenAction,
    StartCooldown=forbiddenAction,FlushPendingAmbient=forbiddenAction,CooldownReady=forbiddenAction,
    ChooseMusicText=forbiddenAction,
    localeData={enUS={Blessings={MIGHT={ziel={"Wrong %s"},gruppe={"Normal blessing"}}},
        GreaterBlessings={MIGHT={ziel={"Wrong %s"},gruppe={"Greater blessing"}}}}}}
local normal=d.command("preview 19740")
assert(normal:find("PaladinRP:MIGHT | standard / enUS",1,true))
assert(normal:find("Vorschau [SPEECH]: Normal blessing",1,true))
local greater=d.command("preview 25782")
assert(greater:find("PaladinRP:GREATER_MIGHT | standard / enUS",1,true))
assert(greater:find("Vorschau [SPEECH]: Greater blessing",1,true))
assert(d.forbidden==0)
-- Reproduce the live Knisterix report: 5697 is now routed and previewed.
local breath=newClient()
breath.env.UnitClass=function() return "Warlock","WARLOCK" end
breath.env.HexerRP={ready=true,db={outputLanguage="deDE",racialTextChance=0},
    TryText=forbiddenAction,BuildText=forbiddenAction,SendText=forbiddenAction,
    StartCooldown=forbiddenAction,FlushPendingAmbient=forbiddenAction,
    localeData={deDE={texts={UNENDING_BREATH={gruppe={"Atmen ist erstaunlich optional."}}}}}}
breath.command("on")
breath.cast("player",5697)
assert(breath.command("dispatch"):find("HexerRP:UNENDING_BREATH | Klassen-Addon bereit",1,true))
assert(breath.command("preview"):find("Vorschau [SPEECH]: Atmen ist erstaunlich optional.",1,true))
assert(breath.command("unknown"):find("0 verschiedene IDs",1,true))
breath.env.UnitClass=function() return "Mage","MAGE" end
assert(breath.addon.ResolveDispatch(5697).status=="other_class")
breath.command("off")
assert(breath.forbidden==0)
-- Catalog wave 1: representative ranks and class isolation.
local coverage=newClient()
local a=coverage.addon
coverage.env.UnitClass=function() return "Paladin","PALADIN" end
for _,case in ipairs({{26573,"CONSECRATION",1},{20924,"CONSECRATION",5},{10314,"EXORCISM",6},
    {19750,"FLASH_OF_LIGHT",1},{19943,"FLASH_OF_LIGHT",6},{679,"HOLY_STRIKE",1},
    {10333,"HOLY_STRIKE",8},{1311015,"TEMPLARS_BULWARK"},{20165,"LIGHT",1},
    {1310911,"LIGHT_WATCH",1}}) do
    local r=a.ResolveSpell(case[1])
    assert(r.status=="mapped" and r.addon=="PaladinRP" and r.key==case[2] and r.rank==case[3])
end
coverage.env.UnitClass=function() return "Hunter","HUNTER" end
for _,case in ipairs({{1515,"TAME_BEAST"},{883,"CALL_PET"},{13544,"MEND_PET",7},
    {2643,"MULTI_SHOT"},{1242634,"COUNTERATTACK",2},{1293527,"SUMMON_HAWK",4},
    {1317257,"STRIDER_KICK",1},{1299332,"LACERATE",4},{19879,"TRACK_DRAGONKIN"}}) do
    local r=a.ResolveSpell(case[1])
    assert(r.status=="mapped" and r.addon=="JaegerRP" and r.key==case[2] and r.rank==case[3])
end
assert(a.ResolveSpell(26573).status=="other_class")
assert(a.ResolveSpell(17253).status=="unknown","pet Bite must not map to player action")
assert(coverage.forbidden==0)
-- Catalog wave 2: mage variants and warlock player routing, never pet actions.
coverage.env.UnitClass=function() return "Mage","MAGE" end
for _,case in ipairs({{118,"POLYMORPH",1},{12826,"POLYMORPH",4},
    {28272,"POLYMORPH_PIG"},{28271,"POLYMORPH_TURTLE"},{28270,"POLYMORPH_COW"},
    {1326079,"ARCANE_WRATH",1},{1326080,"ARCANE_WRATH",2},
    {1326081,"ARCANE_WRATH",3},{1326082,"ARCANE_WRATH",4},
    {1296017,"COMPREHEND_SCROLL"},{468766,"CONJURE_WATER",8}}) do
    local r=a.ResolveSpell(case[1])
    assert(r.status=="mapped" and r.addon=="MagierRP" and r.key==case[2] and r.rank==case[3])
end
-- Removed spells, unclear learning paths, and internal item-processing IDs stay unmapped.
for _,id in ipairs({1326053,1326054,1326055,14105,24530,1310030,2855,1263296}) do
    assert(a.ResolveSpell(id).status=="unknown", "unverified mage action must remain unmapped: "..id)
end
coverage.env.UnitClass=function() return "Warlock","WARLOCK" end
for _,case in ipairs({{980,"OMEN_AGONY",1},{11713,"OMEN_AGONY",6},
    {603,"CURSE_DOOM"},{1225228,"BANE_OF_HAVOC"},{18932,"CONFLAGRATE",6},
    {1311680,"CURSE_ELEMENTS",4},{688,"SUMMON_IMP"},{712,"SUMMON_SUCCUBUS"},
    {691,"SUMMON_FELHUNTER"},{1122,"SUMMON_INFERNAL"},{1316697,"WRACK",1},
    {1098,"ENSLAVE_DEMON",1},{11726,"ENSLAVE_DEMON",3},{698,"RITUAL_SUMMONING"},
    {687,"DEMON_SKIN",1},{696,"DEMON_SKIN",2},{18288,"AMPLIFY_CURSE"}}) do
    local r=a.ResolveSpell(case[1])
    assert(r.status=="mapped" and r.addon=="HexerRP" and r.key==case[2] and r.rank==case[3])
end
for _,id in ipairs({3110,19244,7812,6358,713}) do
    assert(a.ResolveSpell(id).status=="unknown","pet or unresolved ID must remain unmapped")
end
assert(a.ResolveSpell(28272).status=="other_class")
coverage.env.UnitClass=function() return "Mage","MAGE" end
for _,id in ipairs({687,696,18288}) do assert(a.ResolveSpell(id).status=="other_class") end
coverage.env.UnitClass=function() return "Warlock","WARLOCK" end
local counts={}
for _,row in ipairs(a.GetSpellRegistryCounts()) do counts[row.class]=row end
assert(counts.MAGE.keys==61 and counts.MAGE.ids==198)
assert(counts.WARLOCK.keys==52 and counts.WARLOCK.ids==170)
assert(coverage.forbidden==0)
-- Catalog wave 3: druid ranks, forms, and conservative mapping of changed rank lists.
coverage.env.UnitClass=function() return "Druid","DRUID" end
for _,case in ipairs({{5487,"BEAR"},{9634,"BEAR"},{768,"CAT"},{783,"TRAVEL"},
    {339,"ROOTS",1},{9853,"ROOTS",6},{16689,"NATURES_GRASP",1},{17329,"NATURES_GRASP",6},
    {8936,"REGROWTH",1},{9858,"REGROWTH",9},{20748,"REBIRTH",5},
    {1238215,"WILD_GROWTH",3},{25298,"STARFIRE",7},{18562,"SWIFTMEND"},
    {414644,"LACERATE"},{1235827,"LACERATE"},{22568,"FEROCIOUS_BITE"},{407995,"PRIMAL_BITE"},
    {8998,"COWER",1},{9000,"COWER",2},{9892,"COWER",3},
    {6785,"RAVAGE",1},{6787,"RAVAGE",2},{9866,"RAVAGE",3},{9867,"RAVAGE",4},
    {18960,"TELEPORT_MOONGLADE"},{417141,"BERSERK"},{1322605,"SHIFTING_POWER"},{5225,"TRACK_HUMANOIDS"}}) do
    local r=a.ResolveSpell(case[1])
    assert(r.status=="mapped" and r.addon=="DruidenRP" and r.key==case[2] and r.rank==case[3])
end
for _,id in ipairs({20719,1742,1753,1756}) do
    assert(a.ResolveSpell(id).status=="unknown","passive or hunter pet Cower must remain unmapped")
end
assert(a.ResolveSpell(688).status=="other_class")
coverage.env.UnitClass=function() return "Warlock","WARLOCK" end
assert(a.ResolveSpell(5487).status=="other_class")
for _,id in ipairs({8998,9000,9892,6785,6787,9866,9867,18960,417141,1322605,5225}) do
    assert(a.ResolveSpell(id).status=="other_class","druid spell must not route to warlock")
end
coverage.env.UnitClass=function() return "Hunter","HUNTER" end
assert(a.ResolveSpell(8998).status=="other_class","druid Cower must not route to hunter")
assert(a.ResolveSpell(1742).status=="unknown","hunter pet Cower must remain unmapped")
coverage.env.UnitClass=function() return "Warlock","WARLOCK" end
local druidCount,totalIDs
totalIDs=0
for _,row in ipairs(a.GetSpellRegistryCounts()) do
    totalIDs=totalIDs+row.ids
    if row.class=="DRUID" then druidCount=row end
end
assert(druidCount.keys==58 and druidCount.ids==208)
assert(coverage.forbidden==0)
-- Catalog wave 4: warrior active spells, stance isolation, changed Forever IDs.
coverage.env.UnitClass=function() return "Warrior","WARRIOR" end
for _,case in ipairs({{2457,"BATTLE_STANCE"},{71,"DEFENSIVE_STANCE"},{2458,"BERSERKER_STANCE"},
    {6343,"THUNDER_CLAP",1},{11581,"THUNDER_CLAP",6},{5308,"EXECUTE",1},{20662,"EXECUTE",5},
    {1240193,"SLAM",1},{1464,"SLAM",2},{11605,"SLAM",5},{1310222,"SPEARING_STRIKE"},
    {402927,"VICTORY_RUSH"},{1329555,"RECKLESS_SWINGS"},{355,"TAUNT"},{871,"SHIELD_WALL"},{23894,"BLOODTHIRST",4},
    {11597,"SUNDER_ARMOR",5},{12809,"CONCUSSION_BLOW"},{20560,"MOCKING_BLOW",5}}) do
    local r=a.ResolveSpell(case[1])
    assert(r.status=="mapped" and r.addon=="KriegerRP" and r.key==case[2] and r.rank==case[3])
end
for _,id in ipairs({1310185,1329554,6603,2764,20243}) do
    assert(a.ResolveSpell(id).status=="unknown","passive, generic, triggered or unresolved spell")
end
assert(a.ResolveSpell(5487).status=="other_class")
coverage.env.UnitClass=function() return "Druid","DRUID" end
assert(a.ResolveSpell(402927).status=="other_class")
assert(a.ResolveSpell(1329555).status=="other_class")
local warriorCount,totalIDs
totalIDs=0
for _,row in ipairs(a.GetSpellRegistryCounts()) do
    totalIDs=totalIDs+row.ids
    if row.class=="WARRIOR" then warriorCount=row end
end
assert(warriorCount.keys==42 and warriorCount.ids==117)
assert(coverage.forbidden==0)
-- Catalog wave 5: priest cast ranks, racial priest spells, and triggered effect exclusion.
coverage.env.UnitClass=function() return "Priest","PRIEST" end
for _,case in ipairs({{1277455,"CONFOUNDING_FLASH"},{1277640,"CONTINGENCY_PLAN",5},
    {1277335,"CHASTISE",5},{1277378,"DIVINE_GRACE",7},{1277328,"DARK_SACRIFICE",5},
    {402174,"PENANCE",1},{1316995,"PENANCE",4},{401859,"PRAYER_OF_MENDING",1},
    {1240827,"PRAYER_OF_MENDING",3},{2061,"FLASH_HEAL",1},{10917,"FLASH_HEAL",7},
    {25314,"GREATER_HEAL",5},{15261,"HOLY_FIRE",8},{27801,"HOLY_NOVA",6},
    {6346,"FEAR_WARD"},{2651,"ELUNES_GRACE"},{19305,"STARSHARDS",7},
    {19266,"TOUCH_OF_WEAKNESS",6},{27681,"PRAYER_OF_SPIRIT",1},
    {724,"LIGHTWELL",1},{27870,"LIGHTWELL",2},{27871,"LIGHTWELL",3}}) do
    local r=a.ResolveSpell(case[1])
    assert(r.status=="mapped" and r.addon=="PriesterRP" and r.key==case[2] and r.rank==case[3])
end
for _,id in ipairs({401937,1240770,1240771,1240772,1240773,1240774,7001,27874,1309957,6603}) do
    assert(a.ResolveSpell(id).status=="unknown","unresolved key, triggered effect, passive or generic action")
end
assert(a.ResolveSpell(402927).status=="other_class")
coverage.env.UnitClass=function() return "Warrior","WARRIOR" end
assert(a.ResolveSpell(6346).status=="other_class")
local priestCount
totalIDs=0
for _,row in ipairs(a.GetSpellRegistryCounts()) do
    totalIDs=totalIDs+row.ids
    if row.class=="PRIEST" then priestCount=row end
end
assert(priestCount.keys==55 and priestCount.ids==235)
assert(coverage.forbidden==0)
-- Catalog wave 6: both new class owners and neutral preview.
coverage.env.UnitClass=function() return "Rogue","ROGUE" end
for _,case in ipairs({{1752,"SINISTER_STRIKE",1},{11294,"SINISTER_STRIKE",8},{1310707,"MUTILATE",1},{1241584,"MUTILATE",4},{1787,"STEALTH",4},{1310703,"VENOM"},{921,"PICK_POCKET"}}) do
    local v=a.ResolveSpell(case[1])
    assert(v.status=="mapped" and v.addon=="SchurkenRP" and v.key==case[2] and v.rank==case[3])
end
assert(a.ResolveDispatch(1752).status=="missing_addon")
coverage.env.SchurkenRP={ready=false,db={}}
assert(a.ResolveDispatch(1752).status=="not_ready")
coverage.env.SchurkenRP.ready=true
coverage.env.SchurkenRP.db={outputLanguage="deDE",racialTextChance=100}
coverage.env.SchurkenRP.localeData={deDE={texts={STEALTH={gruppe={"Standard"}}},racial={DWARF={STEALTH={"Rogue racial"}}}}}
coverage.env.UnitRace=function() return "Dwarf","Dwarf" end
assert(a.PreviewSpell(1784).source=="racial")
assert(a.PreviewSpell(1784).text=="Rogue racial")
assert(a.ResolveSpell(403).status=="other_class")
for _,id in ipairs({6510,3420,8681,2836,1860,1804}) do assert(a.ResolveSpell(id).status=="unknown") end
coverage.env.UnitClass=function() return "Shaman","SHAMAN" end
for _,case in ipairs({{403,"LIGHTNING_BOLT",1},{15208,"LIGHTNING_BOLT",10},{331,"HEALING_WAVE",1},{25357,"HEALING_WAVE",10},{437009,"TOTEMIC_PROJECTION"},{408345,"FIRE_NOVA",5},{66843,"CALL_OF_THE_ANCESTORS"},{408510,"WATER_SHIELD"}}) do
    local v=a.ResolveSpell(case[1])
    assert(v.status=="mapped" and v.addon=="SchamanenRP" and v.key==case[2] and v.rank==case[3])
end
assert(a.ResolveDispatch(403).status=="missing_addon")
coverage.env.SchamanenRP={ready=true,db={outputLanguage="enUS",racialTextChance=100},
    localeData={enUS={texts={LIGHTNING_BOLT={gruppe={"Standard"}}},racial={SKYBORNE={LIGHTNING_BOLT={"Skyborne racial"}}}}}}
coverage.env.UnitRace=function() return "Skyborne","SkyborneWindshaper",96 end
assert(a.PreviewSpell(403).source=="racial")
assert(a.PreviewSpell(403).text=="Skyborne racial")
coverage.env.UnitRace=function() return "Windshaper","Windshaper" end
assert(a.PreviewSpell(403).text=="Skyborne racial")
assert(a.ResolveSpell(1752).status=="other_class")
assert(a.ResolveSpell(20608).status=="unknown")
local wave6={}
totalIDs=0
for _,row in ipairs(a.GetSpellRegistryCounts()) do wave6[row.class]=row; totalIDs=totalIDs+row.ids end
assert(wave6.ROGUE.keys==32 and wave6.ROGUE.ids==98)
assert(wave6.SHAMAN.keys==55 and wave6.SHAMAN.ids==180 and totalIDs==1517)
assert(coverage.forbidden==0)
print("RPChatMod passive spell observation, resolver and dispatcher: all checks passed")


-- Local diagnostics follow UI locale; registry tokens and IDs never do.
for _, values in ipairs({
    {"enUS","Readable: 0","no spell ID observed","Unmapped","Manual ID"},
    {"frFR","Lisible : 0","aucun ID de sort observé","Non associé","ID manuel"},
}) do
    local loc=newClient(values[1])
    assert(loc.command("status"):find(values[2],1,true))
    assert(loc.command("last"):find(values[3],1,true))
    local unknown=loc.command("resolve 99999999")
    assert(unknown:find(values[4],1,true) and unknown:find("99999999",1,true),unknown)
    assert(loc.command("dispatch 99999999"):find(values[5],1,true))
    assert(loc.forbidden==0)
end

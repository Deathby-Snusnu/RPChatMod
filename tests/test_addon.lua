-- Source-only-Regressionstests: lua tests/test_addon.lua [Addon-Verzeichnis]
-- WoW stellt diese Testdatei nicht über die TOC bereit.
local scriptPath = (arg and arg[0] or ""):gsub("\\", "/")
local root = arg and arg[1] or scriptPath:match("^(.*)/tests/[^/]+$") or "."
if root == "" then
    root = "."
end

local function Equal(actual, expected, description)
    assert(actual == expected, (description or "Wert") ..
        ": erwartet " .. tostring(expected) .. ", erhalten " .. tostring(actual))
end

local function LoadAddon(savedValues, beforeLogin)
    local state = {
        time = 100,
        race = "Human",
        class = "UNKNOWN",
        languages = { { "Gemeinsprache", 7 }, { "Gossensprache", 33 } },
        messages = {},
        errors = {},
        sent = {},
        timers = {},
        animations = {},
        randomCalls = 0,
        roll = 1,
    }
    local environment = setmetatable({}, { __index = _G })
    environment._G = environment
    environment.RPChatMod_CharacterDB = savedValues
    environment.SlashCmdList = {}
    environment.LE_PARTY_CATEGORY_INSTANCE = 2
    environment.math = {}
    for key, value in pairs(math) do
        environment.math[key] = value
    end
    environment.math.random = function(minimum, maximum)
        state.randomCalls = state.randomCalls + 1
        if maximum == 100 then
            return state.roll
        end
        return minimum
    end
    environment.print = function(message)
        state.messages[#state.messages + 1] = message
    end
    environment.GetTime = function()
        return state.time
    end
    environment.UnitRace = function()
        return "Volk", state.race
    end
    environment.UnitClass = function()
        return "Klasse", state.class
    end
    environment.UnitExists = function()
        return state.targetExists
    end
    environment.UnitName = function()
        return state.targetName
    end
    environment.IsInGroup = function(category)
        if category == 2 then
            return state.instance
        end
        return state.party
    end
    environment.IsInRaid = function()
        return state.raid
    end
    environment.GetNumLanguages = function()
        return #state.languages
    end
    environment.GetLanguageByIndex = function(index)
        local language = state.languages[index]
        return language[1], language[2]
    end
    environment.UIErrorsFrame = {
        AddMessage = function(_, ...)
            state.errors[#state.errors + 1] = { ... }
        end,
    }
    environment.C_Timer = {
        After = function(delay, callback)
            state.timers[#state.timers + 1] = { delay, callback }
        end,
    }
    environment.DoEmote = function(emote)
        state.animations[#state.animations + 1] = emote
    end
    environment.C_ChatInfo = {
        SendChatMessage = function(text, channel, languageID)
            if state.sendError then
                error("Mock-Sendefehler")
            end
            state.sent[#state.sent + 1] = { text, channel, languageID }
            -- Wie die WoW-Funktion kein bestätigendes boolesches Ergebnis.
            return nil
        end,
    }
    state.frames = {}
    environment.CreateFrame = function()
        local frame = { events = {}, scripts = {} }
        function frame:RegisterEvent(event) self.events[event] = true end
        function frame:SetScript(event, callback) self.scripts[event] = callback end
        state.frames[#state.frames + 1] = frame
        return frame
    end
    function state.login()
        for _, frame in ipairs(state.frames) do
            if frame.events.PLAYER_LOGIN then
                frame.scripts.OnEvent(frame, "PLAYER_LOGIN")
            end
        end
    end

    local addon = {}
    local toc = assert(io.open(root .. "/RPChatMod.toc", "r"))
    for line in toc:lines() do
        local file = line:match("^%s*(.-)%s*$"):gsub("\\", "/")
        if file:match("%.lua$") then
            local chunk, loadError
            if _VERSION == "Lua 5.1" then
                chunk, loadError = loadfile(root .. "/" .. file)
                if chunk then
                    setfenv(chunk, environment)
                end
            else
                chunk, loadError = loadfile(root .. "/" .. file, "t", environment)
            end
            assert(chunk, loadError)
            chunk("RPChatMod", addon)
        end
    end
    toc:close()
    if not beforeLogin then state.login() end
    return addon, environment, state
end

local tests = {}
local function Test(name, callback)
    tests[#tests + 1] = { name, callback }
end

Test("TOC, Defaults, isolierter Namespace und öffentliche API", function()
    local addon, env, state = LoadAddon()
    Equal(addon.defaults.textChance, 30)
    Equal(addon.defaults.cooldown, 20)
    Equal(addon.defaults.nativeEmotes, true)
    Equal(addon.defaults.emoteDelay, 0.3)
    Equal(addon.defaults.chatChannel, "SAY")
    Equal(rawget(env, "RPChatMod_Settings"), nil)
    Equal(rawget(env, "RPChatMod_GeneralTexts"), nil)
    Equal(rawget(env, "RPChatMod_RaceTexts"), nil)
    Equal(rawget(env, "RPChatMod_ClassTexts"), nil)
    Equal(rawget(env, "RPChatMod_RaceClassTexts"), nil)
    Equal(env.RPChatMod, addon)
    Equal(type(env.RPChatMod.TryText), "function")
    Equal(env.SLASH_RPCHATMOD1, "/rc")
    Equal(env.SlashCmdList.RPCHATMOD, addon.HandleCommand)
    Equal(#state.messages, 1)
    Equal(state.messages[1],
        "|cffC79C6ERPChatMod|r ? | |cffA6E3A1Geladen|r | /rc help")
end)

Test("DB-Identität, gültige Werte und unbekannte Felder bleiben erhalten", function()
    local marker = {}
    local saved = { textChance = 81, cooldown = 42, chatChannel = "GROUP", custom = marker }
    local addon, env = LoadAddon(saved)
    Equal(addon.db, saved)
    Equal(env.RPChatMod_CharacterDB, saved)
    Equal(addon.db.textChance, 81)
    Equal(addon.db.cooldown, 42)
    Equal(addon.db.chatChannel, "GROUP")
    Equal(saved.custom, marker)
    addon.HandleCommand("chance 10")
    Equal(saved.textChance, 10)
    Equal(addon.defaults.textChance, 30)
end)

Test("Ungültige gespeicherte Werte werden gemeldet und repariert", function()
    local addon = LoadAddon({ textChance = false, chatChannel = "BROKEN" })
    Equal(addon.db.textChance, 30)
    Equal(addon.db.cooldown, 20)
    Equal(addon.db.chatChannel, "SAY")
    Equal(addon.GetChatChannel(), "SAY")
end)

Test("Sofortiger erster Text und globale Cooldown-Wrapper", function()
    local addon, env, state = LoadAddon()
    state.time = 0
    Equal(env.RPChatMod_CooldownReady(), true)
    Equal(env.RPChatMod_GetRemainingCooldown(), 0)
    state.time = 20
    Equal(env.RPChatMod_CooldownReady(), true)
    Equal(env.RPChatMod_UpdateCooldown(), nil)
    Equal(addon.GetRemainingCooldown(), 20)
    state.time = 40
    Equal(addon.GetRemainingCooldown(), 0)
end)

Test("Animation sofort, Cooldown vor Chance, kein Timer", function()
    local addon, _, state = LoadAddon({ textChance = 100, cooldown = 20 })
    state.time = 0
    Equal(addon.TryText("WAVE"), true)
    state.timers, state.sent, state.animations, state.randomCalls = {}, {}, {}, 0
    addon.HandleCommand("wave")
    Equal(#state.timers, 0)
    Equal(#state.animations, 1)
    Equal(state.randomCalls, 0)
    Equal(#state.sent, 0)
    Equal(state.errors[1][1], "RP-Text auf Abklingzeit. Noch 20.0s.")
    Equal(state.animations[1], "WAVE")
end)

Test("Chancegrenze und Cooldown nach normal zurückkehrendem Versand", function()
    local addon, _, state = LoadAddon({ textChance = 30, cooldown = 20 })
    state.roll = 31
    addon.HandleCommand("wave")
    Equal(#state.sent, 0)
    Equal(state.errors[1][1], "RP-Text nicht ausgelöst.")
    Equal(addon.CooldownReady(), true)
    state.roll = 30
    addon.HandleCommand("wave")
    Equal(#state.sent, 1)
    Equal(addon.CooldownReady(), false)
    Equal(#state.timers, 0)
    Equal(#state.animations, 2)
end)

Test("Chance 0/100 und fehlender Pool unterdrücken niemals die Animation", function()
    local addon, _, state = LoadAddon({ textChance = 0, cooldown = 0 })
    addon.HandleCommand("wave")
    Equal(#state.sent, 0)
    Equal(#state.timers, 0)
    Equal(#state.animations, 1)
    addon.HandleCommand("chance 100")
    state.roll = 100
    addon.HandleCommand("unbekannt")
    Equal(#state.sent, 0)
    Equal(#state.timers, 0)
    Equal(#state.animations, 2)
    Equal(addon.CooldownReady(), true)
    Equal(state.messages[#state.messages],
        "|cffC79C6ERPChatMod:|r |cffFF6060Kein Text für UNBEKANNT vorhanden.|r")
    addon.HandleCommand("wave")
    Equal(#state.sent, 1)
end)

Test("Sendefehler aktualisiert Cooldown nicht", function()
    local addon, _, state = LoadAddon({ textChance = 100, cooldown = 20 })
    state.sendError = true
    Equal(pcall(addon.HandleCommand, "wave"), false)
    Equal(addon.CooldownReady(), true)
    Equal(#state.timers, 0)
    Equal(#state.animations, 1)
end)

Test("Explizite Kanäle ohne SAY-Fallback in allen Gruppenkombinationen", function()
    local addon, env, state = LoadAddon()
    for mask = 0, 7 do
        state.instance = mask % 2 == 1
        state.raid = math.floor(mask / 2) % 2 == 1
        state.party = math.floor(mask / 4) % 2 == 1
        local grouped = state.instance and "INSTANCE_CHAT" or
            state.raid and "RAID" or state.party and "PARTY" or "SAY"
        local expected = {
            SAY = "SAY",
            INSTANCE_CHAT = state.instance and "INSTANCE_CHAT" or false,
            GROUP = grouped ~= "SAY" and grouped or false,
            PARTY = state.party and "PARTY" or false,
            RAID = state.raid and "RAID" or false,
            AUTO = grouped,
        }
        for setting, channel in pairs(expected) do
            addon.db.chatChannel = setting
            Equal(env.RPChatMod_GetChatChannel(), channel or nil, setting .. "/" .. mask)
        end
    end
end)

Test("Zentraler Versand, Sprach-IDs und Wrapper-Rückgaben", function()
    local addon, env, state = LoadAddon()
    Equal(env.RPChatMod_SendText("Hallo"), true)
    Equal(state.sent[1][1], "Hallo")
    Equal(state.sent[1][2], "SAY")
    Equal(state.sent[1][3], 7)
    state.race = "Scourge"
    addon.SendText("Hallo")
    Equal(state.sent[2][3], 33)
    state.languages = { { "Gutterspeak", 33 } }
    addon.SendText("Hallo")
    Equal(state.sent[3][3], 33)
    state.party = true
    addon.db.chatChannel = "GROUP"
    addon.SendText("Hallo")
    Equal(state.sent[4][2], "PARTY")
    Equal(state.sent[4][3], nil)
    Equal(env.RPChatMod_PlayEmote(nil), nil)
    Equal(env.RPChatMod_GetRandom({}), nil)
    Equal(env.RPChatMod_GetRandom({ "einzig" }), "einzig")
end)

Test("Poolpriorität RaceClass/Class/Race/General ohne Klassenbeschränkung", function()
    local addon, _, state = LoadAddon()
    state.race, state.class = "Dwarf", "PALADIN"
    Equal(addon.GetTextPool("WAVE"), addon.raceClassTexts.Dwarf.PALADIN.WAVE)
    Equal(addon.GetTextPool("BOW"), addon.raceTexts.Dwarf.BOW,
        "race-specific speech takes priority over class speech")
    state.class = "UNKNOWN"
    Equal(addon.GetTextPool("BOW"), addon.raceTexts.Dwarf.BOW)
    state.race = "UNKNOWN"
    Equal(addon.GetTextPool("BOW"), addon.generalTexts.BOW)
    state.class = "WARRIOR"
    Equal(addon.GetTextPool("WAVE"), addon.classTexts.WARRIOR.WAVE)
    Equal(addon.GetTextPool("UNBEKANNT"), nil)
end)

Test("Rogue-Social-Text bleibt neben dem Rassentext erreichbar", function()
    local addon, env, state = LoadAddon()
    state.race, state.class = "Human", "ROGUE"
    state.targetExists = false
    addon.SetOutputLanguage("deDE")
    addon.localeData.deDE.raceClassTexts.Human.ROGUE.WAVE = nil
    addon.localeData.deDE.raceTexts.Human.WAVE = {
        gruppe = { "RACE_SENTINEL" },
    }
    addon.localeData.deDE.classTexts.ROGUE.WAVE = {
        gruppe = { "CLASS_SENTINEL" },
    }

    local originalRandom = env.math.random
    env.math.random = function(minimum, maximum) return maximum or minimum end
    Equal(addon.BuildText("WAVE"), "CLASS_SENTINEL",
        "class-specific voice remains reachable")
    env.math.random = function() return 1 end
    Equal(addon.BuildText("WAVE"), "RACE_SENTINEL",
        "existing race voice remains available")
    env.math.random = originalRandom
end)

Test("Scourge verwendet die vorhandenen Undead-Textdaten", function()
    local addon, _, state = LoadAddon()
    state.race, state.class = "Scourge", "UNKNOWN"
    Equal(addon.GetTextPool("WAVE"), addon.raceTexts.Undead.WAVE)
    state.race = "Undead"
    Equal(addon.GetTextPool("WAVE"), addon.raceTexts.Undead.WAVE)
    state.class = "PALADIN"
    Equal(addon.GetTextPool("WAVE"), addon.raceClassTexts.Undead.PALADIN.WAVE)
end)

Test("Zieltexte, Gruppentexte und Fallback bei unbrauchbarem Spezialpool", function()
    local addon, _, state = LoadAddon()
    state.race = "UNKNOWN"
    addon.generalTexts.HELLO = {
        ziel = { "Seid gegruesst, %s." },
        gruppe = { "Seid gegruesst, miteinander." },
    }
    state.targetExists, state.targetName = true, "A%name"
    Equal(addon.GetText("HELLO"), "Seid gegruesst, A%name.")
    state.targetExists = false
    Equal(addon.GetText("HELLO"), "Seid gegruesst, miteinander.")
    addon.raceTexts.UNKNOWN = { HELLO = {} }
    Equal(addon.GetText("HELLO"), "Seid gegruesst, miteinander.")
end)

Test("Targetloser Race-Class-Text fällt auf die Rassensprache zurück", function()
    local addon, _, state = LoadAddon()
    state.race, state.class = "Dwarf", "PRIEST"
    state.targetExists = false
    addon.SetOutputLanguage("enUS")
    Equal(addon.BuildText("HELLO"), "Stone, steel, and a proper greeting!")
end)

Test("Literale Platzhalterersetzung und Textgrenzen", function()
    local addon, _, state = LoadAddon()
    state.race = "UNKNOWN"
    state.targetExists, state.targetName = true, "Name"
    addon.generalTexts.PROBE = { ziel = { "100% für %s" } }
    Equal(addon.GetText("PROBE"), "100% für Name")
    addon.generalTexts.PROBE.ziel[1] = "%d"
    Equal(addon.GetText("PROBE"), "%d")
    for _, text in ipairs({ string.rep("x", 256), "a\nb", "a\rb", "|Htest|h" }) do
        Equal(addon.SendText(text), false)
    end
    Equal(#state.sent, 0)
    Equal(addon.SendText(string.rep("x", 255)), true)
    Equal(#state.sent[1][1], 255)
    state.targetName = "Ziel%1"
    addon.generalTexts.PROBE.ziel[1] = "Hallo %s."
    Equal(addon.GetText("PROBE"), "Hallo Ziel%1.")
end)

Test("Strikte Slash-Grammatik, Hilfebefehle und Kanalabfrage", function()
    local addon, _, state = LoadAddon()
    addon.HandleCommand("")
    Equal(#state.messages, 29)
    Equal(state.messages[28], "|cffC79C6ERPChatMod:|r /rc spellprobe on|off|status|clear|last|list|unknown|registry|resolve ID|dispatch [ID]|preview [ID] (nur Diagnose)")
    Equal(state.messages[29], "|cffC79C6ERPChatMod:|r /rc chatprobe status|off|send KANAL confirm|arm GRUPPENKANAL confirm (Test)")
    Equal(state.messages[2], "|cffC79C6ERPChatMod:|r Hilfe")
    Equal(state.messages[3], "|cffC79C6ERPChatMod:|r /rc hello")
    Equal(state.messages[17], "|cffC79C6ERPChatMod:|r /rc channel say|yell|group|party|raid|instance|auto")
    Equal(state.messages[21], "|cffC79C6ERPChatMod:|r /rc buffthanks on|off|status|chance 0-100")
    Equal(state.messages[14], "|cffC79C6ERPChatMod:|r /rc personal chance [0-100]")
    addon.HandleCommand("personal chance 35")
    Equal(addon.db.personalTextChance, 35)
    addon.HandleCommand("personal chance")
    Equal(state.messages[#state.messages], "|cffC79C6ERPChatMod:|r Persönliche Textpriorität: 35%")
    addon.HandleCommand("personal chance 101")
    Equal(addon.db.personalTextChance, 35)
    addon.HandleCommand("chance 100")
    addon.HandleCommand("  CHANCE 999  ")
    Equal(addon.db.textChance, 100)
    for _, argument in ipairs({ "-1", "1.5", "50 extra", "" }) do
        addon.HandleCommand("chance " .. argument)
        Equal(addon.db.textChance, 100)
        Equal(state.messages[#state.messages], "|cffC79C6ERPChatMod:|r Benutzung: /rc chance 0-100")
    end
    addon.HandleCommand("cooldown 3601")
    Equal(addon.db.cooldown, 20)
    addon.HandleCommand("channel GROUP")
    Equal(addon.db.chatChannel, "GROUP")
    addon.HandleCommand("channel")
    Equal(state.messages[#state.messages], "|cffC79C6ERPChatMod:|r Aktueller Chatkanal: GROUP")
    addon.HandleCommand("wave extra")
    Equal(#state.timers, 0)
    addon.HandleCommand("help")
    addon.HandleCommand("list")
    addon.HandleCommand("status")
end)

Test("Vor Login sicher und beschädigte Datenbank repariert", function()
    local addon, env, state = LoadAddon("invalid", true)
    Equal(addon.TryText("WAVE"), false)
    addon.HandleCommand("chance 100")
    Equal(env.RPChatMod_CharacterDB, "invalid")
    Equal(#state.timers, 0)
    state.login()
    Equal(type(addon.db), "table")
    Equal(addon.db.textChance, 30)
    local repaired = LoadAddon({ textChance = 1.5, cooldown = 1.5 })
    Equal(repaired.db.textChance, 30)
    Equal(repaired.db.cooldown, 20)
end)

Test("Gespeicherter Buff-Dank bleibt gesperrt", function()
    local saved = { buffThanksEnabled = true }
    local addon, _, state = LoadAddon(saved, true)
    state.login()
    Equal(addon.db.buffThanksEnabled, false)
    addon.HandleCommand("buffthanks on")
    Equal(addon.db.buffThanksEnabled, false)
    addon.db.buffThanksEnabled = true
    local before = #state.frames
    Equal(addon.StartBuffThanksListener(), false)
    Equal(addon.db.buffThanksEnabled, false)
    Equal(#state.frames, before)
    for _, frame in ipairs(state.frames) do
        Equal(frame.events.COMBAT_LOG_EVENT_UNFILTERED, nil,
            "Buff-Dank darf geschütztes Kampflog-Ereignis nicht registrieren")
    end
end)

Test("Fehlende Chat-API startet keinen Cooldown und verhindert keine Animation", function()
    local addon, env, state = LoadAddon({ textChance = 100, cooldown = 20 })
    state.time = 0
    env.C_ChatInfo = nil
    Equal(addon.TryText("WAVE"), false)
    Equal(addon.CooldownReady(), true)
    Equal(addon.GetRemainingCooldown(), 0)
    Equal(#state.timers, 0)
    Equal(#state.animations, 1)
    Equal(addon.TryText({}), false)
end)


Test("Vollständiges klassisches Emote-Sprachvokabular und keine doppelten /me", function()
    local addon, env, state = LoadAddon({textChance = 100, cooldown = 0})
    Equal(addon.db.nativeEmotes, true)
    state.race = "UNKNOWN"
    local total = 0
    for key, pool in pairs(addon.localeData.deDE.generalTexts) do
        total = total + 1
        assert(type(key) == "string" and type(pool) == "table")
        for _, lang in ipairs({"deDE", "enUS", "frFR"}) do
            local locale = addon.localeData[lang]
            assert(type(locale.generalTexts[key]) == "table", lang .. ": " .. key)
            assert(addon.SetOutputLanguage(lang), "locale switch " .. lang)
            local line = addon.BuildText(key)
            assert(type(line) == "string" and line ~= ""
                and #line <= 255, lang .. ": " .. key)
            assert(not (line:sub(1,1) == "*" and line:sub(-1) == "*"),
                lang .. " must never generate /me for " .. key)
        end
    end
    Equal(total, 194, "20 existing and 174 expanded spoken keys")
    addon.SetOutputLanguage("deDE")
    Equal(addon.ResolveEmoteAlias("APPLAUSE"), "APPLAUD")
    Equal(addon.ResolveEmoteAlias("THANKS"), "THANK")
    Equal(addon.ResolveEmoteAlias("LIE"), "SLEEP")
    state.targetExists, state.targetName = true, "ZIEL_SENTINEL_870"
    assert(addon.BuildText("INSULT"):find("ZIEL_SENTINEL_870",1,true),
        "targeted spoken line uses player-selected target")
    Equal(addon.DoEmote("INSULT"), true)
    Equal(state.sent[#state.sent][2], "SAY")
    Equal(#state.timers, 0)
    Equal(state.animations[#state.animations], "INSULT")
    state.targetExists = false
    addon.localeData.deDE.raceTexts.UNKNOWN = {
        WAVE = {gruppe = {"*winkt und verbeugt sich*"}},
    }
    local spoken = addon.BuildText("WAVE")
    assert(spoken and spoken:sub(1,1) ~= "*",
        "old emote-only racial override falls back to spoken general text")
end)

Test("Ehemalige /me-Zeilen werden weder bei Emotes noch bei Bonustexten gesendet", function()
    local addon, _, state = LoadAddon({textChance=100, cooldown=0})
    state.race, state.class = "UNKNOWN", "UNKNOWN"
    -- The original 0.5.0 pools still include star-marked /me lines.
    local old = addon.localeData.deDE.generalTexts.APPLAUD
    assert(old.gruppe[3]:sub(1,1) == "*")
    for _ = 1, 8 do
        Equal(addon.TryText("APPLAUD"), true)
        Equal(state.sent[#state.sent][2], "SAY")
        assert(not state.sent[#state.sent][1]:find("*", 1, true))
    end
    -- Old per-character configuration has priority over the new default.
    local disabled, _, disabledState = LoadAddon({
        nativeEmotes=false, textChance=100, cooldown=0,
    })
    Equal(disabled.db.nativeEmotes, false)
    Equal(disabled.TryText("WAVE"), true)
    Equal(#disabledState.timers, 0)
    Equal(#disabledState.animations, 0)
    Equal(disabledState.sent[1][2], "SAY")
end)

Test("175 Chefkoch-Emotes mit nativen sicheren Aliasnamen", function()
    local addon, env, state = LoadAddon({
        textChance=100, cooldown=0, nativeEmotes=true,
    })
    state.race = "UNKNOWN"
    for shortcut, canonical in pairs({
        CURT="CURTSEY", SHIV="SHIVER", YAY="HAPPY",
    }) do
        Equal(addon.ResolveEmoteAlias(shortcut), canonical)
        assert(addon.GetTextPool(canonical), "Spoken pool: " .. canonical)
        Equal(addon.TryText(shortcut), true)
        Equal(state.sent[#state.sent][2], "SAY")
        local spoken = state.sent[#state.sent][1]
        assert(spoken:sub(1,1) ~= "*" and spoken ~= "")
        Equal(#state.timers, 0)
        Equal(state.animations[#state.animations], canonical,
            "known native token for " .. shortcut)
    end
    local off, _, stateOff = LoadAddon({
        nativeEmotes=false, textChance=100, cooldown=0,
    })
    Equal(off.TryText("SHIV"), true)
    Equal(#stateOff.timers, 0, "saved native-emote-off is preserved")
    Equal(#stateOff.animations, 0)
end)


Test("Soziale Welle 5: neue Dialoge, echte Zielnamen und manueller Dank", function()
    local addon, env, state = LoadAddon({textChance=100, cooldown=0, nativeEmotes=true})
    local races={"Dwarf","Gnome","Human","NightElf","Skyborne","Draenei","Orc","Troll","Tauren","Undead","BloodElf"}
    local profiles={{"Dwarf","WARRIOR"},{"Dwarf","PRIEST"},{"Gnome","WARLOCK"},
        {"Gnome","MAGE"},{"Dwarf","HUNTER"},{"Dwarf","PALADIN"},{"NightElf","DRUID"},
        {"Troll","SHAMAN"},{"Undead","ROGUE"}}
    local actions={"HELLO","FAREWELL","THANK","COMFORT","MOURN","SORRY","PRAISE","CONGRATS",
        "FLIRT","INSULT","TEASE","CHEERS","DRINK","EAT","SIT","LISTEN","DANCE","LAUGH"}
    local function safe(line, target)
        assert(type(line)=="string" and #line>0 and #line<=255,line)
        assert(not line:find("[%c|*]"),line)
        local _, n=line:gsub("%%s","")
        Equal(n,target and 1 or 0,line)
        assert(not line:gsub("%%s",""):find("%%"),line)
    end
    env.math.random=function(a,b) if b==100 then return 1 end return b or a end
    for _,lang in ipairs({"deDE","enUS","frFR"}) do
        assert(addon.SetOutputLanguage(lang))
        local d=addon.localeData[lang]
        for _,key in ipairs(actions) do
            local pool=assert(d.generalTexts[key],key)
            safe(pool.ziel[#pool.ziel],true)
            safe(pool.gruppe[#pool.gruppe],false)
        end
        for _,race in ipairs(races) do
            for _,key in ipairs({"COMFORT","CHEERS"}) do
                local pool=assert(d.raceTexts[race][key],race.."/"..key)
                safe(pool.ziel[#pool.ziel],true)
                safe(pool.gruppe[#pool.gruppe],false)
            end
        end
        for _,profile in ipairs(profiles) do
            state.race,state.class=profile[1],profile[2]
            local p=d.raceClassTexts[state.race][state.class]
            safe(p.HELLO.ziel[#p.HELLO.ziel],true)
            safe(p.THANK.gruppe[#p.THANK.gruppe],false)
            safe(p.FAREWELL.gruppe[#p.FAREWELL.gruppe],false)
            state.targetExists=false
            local line=addon.BuildText("THANK")
            assert(line and not line:find("%s",1,true))
            if state.class~="ROGUE" and state.class~="SHAMAN" then
                Equal(line,p.THANK.gruppe[#p.THANK.gruppe],"specific thanks without target")
            end
            state.targetExists,state.targetName=true,"SOCIAL_TEST_TARGET"
            Equal(addon.BuildText("HELLO"),p.HELLO.ziel[#p.HELLO.ziel]:gsub("%%s","SOCIAL_TEST_TARGET"))
        end
        state.race,state.class="Dwarf","WARRIOR"
        state.targetExists=false
        local sent,animations=#state.sent,#state.animations
        Equal(addon.TryText("THANK"),true)
        Equal(#state.sent,sent+1)
        Equal(#state.animations,animations+1)
        Equal(state.sent[#state.sent][2],"SAY")
        Equal(#state.timers,0)
        safe(state.sent[#state.sent][1],false)
    end
end)


Test("Persoenliche Emotes: Sprachwahl und keine native Geste bei eigenem Schluessel", function()
    local addon, env, state = LoadAddon({textChance=100,cooldown=0,nativeEmotes=true,
        outputLanguage="enUS",personalTexts={HELLO={"Legacy greeting"}},
        personalTextsByLocale={enUS={HELLO={"Personal greeting"},PRIVATE_NOTE={"A private voice"}}}})
    Equal(addon.TryText("HELLO"),true)
    Equal(state.sent[#state.sent][1],"Personal greeting")
    Equal(#state.animations,1)
    Equal(addon.TryText("PRIVATE_NOTE"),true)
    Equal(state.sent[#state.sent][1],"A private voice")
    Equal(#state.animations,1,"No unknown native emote for custom key")
    Equal(#state.timers,0)
end)

Test("Textliste berücksichtigt persönliche Textpriorität", function()
    local legacy = { LEGACY_ONLY = {"Legacy"}, HELLO = {"Personal greeting"} }
    local localized = { LOCAL_ONLY = {"Localized"}, HELLO = {"Localized greeting"} }
    local addon, _, state = LoadAddon({outputLanguage="enUS", personalTextChance=0,
        personalTexts=legacy, personalTextsByLocale={enUS=localized}})
    local function list(mode)
        state.messages = {}
        addon.HandleCommand("list" .. mode)
        return table.concat(state.messages, "\n")
    end
    local current = list("")
    assert(not current:find("LEGACY_ONLY", 1, true))
    assert(not current:find("LOCAL_ONLY", 1, true))
    assert(current:find("HELLO", 1, true))
    local all = list(" all")
    local source = addon.Console.L("Persönlich", "Personal", "Personnel")
    assert(all:find("LEGACY_ONLY [" .. source .. "]", 1, true))
    assert(all:find("LOCAL_ONLY [" .. source .. "]", 1, true))
    assert(not list(" racial"):find("LEGACY_ONLY", 1, true))
    assert(not list(" racial"):find("LOCAL_ONLY", 1, true))
    for _, chance in ipairs({1, 100, -1}) do
        addon.db.personalTextChance = chance
        current = list("")
        assert(current:find("LEGACY_ONLY", 1, true))
        assert(current:find("LOCAL_ONLY", 1, true))
    end
    Equal(addon.db.personalTexts, legacy)
    Equal(addon.db.personalTextsByLocale.enUS, localized)
end)

local failures = 0
for _, test in ipairs(tests) do
    local success, testError = pcall(test[2])
    if success then
        print("OK: " .. test[1])
    else
        failures = failures + 1
        print("FEHLER: " .. test[1] .. "\n" .. tostring(testError))
    end
end
print(string.format("%d Tests, %d Fehler (%s)", #tests, failures, _VERSION))
if failures > 0 then
    os.exit(1)
end

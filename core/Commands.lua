-- SPDX-License-Identifier: MPL-2.0
-- Copyright (c) 2026 Hannes Weichselbaum
--
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

local _, addon = ...
local L = addon.Console.L

local channelAliases = {
    say = "SAY",
    yell = "YELL",
    group = "GROUP",
    instance = "INSTANCE_CHAT",
    auto = "AUTO",
    party = "PARTY",
    raid = "RAID",
    instance_chat = "INSTANCE_CHAT",
}

-- Dynamic text-key listing, including keys added through RP Text Studio.
-- "list": usable for this character; "list racial": racial keys for this race;
-- "list all": all races/classes, with source labels.
local function ShowDynamicList(mode, kind)
    if mode ~= "" and mode ~= "racial" and mode ~= "all" then
        addon.Notify(L("Benutzung: ", "Usage: ", "Utilisation : ") .. "/" .. kind .. " list [racial|all]")
        return
    end
    local race = addon.GetPlayerRaceToken and addon.GetPlayerRaceToken() or select(2, UnitRace("player"))
    local _, class = UnitClass("player")
    local found = {}
    local function Add(key, source)
        if type(key) ~= "string" then return end
        if not found[key] then found[key] = {} end
        found[key][source] = true
    end
    local function Flat(pool, source)
        if type(pool) ~= "table" then return end
        for key, val in pairs(pool) do
            if type(val) == "table" then Add(key, source) end
        end
    end
    local function Racial(pool, source)
        if type(pool) ~= "table" then return end
        if mode == "all" then
            for raceKey, values in pairs(pool) do Flat(values, source .. ":" .. raceKey) end
        else
            Flat(pool[race], source .. ":" .. tostring(race))
        end
    end
    local function Class(pool, source)
        if type(pool) ~= "table" then return end
        if mode == "all" then
            for classKey, values in pairs(pool) do Flat(values, source .. ":" .. classKey) end
        else
            Flat(pool[class], source .. ":" .. tostring(class))
        end
    end
    local function RaceClass(pool)
        if type(pool) ~= "table" then return end
        if mode == "all" then
            for raceKey, classes in pairs(pool) do
                for classKey, values in pairs(classes) do
                    Flat(values, L("Rasse+Klasse:", "Race+Class:", "Race+Classe :") .. raceKey .. "/" .. classKey)
                end
            end
        else
            local classes = pool[race]
            if type(classes) == "table" then Flat(classes[class], L("Rasse+Klasse:", "Race+Class:", "Race+Classe :") .. tostring(race) .. "/" .. tostring(class)) end
        end
    end
    local lang = addon.GetOutputLanguage and addon.GetOutputLanguage() or "deDE"
    for _, locale in ipairs({lang, "deDE"}) do
        local data = addon.localeData and addon.localeData[locale]
        if type(data) == "table" then
            if mode ~= "racial" then
                if kind == "prp" then
                    for _, tableName in ipairs({"Blessings", "Auras", "Seals", "Abilities"}) do Flat(data[tableName], tableName) end
                    if type(data.GreaterBlessings) == "table" then
                        for key, val in pairs(data.GreaterBlessings) do
                            if type(val) == "table" then Add("GREATER_" .. key, "GreaterBlessings") end
                        end
                    end
                elseif kind == "rc" then
                    Flat(data.generalTexts, L("Allgemein", "General", "Général"))
                    Class(data.classTexts, L("Klasse", "Class", "Classe"))
                    RaceClass(data.raceClassTexts)
                else
                    Flat(data.texts, L("Allgemein", "General", "Général"))
                end
            end
            if kind == "prp" then Racial(data.Racial, L("Rasse", "Race", "Race"))
            elseif kind == "rc" then Racial(data.raceTexts, L("Rasse", "Race", "Race"))
            else Racial(data.racial, L("Rasse", "Race", "Race")) end
        end
    end
    if mode ~= "racial" and (kind ~= "rc" or mode == "all" or addon.GetPersonalTextChance() ~= 0) then
        if type(addon.db) == "table" then Flat(addon.db.personalTexts, L("Persönlich", "Personal", "Personnel")) end
        if addon.GetLocalizedPersonalTexts then Flat(addon.GetLocalizedPersonalTexts(), L("Persönlich", "Personal", "Personnel")) end
    end
    local keys = {}
    for key in pairs(found) do keys[#keys + 1] = key end
    table.sort(keys)
    addon.Notify(L("Textschlüssel (", "Text keys (", "Clés de texte (") .. (mode == "" and L("aktuell", "current", "actuel") or mode) .. "): " .. #keys)
    if #keys == 0 then addon.Notify(L("Keine passenden Textschlüssel gefunden.", "No matching text keys found.", "Aucune clé de texte correspondante.")) end
    for _, key in ipairs(keys) do
        if mode == "all" then
            local sources = {}
            for source in pairs(found[key]) do sources[#sources + 1] = source end
            table.sort(sources)
            addon.Notify(key .. " [" .. table.concat(sources, ", ") .. "]")
        else
            addon.Notify(key)
        end
    end
end

local function ShowHelp()
    addon.Notify(addon.Console.L("Hilfe", "Help", "Aide"))
    for _, emote in ipairs({
        "hello", "wave", "salute", "bow", "laugh",
        "dance", "sit", "sleep", "thank", "flirt",
    }) do
        addon.Notify("/rc " .. emote)
    end
    addon.Notify("/rc chance 30")
    addon.Notify("/rc personal chance [0-100]")
    addon.Notify("/rc cooldown 20")
    addon.Notify("/rc help | list [racial|all] | status")
    addon.Notify("/rc channel say|yell|group|party|raid|instance|auto")
    addon.Notify("/rc language deDE|enUS|frFR")
    addon.Notify("/rc native on|off")
    addon.Notify("/rc quietlogin on|off|status")
    addon.Notify("/rc buffthanks on|off|status|chance 0-100")
    addon.Notify(L("/rc <emote> = WoW-Emote + gesprochener RP-Satz (kein /me)", "/rc <emote> = WoW emote + spoken RP line (no /me)", "/rc <emote> = emote WoW + phrase RP parlée (sans /me)"))
    addon.Notify("/rc racelanguage auto|on|off")
    addon.Notify("/rc racelangdebug")
    addon.Notify("/rc grouplanguage on|off")
    addon.Notify("/rc languagestatus")
    addon.Notify("/rc langdebug")
    addon.Notify("/rc spellprobe on|off|status|clear|last|list|unknown|registry|resolve ID|dispatch [ID]|preview [ID]" .. L(" (nur Diagnose)", " (diagnostics only)", " (diagnostic uniquement)"))
    addon.Notify(L("/rc chatprobe status|off|send KANAL confirm|arm GRUPPENKANAL confirm (Test)", "/rc chatprobe status|off|send CHANNEL confirm|arm GROUPCHANNEL confirm (test)", "/rc chatprobe status|off|send CANAL confirm|arm CANAL_GROUPE confirm (test)"))
end

local function SetChance(argument)
    local value = tonumber(argument)
    if not argument:match("^%d+$") or not addon.ValidNumber(value, 100) then
        addon.Notify(L("Benutzung: ", "Usage: ", "Utilisation : ") .. "/rc chance 0-100")
        return
    end
    addon.SetSetting("textChance", value)
    addon.Notify(string.format(L("Textchance: %d%%", "Text chance: %d%%", "Chance de texte : %d%%"), value))
end

local function SetCooldown(argument)
    local value = tonumber(argument)
    if not argument:match("^%d+$") or not addon.ValidNumber(value, 3600) then
        addon.Notify(L("Benutzung: ", "Usage: ", "Utilisation : ") .. L("/rc cooldown <ganze Zahl 0-3600>", "/rc cooldown <integer 0-3600>", "/rc cooldown <entier 0-3600>"))
        return
    end
    addon.SetSetting("cooldown", value)
    addon.Notify(string.format(L("Cooldown: %d Sekunden", "Cooldown: %d seconds", "Recharge : %d secondes"), value))
end

local function SetChannel(argument)
    if argument == "" then
        addon.Notify(L("Aktueller Chatkanal: ", "Current chat channel: ", "Canal actuel : ") .. addon.db.chatChannel)
        return
    end
    local channel = channelAliases[string.lower(argument or "")]
    if not channel then
        addon.Notify(L("Benutzung: ", "Usage: ", "Utilisation : ") .. "/rc channel say|yell|group|party|raid|instance|auto")
        return
    end
    addon.SetSetting("chatChannel", channel)
    addon.Notify(string.format(
        L("Chatkanal: %s", "Chat channel: %s", "Canal : %s"),
        string.lower(argument)
    ))
end

local function HandleLanguage(argument)
    if argument == "" then
        addon.Notify(L("Ausgabesprache: ", "Output language: ", "Langue de sortie : ") .. addon.GetOutputLanguage() .. " (deDE, enUS, frFR)")
        return
    end
    local aliases = { de = "deDE", dede = "deDE", deDE = "deDE", en = "enUS", enus = "enUS", enUS = "enUS", fr = "frFR", frfr = "frFR", frFR = "frFR" }
    local language = aliases[argument] or aliases[string.lower(argument or "")]
    if not language or not addon.outputLanguages[language] then
        addon.Notify(L("Sprachen: deDE, enUS, frFR", "Languages: deDE, enUS, frFR", "Langues : deDE, enUS, frFR"))
        return
    end
    local ok, reason = addon.SetOutputLanguage(language)
    if not ok then
        if reason == "not_loaded" then
            addon.Notify(L("Sprachdateien für ", "Language files for ", "Fichiers de langue pour ") .. language .. L(" wurden nicht geladen. Bitte AddOn-Dateien/TOC prüfen.", " were not loaded. Check addon files/TOC.", " non chargés. Vérifiez les fichiers/TOC."))
        else
            addon.Notify(L("Sprache konnte nicht aktiviert werden.", "Language could not be activated.", "Impossible d’activer la langue."))
        end
        return
    end
    addon.Notify(L("Ausgabesprache: ", "Output language: ", "Langue de sortie : ") .. language .. " (" .. addon.outputLanguageNames[language] .. ")")
end

local function ShowLanguageDebug()
    local selected = addon.db and addon.db.outputLanguage or "<nil>"
    local active = addon.GetOutputLanguage()
    addon.Notify(L("Sprach-Debug: gespeichert=", "Language debug: saved=", "Diagnostic langue : enregistrée=") .. tostring(selected) .. L(" | aktiv=", " | active=", " | active=") .. tostring(active))
    for _, lang in ipairs({ "deDE", "enUS", "frFR" }) do
        local loaded = addon.IsLocaleLoaded(lang) and L("ja", "yes", "oui") or L("nein", "no", "non")
        local thank = addon.GetLocalePoolExact(lang, "generalTexts", "THANK") and L("ja", "yes", "oui") or L("nein", "no", "non")
        addon.Notify(lang .. L(": geladen=", ": loaded=", " : chargée=") .. loaded .. " | General.THANK=" .. thank)
    end
end


local function SetNativeEmotes(argument)
    local value = string.lower(argument or "")
    if value == "on" then
        addon.SetSetting("nativeEmotes", true)
        addon.Notify(L("Native WoW-Emotes: an", "Native WoW emotes: on", "Emotes WoW natives : actives"))
    elseif value == "off" then
        addon.SetSetting("nativeEmotes", false)
        addon.Notify(L("Native WoW-Emotes: aus", "Native WoW emotes: off", "Emotes WoW natives : inactives"))
    else
        addon.Notify(L("Gruppensprache (SAY/YELL): ", "Group language (SAY/YELL): ", "Langue de groupe (SAY/YELL) : ") .. addon.GetGroupLanguageMode())
        addon.Notify(L("Native WoW-Emotes: ", "Native WoW emotes: ", "Emotes WoW natives : ") .. (addon.db.nativeEmotes and L("an","on","actif") or L("aus","off","inactif")) .. L(". Benutzung: /rc native on|off", ". Usage: /rc native on|off", ". Utilisation : /rc native on|off"))
    end
end


local function SetRacialLanguage(argument)
    local value = string.lower(argument or "")
    if value == "" then
        addon.Notify(L("Volkssprache: ", "Racial language: ", "Langue raciale : ") .. addon.GetRacialLanguageMode() .. L(" | erkannt: ", " | detected: ", " | détectée : ") .. addon.GetRacialLanguageName(addon.GetRacialLanguageMode() == "on"))
        return
    end
    if value ~= "auto" and value ~= "on" and value ~= "off" then
        addon.Notify(L("Benutzung: ", "Usage: ", "Utilisation : ") .. "/rc racelanguage auto|on|off")
        return
    end
    addon.SetSetting("racialLanguageMode", value)
    local force = value == "on"
    addon.Notify(L("Volkssprache: ", "Racial language: ", "Langue raciale : ") .. value .. L(" | erkannt: ", " | detected: ", " | détectée : ") .. addon.GetRacialLanguageName(force))
end

local function ShowRacialLanguageDebug()
    local race, wanted, knownID, knownName = addon.GetRacialLanguageDebugInfo()
    addon.Notify(L("Volkssprachen-Debug: Rasse=", "Racial language debug: race=", "Diagnostic langue raciale : race=") .. tostring(race)
        .. L(" | Modus=", " | mode=", " | mode=") .. tostring(addon.GetRacialLanguageMode()))
    addon.Notify(L("Erwartete Sprach-ID=", "Expected language ID=", "ID de langue attendu=") .. tostring(wanted)
        .. L(" | vom Client bekannt=", " | known to client=", " | connu du client=") .. tostring(knownID)
        .. L(" | Name=", " | name=", " | nom=") .. tostring(knownName))
    if type(GetNumLanguages) == "function" and type(GetLanguageByIndex) == "function" then
        local available = {}
        for index = 1, GetNumLanguages() do
            local name, languageID = GetLanguageByIndex(index)
            available[#available + 1] = tostring(name) .. "(" .. tostring(languageID) .. ")"
        end
        addon.Notify(L("Verfuegbare Sprachen: ", "Available languages: ", "Langues disponibles : ") .. (#available > 0 and table.concat(available, ", ") or L("keine", "none", "aucune")))
    end
end

local function SetGroupLanguage(argument)
    local value = string.lower(argument or "")
    if value == "on" or value == "off" then
        addon.SetSetting("groupLanguageMode", value)
    elseif value ~= "" then
        addon.Notify(L("Benutzung: ", "Usage: ", "Utilisation : ") .. "/rc grouplanguage on|off")
        return
    end
    addon.Notify(L("Gruppensprache für SAY/YELL: ", "Group language for SAY/YELL: ", "Langue de groupe pour SAY/YELL : ") .. addon.GetGroupLanguageMode())
end

local function ShowEffectiveLanguage()
    local grouped = type(IsInGroup) == "function" and
        (IsInGroup() or (LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE)))
    local channel = addon.GetChatChannel()
    local id = channel and addon.GetChatLanguageID(channel) or nil
    addon.Notify(L("Gruppe: ", "Group: ", "Groupe : ") .. (grouped and L("ja", "yes", "oui") or L("nein", "no", "non"))
        .. L(" | Kanal: ", " | Channel: ", " | Canal : ") .. tostring(channel)
        .. L(" | Sprach-ID: ", " | Language ID: ", " | ID de langue : ") .. tostring(id or L("Clientstandard", "client default", "défaut du client")))
    addon.Notify(L("Volkssprache: ", "Racial language: ", "Langue raciale : ") .. addon.GetRacialLanguageMode()
        .. L(" | Gruppensprache: ", " | Group language: ", " | Langue de groupe : ") .. addon.GetGroupLanguageMode())
end

local function SetBuffThanks(argument)
    -- WoW Forever restricts COMBAT_LOG_EVENT_UNFILTERED for third-party addons.
    -- This toggle must not promise automatic behavior or register forbidden events.
    if string.lower(argument or "") == "on" then
        addon.SetSetting("buffThanksEnabled", false)
        addon.Notify(L("Automatischer Buff-Dank ist in diesem Client deaktiviert (geschütztes Kampflog-Ereignis).", "Automatic buff thanks is disabled in this client (protected combat log event).", "Les remerciements automatiques sont désactivés dans ce client (événement de combat protégé)."))
        return
    end
    if string.lower(argument or "") == "off" then addon.SetSetting("buffThanksEnabled", false) end
    addon.Notify(L("Automatischer Buff-Dank: nicht verfügbar. Manuelle RP-Emotes bleiben aktiv.", "Automatic buff thanks unavailable. Manual RP emotes remain enabled.", "Remerciements automatiques indisponibles. Les emotes RP manuelles restent actives."))
end

local function QuietLoginStatus()
    addon.Notify(L("Leiser Login: ", "Quiet login: ", "Connexion silencieuse : ") ..
        (addon.db.quietLogin and L("an", "on", "actif") or L("aus", "off", "inactif")) ..
        L(" (wirksam beim nächsten Login oder /reload)",
          " (applies at next login or /reload)",
          " (au prochain lancement ou /reload)"))
end

local function SetQuietLogin(argument)
    local value = string.lower(argument or "")
    if value == "on" or value == "off" then
        addon.SetQuietLogin(value == "on")
    elseif value ~= "" and value ~= "status" then
        addon.Notify(L("Benutzung: ", "Usage: ", "Utilisation : ") .. "/rc quietlogin on|off|status", "warning")
        return
    end
    QuietLoginStatus()
end

local commandHandlers = {
    language = HandleLanguage,
    lang = HandleLanguage,
    langdebug = ShowLanguageDebug,
    chance = SetChance,
    cooldown = SetCooldown,
    channel = SetChannel,
    native = SetNativeEmotes,
    quietlogin = SetQuietLogin,
    buffthanks = SetBuffThanks,
    spellprobe = addon.HandleSpellProbe,
    chatprobe = addon.HandleChatProbe,
    racelanguage = SetRacialLanguage,
    racelang = SetRacialLanguage,
    racelangdebug = ShowRacialLanguageDebug,
    grouplanguage = SetGroupLanguage,
    grouplang = SetGroupLanguage,
    languagestatus = ShowEffectiveLanguage,
}




function addon.HandleCommand(message)
    if not addon.ready then
        addon.Notify(L("Noch nicht geladen. Bitte wartet auf PLAYER_LOGIN.", "Not loaded yet. Wait for PLAYER_LOGIN.", "Pas encore chargé. Attendez PLAYER_LOGIN."))
        return
    end
    local command, argument = string.match(
        message or "", "^%s*(%S+)%s*(.-)%s*$"
    )
    command = command and command:lower() or "help"
    argument = argument or ""
    if addon.HandlePersonalChanceCommand and addon.HandlePersonalChanceCommand(command, argument, "/rc") then return end
    if command == "help" and argument == "" then
        ShowHelp()
        return
    end
    if command == "list" then
        ShowDynamicList(argument:lower(), "rc")
        return
    end
    if command == "status" and argument == "" then
        addon.Notify(string.format(L("Chance: %g%% | Cooldown: %gs | Kanal: %s | Ausgabe: %s", "Chance: %g%% | Cooldown: %gs | Channel: %s | Output: %s", "Chance : %g%% | Recharge : %gs | Canal : %s | Sortie : %s"),
            addon.db.textChance, addon.db.cooldown, addon.db.chatChannel, addon.GetOutputLanguage()))
        local raceMode = addon.GetRacialLanguageMode()
        addon.Notify(L("Volkssprache (SAY/YELL): ", "Racial language (SAY/YELL): ", "Langue raciale (SAY/YELL) : ") .. raceMode .. " | " .. addon.GetRacialLanguageName(raceMode == "on"))
        addon.Notify(L("Gruppensprache (SAY/YELL): ", "Group language (SAY/YELL): ", "Langue de groupe (SAY/YELL) : ") .. addon.GetGroupLanguageMode())
        addon.Notify(L("Native WoW-Emotes: ", "Native WoW emotes: ", "Emotes WoW natives : ") .. (addon.db.nativeEmotes and L("an","on","actif") or L("aus","off","inactif")))
        QuietLoginStatus()
        addon.Notify(L("Buff-Dank: ", "Buff thanks: ", "Remerciements de buffs : ") .. (addon.db.buffThanksEnabled and L("an","on","actif") or L("aus","off","inactif")) .. " (" .. addon.db.buffThanksChance .. "%)")
        return
    end
    local handler = commandHandlers[command]
    if handler then
        handler(argument)
        return
    end
    if argument ~= "" then
        addon.Notify(L("Benutzung: /rc <emote>. /rc help zeigt die Befehle.", "Usage: /rc <emote>. /rc help lists commands.", "Utilisation : /rc <emote>. /rc help affiche les commandes."))
        return
    end
    addon.DoEmote(command)
end

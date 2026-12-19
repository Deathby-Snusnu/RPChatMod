-- SPDX-License-Identifier: MPL-2.0
-- Copyright (c) 2026 Hannes Weichselbaum
--
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

local _, addon = ...
local L = addon.Console.L


-- Normalisiert Custom-Rassen von WoW Forever.
-- Der lokalisierte Rassenname wird bewusst mitgeprueft, falls der Beta-Client
-- fuer eine neue Rasse intern noch einen Legacy-Token liefert.
function addon.GetPlayerRaceToken()
    local localizedRace, raceToken = UnitRace("player")

    local function IsSkyborne(value)
        if type(value) ~= "string" then
            return false
        end
        local lowered = value:lower()
        return lowered:find("skyborne", 1, true) ~= nil
            or lowered:find("himmelsgebor", 1, true) ~= nil
    end

    if IsSkyborne(localizedRace) or IsSkyborne(raceToken) then
        return "Skyborne"
    end
    if raceToken == "Scourge" then
        return "Undead"
    end
    return raceToken
end

function addon.Notify(message, level)
    addon.Console.Notify(message, level)
end

function addon.ValidNumber(value, maximum)
    return type(value) == "number" and value == value
        and value >= 0 and value <= maximum and value % 1 == 0
end

function addon.InitializeDatabase()
    if RPChatMod_CharacterDB ~= nil and type(RPChatMod_CharacterDB) ~= "table" then
        addon.Notify(L("Ungültige gespeicherte Einstellungen; Standardwerte werden geladen.", "Invalid saved settings; loading defaults.", "Réglages enregistrés invalides ; chargement des valeurs par défaut."), "warning")
        RPChatMod_CharacterDB = nil
    end
    RPChatMod_CharacterDB = RPChatMod_CharacterDB or {}
    addon.db = RPChatMod_CharacterDB
    local db = addon.db
    if type(db.quietLogin) ~= "boolean" then
        db.quietLogin = addon.defaults.quietLogin
    end
    if db.outputLanguage ~= nil and not addon.outputLanguages[db.outputLanguage] then
        addon.Notify(L("Ungueltige Ausgabesprache; Deutsch wird verwendet.", "Invalid output language; using German.", "Langue de sortie invalide ; utilisation de l’allemand."), "warning")
        db.outputLanguage = nil
    end
    db.outputLanguage = db.outputLanguage or addon.defaults.outputLanguage
    addon.runtimeOutputLanguage = db.outputLanguage
    for _, key in ipairs({ "textChance", "cooldown" }) do
        local maximum = key == "textChance" and 100 or 3600
        if db[key] ~= nil and not addon.ValidNumber(db[key], maximum) then
            addon.Notify(L("Ungültiger Wert für ", "Invalid value for ", "Valeur invalide pour ") .. key .. L("; Standardwert wird geladen.", "; loading default.", " ; chargement de la valeur par défaut."), "warning")
            db[key] = nil
        end
        if db[key] == nil then
            db[key] = addon.defaults[key]
        end
    end
    if db.chatChannel ~= nil and not addon.channels[db.chatChannel] then
        addon.Notify(L("Ungültiger Chatkanal; Standardkanal wird geladen.", "Invalid chat channel; loading default.", "Canal de chat invalide ; chargement du canal par défaut."), "warning")
        db.chatChannel = nil
    end
    db.chatChannel = db.chatChannel or addon.defaults.chatChannel

    local validRacialLanguageModes = { auto = true, on = true, off = true }
    if db.racialLanguageMode ~= nil and not validRacialLanguageModes[db.racialLanguageMode] then
        addon.Notify(L("Ungueltiger Volkssprachenmodus; auto wird verwendet.", "Invalid racial language mode; using auto.", "Mode de langue raciale invalide ; utilisation d’auto."), "warning")
        db.racialLanguageMode = nil
    end
    db.racialLanguageMode = db.racialLanguageMode or addon.defaults.racialLanguageMode
    if db.groupLanguageMode ~= "on" and db.groupLanguageMode ~= "off" then
        db.groupLanguageMode = addon.defaults.groupLanguageMode
    end
    -- v0.6.0: the client handles the native gesture by default.
    -- Never overwrite a saved boolean (especially nativeEmotes=false).
    -- The old migration marker may remain in SavedVariables, but cannot
    -- force old or new characters to an unwanted state.
    if type(db.nativeEmotes) ~= "boolean" then
        db.nativeEmotes = addon.defaults.nativeEmotes
    end
    if type(db.buffThanksEnabled) ~= "boolean" then
        db.buffThanksEnabled = addon.defaults.buffThanksEnabled
    end
    if not addon.ValidNumber(db.buffThanksChance, 100) then
        db.buffThanksChance = addon.defaults.buffThanksChance
    end
    -- Disable previously enabled auto-buff behavior on restricted clients.
    db.buffThanksEnabled = false
    db.nativeEmotesMigration1 = true
end

function addon.SetSetting(key, value)
    addon.db[key] = value
end


function addon.SetQuietLogin(enabled)
    if type(enabled) ~= "boolean" or type(addon.db) ~= "table" then return false end
    addon.db.quietLogin = enabled
    return true
end

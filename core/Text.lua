-- SPDX-License-Identifier: MPL-2.0
-- Copyright (c) 2026 Hannes Weichselbaum
--
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

-- Einheitliche Poolprioritaet und robuste zielabhaengige Textauswahl.
local _, addon = ...

-- A missing/invalid setting keeps the historical personal-first behavior.
function addon.GetPersonalTextChance()
    local chance = type(addon.db) == "table" and addon.db.personalTextChance
    if type(chance) ~= "number" or chance ~= chance or chance < 0 or chance > 100
        or chance ~= math.floor(chance) then return 100 end
    return chance
end

-- Selection only: never send chat, bypass a gate or change a pool.
-- In mixed mode, an unavailable preferred source falls back to the other.
function addon.SelectPersonalOrStandard(personal, standard)
    local chance = addon.GetPersonalTextChance()
    if chance == 0 then return standard() end
    if chance == 100 or math.random(100) <= chance then
        local line = personal()
        if line then return line end
        return standard()
    end
    local line = standard()
    if line then return line end
    return personal()
end

-- Multiword command leaves existing custom PERSONAL keys callable.
function addon.HandlePersonalChanceCommand(command, argument, slash)
    if command ~= "personal" then return false end
    local op, value = (argument or ""):match("^%s*(%S*)%s*(.-)%s*$")
    if op:lower() ~= "chance" then return false end
    if type(addon.db) ~= "table" then return true end
    local L = addon.Console.L
    if value ~= "" then
        local chance = tonumber(value)
        if not chance or chance ~= chance or chance < 0 or chance > 100
            or chance ~= math.floor(chance) then
            addon.Notify(L("Benutzung: ", "Usage: ", "Utilisation : ") .. slash .. " personal chance 0-100", "error")
            return true
        end
        addon.db.personalTextChance = chance
    end
    addon.Notify(string.format(L("Persönliche Textpriorität: %d%%", "Personal text priority: %d%%",
        "Priorité des textes personnels : %d%%"), addon.GetPersonalTextChance()))
    return true
end



-- Optional locale-specific, per-character overrides. Do not initialize,
-- migrate or delete stored maps: missing/malformed values simply fall back.
function addon.GetLocalizedPersonalTexts()
    local db = addon.db
    if type(db) ~= "table" or type(db.personalTextsByLocale) ~= "table" then return nil end
    local lang = addon.GetOutputLanguage and addon.GetOutputLanguage() or db.outputLanguage
    if lang ~= "deDE" and lang ~= "enUS" and lang ~= "frFR" then lang = "deDE" end
    local pools = db.personalTextsByLocale[lang]
    if type(pools) == "table" then return pools end
end

function addon.GetPersonalTextKeys()
    local result = {}
    local function collect(pools)
        if type(pools) ~= "table" then return end
        for key, pool in pairs(pools) do
            if type(key) == "string" and key:match("^[A-Z][A-Z0-9_]*$") and type(pool) == "table" then
                result[key] = true
            end
        end
    end
    collect(addon.db and addon.db.personalTexts)
    collect(addon.GetLocalizedPersonalTexts())
    return result
end

local function readableName(value)
    if type(issecretvalue) == "function" and issecretvalue(value) then return nil end
    if type(value) == "string" and value ~= "" and not value:find("[%c|]") then return value end
end

-- Validate each localized line before random selection. Legacy class pools
-- keep their established rendering and routing unchanged.
local function choosePersonalLine(pool, target, pet)
    if type(pool) ~= "table" then return nil end
    target, pet = readableName(target), readableName(pet)
    local valid = {}
    local function choose(lines, name)
        if type(lines) ~= "table" then return nil end
        valid = {}
        for _, line in ipairs(lines) do
            if type(line) == "string" and not line:find("[%c|]") then
                local missing = false
                local value = line:gsub("%%(.?)", function(token)
                    if token == "%" then return "%" end
                    if token == "s" and name then return name end
                    if token == "p" and pet then return pet end
                    missing = true
                    return ""
                end)
                local first, last = value:sub(1,1) == "*", value:sub(-1) == "*"
                local payload = first and last and value:sub(2,-2) or value
                payload = payload:match("^%s*(.-)%s*$")
                if not missing and first == last and payload ~= "" and #value <= 255
                    and not value:find("[%c|]") and payload:sub(1,1) ~= "/" and not first then
                    valid[#valid+1] = value
                end
            end
        end
        if #valid > 0 then return valid[math.random(#valid)] end
    end
    return choose(pool, target) or (target and choose(pool.ziel, target))
        or choose(pool.gruppe, target) or choose(pool.ziel, target)
end

function addon.GetLocalizedPersonalText(key, target, pet)
    local pools = addon.GetLocalizedPersonalTexts()
    return pools and choosePersonalLine(pools[key], target, pet) or nil
end

local function ChooseArray(pool, targetName)
    if type(pool) ~= "table" or #pool == 0 then return nil end
    local usable = {}
    for _, text in ipairs(pool) do
        -- WoW already prints its own emote. RPChatMod sends spoken lines only.
        -- Historical *...* pools remain on disk for compatibility but cannot
        -- produce a second /me message through RPChatMod.
        if type(text) == "string" and text ~= ""
            and not (text:sub(1, 1) == "*" and text:sub(-1) == "*") then
            local needsTarget = text:find("%s", 1, true) ~= nil
            if not needsTarget or targetName then
                usable[#usable + 1] = text
            end
        end
    end
    if #usable == 0 then return nil end
    local text = usable[math.random(#usable)]
    if targetName then
        text = text:gsub("%%s", function() return targetName end)
    end
    return text
end

local function ChooseStructured(pool, targetName)
    if type(pool) ~= "table" then return nil end
    if #pool > 0 then return ChooseArray(pool, targetName) end

    -- Mit Ziel zuerst ziel, danach immer gruppe als robuster Fallback.
    if targetName then
        local text = ChooseArray(pool.ziel, targetName)
        if text then return text end
    end
    local text = ChooseArray(pool.gruppe, targetName)
    if text then return text end

    -- Ohne Ziel kann ein ziel-Pool trotzdem zielunabhaengige Eintraege enthalten.
    return ChooseArray(pool.ziel, targetName)
end

local rogueShamanSocialActions = {
    WAVE = true,
    THANK = true,
    SIT = true,
    LAUGH = true,
    SALUTE = true,
}

local function CombineStructured(primary, secondary)
    local combined = { ziel = {}, gruppe = {} }
    for _, pool in ipairs({ primary, secondary }) do
        if type(pool) == "table" then
            if #pool > 0 then
                for _, text in ipairs(pool) do
                    combined.gruppe[#combined.gruppe + 1] = text
                end
            else
                for _, kind in ipairs({ "ziel", "gruppe" }) do
                    if type(pool[kind]) == "table" then
                        for _, text in ipairs(pool[kind]) do
                            combined[kind][#combined[kind] + 1] = text
                        end
                    end
                end
            end
        end
    end
    return combined
end

function addon.GetTextPool(emote)
    local race = addon.GetPlayerRaceToken()
    local _, class = UnitClass("player")
    local lang = addon.GetOutputLanguage()

    local function Find(language)
        -- Einheitliche Prioritaet fuer soziale RP-Texte:
        -- Rasse+Klasse -> Rasse -> Klasse -> Allgemein.
        return addon.GetLocalePoolExact(language, "raceClassTexts", race, class, emote)
            or addon.GetLocalePoolExact(language, "raceTexts", race, emote)
            or addon.GetLocalePoolExact(language, "classTexts", class, emote)
            or addon.GetLocalePoolExact(language, "generalTexts", emote)
    end

    return Find(lang) or Find("deDE")
end

function addon.BuildText(emote)
    local name = UnitExists("target") and UnitName("target") or nil
    local race = addon.GetPlayerRaceToken()
    local _, class = UnitClass("player")
    local lang = addon.GetOutputLanguage()
    local function personalText()
        local personal = addon.GetLocalizedPersonalText(emote, name)
        local legacy = addon.db and addon.db.personalTexts
        if not personal and type(legacy) == "table" then personal = choosePersonalLine(legacy[emote], name) end
        if personal then return personal end
    end
    local function standardText()
        -- Try specific speech pools first, but skip legacy pools containing only
        -- *emote* descriptions. Do not override or rewrite user-authored files.
        for _, language in ipairs(lang == "deDE" and {"deDE"} or {lang, "deDE"}) do
            local data = addon.localeData[language]
            if data then
                local function Try(pool)
                    return ChooseStructured(pool, name)
                end
                local raceClassPool = addon.GetLocalePoolExact(language, "raceClassTexts", race, class, emote)
                local racePool = addon.GetLocalePoolExact(language, "raceTexts", race, emote)
                local classPool = addon.GetLocalePoolExact(language, "classTexts", class, emote)
                local specificPool = raceClassPool or racePool
                if specificPool and classPool
                    and (class == "ROGUE" or class == "SHAMAN")
                    and rogueShamanSocialActions[emote] then
                    specificPool = CombineStructured(specificPool, classPool)
                end
                local line = Try(specificPool)
                if not line and raceClassPool then
                    line = Try(racePool)
                end
                line = line or Try(classPool)
                    or Try(addon.GetLocalePoolExact(language, "generalTexts", emote))
                if line then return line end
            end
        end
        return nil
    end
    return addon.SelectPersonalOrStandard(personalText, standardText)
end

addon.ChooseStructuredText = ChooseStructured
addon.GetText = addon.BuildText

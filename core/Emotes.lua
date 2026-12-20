-- SPDX-License-Identifier: MPL-2.0
-- Copyright (c) 2026 Hannes Weichselbaum
--
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

-- Animation und Ablauf eines RP-Emotes.
local _, addon = ...
local L = addon.Console.L

local EMOTE_ALIASES = {
    APPLAUSE = "APPLAUD", BRAVO = "APPLAUD", CLAP = "APPLAUD",
    APOLOGIZE = "SORRY", MAD = "ANGRY", LOL = "LAUGH", ROFL = "LAUGH",
    BYE = "FAREWELL", GOODBYE = "FAREWELL",
    GREET = "HELLO", GREETINGS = "HELLO", HI = "HELLO",
    THANKS = "THANK", TY = "THANK", THANKYOU = "THANK",
    NOD = "YES", CONGRATULATE = "CONGRATS", CONGRATULATIONS = "CONGRATS",
    LAY = "SLEEP", LIE = "SLEEP", LAYDOWN = "SLEEP", LIEDOWN = "SLEEP",
    -- Alternate commands from the historical German Chefkoch emote list.
    CURT = "CURTSEY", SHIV = "SHIVER", YAY = "HAPPY",

}
function addon.ResolveEmoteAlias(emote)
    return EMOTE_ALIASES[emote] or emote
end

-- The WoW client does not consistently support short forms such as /curt
-- and /shiv. Send the established native token when invoking DoEmote, while
-- keeping the requested shortcut available via /rc.
local NATIVE_EMOTE_ALIASES = {
    CURT = "CURTSEY", SHIV = "SHIVER", YAY = "HAPPY",
}

function addon.PlayEmote(emote)
    if type(emote) ~= "string" or emote == "" or type(DoEmote) ~= "function" then
        return
    end
    -- Execute only within the caller's action; never defer a native emote to a timer.
    DoEmote(emote)
end

local function IsTextAllowed()
    if not addon.CooldownReady() then
        UIErrorsFrame:AddMessage(
            string.format(
                "RP-Text auf Abklingzeit. Noch %.1fs.",
                addon.GetRemainingCooldown()
            ),
            1.0, 0.1, 0.1, 1.0
        )
        return false
    end
    if math.random(1, 100) > addon.db.textChance then
        UIErrorsFrame:AddMessage(
            "RP-Text nicht ausgelöst.",
            1.0, 0.8, 0.0, 1.0
        )
        return false
    end
    return true
end

function addon.DoEmote(emote)
    if not addon.ready then
        addon.Notify(L("Noch nicht geladen. Bitte wartet auf PLAYER_LOGIN.", "Not loaded yet. Wait for PLAYER_LOGIN.", "Pas encore chargé. Attendez PLAYER_LOGIN."))
        return false
    end
    if type(emote) ~= "string" or emote == "" then
        addon.Notify(L("Kein Emote angegeben.", "No emote specified.", "Aucune emote indiquée."), "warning")
        return false
    end
    emote = emote:upper()
    local key = addon.ResolveEmoteAlias(emote)
    local customOnly = addon.GetPersonalTextKeys and addon.GetPersonalTextKeys()[key]
        and not addon.GetTextPool(key)
    if addon.db.nativeEmotes and not customOnly then
        -- The client performs the real emote (animation + standard emote line).
        -- Addon speech is independent of the client's native message.
        addon.PlayEmote(NATIVE_EMOTE_ALIASES[emote] or emote)
    end
    if not IsTextAllowed() then
        return false
    end
    local text = addon.BuildText(key)
    if not text then
        addon.Notify(L("Kein Text für ", "No text for ", "Aucun texte pour ") .. emote .. L(" vorhanden.", " available.", " disponible."), "error")
        return false
    end
    if not addon.SendText(text) then
        return false
    end
    addon.StartCooldown()
    return true
end

addon.TryText = addon.DoEmote

function RPChatMod_PlayEmote(emote)
    return addon.PlayEmote(emote)
end

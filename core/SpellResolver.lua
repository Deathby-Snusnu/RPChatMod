-- SPDX-License-Identifier: MPL-2.0
-- Read-only lookup. Never dispatch a class addon or infer a key from a name.
local _, addon = ...
local L = addon.Console.L
local function readable(v)
    return type(issecretvalue)=="function" and not issecretvalue(v)
end
local function validID(id)
    return readable(id) and type(id)=="number" and id==id and id>0
        and id<math.huge and id%1==0
end
local function safeName(value)
    if readable(value) and type(value)=="string" and #value>0
        and #value<=120 and not value:find("[%c|]") then return value end
end
local function clientName(id)
    -- Only called by an explicit local diagnostic command, never an event.
    if type(C_Spell)~="table" then return nil end
    local ok,name=pcall(function()
        if type(C_Spell.GetSpellName)=="function" then
            local n=safeName(C_Spell.GetSpellName(id))
            if n then return n end
        end
        if type(C_Spell.GetSpellInfo)=="function" then
            local info=C_Spell.GetSpellInfo(id)
            if readable(info) and type(info)=="table" then return safeName(info.name) end
        end
    end)
    if ok then return name end
end
local function playerClass()
    if type(UnitClass)~="function" then return nil end
    local ok,_,class=pcall(UnitClass,"player")
    if ok and readable(class) and type(class)=="string" then return class end
end
function addon.ResolveSpell(id)
    if not validID(id) then return {status="invalid"} end
    local entry=addon.LookupSpellRegistry(id)
    local result={id=id,name=clientName(id),status="unknown"}
    if not entry then return result end
    result.rank=entry.rank
    if entry.class=="PROFESSION" then
        result.status="profession"
        result.activity=entry.key
    elseif entry.class=="RACIAL" then
        -- Classification only; no permission to dispatch and no race lookup.
        result.status="racial"
        result.activity=entry.key
    elseif entry.class==playerClass() then
        result.status="mapped"
        result.class=entry.class
        result.addon=entry.addon
        result.key=entry.key
    else
        result.status="other_class"
        result.class=entry.class
    end
    return result
end
function addon.DescribeSpell(id)
    local r=addon.ResolveSpell(id)
    if r.status=="invalid" then return L("Ungültige oder geschützte Zauber-ID.", "Invalid or protected spell ID.", "ID de sort invalide ou protégé.") end
    local line=tostring(r.id).." | "..(r.name or L("Name nicht verfügbar", "Name unavailable", "Nom indisponible"))
    if r.rank then line=line..L(" | Rang ", " | Rank ", " | Rang ")..r.rank end
    if r.status=="mapped" then return line.." | "..r.addon..":"..r.key, r.status end
    if r.status=="profession" then return line..L(" | Beruf/Aktivität: ", " | Profession/activity: ", " | Métier/activité : ")..r.activity, r.status end
    if r.status=="racial" then return line..L(" | Volksfähigkeit: ", " | Racial ability: ", " | Technique raciale : ")..r.activity, r.status end
    if r.status=="other_class" then return line..L(" | Andere/unklare Klasse: ", " | Other/uncertain class: ", " | Autre classe/classe incertaine : ")..r.class, r.status end
    return line..L(" | Nicht zugeordnet", " | Unmapped", " | Non associé"),r.status
end

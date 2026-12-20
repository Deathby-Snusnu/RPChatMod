-- SPDX-License-Identifier: MPL-2.0
-- Read-only dispatch and explicitly requested, target-neutral preview.
-- No class action, target/pet API, cooldown, timer or chat transport is called.
local _, addon = ...
local L = addon.Console.L
local owners = {
    PALADIN="PaladinRP", HUNTER="JaegerRP", DRUID="DruidenRP", WARLOCK="HexerRP",
    MAGE="MagierRP", WARRIOR="KriegerRP", PRIEST="PriesterRP",
    ROGUE="SchurkenRP", SHAMAN="SchamanenRP",
}
local function readable(v)
    return type(issecretvalue)=="function" and not issecretvalue(v)
end
local function get(value,key)
    if readable(value) and type(value)=="table" and key~=nil then
        local v=rawget(value,key)
        if readable(v) then return v end
    end
end
local function route(id)
    local result=addon.ResolveSpell(id)
    if result.status~="mapped" then return result end
    if owners[result.class]~=result.addon or type(result.key)~="string"
        or not result.key:match("^[A-Z][A-Z0-9_]*$") then
        result.status="invalid_route"
        return result
    end
    local classAddon=get(_G,result.addon)
    if type(classAddon)~="table" then
        result.status="missing_addon"
    elseif get(classAddon,"ready")~=true or type(get(classAddon,"db"))~="table" then
        result.status="not_ready"
    else
        result.status="ready"
        return result,classAddon
    end
    return result
end
function addon.ResolveDispatch(id)
    local result=route(id)
    return result
end

local function neutralLine(line)
    if not readable(line) or type(line)~="string" or #line>1024
        or line:find("[%c|]") then return nil end
    -- Interpret literal %% only; reject unresolved substitutions, including
    -- format specifiers we do not understand. Never guess a target or pet.
    local unresolved=false
    line=line:gsub("%%(.)",function(token)
        if token=="%" then return "%" end
        if token:match("[A-Za-z0-9%+%-%.#]") then unresolved=true end
        return "%"..token
    end)
    if unresolved then return nil end
    line=line:match("^%s*(.-)%s*$")
    if line=="" then return nil end
    local emote=line:sub(1,1)=="*"
    if emote~=(line:sub(-1)=="*") then return nil end
    if emote then line=line:sub(2,-2):match("^%s*(.-)%s*$") end
    if line=="" or #line>255 or line:sub(1,1)=="/" then return nil end
    return line,emote and "EMOTE" or "SPEECH"
end
local function pick(pool)
    if type(pool)~="table" then return nil end
    -- Structured target-only pools are intentionally excluded, even if a
    -- particular line happens not to contain a placeholder.
    local lines=get(pool,"gruppe") or pool
    if type(lines)~="table" then return nil end
    local usable={}
    for i=1,math.min(#lines,2048) do
        local line,kind=neutralLine(get(lines,i))
        if line then usable[#usable+1]={text=line,kind=kind} end
    end
    if #usable>0 then return usable[math.random(#usable)] end
end
local function enabled(chance)
    return type(chance)=="number" and chance>0 and chance<=100
        and math.random(100)<=chance
end
local function language(module,db)
    local lang=get(module,"runtimeOutputLanguage") or get(db,"outputLanguage")
    if lang=="deDE" or lang=="enUS" or lang=="frFR" then return lang end
    return "deDE"
end
local function playerRace(moduleName)
    if type(UnitRace)~="function" then return nil end
    local ok,_,race,id=pcall(UnitRace,"player")
    if not ok or not readable(race) or type(race)~="string" then return nil end
    if race=="Scourge" then race="Undead" end
    if race:lower():find("skyborne",1,true) then
        race="Skyborne"
        if moduleName=="JaegerRP" or moduleName=="DruidenRP" then
            if readable(id) and id==95 then race="SkyborneHighOrder"
            elseif readable(id) and id==96 then race="SkyborneWindshaper" end
        end
    end
    if moduleName=="SchurkenRP" or moduleName=="SchamanenRP" then
        race=race:upper():gsub("[^A-Z_]", "")
        if race=="HIGHELF" then race="HIGH_ELF" end
        if race=="WINDSHAPER" then race="SKYBORNE" end
        return race
    end
    if moduleName=="MagierRP" or moduleName=="KriegerRP" or moduleName=="PriesterRP" then
        race=race:upper()
        if race=="HIGHELF" then race="HIGH_ELF" end
        if race=="SKYBORNE" and moduleName~="MagierRP" then race="NIGHTELF" end
    end
    return race
end
local function standardPool(data,key,paladin)
    if not paladin then return get(get(data,"texts"),key) end
    local baseKey=key:match("^GREATER_(.+)$")
    if baseKey then
        local pool=get(get(data,"GreaterBlessings"),baseKey)
        if pool then return pool end
    end
    for _,group in ipairs({"Blessings","GreaterBlessings","Auras","Seals","Abilities"}) do
        local pool=get(get(data,group),key)
        if pool then return pool end
    end
end
local function musicPool(module,lang,key,race)
    local ref=get(get(module,"musicRPReferences"),key)
    local requiredRace=get(ref,"race")
    if requiredRace and requiredRace~=race then return nil end
    local lines=pick(get(get(get(module,"musicRP"),lang),key))
    if lines then return lines end
    local extra=get(get(get(module,"musicRPBonus"),lang),key)
    if type(extra)=="table" then
        for i=1,math.min(#extra,128) do
            lines=pick(get(extra,i))
            if lines then return lines end
        end
    end
end
function addon.PreviewSpell(id)
    local result,module=route(id)
    if not module then return result end
    local db=get(module,"db")
    local key=result.key
    local lang=language(module,db)
    local paladin=result.class=="PALADIN"
    local function finish(sample,source,actualLanguage)
        result.status="preview"
        result.text=sample.text
        result.kind=sample.kind
        result.source=source
        result.language=actualLanguage
        return result
    end
    local sample=pick(get(get(get(db,"personalTextsByLocale"),lang),key))
    if sample then return finish(sample,"personal",lang) end
    sample=pick(get(get(db,"personalTexts"),key))
    if sample then return finish(sample,"personal",nil) end
    local race=playerRace(result.addon)
    local music=get(db,"musicEnabled")==true and enabled(get(db,"musicChance"))
    local racial=enabled(get(db,"racialTextChance"))
    local languages={lang}
    if lang~="deDE" then languages[2]="deDE" end
    if music then
        for _,code in ipairs(languages) do
            sample=musicPool(module,code,key,race)
            if sample then return finish(sample,"music",code) end
        end
    end
    for _,code in ipairs(languages) do
        local data=get(get(module,"localeData"),code)
        if racial and race then
            local races=get(data,paladin and "Racial" or "racial")
            sample=pick(get(get(races,race),key))
            if not sample and (race=="SkyborneHighOrder" or race=="SkyborneWindshaper") then
                sample=pick(get(get(races,"Skyborne"),key))
            end
            if sample then return finish(sample,"racial",code) end
        end
        sample=pick(standardPool(data,key,paladin))
        if sample then return finish(sample,"standard",code) end
    end
    result.status="no_neutral_text"
    return result
end

local labels={
    invalid=L("Ungültige oder geschützte Zauber-ID", "Invalid or protected spell ID", "ID de sort invalide ou protégé"),
    unknown=L("Nicht zugeordnet", "Unmapped", "Non associé"), other_class=L("Andere/unklare Klasse", "Other/uncertain class", "Autre classe/classe incertaine"),
    profession=L("Berufsaktivität (noch kein Routing)", "Profession activity (no routing yet)", "Activité de métier (pas encore de routage)"), racial=L("Volksfähigkeit (noch kein Routing)", "Racial ability (no routing yet)", "Technique raciale (pas encore de routage)"),
    invalid_route=L("Ungültige Routing-Metadaten", "Invalid routing metadata", "Métadonnées de routage invalides"), missing_addon=L("Klassen-Addon nicht geladen", "Class addon not loaded", "Extension de classe non chargée"),
    not_ready=L("Klassen-Addon noch nicht bereit", "Class addon not ready yet", "Extension de classe pas encore prête"), ready=L("Klassen-Addon bereit", "Class addon ready", "Extension de classe prête"),
    no_neutral_text=L("Kein geeigneter zielneutraler Text", "No suitable target-neutral text", "Aucun texte adapté sans cible"),
}
function addon.DescribeDispatch(id,preview,manual)
    local result=preview and addon.PreviewSpell(id) or addon.ResolveDispatch(id)
    local label=(manual and L("Manuelle ID", "Manual ID", "ID manuel") or L("Letzte lesbare ID", "Last readable ID", "Dernier ID lisible"))
    local line=L("RPDispatcher (nur lokal, ", "RPDispatcher (local only, ", "RPDispatcher (local uniquement, ")..label.."): "..tostring(result.id or "-")
    if result.addon and result.key then line=line.." | "..result.addon..":"..result.key end
    if result.activity then line=line.." | "..result.activity end
    if result.status~="preview" then
        addon.Notify(line.." | "..(labels[result.status] or result.status))
        return
    end
    addon.Notify(line.." | "..result.source..(result.language and " / "..result.language or ""))
    addon.Notify(L("Vorschau [", "Preview [", "Aperçu [")..result.kind.."]: "..result.text)
end

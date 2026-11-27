local _, ns = ...

local DB = LibQuestieDB

local ok, err = DB.RequireContract(4)
if not ok then
  print("|cffff7a5cQuest Giver Map|r: " .. err)
  return
end

local Quest, Npc, Object = DB.Quest, DB.Npc, DB.Object
local Enum = DB.Enum

local DUNGEON_TAG = 81
local SOON_LEVELS = 5
local BATTLEGROUNDS = { [2597] = true, [3277] = true, [3358] = true }

local EVENTS = {}
for _, name in ipairs({
  "WINTER_VEIL", "HARVEST_FESTIVAL", "CHILDRENS_WEEK", "LOVE_IS_IN_THE_AIR", "PILGRIMS_BOUNTY", "NOBLEGARDEN",
  "BREWFEST", "MIDSUMMER", "LUNAR_FESTIVAL", "DARKMOON_FAIRE", "DAY_OF_THE_DEAD", "SEASONAL", "HALLOWS_END",
  "INVASION", "AHN_QIRAJ_WAR",
}) do
  EVENTS[Enum.sortKeys[name]] = true
end

local BELOW_NEUTRAL = {
  [87] = true, [576] = true, [910] = true, [941] = true, [970] = true, [978] = true, [1015] = true, [1171] = true,
}

local PROFESSION_ICONS = {
  [129] = "Spell_Holy_SealOfSacrifice",
  [164] = "Trade_BlackSmithing",
  [165] = "INV_Misc_ArmorKit_17",
  [171] = "Trade_Alchemy",
  [182] = "Spell_Nature_NatureTouchGrow",
  [185] = "INV_Misc_Food_15",
  [186] = "Trade_Mining",
  [197] = "Trade_Tailoring",
  [202] = "Trade_Engineering",
  [333] = "Trade_Engraving",
  [356] = "Trade_Fishing",
  [393] = "INV_Misc_Pelt_Wolf_01",
  [762] = "Spell_Nature_Swiftness",
}

local DUNGEON_BADGE = { key = "dungeon", atlas = "Dungeon" }

local QuestGiverMap = { turnedIn = {} }
_G.QuestGiverMap = QuestGiverMap

BINDING_HEADER_QUESTGIVERMAP = "Quest Giver Map"
BINDING_NAME_QUESTGIVERMAP_LOWLEVEL = "Toggle low-level quests"
BINDING_NAME_QUESTGIVERMAP_LEVELS = "Toggle quest levels"
BINDING_NAME_QUESTGIVERMAP_SOON = "Toggle soon available quests"

local function HidesLowLevel()
  return QuestGiverMapDB and QuestGiverMapDB.hideLowLevel or false
end

local function ShowsLevels()
  return QuestGiverMapDB and QuestGiverMapDB.showLevels or false
end

local function ShowsSoon()
  return QuestGiverMapDB and QuestGiverMapDB.showSoon or false
end

local function HasBit(mask, flag)
  return mask % (flag * 2) >= flag
end

local areaToMap
local function AreaToMap()
  if areaToMap then return areaToMap end
  areaToMap = {}
  local private = DB.Support.Get("ZoneDB").private
  for _, name in ipairs({ "areaIdToUiMapId", "areaIdToUiMapIdOverride" }) do
    for area, map in pairs(assert(loadstring(private[name]))()) do
      areaToMap[area] = map
    end
  end
  return areaToMap
end

local dungeonAreas
local function DungeonAreas()
  if dungeonAreas then return dungeonAreas end
  dungeonAreas = {}
  for area, dungeon in pairs(DB.Support.Get("ZoneDB").private.dungeons) do
    if not BATTLEGROUNDS[area] then
      dungeonAreas[area] = true
      for _, alternative in ipairs(dungeon[2] or {}) do
        dungeonAreas[alternative] = true
      end
    end
  end
  return dungeonAreas
end

local function TrivialRange()
  if C_QuestLog.GetTrivialRange then return C_QuestLog.GetTrivialRange() end
  return GetQuestGreenRange()
end

local function Color(p, questLevel)
  local diff = questLevel - p.level
  if diff >= 5 then return 1, 0.1, 0.1 end
  if diff >= 3 then return 1, 0.5, 0.25 end
  if diff >= -2 then return 1, 0.82, 0 end
  if questLevel >= p.minLevel then return 0.25, 0.75, 0.25 end
  return 0.75, 0.75, 0.75
end

local function Skills()
  local skills = {}
  if C_SkillInfo and C_SkillInfo.GetNumSkillLines then
    for i = C_SkillInfo.GetNumSkillLines(), 1, -1 do
      local line = C_SkillInfo.GetSkillLineInfo(i)
      if line and line.isHeader and line.isCollapsed then
        C_SkillInfo.ExpandSkillHeader(i)
      end
    end
    for i = 1, C_SkillInfo.GetNumSkillLines() do
      local line = C_SkillInfo.GetSkillLineInfo(i)
      if line and not line.isHeader and line.skillID then
        skills[line.skillID] = line.rank
      end
    end
    return skills
  end
  local byName = {}
  for key, id in pairs(Enum.professionKeys) do
    byName[key:gsub("_", " "):lower()] = id
  end
  for i = GetNumSkillLines(), 1, -1 do
    local _, isHeader, isExpanded = GetSkillLineInfo(i)
    if isHeader and not isExpanded then
      ExpandSkillHeader(i)
    end
  end
  for i = 1, GetNumSkillLines() do
    local name, isHeader, _, rank = GetSkillLineInfo(i)
    local id = name and not isHeader and byName[name:lower()]
    if id then
      skills[id] = rank
    end
  end
  return skills
end

local function Standing(faction)
  if C_Reputation and C_Reputation.GetFactionDataByID then
    local data = C_Reputation.GetFactionDataByID(faction)
    return data and data.currentStanding
  end
  local name, _, _, _, _, standing = GetFactionInfoByID(faction)
  return name and standing
end

local function Player()
  local completed = {}
  for _, id in ipairs(C_QuestLog.GetAllCompletedQuestIDs()) do
    completed[id] = true
  end
  for id in pairs(QuestGiverMap.turnedIn) do
    completed[id] = true
  end
  local active = setmetatable({}, {
    __index = function(t, id)
      local on = C_QuestLog.IsOnQuest(id) or false
      t[id] = on
      return on
    end,
  })
  local classFile = UnitClassBase("player")
  local _, _, race = UnitRace("player")
  local level = math.max(UnitLevel("player"), QuestGiverMap.level or 0)
  return {
    completed = completed,
    active = active,
    level = level,
    minLevel = level - TrivialRange(),
    race = Enum.raceMaskById[race],
    class = Enum.classKeys[classFile],
    classFile = classFile,
    skills = Skills(),
    standings = {},
  }
end

local function StandingOf(p, faction)
  local standing = p.standings[faction]
  if standing == nil then
    standing = Standing(faction) or (BELOW_NEUTRAL[faction] and -36000 or 0)
    p.standings[faction] = standing
  end
  return standing
end

local function Taken(p, id)
  return id and id ~= 0 and (p.completed[id] or p.active[id])
end

local function AnyTaken(p, ids)
  for _, id in ipairs(ids or {}) do
    if Taken(p, id) then return true end
  end
  return false
end

local function PreQuestGroupDone(p, ids)
  for _, id in ipairs(ids) do
    if id < 0 then
      if not p.completed[-id] then return false end
    elseif not p.completed[id] then
      local done = false
      for _, ex in ipairs(Quest.exclusiveTo(id) or {}) do
        if p.completed[ex] then done = true end
      end
      if not done then return false end
    end
  end
  return true
end

local function HasSpecialization(p, spec)
  for key, profession in pairs(Enum.professionKeys) do
    if profession == spec then
      for specKey, spell in pairs(Enum.specializationKeys) do
        if specKey:find("^" .. key .. "_") and IsSpellKnown(spell) then return false end
      end
      return p.skills[spec] ~= nil
    end
  end
  return IsSpellKnown(spec)
end

local function QuestLevel(p, id)
  local level = Quest.questLevel(id)
  if level == -1 then return math.max(p.level, Quest.requiredLevel(id) or 0) end
  if level and level > 0 then return level end
  return Quest.requiredLevel(id) or p.level
end

local function RequiredLevel(p, id)
  local level = Quest.requiredLevel(id)
  if level and level > 0 then return level end
  return QuestLevel(p, id)
end

local function Available(p, id)
  if ns.hidden[id] or p.completed[id] or p.active[id] then return false end
  if not Quest.name(id) or EVENTS[Quest.zoneOrSort(id)] then return false end

  if RequiredLevel(p, id) > p.level + (ShowsSoon() and SOON_LEVELS or 0) then return false end
  local requiredMaxLevel = Quest.requiredMaxLevel(id)
  if requiredMaxLevel and requiredMaxLevel > 0 and requiredMaxLevel < p.level then return false end
  if HidesLowLevel() and QuestLevel(p, id) < p.minLevel then return false end

  local races = Quest.requiredRaces(id)
  if races and races ~= 0 and not (p.race and HasBit(races, p.race)) then return false end
  local classes = Quest.requiredClasses(id)
  if classes and classes ~= 0 and not (p.class and HasBit(classes, p.class)) then return false end

  local skill = Quest.requiredSkill(id)
  if skill and not (p.skills[skill[1]] and p.skills[skill[1]] >= skill[2]) then return false end
  if Quest.requiredRanks(id) then return false end
  local minRep = Quest.requiredMinRep(id)
  if minRep and StandingOf(p, minRep[1]) < minRep[2] then return false end
  local maxRep = Quest.requiredMaxRep(id)
  if maxRep and StandingOf(p, maxRep[1]) >= maxRep[2] then return false end
  local specialization = Quest.requiredSpecialization(id)
  if specialization and specialization > 0 and not HasSpecialization(p, specialization) then return false end
  local spell = Quest.requiredSpell(id)
  if spell and spell ~= 0 and (spell > 0) ~= (IsSpellKnown(math.abs(spell)) and true or false) then
    return false
  end

  local preQuestSingle = Quest.preQuestSingle(id)
  if preQuestSingle and next(preQuestSingle) then
    local done = false
    for _, pre in ipairs(preQuestSingle) do
      if p.completed[pre] then done = true end
    end
    if not done then return false end
  else
    local preQuestGroup = Quest.preQuestGroup(id)
    if preQuestGroup and not PreQuestGroupDone(p, preQuestGroup) then return false end
  end

  local parent = Quest.parentQuest(id)
  if parent and parent ~= 0 and not p.active[parent] then return false end
  if Taken(p, Quest.nextQuestInChain(id)) then return false end
  if AnyTaken(p, Quest.exclusiveTo(id)) then return false end
  if Taken(p, Quest.breadcrumbForQuestId(id)) then return false end
  for _, breadcrumb in ipairs(Quest.breadcrumbs(id) or {}) do
    if p.active[breadcrumb] then return false end
  end
  local disabledBy = Quest.disabledByQuest(id)
  if disabledBy and disabledBy ~= 0 and p.active[disabledBy] then return false end
  local until_ = Quest.availableUntilCompleted(id)
  if until_ and until_ ~= 0 and p.completed[until_] then return false end
  local startingWith = Quest.availableStartingWith(id)
  if startingWith and startingWith ~= 0 and not Taken(p, startingWith) then return false end
  return true
end

local function IsDungeon(id)
  if DungeonAreas()[Quest.zoneOrSort(id)] then return true end
  local tag = C_QuestLog.GetQuestTagInfo and C_QuestLog.GetQuestTagInfo(id)
  return tag ~= nil and tag.tagID == DUNGEON_TAG
end

local function Badges(p, id)
  local badges = {}
  local classes = Quest.requiredClasses(id)
  if classes and classes ~= 0 and classes ~= Enum.classKeys.ALL_CLASSES then
    table.insert(badges, {
      key = "class",
      texture = "Interface\\TargetingFrame\\UI-Classes-Circles",
      coords = CLASS_ICON_TCOORDS[p.classFile],
    })
  end
  local skill = Quest.requiredSkill(id)
  local profession = skill and skill[1] or Quest.requiredSpecialization(id)
  if profession and profession > 0 then
    table.insert(badges, {
      key = "profession" .. profession,
      texture = "Interface\\Icons\\" .. (PROFESSION_ICONS[profession] or "INV_Misc_QuestionMark"),
    })
  end
  if IsDungeon(id) then
    table.insert(badges, DUNGEON_BADGE)
  end
  return badges
end

local function AddGiver(byMap, givers, entity, kind, giverId, quest)
  local key = kind .. giverId
  local giver = givers[key]
  if not giver then
    giver = { name = entity.name(giverId), quests = {}, badges = {}, badgeKeys = {} }
    givers[key] = giver
    local maps = AreaToMap()
    for area, spawns in pairs(entity.spawns(giverId) or {}) do
      local map = maps[area]
      if map and map ~= 0 then
        for _, spawn in ipairs(spawns) do
          if spawn[1] >= 0 and spawn[2] >= 0 then
            byMap[map] = byMap[map] or {}
            table.insert(byMap[map], { giver = giver, x = spawn[1] / 100, y = spawn[2] / 100 })
          end
        end
      end
    end
  end
  table.insert(giver.quests, quest)
  if not quest.soon then
    giver.available = true
  end
  for _, badge in ipairs(quest.badges) do
    if not giver.badgeKeys[badge.key] then
      giver.badgeKeys[badge.key] = true
      table.insert(giver.badges, badge)
    end
  end
end

local byMap
function QuestGiverMap.Givers()
  if byMap then return byMap end
  local p = Player()
  local result = {}
  local givers = {}
  for _, id in ipairs(Quest.GetAllIds()) do
    if Available(p, id) then
      local quest = { id = id, name = Quest.name(id), level = QuestLevel(p, id), badges = Badges(p, id) }
      quest.required = RequiredLevel(p, id)
      quest.soon = quest.required > p.level
      quest.r, quest.g, quest.b = Color(p, quest.level)
      local startedBy = Quest.startedBy(id) or {}
      for _, npc in ipairs(startedBy[1] or {}) do
        AddGiver(result, givers, Npc, "npc", npc, quest)
      end
      for _, object in ipairs(startedBy[2] or {}) do
        AddGiver(result, givers, Object, "object", object, quest)
      end
    end
  end
  for _, giver in pairs(givers) do
    table.sort(giver.quests, function(a, b)
      if a.level ~= b.level then return a.level < b.level end
      return a.name < b.name
    end)
  end
  byMap = result
  return byMap
end

local function InlineIcons(badges)
  local icons = ""
  for _, badge in ipairs(badges) do
    local c = badge.coords
    if badge.atlas then
      icons = icons .. format("|A:%s:0:0|a ", badge.atlas)
    elseif c then
      icons = icons .. format("|T%s:0:0:0:0:256:256:%d:%d:%d:%d|t ", badge.texture, c[1] * 256, c[2] * 256, c[3] * 256,
        c[4] * 256)
    else
      icons = icons .. format("|T%s:0|t ", badge.texture)
    end
  end
  return icons
end

local function ShowTooltip(tooltip, pin)
  tooltip:SetOwner(pin, "ANCHOR_RIGHT")
  tooltip:SetText(pin.giver.name or "?")
  for _, quest in ipairs(pin.giver.quests) do
    local soon = quest.soon and format(" |cff9d9d9d(from level %d)|r", quest.required) or ""
    tooltip:AddLine(format("%s[%d] %s%s", InlineIcons(quest.badges), quest.level, quest.name, soon), quest.r,
      quest.g, quest.b)
  end
  tooltip:Show()
end

local holder
local pins = {}

local function Pin(i)
  local pin = pins[i]
  if pin then return pin end
  pin = CreateFrame("Frame", nil, holder)
  pin:SetSize(16, 16)
  pin.Icon = pin:CreateTexture(nil, "ARTWORK")
  pin.Icon:SetAllPoints()
  pin.Icon:SetAtlas("QuestNormal")
  pin.Badges = {}
  for b = 1, 3 do
    local badge = pin:CreateTexture(nil, "OVERLAY")
    badge:SetSize(10, 10)
    badge:SetPoint("LEFT", pin, "RIGHT", (b - 1) * 10 - 3, 0)
    pin.Badges[b] = badge
  end
  pin.Level = pin:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmallOutline")
  pin.Level:SetPoint("TOP", pin, "BOTTOM", 0, 1)
  pin:SetMouseMotionEnabled(true)
  pin:SetScript("OnEnter", function(self) ShowTooltip(GameTooltip, self) end)
  pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
  pins[i] = pin
  return pin
end

local gamepadTooltip = CreateFrame("GameTooltip", "QuestGiverMapGamepadTooltip", UIParent, "GameTooltipTemplate")
local pointed
local sinceUpdate = 0

local function PinUnderGamepadCursor()
  local container = WorldMapFrame.ScrollContainer
  if not (InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()
        and not GetCVarBool("GamepadDisableTooltips") and SoftCursor and SoftCursor:IsShown()
        and container.GetGamepadCursorPosition) then
    return
  end
  local x, y = container:GetGamepadCursorPosition()
  local found, nearest = nil, 12 * 12
  for _, pin in ipairs(pins) do
    if pin:IsShown() then
      local cx, cy = pin:GetCenter()
      local distance = (cx - x) ^ 2 + (cy - y) ^ 2
      if distance <= nearest then
        found, nearest = pin, distance
      end
    end
  end
  return found
end

local function FollowGamepadCursor(_, elapsed)
  sinceUpdate = sinceUpdate + elapsed
  if sinceUpdate < 0.05 then return end
  sinceUpdate = 0
  local pin = PinUnderGamepadCursor()
  if pin == pointed then return end
  pointed = pin
  if pin then
    ShowTooltip(gamepadTooltip, pin)
  else
    gamepadTooltip:Hide()
  end
end

local function Draw()
  gamepadTooltip:Hide()
  pointed = nil
  for _, pin in ipairs(pins) do
    pin:Hide()
  end
  if not WorldMapFrame:IsShown() then return end
  local canvas = WorldMapFrame:GetCanvas()
  if not holder then
    holder = CreateFrame("Frame", nil, canvas)
    holder:SetAllPoints(canvas)
    holder:SetFrameLevel(WorldMapFrame:GetPinFrameLevelsManager():GetValidFrameLevel("PIN_FRAME_LEVEL_AREA_POI"))
    holder:SetScript("OnUpdate", FollowGamepadCursor)
  end
  local width, height = canvas:GetSize()
  local scale = WorldMapFrame:GetCanvasScale()
  for i, data in ipairs(QuestGiverMap.Givers()[WorldMapFrame:GetMapID()] or {}) do
    local pin = Pin(i)
    local quests = data.giver.quests
    local first, last = quests[1], quests[#quests]
    pin.giver = data.giver
    pin.Icon:SetDesaturated(not data.giver.available)
    pin:SetScale(1 / scale)
    pin:ClearAllPoints()
    pin:SetPoint("CENTER", holder, "TOPLEFT", data.x * width * scale, -data.y * height * scale)
    pin.Level:SetText(first.level == last.level and first.level or first.level .. "-" .. last.level)
    pin.Level:SetTextColor(last.r, last.g, last.b)
    pin.Level:SetShown(ShowsLevels())
    for b, badge in ipairs(pin.Badges) do
      local info = data.giver.badges[b]
      if info then
        if info.atlas then
          badge:SetAtlas(info.atlas)
        else
          badge:SetTexture(info.texture)
          badge:SetTexCoord(unpack(info.coords or { 0, 1, 0, 1 }))
        end
        badge:Show()
      else
        badge:Hide()
      end
    end
    pin:Show()
  end
end

function QuestGiverMap.ToggleLowLevel()
  QuestGiverMapDB = QuestGiverMapDB or {}
  QuestGiverMapDB.hideLowLevel = not QuestGiverMapDB.hideLowLevel
  byMap = nil
  print(format("|cffffd100Quest Giver Map|r: low-level quests %s", HidesLowLevel() and "hidden" or "shown"))
  Draw()
end

function QuestGiverMap.ToggleLevels()
  QuestGiverMapDB = QuestGiverMapDB or {}
  QuestGiverMapDB.showLevels = not QuestGiverMapDB.showLevels
  print(format("|cffffd100Quest Giver Map|r: quest levels %s", ShowsLevels() and "shown" or "hidden"))
  Draw()
end

function QuestGiverMap.ToggleSoon()
  QuestGiverMapDB = QuestGiverMapDB or {}
  QuestGiverMapDB.showSoon = not QuestGiverMapDB.showSoon
  byMap = nil
  print(format("|cffffd100Quest Giver Map|r: soon available quests %s", ShowsSoon() and "shown" or "hidden"))
  Draw()
end

local function Option(category, variable, label, default, get, toggle)
  local setting = Settings.RegisterProxySetting(category, "QUESTGIVERMAP_" .. variable, "boolean", label, default, get,
    function(value)
      if value ~= get() then toggle() end
    end)
  Settings.CreateCheckbox(category, setting)
end

local category = Settings.RegisterVerticalLayoutCategory("Quest Giver Map")
Option(category, "LOWLEVEL", "Show low-level quests", true, function() return not HidesLowLevel() end,
  QuestGiverMap.ToggleLowLevel)
Option(category, "LEVELS", "Show quest levels on the map", false, ShowsLevels, QuestGiverMap.ToggleLevels)
Option(category, "SOON", "Show soon available quests", false, ShowsSoon, QuestGiverMap.ToggleSoon)
Settings.RegisterAddOnCategory(category)

WorldMapFrame:HookScript("OnShow", Draw)
WorldMapFrame:HookScript("OnHide", Draw)
hooksecurefunc(WorldMapFrame, "OnMapChanged", Draw)
if WorldMapFrame.OnCanvasScaleChanged then
  hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", Draw)
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, ...)
  if event == "QUEST_TURNED_IN" then
    local questId = ...
    QuestGiverMap.turnedIn[questId] = true
  elseif event == "PLAYER_LEVEL_UP" then
    QuestGiverMap.level = ...
  end
  byMap = nil
  Draw()
end)
for _, event in ipairs({
  "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "PLAYER_LEVEL_UP", "SKILL_LINES_CHANGED", "UPDATE_FACTION",
  "SPELLS_CHANGED",
}) do
  events:RegisterEvent(event)
end

SLASH_QUESTGIVERMAP1 = "/qgm"
SlashCmdList.QUESTGIVERMAP = function(msg)
  msg = msg:lower():match("^%s*(.-)%s*$")
  if msg == "low" then
    QuestGiverMap.ToggleLowLevel()
    return
  end
  if msg == "levels" then
    QuestGiverMap.ToggleLevels()
    return
  end
  if msg == "soon" then
    QuestGiverMap.ToggleSoon()
    return
  end
  local map = C_Map.GetBestMapForUnit("player")
  local here = QuestGiverMap.Givers()[map] or {}
  local quests = {}
  for _, data in ipairs(here) do
    for _, quest in ipairs(data.giver.quests) do
      quests[quest.id] = true
    end
  end
  local count = 0
  for _ in pairs(quests) do
    count = count + 1
  end
  print(format("|cffffd100Quest Giver Map|r: map %s, %d pins, %d quests", tostring(map), #here, count))
end

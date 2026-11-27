local addonName = ...

local SIZE = 16
local INSPECT_INTERVAL = 0.2
local INSPECT_TIMEOUT = 2
local INSPECT_RETRY = 5

local holders = {}
local units = {}
local specs = {}
local tried = {}
local pending, pendingAt
local ticker

local function Readable(...)
  if not issecretvalue then return true end
  for i = 1, select("#", ...) do
    if issecretvalue((select(i, ...))) then return false end
  end
  return true
end

local function Holder(frame)
  local holder = holders[frame]
  if holder then return holder end
  holder = CreateFrame("Frame", nil, frame)
  holder:SetSize(SIZE * 2 + 2, SIZE)
  holder:SetPoint("BOTTOM", frame.name or frame, "TOP", 0, 2)
  holder.class = holder:CreateTexture(nil, "OVERLAY")
  holder.class:SetSize(SIZE, SIZE)
  holder.spec = holder:CreateTexture(nil, "OVERLAY")
  holder.spec:SetSize(SIZE, SIZE)
  holder.spec:SetPoint("LEFT", holder, "CENTER", 1, 0)
  holder:Hide()
  holders[frame] = holder
  return holder
end

local function OtherPlayer(unit)
  local isPlayer, isSelf, guid = UnitIsPlayer(unit), UnitIsUnit(unit, "player"), UnitGUID(unit)
  if not Readable(isPlayer, isSelf, guid) or not isPlayer or isSelf then return end
  return guid
end

local function Update(unit)
  local frame = units[unit]
  if not frame then return end
  local guid = OtherPlayer(unit)
  local _, class = UnitClass(unit)
  if not guid or not Readable(class) or not class then return end
  local holder = Holder(frame)
  holder.class:SetAtlas("classicon-" .. class:lower())
  holder.class:ClearAllPoints()
  local spec = specs[guid]
  if spec then
    holder.class:SetPoint("RIGHT", holder, "CENTER", -1, 0)
    holder.spec:SetTexture(spec)
    holder.spec:Show()
  else
    holder.class:SetPoint("CENTER")
    holder.spec:Hide()
  end
  holder:Show()
end

local function InspectedSpec()
  local config = Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID
  local info = C_Traits.GetConfigInfo(config)
  local tree = info and info.treeIDs and info.treeIDs[1]
  if not tree then return end
  local ids, groups = {}, {}
  for _, group in ipairs(C_Traits.GetGroupDisplayInfoByTreeID(tree) or {}) do
    ids[#ids + 1] = group.groupID
    groups[group.groupID] = group
  end
  local result = C_Traits.GetGroupCurrencyInfo(config, ids) or {}
  if result.traitNodeGroupID then result = { result } end
  local best, most = nil, 0
  for _, entry in ipairs(result) do
    local spent = 0
    for _, currency in ipairs(entry.currencyInfos or {}) do
      spent = spent + (currency.spent or 0)
    end
    if spent > most then best, most = groups[entry.traitNodeGroupID], spent end
  end
  return best and best.icon
end

local function InspectFrameShown()
  return InspectFrame and InspectFrame:IsShown()
end

local function Inspectable(unit)
  local can = CanInspect(unit)
  if not Readable(can) or not can then return false end
  if InCombatLockdown() then return true end
  local near = CheckInteractDistance(unit, 1)
  return Readable(near) and near
end

local function Inspect()
  local now = GetTime()
  if pending and now - pendingAt < INSPECT_TIMEOUT then return end
  pending = nil
  if InspectFrameShown() then return end
  for unit in pairs(units) do
    local guid = OtherPlayer(unit)
    local due = guid and specs[guid] == nil and now - (tried[guid] or -INSPECT_RETRY) >= INSPECT_RETRY
    if due and Inspectable(unit) then
      tried[guid] = now
      pending, pendingAt = guid, now
      NotifyInspect(unit)
      return
    end
  end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
frame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
frame:RegisterEvent("INSPECT_READY")
frame:RegisterEvent("ADDON_ACTION_FORBIDDEN")
frame:SetScript("OnEvent", function(_, event, arg1)
  if event == "NAME_PLATE_UNIT_ADDED" then
    local plate = C_NamePlate.GetNamePlateForUnit(arg1)
    units[arg1] = plate and plate.UnitFrame
    Update(arg1)
    C_Timer.After(0.1, function() Update(arg1) end)
  elseif event == "NAME_PLATE_UNIT_REMOVED" then
    local plate = units[arg1]
    units[arg1] = nil
    if plate and holders[plate] then holders[plate]:Hide() end
  elseif event == "INSPECT_READY" then
    if not pending or not Readable(arg1) or arg1 ~= pending then return end
    pending = nil
    local ok, spec = pcall(InspectedSpec)
    specs[arg1] = ok and spec or nil
    if not InspectFrameShown() then ClearInspectPlayer() end
    for unit in pairs(units) do
      if OtherPlayer(unit) == arg1 then Update(unit) end
    end
  elseif event == "ADDON_ACTION_FORBIDDEN" and arg1 == addonName then
    ticker:Cancel()
  end
end)

ticker = C_Timer.NewTicker(INSPECT_INTERVAL, Inspect)

local addonName = ...

local REPLICATE_INTERVAL = 15 * 60

local db, neutral, scanning
local replicated = 0
local refresh

local function Price(itemID)
  return db and db.prices[itemID]
end

local function Money(copper)
  return GetMoneyString(copper, true)
end

local function Cost(recipeID)
  local schematic = C_TradeSkillUI.GetRecipeSchematic(recipeID, false)
  local total, slots, missing = 0, 0, 0
  for _, slot in ipairs(schematic.reagentSlotSchematics) do
    if slot.reagentType == Enum.CraftingReagentType.Basic then
      slots = slots + 1
      local best
      for _, reagent in ipairs(slot.reagents) do
        local price = reagent.itemID and Price(reagent.itemID)
        if price and (not best or price < best) then best = price end
      end
      if best then
        total = total + best * slot.quantityRequired
      else
        missing = missing + 1
      end
    end
  end
  return total, slots, missing
end

local frame = CreateFrame("Frame")

local function Replicated()
  frame:UnregisterEvent("REPLICATE_ITEM_LIST_UPDATE")
  local prices = {}
  for i = 0, C_AuctionHouse.GetNumReplicateItems() - 1 do
    local _, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, itemID = C_AuctionHouse.GetReplicateItemInfo(i)
    if itemID and buyout and buyout > 0 and count > 0 then
      local unit = math.ceil(buyout / count)
      if not prices[itemID] or unit < prices[itemID] then prices[itemID] = unit end
    end
  end
  scanning.prices = prices
  scanning.scanned = time()
  local items = 0
  for _ in pairs(prices) do items = items + 1 end
  print(string.format("%s: priced %d items%s", addonName, items, scanning == neutral and " (neutral)" or ""))
  if refresh then refresh() end
end

local function Store(faction)
  local key = GetRealmName() .. "-" .. faction
  AuctionPricesDB[key] = AuctionPricesDB[key] or { prices = {} }
  return AuctionPricesDB[key]
end

local function Scan()
  local faction = UnitFactionGroup("npc")
  local store = (faction == "Alliance" or faction == "Horde") and Store(faction) or neutral
  local now = time()
  if now - replicated < REPLICATE_INTERVAL then
    local wait = math.ceil((replicated + REPLICATE_INTERVAL - now) / 60)
    if store.scanned then
      print(string.format("%s: prices are %d min old, next scan in %d min", addonName,
        math.floor((now - store.scanned) / 60), wait))
    else
      print(string.format("%s: next scan in %d min", addonName, wait))
    end
    return
  end
  replicated = now
  scanning = store
  frame:RegisterEvent("REPLICATE_ITEM_LIST_UPDATE")
  C_AuctionHouse.ReplicateItems()
end

frame:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then
    AuctionPricesDB = AuctionPricesDB or {}
    db = Store(UnitFactionGroup("player") or "Neutral")
    neutral = Store("Neutral")
  elseif event == "AUCTION_HOUSE_SHOW" then
    Scan()
  elseif event == "REPLICATE_ITEM_LIST_UPDATE" then
    Replicated()
  end
end)
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("AUCTION_HOUSE_SHOW")

local function Age(seconds)
  if seconds < 3600 then return string.format("%d min ago", seconds / 60) end
  if seconds < 48 * 3600 then return string.format("%d h ago", seconds / 3600) end
  return string.format("%d days ago", seconds / 86400)
end

local function Line(tooltip, label, store, id)
  local price = store.prices[id]
  tooltip:AddDoubleLine(label .. " |cff808080" .. Age(time() - store.scanned) .. "|r",
    price and Money(price) or "|cff808080no listings|r", 1, 0.82, 0, 1, 1, 1)
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
  local id = data and data.id
  if not db or not id or (issecretvalue and issecretvalue(id)) then return end
  if db.scanned then
    Line(tooltip, "Auction", db, id)
  else
    tooltip:AddDoubleLine("Auction", "|cff808080open the auction house to scan|r", 1, 0.82, 0)
  end
  if neutral ~= db and neutral.scanned then Line(tooltip, "Neutral", neutral, id) end
end)

EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", function()
  local form = ProfessionsFrame.CraftingPage.SchematicForm
  local cost = form:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  cost:SetPoint("LEFT", form.Reagents.Label, "RIGHT", 6, 0)
  local recipeID
  refresh = function()
    local text = ""
    if recipeID then
      local total, slots, missing = Cost(recipeID)
      if missing == slots then
        if slots > 0 then text = "|cff808080no auction prices|r" end
      elseif missing > 0 then
        text = string.format("%s |cff808080+ %d unpriced|r", Money(total), missing)
      else
        text = Money(total)
      end
    end
    cost:SetText(text)
  end
  hooksecurefunc(form, "Init", function(_, info)
    recipeID = info and info.recipeID
    refresh()
  end)
end)

local REPLICATE_INTERVAL = 15 * 60

local db, neutral, scanning, here
local replicated = 0
local refresh, redraw, repriced, refill, rename, timer, Loaded
local requested, loading = {}, 0
local panelSearch = false

local function Price(itemID)
  return db and db.prices[itemID]
end

local items = {}

local function Info(itemID)
  if items[itemID] then return items[itemID] end
  local name, _, quality, level, _, _, _, _, _, texture, vendor, class = C_Item.GetItemInfo(itemID)
  if not name then return end
  items[itemID] = { name = name, quality = quality, level = level, texture = texture, vendor = vendor, class = class }
  return items[itemID]
end

local function Print(text, ...)
  print("|cffffd100Auction Prices|r: " .. string.format(text, ...))
end

local function Money(copper)
  return GetMoneyString(copper, true)
end

local function Cheapest(itemID)
  local auction, vendor = Price(itemID), AuctionPricesDB.vendor[itemID]
  if auction and vendor then return math.min(auction, vendor) end
  return auction or vendor
end

local function Cost(recipeID)
  local schematic = C_TradeSkillUI.GetRecipeSchematic(recipeID, false)
  local total, slots, missing = 0, 0, 0
  for _, slot in ipairs(schematic.reagentSlotSchematics) do
    if slot.reagentType == Enum.CraftingReagentType.Basic then
      slots = slots + 1
      local best
      for _, reagent in ipairs(slot.reagents) do
        local price = reagent.itemID and Cheapest(reagent.itemID)
        if price and (not best or price < best) then best = price end
      end
      if best then
        total = total + best * slot.quantityRequired
      else
        missing = missing + 1
      end
    end
  end
  return math.ceil(total), slots, missing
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
  Print("priced %d items%s", items, scanning == neutral and " (neutral)" or "")
  scanning = nil
  if refresh then refresh() end
  if redraw then redraw() end
end

local function Store(faction)
  local key = GetRealmName() .. "-" .. faction
  AuctionPricesDB[key] = AuctionPricesDB[key] or { prices = {} }
  return AuctionPricesDB[key]
end

local function Merchant()
  for i = 1, GetMerchantNumItems() do
    local info = C_MerchantFrame.GetItemInfo(i)
    local itemID = GetMerchantItemID(i)
    if info and itemID and not info.hasExtendedCost and info.price > 0 and info.stackCount > 0 then
      local unit = info.price / info.stackCount
      local known = AuctionPricesDB.vendor[itemID]
      if not known or unit < known then AuctionPricesDB.vendor[itemID] = unit end
    end
  end
end

local function Opened()
  local faction = UnitFactionGroup("npc")
  here = (faction == "Alliance" or faction == "Horde") and Store(faction) or neutral
  if redraw then redraw() end
end

local function Scan()
  if not here then return end
  if scanning then
    Print("a scan is already running")
    return
  end
  local now = time()
  if now - replicated < REPLICATE_INTERVAL then
    local wait = math.ceil((replicated + REPLICATE_INTERVAL - now) / 60)
    if here.scanned then
      Print("prices are %d min old, next scan in %d min", math.floor((now - here.scanned) / 60), wait)
    else
      Print("next scan in %d min", wait)
    end
    return
  end
  replicated = now
  scanning = here
  Print("scanning the auction house%s, posting auctions waits until it finishes",
    here == neutral and " (neutral)" or "")
  if redraw then redraw() end
  frame:RegisterEvent("REPLICATE_ITEM_LIST_UPDATE")
  C_AuctionHouse.ReplicateItems()
end

local function Update(prices, rerank)
  if not here then return end
  for itemID, price in pairs(prices) do
    here.prices[itemID] = price or nil
  end
  if rerank then
    if redraw then redraw() end
  elseif repriced then
    repriced(prices)
  end
end

local function Browsed()
  local cheapest = {}
  for _, result in ipairs(C_AuctionHouse.GetBrowseResults()) do
    local itemID, price = result.itemKey.itemID, result.minPrice
    if result.totalQuantity > 0 and (not cheapest[itemID] or price < cheapest[itemID]) then
      cheapest[itemID] = price
    end
  end
  Update(cheapest, not panelSearch)
end

local function ItemSearched(itemKey)
  local best
  for i = 1, C_AuctionHouse.GetNumItemSearchResults(itemKey) do
    local info = C_AuctionHouse.GetItemSearchResultInfo(itemKey, i)
    if info and info.buyoutAmount and info.quantity > 0 and (not best or info.buyoutAmount < best) then
      best = info.buyoutAmount
    end
  end
  if best or C_AuctionHouse.HasFullItemSearchResults(itemKey) then
    Update({ [itemKey.itemID] = best or false })
  end
end

local function CommoditySearched(itemID)
  if C_AuctionHouse.GetNumCommoditySearchResults(itemID) > 0 then
    local info = C_AuctionHouse.GetCommoditySearchResultInfo(itemID, 1)
    if info then Update({ [itemID] = info.unitPrice }) end
  elseif C_AuctionHouse.HasFullCommoditySearchResults(itemID) then
    Update({ [itemID] = false })
  end
end

frame:SetScript("OnEvent", function(_, event, ...)
  if event == "PLAYER_LOGIN" then
    AuctionPricesDB = AuctionPricesDB or {}
    AuctionPricesDB.vendor = AuctionPricesDB.vendor or {}
    db = Store(UnitFactionGroup("player") or "Neutral")
    neutral = Store("Neutral")
  elseif event == "AUCTION_HOUSE_SHOW" then
    Opened()
    if AuctionPricesDB.autoScan ~= false then Scan() end
  elseif event == "AUCTION_HOUSE_CLOSED" then
    if scanning then
      frame:UnregisterEvent("REPLICATE_ITEM_LIST_UPDATE")
      scanning = nil
      replicated = 0
    end
  elseif event == "REPLICATE_ITEM_LIST_UPDATE" then
    Replicated()
  elseif event == "MERCHANT_SHOW" or event == "MERCHANT_UPDATE" then
    Merchant()
  elseif event == "ITEM_DATA_LOAD_RESULT" then
    Loaded(...)
    if refill then refill(...) end
  elseif event == "ITEM_KEY_ITEM_INFO_RECEIVED" then
    if rename then rename(...) end
  elseif event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" or event == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then
    Browsed()
  elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then
    ItemSearched(...)
  elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then
    CommoditySearched(...)
  end
end)
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("AUCTION_HOUSE_SHOW")
frame:RegisterEvent("AUCTION_HOUSE_CLOSED")
frame:RegisterEvent("MERCHANT_SHOW")
frame:RegisterEvent("MERCHANT_UPDATE")
frame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
frame:RegisterEvent("ITEM_KEY_ITEM_INFO_RECEIVED")
frame:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
frame:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_ADDED")
frame:RegisterEvent("ITEM_SEARCH_RESULTS_UPDATED")
frame:RegisterEvent("COMMODITY_SEARCH_RESULTS_UPDATED")

local function Age(seconds)
  if seconds < 3600 then return string.format("%d min ago", seconds / 60) end
  if seconds < 48 * 3600 then return string.format("%d h ago", seconds / 3600) end
  return string.format("%d days ago", seconds / 86400)
end

local function Line(tooltip, label, store, id, count)
  local price = store.prices[id]
  local text = "|cff808080no listings|r"
  if price and count > 1 then
    text = string.format("%s (%s each)", Money(price * count), Money(price))
  elseif price then
    text = Money(price)
  end
  tooltip:AddDoubleLine(label .. " |cff808080" .. Age(time() - store.scanned) .. "|r", text, 1, 0.82, 0, 1, 1, 1)
end

local function Count(data)
  local guid = data.guid
  if not guid or (issecretvalue and issecretvalue(guid)) then return 1 end
  local location = C_Item.GetItemLocation(guid)
  if not location or not location:IsValid() then return 1 end
  return C_Item.GetStackCount(location)
end

local DISENCHANT = {
  [Enum.ItemQuality.Uncommon] = {
    min = 5,
    { 15, { 10940, 1.5, 0.8, 0.2 }, { 10938, 1.5, 0.2, 0.8 } },
    { 20, { 10940, 2.5, 0.75, 0.2 }, { 10939, 1.5, 0.2, 0.75 }, { 10978, 1, 0.05 } },
    { 25, { 10940, 5, 0.75, 0.15 }, { 10998, 1.5, 0.15, 0.75 }, { 10978, 1, 0.1 } },
    { 30, { 11083, 1.5, 0.75, 0.2 }, { 11082, 1.5, 0.2, 0.75 }, { 11084, 1, 0.05 } },
    { 35, { 11083, 3.5, 0.75, 0.2 }, { 11134, 1.5, 0.2, 0.75 }, { 11138, 1, 0.05 } },
    { 40, { 11137, 1.5, 0.75, 0.2 }, { 11135, 1.5, 0.2, 0.75 }, { 11139, 1, 0.05 } },
    { 45, { 11137, 3.5, 0.75, 0.2 }, { 11174, 1.5, 0.2, 0.75 }, { 11177, 1, 0.05 } },
    { 50, { 11176, 1.5, 0.75, 0.2 }, { 11175, 1.5, 0.2, 0.75 }, { 11178, 1, 0.05 } },
    { 55, { 11176, 3.5, 0.75, 0.22 }, { 16202, 1.5, 0.2, 0.75 }, { 14343, 1, 0.05, 0.03 } },
    { 60, { 16204, 1.5, 0.75, 0.22 }, { 16203, 1.5, 0.2, 0.75 }, { 14344, 1, 0.05, 0.03 } },
    { 99, { 16204, 3.5, 0.75, 0.22 }, { 16203, 2.5, 0.2, 0.75 }, { 14344, 1, 0.05, 0.03 } },
  },
  [Enum.ItemQuality.Rare] = {
    min = 5,
    { 25, { 10978, 1, 1 } },
    { 30, { 11084, 1, 1 } },
    { 35, { 11138, 1, 1 } },
    { 40, { 11139, 1, 1 } },
    { 45, { 11177, 1, 1 } },
    { 50, { 11178, 1, 1 } },
    { 55, { 14343, 1, 1 } },
    { 99, { 14344, 1, 0.995 }, { 20725, 1, 0.005 } },
  },
  [Enum.ItemQuality.Epic] = {
    min = 40,
    { 45, { 11177, 3, 1 } },
    { 50, { 11178, 3, 1 } },
    { 55, { 14343, 3, 1 } },
    { 60, { 20725, 1, 1 } },
    { 99, { 20725, 1.5, 1 } },
  },
}

local function Disenchant(id)
  local info = Info(id)
  if not info then return end
  local quality, level, class = info.quality, info.level, info.class
  if class ~= Enum.ItemClass.Armor and class ~= Enum.ItemClass.Weapon then return end
  local brackets = DISENCHANT[quality]
  if not brackets or level < brackets.min then return end
  for _, bracket in ipairs(brackets) do
    if level <= bracket[1] then
      local total, priced, missing = 0, 0, 0
      for i = 2, #bracket do
        local item, quantity, armor, weapon = unpack(bracket[i])
        local chance = class == Enum.ItemClass.Weapon and weapon or armor
        local price = Price(item)
        if price then
          total = total + price * quantity * chance
          priced = priced + 1
        else
          missing = missing + 1
        end
      end
      return total, priced, missing
    end
  end
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
  local id = data and data.id
  if not db or not id or (issecretvalue and issecretvalue(id)) then return end
  local count = Count(data)
  if db.scanned then
    Line(tooltip, "Auction", db, id, count)
  else
    tooltip:AddDoubleLine("Auction", "|cff808080press Scan at the auction house|r", 1, 0.82, 0)
  end
  if neutral ~= db and neutral.scanned then Line(tooltip, "Neutral", neutral, id, count) end
  if not db.scanned then return end
  local total, priced, missing = Disenchant(id)
  if not total then return end
  local text
  if priced == 0 then
    text = "|cff808080no listings|r"
  elseif missing > 0 then
    text = string.format("%s |cff808080+ %d unpriced|r", Money(math.floor(total)), missing)
  else
    text = Money(math.floor(total))
  end
  tooltip:AddDoubleLine("Disenchant", text, 1, 0.82, 0, 1, 1, 1)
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
        if slots > 0 then text = "|cff808080no prices|r" end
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

local COLUMN = 80

local function Short(copper)
  copper = math.floor(copper)
  if copper >= 10000 then copper = copper - copper % 100 end
  return GetMoneyString(copper, true)
end

local function Signed(copper)
  return (copper < 0 and "-" or "+") .. Short(math.abs(copper))
end

local function Shade(label, good)
  if good then
    label:SetTextColor(0.1, 1, 0.1)
  else
    label:SetTextColor(0.7, 0.7, 0.7)
  end
end

local function Fill(labels, itemID, price)
  local info = Info(itemID)
  local vendor = info and info.vendor
  if vendor and vendor > 0 then
    local markup = price - vendor
    labels.markup:SetText(Signed(markup))
    Shade(labels.markup, markup < 0)
  end
  local total, priced = Disenchant(itemID)
  if total and priced > 0 then
    labels.disenchant:SetText(Short(total))
    Shade(labels.disenchant, total > price)
  end
end

local columns = setmetatable({}, { __mode = "k" })
local rows = setmetatable({}, { __mode = "k" })

EventUtil.ContinueOnAddOnLoaded("Blizzard_AuctionHouseUI", function()
  local list = AuctionHouseFrame.BrowseResultsFrame.ItemList
  local headers = {}
  for i, text in ipairs({ "Markup", "Disenchant" }) do
    headers[i] = list:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    headers[i]:SetText(text)
  end
  hooksecurefunc(list, "UpdateTableBuilderLayout", function()
    for _, column in ipairs(list.tableBuilder:GetColumns()) do
      local header = column:GetHeaderFrame()
      if header and header.sortOrder == Enum.AuctionHouseSortOrder.Name then
        for i, label in ipairs(headers) do
          label:SetParent(header)
          label:SetPoint("RIGHT", header, "RIGHT", (i - #headers) * COLUMN, 0)
        end
      end
    end
  end)

  local function Name(cell)
    local rowData = rows[cell]
    if not rowData or not rowData.itemKey or (cell.Text:GetText() or "") ~= "" then return end
    local info = C_AuctionHouse.GetItemKeyInfo(rowData.itemKey, cell.restrictQualityToFilter)
    if not info then return end
    cell.Text:SetText(AuctionHouseUtil.GetItemDisplayTextFromItemKey(rowData.itemKey, info, cell.hideItemLevel))
    cell.Icon:SetTexture(info.iconFileID)
    cell.Icon:Show()
  end
  rename = function(itemID)
    for cell, rowData in pairs(rows) do
      if rowData.itemKey and rowData.itemKey.itemID == itemID then Name(cell) end
    end
  end
  hooksecurefunc(AuctionHouseTableCellItemDisplayMixin, "HandleItemNameTruncation", function(cell)
    Name(cell)
    cell.Text:SetPoint("RIGHT", cell, "RIGHT", -2 * COLUMN, 0)
  end)
  hooksecurefunc(AuctionHouseTableCellItemDisplayMixin, "Populate", function(cell, rowData)
    local labels = columns[cell]
    if not labels then
      labels = {
        markup = cell:CreateFontString(nil, "OVERLAY", "Number14FontWhite"),
        disenchant = cell:CreateFontString(nil, "OVERLAY", "Number14FontWhite"),
      }
      labels.markup:SetPoint("RIGHT", -COLUMN, 0)
      labels.disenchant:SetPoint("RIGHT")
      columns[cell] = labels
    end
    labels.markup:SetText("")
    labels.disenchant:SetText("")
    rows[cell] = rowData
    local itemID = rowData.itemKey and rowData.itemKey.itemID
    if not itemID or rowData.totalQuantity == 0 or not rowData.minPrice then return end
    if Info(itemID) then
      Fill(labels, itemID, rowData.minPrice)
    else
      C_Item.RequestLoadItemDataByID(itemID)
    end
  end)
  refill = function(itemID)
    if not Info(itemID) then return end
    for cell, rowData in pairs(rows) do
      if rowData.itemKey and rowData.itemKey.itemID == itemID and rowData.minPrice and rowData.totalQuantity > 0 then
        Fill(columns[cell], itemID, rowData.minPrice)
      end
    end
  end
end)

local ROWS = 21
local ROW_HEIGHT = 20

local GAINS = {
  function(itemID, price)
    local total, priced = Disenchant(itemID)
    if total and priced > 0 then return total - price end
  end,
  function(itemID, price)
    local vendor = Info(itemID).vendor
    if vendor and vendor > 0 then return vendor - price end
  end,
}

Loaded = function(itemID)
  if not requested[itemID] then return end
  requested[itemID] = false
  loading = loading - 1
  if timer then timer:Cancel() end
  if loading == 0 then
    timer = nil
    redraw()
  else
    timer = C_Timer.NewTimer(3, redraw)
  end
end

local function Ranked(tab)
  local ranked = {}
  for itemID, price in pairs(here.prices) do
    local _, _, _, _, _, class = C_Item.GetItemInfoInstant(itemID)
    if tab == 2 or class == Enum.ItemClass.Armor or class == Enum.ItemClass.Weapon then
      if Info(itemID) then
        local gain = GAINS[tab](itemID, price)
        if gain then table.insert(ranked, { itemID, price, gain }) end
      elseif requested[itemID] == nil and C_Item.DoesItemExistByID(itemID) then
        requested[itemID] = true
        loading = loading + 1
        C_Item.RequestLoadItemDataByID(itemID)
      end
    end
  end
  table.sort(ranked, function(a, b)
    if a[3] ~= b[3] then return a[3] > b[3] end
    return a[1] < b[1]
  end)
  return ranked
end

local category = Settings.RegisterVerticalLayoutCategory("Auction Prices")
Settings.CreateCheckbox(category, Settings.RegisterProxySetting(category, "AUCTIONPRICES_AUTOSCAN", "boolean",
  "Scan when the auction house opens", true,
  function() return AuctionPricesDB.autoScan ~= false end,
  function(value) AuctionPricesDB.autoScan = value end))
Settings.RegisterAddOnCategory(category)

hooksecurefunc(C_AuctionHouse, "SendBrowseQuery", function() panelSearch = false end)

EventUtil.ContinueOnAddOnLoaded("Blizzard_AuctionHouseUI", function()
  local panel = CreateFrame("Frame", nil, AuctionHouseFrame, "BackdropTemplate")
  panel:SetBackdrop(BACKDROP_DARK_DIALOG_32_32)
  panel:SetWidth(380)
  panel:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT")
  panel:SetPoint("BOTTOMLEFT", AuctionHouseFrame, "BOTTOMRIGHT")

  local function Button(text, onClick)
    local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    button:SetSize(120, 22)
    button:SetText(text)
    button:SetScript("OnEnter", nil)
    button:SetScript("OnLeave", nil)
    button:SetScript("OnClick", onClick)
    return button
  end

  local tabs, selected, offset = {}, 1, 0
  for i, text in ipairs({ "Disenchant", "Markup" }) do
    tabs[i] = Button(text, function()
      selected = i
      offset = 0
      redraw()
    end)
    tabs[i]:SetPoint("TOPLEFT", 16 + (i - 1) * 124, -14)
  end

  local scan = Button("Scan", Scan)
  scan:SetWidth(80)
  scan:SetPoint("TOPRIGHT", -16, -14)

  local ranked, Draw = {}, nil
  local function Scroll(rows)
    offset = math.max(0, offset + rows)
    Draw()
  end
  local previous = Button("Previous", function() Scroll(-ROWS) end)
  previous:SetPoint("BOTTOMLEFT", 16, 32)
  local following = Button("Next", function() Scroll(ROWS) end)
  following:SetPoint("BOTTOMRIGHT", -16, 32)
  panel:EnableMouseWheel(true)
  panel:SetScript("OnMouseWheel", function(_, delta) Scroll(-3 * delta) end)

  local headers = {}
  for i, text in ipairs({ "Item", "Price", "" }) do
    headers[i] = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    headers[i]:SetText(text)
  end
  headers[1]:SetPoint("TOPLEFT", 16, -44)
  headers[2]:SetPoint("TOPRIGHT", -16 - COLUMN, -44)
  headers[3]:SetPoint("TOPRIGHT", -16, -44)

  local status = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  status:SetPoint("BOTTOMLEFT", 16, 14)
  status:SetPoint("BOTTOMRIGHT", -16, 14)
  status:SetJustifyH("CENTER")

  local buttons = {}
  for i = 1, ROWS do
    local row = CreateFrame("Button", nil, panel)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", 12, -40 - i * ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", -12, -40 - i * ROW_HEIGHT)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ROW_HEIGHT - 4, ROW_HEIGHT - 4)
    icon:SetPoint("LEFT", 4, 0)
    local profit = row:CreateFontString(nil, "OVERLAY", "Number14FontWhite")
    profit:SetPoint("RIGHT", -4, 0)
    local price = row:CreateFontString(nil, "OVERLAY", "Number14FontWhite")
    price:SetPoint("RIGHT", -4 - COLUMN, 0)
    local name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    name:SetPoint("LEFT", icon, "RIGHT", 4, 0)
    name:SetPoint("RIGHT", -4 - 2 * COLUMN, 0)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(false)
    local entry = { row = row, icon = icon, name = name, price = price, profit = profit }
    row:SetScript("OnClick", function()
      local filters = AuctionHouseFrame.SearchBar.FilterButton
      local minLevel, maxLevel = filters:GetLevelRange()
      C_AuctionHouse.SendBrowseQuery({
        searchString = name:GetText(),
        minLevel = minLevel,
        maxLevel = maxLevel,
        filters = filters:CalculateFiltersArray(),
        sorts = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } },
      })
      panelSearch = true
    end)
    buttons[i] = entry
  end

  Draw = function()
    if not panel:IsVisible() then return end
    offset = math.max(0, math.min(offset, #ranked - ROWS))
    for i, entry in ipairs(buttons) do
      local item = ranked[offset + i]
      entry.row:SetShown(item ~= nil)
      if item then
        local itemID, price, gain = unpack(item)
        local info = Info(itemID)
        entry.icon:SetTexture(info.texture)
        entry.name:SetText(info.name)
        local r, g, b = C_Item.GetItemQualityColor(info.quality)
        entry.name:SetTextColor(r, g, b)
        entry.price:SetText(price and Short(price) or "|cff808080sold|r")
        entry.profit:SetText(gain and Signed(gain) or "")
        Shade(entry.profit, gain and gain > 0)
      end
    end
    if scanning then
      status:SetText("Scanning, posting auctions waits until it finishes")
    else
      status:SetText(string.format("%d-%d of %d items, %s%s", math.min(offset + 1, #ranked),
        math.min(offset + ROWS, #ranked), #ranked,
        here and here.scanned and "prices from the scan " .. Age(time() - here.scanned) or "searches only, press Scan",
        loading > 0 and string.format(", loading %d more", loading) or ""))
    end
  end

  redraw = function()
    if not panel:IsVisible() then return end
    for i, tab in ipairs(tabs) do
      tab:SetButtonState(i == selected and "PUSHED" or "NORMAL", i == selected)
      if i == selected then tab:LockHighlight() else tab:UnlockHighlight() end
    end
    headers[3]:SetText(selected == 1 and "Disenchant profit" or "Vendor profit")
    ranked = here and Ranked(selected) or {}
    Draw()
  end
  repriced = function(prices)
    for _, item in ipairs(ranked) do
      local price = prices[item[1]]
      if price ~= nil then
        item[2] = price or nil
        item[3] = price and GAINS[selected](item[1], price) or nil
      end
    end
    Draw()
  end
  panel:SetScript("OnShow", redraw)
end)

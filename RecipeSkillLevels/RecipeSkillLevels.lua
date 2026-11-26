local _, ns = ...

local function Thresholds(info)
  local levels = ns.levels[info.recipeID]
  local grey = info.maxTrivialLevel
  if not grey or grey <= 0 then grey = levels and levels[2] end
  if not grey then return end
  local yellow = levels and levels[1]
  if not yellow or yellow > grey then return nil, nil, grey end
  return yellow, math.floor((yellow + grey) / 2), grey
end

EventRegistry:RegisterCallback("Professions.RecipeListOnEnter", function(_, row, data)
  local info = data and data.recipeInfo
  if not info then return end
  local yellow, green, grey = Thresholds(info)
  if not grey then return end
  if GameTooltip:GetOwner() ~= row then
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip_SetTitle(GameTooltip, info.name)
  end
  local text = string.format("|cff808080%d|r", grey)
  if yellow then
    text = string.format("|cffffff00%d|r  |cff40bf40%d|r  %s", yellow, green, text)
  end
  GameTooltip:AddLine(text)
  GameTooltip:Show()
end, ns)

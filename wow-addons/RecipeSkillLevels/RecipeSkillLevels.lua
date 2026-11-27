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

EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", function()
  local form = ProfessionsFrame.CraftingPage.SchematicForm
  local levels = form:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall2")
  levels:SetPoint("TOPLEFT", form.OutputText, "BOTTOMLEFT", 0, -3)
  levels:SetJustifyH("LEFT")
  hooksecurefunc(form, "Init", function(_, info)
    local yellow, green, grey
    if info and form.OutputText:IsShown() then
      yellow, green, grey = Thresholds(info)
    end
    levels:SetShown(grey ~= nil)
    if not grey then
      form.RequiredTools:SetPoint("TOPLEFT", form.OutputText, "BOTTOMLEFT", 0, -3)
      return
    end
    local text = string.format("|cff808080%d|r", grey)
    if yellow then
      text = string.format("|cffffff00%d|r  |cff40bf40%d|r  %s", yellow, green, text)
    end
    levels:SetText(text)
    form.RequiredTools:SetPoint("TOPLEFT", levels, "BOTTOMLEFT", 0, -3)
  end)
end)

CreateFrame("Frame"):SetScript("OnUpdate", function()
  if not GamepadGroupLootRollFrame:IsShown() then return end
  local card = SmartNavigation:GetCurrentButton()
  if not card or card.rollListFrame ~= GamepadGroupLootRollFrame then return end
  if GameTooltip:IsShown() and GameTooltip:IsOwned(card) then return end
  GameTooltip:SetOwner(card, "ANCHOR_RIGHT")
  GameTooltip:SetLootRollItem(card.rollID)
  GameTooltip:Show()
end)

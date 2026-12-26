local SellAllJunkItems = C_MerchantFrame.SellAllJunkItems

local frame = CreateFrame("Frame")
frame:RegisterEvent("MERCHANT_SHOW")
frame:SetScript("OnEvent", function()
  if C_MerchantFrame.IsSellAllJunkEnabled() then SellAllJunkItems() end
end)

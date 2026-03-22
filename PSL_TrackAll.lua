local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")

eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName ~= "PSL_TrackAll" then return end
        self:UnregisterEvent("ADDON_LOADED")
        self:RegisterEvent("CRAFTINGORDERS_UPDATE_ORDER_COUNT")

    elseif event == "CRAFTINGORDERS_UPDATE_ORDER_COUNT" then
        local orderType, numOrders = ...
        if self.button or not numOrders or numOrders < 1 then return end

        local parent = ProfessionsFrame
            and ProfessionsFrame.OrdersPage
            and ProfessionsFrame.OrdersPage.BrowseFrame
        if not parent then return end

        local btn = CreateFrame("Button", "PSL_TrackAllButton", parent, "UIPanelButtonTemplate")
        btn:SetText("Track All")
        btn:SetWidth(btn:GetTextWidth() + 20)
        btn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -25, -5)
        btn:SetScript("OnClick", function()
            local scrollBox = ProfessionsFrame.OrdersPage.BrowseFrame.OrderList.ScrollBox
            if not scrollBox then return end
            local dataProvider = scrollBox:GetDataProvider()
            if not dataProvider then return end
            if not ProfessionShoppingList_Data or not ProfessionShoppingList_Data.Recipes then return end

            local api = ProfessionShoppingList
            dataProvider:ForEach(function(elementData)
                if not elementData or not elementData.option then return end
                local opt = elementData.option
                if not opt.orderID or not opt.spellID then return end

                local key = "order:" .. opt.orderID .. ":" .. opt.spellID
                if ProfessionShoppingList_Data.Recipes[key] then return end

                local recipeInfo = C_TradeSkillUI.GetRecipeInfo(opt.spellID)
                if recipeInfo and recipeInfo.learned then
                    api:TrackRecipe(opt.spellID, 1, opt.isRecraft, opt.orderID)
                end
            end)
        end)

        self.button = btn
    end
end)

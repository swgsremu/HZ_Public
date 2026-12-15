local ObjectManager = require("managers.object.object_manager")
includeFile("vendors/sr_coin_vendor_data.lua")

srCoinVendorScreenplay = Object:new {
	srCoinTemplate = "object/tangible/event_perk/shared_halloween_coin.iff",

	errorCodes = {
		SUCCESS = 0,
		INVENTORYFULL = 1,
		NOTENOUGHCOINS = 2,
		GENERALERROR = 3,
		ITEMCOST = 4,
		INVENTORYERROR = 5,
		TEMPLATEPATHERROR = 6,
		GIVEERROR = 7,
		EMPTYCATEGORY = 8,
	}
}

function srCoinVendorScreenplay:getCategoryData(screenID)
	if screenID == "vehicle_deeds" then
		return srCoinVendorData.vehicleDeeds
	elseif screenID == "paintings" then
		return srCoinVendorData.paintings
	elseif screenID == "housing_deeds" then
		return srCoinVendorData.housingDeeds
	elseif screenID == "nightsister_clothing" then
		return srCoinVendorData.nightsisterClothing
	elseif screenID == "singing_mountain_clothing" then
		return srCoinVendorData.singingMountainClothing
	end

	return nil
end

function srCoinVendorScreenplay:getPlayerSrCoinCount(pPlayer)
	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if pInventory == nil then
		return 0
	end

	local total = 0

	for i = 0, SceneObject(pInventory):getContainerObjectsSize() - 1, 1 do
		local pItem = SceneObject(pInventory):getContainerObject(i)

		if pItem ~= nil and SceneObject(pItem):getTemplateObjectPath() == self.srCoinTemplate then
			total = total + TangibleObject(pItem):getUseCount()
		end
	end

	return total
end

function srCoinVendorScreenplay:deductSrCoins(pPlayer, amount)
	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if pInventory == nil or amount <= 0 then
		return false
	end

	local remaining = amount

	while remaining > 0 do
		local pCoin = nil

		for i = 0, SceneObject(pInventory):getContainerObjectsSize() - 1, 1 do
			local pItem = SceneObject(pInventory):getContainerObject(i)

			if pItem ~= nil and SceneObject(pItem):getTemplateObjectPath() == self.srCoinTemplate then
				pCoin = pItem
				break
			end
		end

		if pCoin == nil then
			return false
		end

		local stackCount = TangibleObject(pCoin):getUseCount()

		if stackCount <= remaining then
			remaining = remaining - stackCount
			SceneObject(pCoin):destroyObjectFromWorld()
			SceneObject(pCoin):destroyObjectFromDatabase()
		else
			TangibleObject(pCoin):decreaseUseCount(remaining)
			remaining = 0
		end
	end

	return true
end

function srCoinVendorScreenplay:generateSuiString(displayName, cost)
	return displayName .. " (Cost: " .. cost .. " SR Coins)"
end

function srCoinVendorScreenplay:getCategoryOptions(categoryData)
	local optionsTable = {}

	if categoryData == nil then
		return optionsTable
	end

	for i = 1, #categoryData.list, 1 do
		local itemKey = categoryData.list[i]
		local itemData = categoryData.items[itemKey]

		if itemData ~= nil and itemData.display ~= nil and itemData.cost ~= nil and (itemData.template ~= nil or itemData.lootTemplate ~= nil) then
			local option = {self:generateSuiString(itemData.display, itemData.cost), 0}
			table.insert(optionsTable, option)
		end
	end

	return optionsTable
end

function srCoinVendorScreenplay:sendPurchaseSui(pNpc, pPlayer, screenID)
	if pNpc == nil or pPlayer == nil then
		return
	end

	local categoryData = self:getCategoryData(screenID)

	if categoryData == nil or #categoryData.list == 0 then
		CreatureObject(pPlayer):sendSystemMessage("This category has no items for sale yet.")
		return
	end

	local options = self:getCategoryOptions(categoryData)

	if #options == 0 then
		CreatureObject(pPlayer):sendSystemMessage("This category has no items for sale yet.")
		return
	end

	local playerID = CreatureObject(pPlayer):getObjectID()

	writeStringData(playerID .. ":sr_coin_purchase", screenID)

	local suiManager = LuaSuiManager()
	suiManager:sendListBox(pNpc, pPlayer, "SR Coin Shop", "Select an item to purchase:", 2, "Cancel", "", "Purchase", "srCoinVendorScreenplay", "handleSuiPurchase", 32, options)
end

function srCoinVendorScreenplay:handleSuiPurchase(pCreature, pSui, eventIndex, arg0)
	local cancelPressed = (eventIndex == 1)

	if pCreature == nil then
		return
	end

	local playerID = SceneObject(pCreature):getObjectID()

	if cancelPressed then
		deleteStringData(playerID .. ":sr_coin_purchase")
		return
	end

	local purchaseCategory = readStringData(playerID .. ":sr_coin_purchase")
	deleteStringData(playerID .. ":sr_coin_purchase")

	if purchaseCategory == "" then
		return
	end

	local categoryData = self:getCategoryData(purchaseCategory)

	if categoryData == nil then
		return
	end

	local purchaseIndex = arg0 + 1
	local itemKey = categoryData.list[purchaseIndex]

	if itemKey == nil then
		return
	end

	local awardResult = self:awardItem(pCreature, categoryData, itemKey)

	if awardResult == self.errorCodes.SUCCESS then
		return
	elseif awardResult == self.errorCodes.INVENTORYFULL then
		CreatureObject(pCreature):sendSystemMessage("@dispenser:inventory_full")
	elseif awardResult == self.errorCodes.NOTENOUGHCOINS then
		CreatureObject(pCreature):sendSystemMessage("You do not have enough SR Coins for this purchase.")
	elseif awardResult == self.errorCodes.ITEMCOST then
		CreatureObject(pCreature):sendSystemMessage("Error determining the cost of this item.")
	elseif awardResult == self.errorCodes.TEMPLATEPATHERROR then
		CreatureObject(pCreature):sendSystemMessage("Error determining data for this item.")
	elseif awardResult == self.errorCodes.GIVEERROR then
		CreatureObject(pCreature):sendSystemMessage("Unable to deliver the purchased item.")
	else
		CreatureObject(pCreature):sendSystemMessage("Unable to complete your purchase.")
	end
end

function srCoinVendorScreenplay:awardItem(pPlayer, categoryData, itemKey)
	local itemData = categoryData.items[itemKey]

	if itemData == nil or itemData.cost == nil or (itemData.template == nil and itemData.lootTemplate == nil) then
		return self.errorCodes.TEMPLATEPATHERROR
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if pInventory == nil then
		return self.errorCodes.INVENTORYERROR
	end

	local itemCost = itemData.cost

	if itemCost == nil or itemCost < 0 then
		return self.errorCodes.ITEMCOST
	end

	if self:getPlayerSrCoinCount(pPlayer) < itemCost then
		return self.errorCodes.NOTENOUGHCOINS
	end

	local slotsRemaining = SceneObject(pInventory):getContainerVolumeLimit() - SceneObject(pInventory):getCountableObjectsRecursive()

	if slotsRemaining < 1 then
		return self.errorCodes.INVENTORYFULL
	end

	if not self:deductSrCoins(pPlayer, itemCost) then
		return self.errorCodes.NOTENOUGHCOINS
	end

	local pItem = nil

	if itemData.lootTemplate ~= nil then
		local lootId = createLoot(pInventory, itemData.lootTemplate, 0, true)

		if lootId == 0 then
			return self.errorCodes.GIVEERROR
		end

		pItem = getSceneObject(lootId)
	else
		pItem = giveItem(pInventory, itemData.template, -1)
	end

	if pItem == nil then
		return self.errorCodes.GIVEERROR
	end

	SceneObject(pItem):sendTo(pPlayer)

	local displayName = itemData.display or "item"
	CreatureObject(pPlayer):sendSystemMessage("Purchased " .. displayName .. " for " .. itemCost .. " SR Coins.")

	return self.errorCodes.SUCCESS
end

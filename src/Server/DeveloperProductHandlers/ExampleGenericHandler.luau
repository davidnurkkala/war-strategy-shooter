return function(player, itemType, itemId)
	print(`{player.DisplayName} bought a(n) {itemId}! It's a type of {itemType}.`)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

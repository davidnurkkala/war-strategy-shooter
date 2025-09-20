local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(ReplicatedStorage.Packages.Promise)

return function(player)
	local success = Promise.try(function()
		-- example of something to do
		local points = player:GetAttribute("Points") or 0
		player:SetAttribute("Points", points + 25)
	end):catch(function()
		return false
	end)

	if success then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	else
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
end

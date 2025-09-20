local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ProductDefs = require(ReplicatedStorage.Shared.Defs.ProductDefs)
local Default = require(ReplicatedStorage.Shared.Util.Default)

local Handlers = ServerScriptService.Server.DeveloperProductHandlers

local ProductService = {
	Priority = 0,
}

function ProductService:InitializeBlocking()
	MarketplaceService.ProcessReceipt = function(info: { PlayerId: number, ProductId: number })
		local player = Players:GetPlayerByUserId(info.PlayerId)
		if not player then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		local purchasedProduct
		for _, product in ProductDefs do
			if product.ProductId == info.ProductId then
				purchasedProduct = product
				break
			end
		end

		if not purchasedProduct then
			warn(`Could not find product for product with AssetId {info.ProductId}`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		local handler
		if purchasedProduct.Handler ~= nil then
			handler = purchasedProduct.Handler
		else
			local sourceName = Default(purchasedProduct.HandlerName, purchasedProduct.Kind)
			local handlerSource = Handlers:FindFirstChild(sourceName)
			if not handlerSource then
				warn(`Could not find handler for product {purchasedProduct.Kind}`)
				return Enum.ProductPurchaseDecision.NotProcessedYet
			end

			handler = require(handlerSource)
		end

		local args = Default(purchasedProduct.HandlerArgs, {})
		return handler(player, table.unpack(args))
	end
end

return ProductService

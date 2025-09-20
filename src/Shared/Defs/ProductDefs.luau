local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sift = require(ReplicatedStorage.Packages.Sift)

local Defs = {
	ExampleProduct = {
		ProductId = 123456789, -- the id of the developer product
		-- as this product has no Handler or HandlerFactory argument, it will be
		-- handled by Server/DeveloperProductHandlers/ExampleProduct
	},
	ExampleHandledProduct = {
		ProductId = 987654321,

		-- Handler lets you define an in-line handler for a product
		Handler = function(player: Player)
			print(`{player.DisplayName} bought this developer product`)
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end,
	},
	ExampleHandlerFactoryProduct = {
		ProductId = 135792468,

		-- HandlerName lets you define which handler should be called to handle this product
		HandlerName = "ExampleGenericHandler",

		-- HandlerArgs lets you pass extra arguments to a handler (other than the purchasing player)
		HandlerArgs = { "Weapon", "Sword" },
	},
}

return Sift.Dictionary.map(Defs, function(def, kind)
	return Sift.Dictionary.merge(def, {
		Kind = kind,
	})
end)

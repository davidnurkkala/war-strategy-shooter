local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sift = require(ReplicatedStorage.Packages.Sift)

local Defs = {
	"JoinedGame",
	"Moved",
}

return Sift.Dictionary.map(Defs, function(kind, order)
	return {
		Kind = kind,
		Order = order,
	}, kind
end)

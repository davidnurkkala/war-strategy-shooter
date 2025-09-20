local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sift = require(ReplicatedStorage.Packages.Sift)

local Defs = {}

return Sift.Dictionary.map(Defs, function(def, kind)
	local animation = Instance.new("Animation")
	animation.AnimationId = `rbxassetid://{def}`
	animation.Name = kind

	return animation
end)

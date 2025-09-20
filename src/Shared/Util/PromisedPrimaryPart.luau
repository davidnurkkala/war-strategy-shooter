local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(ReplicatedStorage.Packages.Promise)

return function(model: Model, timeout: number?)
	local primaryPart = model.PrimaryPart
	if primaryPart ~= nil then
		return Promise.resolve(primaryPart)
	end

	return Promise.fromEvent(model:GetPropertyChangedSignal("PrimaryPart"), function()
		primaryPart = model.PrimaryPart
		return primaryPart ~= nil
	end)
		:andThen(function()
			return primaryPart
		end)
		:timeout(timeout or 5)
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(ReplicatedStorage.Packages.Promise)

return function(model: Model, name: string, timeout: number?)
	local child = model:FindFirstChild(name)
	if child then
		return Promise.resolve(child)
	end

	return Promise.fromEvent(model.ChildAdded, function()
		child = model:FindFirstChild(name)
		return child ~= nil
	end)
		:andThen(function()
			return child
		end)
		:timeout(timeout or 5)
end

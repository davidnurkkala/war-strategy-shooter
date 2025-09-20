local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Promise = require(ReplicatedStorage.Packages.Promise)

return function(duration, callback)
	local timer = 0

	callback(0)

	return Promise.fromEvent(RunService.Heartbeat, function(dt)
		timer += dt

		callback(math.clamp(timer / duration, 0, 1))

		return timer >= duration
	end)
end

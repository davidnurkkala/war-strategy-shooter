local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Observers = require(ReplicatedStorage.Packages.Observers)
local Promise = require(ReplicatedStorage.Packages.Promise)
local LogFunnel = require(ReplicatedStorage.Shared.Util.LogFunnel)
local PromisedChild = require(ReplicatedStorage.Shared.Util.PromisedChild)

local GameService = {
	Priority = 1024,
}

function GameService:InitializeBlocking()
	-- nearly universal onboarding funnel steps
	-- log when player joins and when they move their character
	Observers.observePlayer(function(player)
		LogFunnel(player, "JoinedGame")

		-- remove/adjust this if you're using custom characters or similar
		local movedPromise = Promise.new(function(resolve, _, onCancel)
			local stop = Observers.observeProperty(player, "Character", function(char)
				if not char then
					return
				end

				local innerPromise = PromisedChild(char, "Humanoid"):andThen(function(human)
					return Promise.fromEvent(human:GetPropertyChangedSignal("MoveDirection"))
				end):andThen(resolve)

				return function()
					innerPromise:cancel()
				end
			end)
			onCancel(stop)
		end):andThen(function()
			LogFunnel(player, "Moved")
		end)

		return function()
			movedPromise:cancel()
		end
	end)
end

return GameService

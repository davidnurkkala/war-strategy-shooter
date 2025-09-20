local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)
local Observers = require(ReplicatedStorage.Packages.Observers)
local Promise = require(ReplicatedStorage.Packages.Promise)

local GROUP_ID = -1 -- which group you must be in to receive the reward
local ATTEMPTS_BEFORE_SURRENDER = 3 -- how many times a player can fail the claim check before we just give it to 'em

local doesPlayerHaveReward = Promise.promisify(function(player: Player)
	-- replace with a callback that returns whether the
	-- player has the like and join reward or not
	print(`Does {player.DisplayName} have the reward?`)

	return false
end)

local givePlayerReward = Promise.promisify(function(player)
	-- replace with a callback that actually
	-- gives the player the like and join reward
	print(`Gave {player.DisplayName} the reward.`)

	-- this function should return whether giving
	-- the reward to the player succeeded or not
	return true
end)

local LikeAndJoinService = {}

function LikeAndJoinService:InitializeBlocking()
	local claimAttemptsByPlayer = {}

	self.Comm = Comm.ServerComm.new(ReplicatedStorage, "LikeAndJoinService")
	self.IsClaimedProperty = self.Comm:CreateProperty("IsClaimed", false)
	self.Claimed = self.Comm:CreateSignal("Claimed")

	self.Claimed:Connect(function(player: Player)
		self:DoesPlayerHaveReward(player)
			:andThen(function(hasReward)
				if hasReward then
					return
				end

				return player:IsInGroup(GROUP_ID)
			end)
			:andThen(function(isInGroup)
				if not isInGroup then
					claimAttemptsByPlayer[player] = (claimAttemptsByPlayer[player] or 0) + 1

					if claimAttemptsByPlayer[player] < ATTEMPTS_BEFORE_SURRENDER then
						return
					end
				end

				claimAttemptsByPlayer[player] = nil

				return self:GivePlayerReward(player)
			end)
			:andThen(function(success)
				if not success then
					return
				end

				self.IsClaimedProperty:SetFor(player, true)
			end)
	end)

	Observers.observePlayer(function(player)
		local promise = self:DoesPlayerHaveReward(player):andThen(function(hasReward)
			self.IsClaimedProperty:SetFor(player, hasReward)
		end)

		return function()
			promise:cancel()
			claimAttemptsByPlayer[player] = nil
		end
	end)
end

function LikeAndJoinService:DoesPlayerHaveReward(player: Player)
	return doesPlayerHaveReward(player)
end

function LikeAndJoinService:GivePlayerReward(player: Player)
	return givePlayerReward(player)
end

return LikeAndJoinService

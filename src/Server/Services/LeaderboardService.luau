local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(ReplicatedStorage.Packages.Promise)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Constants = require(ReplicatedStorage.Shared.Constants)

local CacheLifespan = 60 * 5
local BatchTime = 60

local Keys = {}

local LeaderboardService = {
	Priority = 0,
	LeaderboardCaches = {},
	IndividualCaches = {},
	Batches = {},
	DataStores = {},
}

type LeaderboardService = typeof(LeaderboardService)

function LeaderboardService.InitializeBlocking(self: LeaderboardService)
	for _, key in Keys do
		self.DataStores[key] = DataStoreService:GetOrderedDataStore(key .. Constants.LeaderboardVersion)
	end

	game:BindToClose(function()
		Promise.all(Sift.Dictionary.map(self.Batches, function(batch, key)
			local dataStore = self.DataStores[key]

			return Promise.all(Sift.Array.map(Sift.Dictionary.keys(batch), function(incrementId)
				local increment = batch[incrementId]

				return Promise.try(function()
					dataStore:UpdateAsync(incrementId, function(value)
						return (value or 0) + math.round(increment)
					end)
				end)
			end))
		end)):await()
	end)
end

--- Gets a size 20 page of the given leaderboard. Caches the result.
--- @return Promise<LeaderboardData>
function LeaderboardService.GetLeaderboard(self: LeaderboardService, key: string, sortOrder: boolean?)
	assert(self.DataStores[key] ~= nil, `No DataStore {key}`)

	local cache = self.LeaderboardCaches[key]
	if cache then
		local since = tick() - cache.Timestamp
		if since < CacheLifespan then
			return Promise.resolve(cache.Content)
		end
	end

	return Promise.try(function()
		local dataStore = self.DataStores[key]
		local pages = dataStore:GetSortedAsync(if sortOrder == nil then true else sortOrder, 20)
		local content = pages:GetCurrentPage()

		local newCache = {
			Timestamp = tick(),
			Content = content,
		}
		self.LeaderboardCaches[key] = newCache

		return content
	end)
end

--- Gets a player's score. Caches the result.
--- @return Promise<number>
function LeaderboardService.GetScore(self: LeaderboardService, key: string, player: Player)
	assert(self.DataStores[key] ~= nil, `No DataStore {key}`)

	local cache = self.IndividualCaches[key]
	if cache then
		local since = tick() - cache.Timestamp
		if since < CacheLifespan then
			return Promise.resolve(cache.Content)
		end
	end

	return Promise.try(function()
		local dataStore = self.DataStores[key]
		local id = tostring(player.UserId)
		local score = dataStore:GetAsync(id)

		local newCache = {
			Timestamp = tick(),
			Content = score,
		}
		self.IndividualCaches[key] = newCache

		return score
	end)
end

--- Sets the score in this leaderboard to the minimum value.
--- For example: fastest time to complete a race.
--- Doesn't batch, so use sparingly.
--- @return Promise<nil>
function LeaderboardService.SetScoreMinimum(self: LeaderboardService, key: string, player: Player, score: number)
	assert(self.DataStores[key] ~= nil, `No DataStore {key}`)

	local id = tostring(player.UserId)
	local dataStore = self.DataStores[key]

	return Promise.try(function()
		dataStore:UpdateAsync(id, function(value)
			if value == nil then
				return score
			else
				return math.min(value, score)
			end
		end)
	end)
end

--- Sets the score in this leaderboard to the maximum value.
--- For example: most eliminations in a single round.
--- Doesn't batch, so use sparingly.
--- @return Promise<nil>
function LeaderboardService.SetScoreMaximum(self: LeaderboardService, key: string, player: Player, score: number)
	assert(self.DataStores[key] ~= nil, `No DataStore {key}`)

	local id = tostring(player.UserId)
	local dataStore = self.DataStores[key]

	return Promise.try(function()
		dataStore:UpdateAsync(id, function(value)
			if value == nil then
				return score
			else
				return math.max(value, score)
			end
		end)
	end)
end

--- Directly sets a player's score.
--- Doesn't batch, so use sparingly.
--- @return Promise<nil>
function LeaderboardService.SetScore(self: LeaderboardService, key: string, player: Player, score: number)
	assert(self.DataStores[key] ~= nil, `No DataStore {key}`)

	local id = tostring(player.UserId)
	local dataStore = self.DataStores[key]

	return Promise.try(function()
		dataStore:SetAsync(id, score)
	end)
end

--- Adds score to be saved to the leaderboard.
--- For example: lifetime coins collected, lifetime missions completed.
--- Uses batching and can therefore be called repeatedly without concern.
function LeaderboardService.AddScore(self: LeaderboardService, key: string, player: Player, score: number)
	assert(self.DataStores[key] ~= nil, `No DataStore {key}`)

	local id = tostring(player.UserId)
	local batch = self.Batches[key]
	if batch then
		batch[id] = (batch[id] or 0) + score
	else
		batch = { [id] = score }
		self.Batches[key] = batch

		task.delay(BatchTime, function()
			local dataStore = self.DataStores[key]

			Promise.all(Sift.Array.map(Sift.Dictionary.keys(batch), function(incrementId)
				local increment = batch[incrementId]

				return Promise.try(function()
					dataStore:UpdateAsync(incrementId, function(value)
						return (value or 0) + math.round(increment)
					end)
				end)
			end))

			self.Batches[key] = nil
		end)
	end
end

return LeaderboardService

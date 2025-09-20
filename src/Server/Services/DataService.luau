local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Comm = require(ReplicatedStorage.Packages.Comm)
local Lyra = require(ReplicatedStorage.Packages.Lyra)
local Observers = require(ReplicatedStorage.Packages.Observers)
local Promise = require(ReplicatedStorage.Packages.Promise)
local Sift = require(ReplicatedStorage.Packages.Sift)
local t = require(ReplicatedStorage.Packages.t)
local Constants = require(ReplicatedStorage.Shared.Constants)

local TEMPLATE = {}

local SCHEMA = t.strictInterface({})

local MIGRATIONS = {
	--[[
		Lyra.MigrationStep.transform("uniqueMigrationName", function(data)
			-- example: an exploit occurred that required money to be reset
			return Sift.Dictionary.set(data, "Money", 0)
		end)
	]]
}

local DataService = {
	Priority = 1024,
}

function DataService:InitializeBlocking()
	assert(SCHEMA(TEMPLATE), `DataService template does not pass its schema!`)

	local comm = Comm.ServerComm.new(ReplicatedStorage, "DataService")
	local dataProperty = comm:CreateProperty("Data", nil)

	local function replicateData(key, data)
		local player = Players:GetPlayerByUserId(tonumber(key))
		if player == nil then
			return
		end

		dataProperty:SetFor(player, data)
	end

	self._Store = Lyra.createPlayerStore({
		name = `PlayerData{Constants.DataVersion}`,
		template = TEMPLATE,
		schema = SCHEMA,
		migrationSteps = MIGRATIONS,
		changedCallbacks = {
			replicateData,
		},
	})

	game:BindToClose(function()
		self._Store:closeAsync()
	end)

	self._LoadPromisesByPlayer = {}

	Observers.observePlayer(function(player)
		self._LoadPromisesByPlayer[player] = self._Store:load(player)

		return function()
			dataProperty:ClearFor(player)
			self._Store:unload(player)
			self._LoadPromisesByPlayer[player]:cancel()
			self._LoadPromisesByPlayer[player] = nil
		end
	end)
end

function DataService:_Load(player)
	local promise = self._LoadPromisesByPlayer[player]
	if promise then
		return promise
	else
		return Promise.reject(`No load promise`)
	end
end

function DataService:Reset(player)
	assert(RunService:IsStudio(), `This cannot be used in a live game!`)

	return self:_Load(player)
		:andThen(function()
			return self._Store:updateImmutable(player, function()
				return TEMPLATE
			end)
		end)
		:andThen(function()
			player:Kick(`Your data has been completely reset.`)
		end)
end

function DataService:Get(player)
	return self:_Load(player):andThen(function()
		return self._Store:get(player)
	end)
end

function DataService:Update(player, updater: (any) -> boolean)
	return self:_Load(player):andThen(function()
		return self._Store:update(player, updater)
	end)
end

function DataService:Transact(players: { Player }, handler: ({ [Player]: any }) -> boolean)
	return Promise.all(Sift.Array.map(players, function(player)
		return self:_Load(player)
	end)):andThen(function()
		return self._Store:tx(players, handler)
	end)
end

return DataService

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)

local EffectService = {}

function EffectService:InitializeBlocking()
	self.Comm = Comm.ServerComm.new(ReplicatedStorage, "EffectService")
	self.EffectRequested = self.Comm:CreateSignal("EffectRequested")
	self.EffectBatchRequested = self.Comm:CreateSignal("EffectBatchRequested")
end

function EffectService:Effect(player, effectName, args)
	self.EffectRequested:Fire(player, effectName, args)
end

function EffectService:Batch(player, batch)
	self.EffectBatchRequested:Fire(player, batch)
end

function EffectService:All(effectName, args)
	self.EffectRequested:FireAll(effectName, args)
end

function EffectService:Whom(predicate, effectName, args)
	for _, player in Players:GetPlayers() do
		if not predicate(player) then
			continue
		end
		self:Effect(player, effectName, args)
	end
end

function EffectService:BatchAll(batch)
	self.EffectBatchRequested:FireAll(batch)
end

return EffectService

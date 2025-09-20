local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)
local Signal = require(ReplicatedStorage.Packages.Signal)

local EffectClient = {
	GuiEffectRequested = Signal.new(),
}

function EffectClient:InitializeBlocking()
	self.Comm = Comm.ClientComm.new(ReplicatedStorage, true, "EffectService")

	self.EffectRequested = self.Comm:GetSignal("EffectRequested")
	self.EffectRequested:Connect(function(...)
		self:Effect(...)
	end)

	self.EffectBatchRequested = self.Comm:GetSignal("EffectBatchRequested")
	self.EffectBatchRequested:Connect(function(batch)
		for _, entry in batch do
			self:Effect(entry.EffectName, entry.Args)
		end
	end)
end

function EffectClient:Effect(effectName, args)
	local source = ReplicatedStorage.Shared.Effects:FindFirstChild(effectName)
	assert(source, `No effect with name {effectName}`)

	return require(source)(args)
end

return EffectClient :: any

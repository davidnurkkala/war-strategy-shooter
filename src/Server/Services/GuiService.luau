local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)

local GuiService = {}

function GuiService:InitializeBlocking()
	self.Comm = Comm.ServerComm.new(ReplicatedStorage, "GuiService")
	self.EffectRequested = self.Comm:CreateSignal("EffectRequested")
end

return GuiService

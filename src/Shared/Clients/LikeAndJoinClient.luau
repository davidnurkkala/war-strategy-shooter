local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)

local LikeAndJoinClient = {}

function LikeAndJoinClient:InitializeBlocking()
	self.Comm = Comm.ClientComm.new(ReplicatedStorage, true, "LikeAndJoinService")
	self.IsClaimedProperty = self.Comm:GetProperty("IsClaimed")
	self.Claimed = self.Comm:GetSignal("Claimed")
end

return LikeAndJoinClient :: any

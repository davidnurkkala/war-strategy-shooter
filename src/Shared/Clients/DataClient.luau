local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)

local DataClient = {}

function DataClient:InitializeBlocking()
	local comm = Comm.ClientComm.new(ReplicatedStorage, true, "DataService")
	self.DataProperty = comm:GetProperty("Data")
end

return DataClient

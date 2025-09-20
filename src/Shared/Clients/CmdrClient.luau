local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cmdr = require(ReplicatedStorage:WaitForChild("CmdrClient")) :: any

local CmdrClient = {
	Priority = 0,
}

function CmdrClient:InitializeBlocking()
	Cmdr:SetActivationKeys({ Enum.KeyCode.F2 })
end

return CmdrClient

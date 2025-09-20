local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cmdr = require(ReplicatedStorage.Packages.Cmdr)

local CmdrService = {
	Priority = 0,
}

function CmdrService:InitializeBlocking()
	Cmdr:RegisterDefaultCommands()
	Cmdr:RegisterCommandsIn(ReplicatedStorage.Shared.Cmdr.Commands)
	Cmdr:RegisterHooksIn(ReplicatedStorage.Shared.Cmdr.Hooks)
	Cmdr:RegisterTypesIn(ReplicatedStorage.Shared.Cmdr.Types)
end

return CmdrService

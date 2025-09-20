local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerScriptService = game:GetService("ServerScriptService")

local Promise = require(ReplicatedStorage.Packages.Promise)

local ComponentService = {}

function ComponentService:InitializeBlocking()
	for _, object in ServerScriptService.Server.Components:GetDescendants() do
		if object:IsA("ModuleScript") then
			Promise.try(function()
				require(object)
			end):catch(function(...)
				error(`Compenent {object.Name} failed:`, ...)
			end)
		end
	end
end

return ComponentService

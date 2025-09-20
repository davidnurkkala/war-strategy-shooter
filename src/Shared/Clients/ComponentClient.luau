local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComponentClient = {}

function ComponentClient:InitializeBlocking()
	for _, object in ReplicatedStorage.Shared.Components:GetDescendants() do
		if object:IsA("ModuleScript") then
			require(object)
		end
	end
end

return ComponentClient

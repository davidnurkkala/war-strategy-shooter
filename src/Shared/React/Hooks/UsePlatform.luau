local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local React = require(ReplicatedStorage.Packages.React)
local GetPlatform = require(ReplicatedStorage.Shared.Util.GetPlatform)

return function()
	local platform, setPlatform = React.useState(GetPlatform())

	React.useEffect(function()
		local connection = UserInputService.LastInputTypeChanged:Connect(function()
			local newPlatform = GetPlatform()
			if newPlatform ~= platform then
				setPlatform(newPlatform)
			end
		end)

		return function()
			connection:Disconnect()
		end
	end, { platform })

	return platform
end

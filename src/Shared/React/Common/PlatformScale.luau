local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local UsePlatform = require(ReplicatedStorage.Shared.React.Hooks.UsePlatform)

local e = React.createElement

return function()
	local platform = UsePlatform()

	if platform ~= "Mobile" then
		return nil
	end

	return e("UIScale", {
		Scale = 0.5,
	})
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Sift = require(ReplicatedStorage.Packages.Sift)
local PlatformByEnum = Sift.Dictionary.merge(table.unpack(Sift.Dictionary.values(Sift.Dictionary.map({
	Desktop = { "MouseButton1", "MouseButton2", "MouseButton3", "MouseWheel", "MouseMovement", "Keyboard", "TextInput" },
	Mobile = { "Touch", "Accelerometer", "Gyro" },
	Console = { "Gamepad1", "Gamepad2", "Gamepad3", "Gamepad4", "Gamepad5", "Gamepad6", "Gamepad7", "Gamepad8" },
}, function(enumNameList, platform)
	return Sift.Dictionary.map(enumNameList, function(enumName)
		return platform, Enum.UserInputType[enumName]
	end)
end))))

return function()
	return PlatformByEnum[UserInputService:GetLastInputType()] or "Desktop"
end

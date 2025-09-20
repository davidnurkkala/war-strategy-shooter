local RunService = game:GetService("RunService")

local StudioOverrides = {}

local Constants = {
	DataVersion = "1/1/1970",
}

if RunService:IsStudio() then
	for key, val in StudioOverrides do
		Constants[key] = val
	end
end

return Constants

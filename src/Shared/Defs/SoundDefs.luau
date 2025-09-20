local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sift = require(ReplicatedStorage.Packages.Sift)

local Defs = {
	Victory = "rbxassetid://12222253",
	VictoryButLouder = {
		SoundId = "rbxassetid://12222253",
		Volume = 2,
	},
}

return Sift.Dictionary.map(Defs, function(def, kind)
	local sound = Instance.new("Sound")
	sound.Name = kind
	sound.Parent = ReplicatedStorage

	if typeof(def) == "string" then
		sound.SoundId = def
	elseif typeof(def) == "table" then
		for key, val in def do
			sound[key] = val
		end
	else
		error(`Unexpected sound def {kind}`)
	end

	return sound
end)

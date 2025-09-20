local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SoundDefs = require(ReplicatedStorage.Shared.Defs.SoundDefs)

--- Plays the sound found in SoundDefs with the given name inside of the parent with the given props.
--- Destroys the sound when it ends. Not for use with looped sounds.
return function(name: string, parent: Instance, props: { [string]: any }?)
	local sound = SoundDefs[name]:Clone()
	if props then
		for key, val in props do
			sound[key] = val
		end
	end
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound.Parent = parent
	sound:Play()
end

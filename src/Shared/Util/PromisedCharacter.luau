local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(ReplicatedStorage.Packages.Promise)

return function(player: Player, timeout: number?)
	return (if player.Character then Promise.resolve(player.Character) else Promise.fromEvent(player.CharacterAdded))
		:andThen(function()
			assert(player.Character, "Character was nil")
			return Promise.new(function(resolve, reject, onCancel)
				local char
				repeat
					char = player.Character
					if not char then
						reject("No character")
					end

					local human = char:FindFirstChildWhichIsA("Humanoid")
					local root = char.PrimaryPart
					local isInWorld = (root ~= nil) and root:IsDescendantOf(workspace)
					local success = (human ~= nil) and isInWorld

					if not success then
						task.wait()
						if onCancel() then
							return
						end
					end
				until success
				resolve(char)
			end)
		end)
		:timeout(timeout or 5)
end

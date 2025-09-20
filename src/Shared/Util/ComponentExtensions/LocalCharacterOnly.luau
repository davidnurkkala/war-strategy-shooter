local Players = game:GetService("Players")

return {
	ShouldConstruct = function(self)
		local character = Players.LocalPlayer.Character
		return character ~= nil and (self.Instance == character or self.Instance:IsDescendantOf(character))
	end,
}

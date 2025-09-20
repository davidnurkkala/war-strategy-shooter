local Players = game:GetService("Players")

return {
	ShouldConstruct = function(self)
		return self.Instance == Players.LocalPlayer
	end,
}

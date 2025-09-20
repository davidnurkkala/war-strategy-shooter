local RunService = game:GetService("RunService")

return function(registry)
	registry:RegisterHook("BeforeRun", function(context)
		if context.Group == "Help" then
			return
		end

		if RunService:IsStudio() then
			return
		end

		return "You do not have permission to run this command."
	end)
end

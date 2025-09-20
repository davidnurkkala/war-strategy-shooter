local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FunnelDefs = require(ReplicatedStorage.Shared.Defs.FunnelDefs)

return function(player, kind, custom)
	local def = FunnelDefs[kind]
	if def == nil then
		error(`No funnel step {kind}`)
	end

	AnalyticsService:LogOnboardingFunnelStepEvent(player, def.Order, kind, custom)
end

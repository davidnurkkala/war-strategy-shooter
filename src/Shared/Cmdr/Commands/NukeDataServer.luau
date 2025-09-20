local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Server.Services.DataService)

return function(_, players)
	for _, player in players do
		DataService:Reset(player)
	end
end

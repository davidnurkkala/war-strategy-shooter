return function(seconds)
	local data = DateTime.fromUnixTimestamp(seconds):ToUniversalTime()

	if data.Hour > 0 then
		return string.format("%02d:%02d:%02d", data.Hour, data.Minute, data.Second)
	else
		return string.format("%02d:%02d", data.Minute, data.Second)
	end
end

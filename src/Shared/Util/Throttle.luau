return function(interval: number, callback: (...any) -> boolean?)
	local last = 0

	return function(...)
		local now = tick()
		local since = now - last
		if since >= interval then
			local result = callback(...)
			if result ~= false then
				last = now
			end
		end
	end
end

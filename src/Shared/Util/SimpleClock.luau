return function(interval: number, callback: (dt: number) -> boolean, onStop: (() -> ())?): () -> ()
	local active = true

	task.spawn(function()
		while active do
			local dt = task.wait(interval)
			if not active then
				return
			end

			if callback(dt) then
				active = false
				if onStop then
					task.spawn(onStop)
				end
				return
			end
		end
	end)

	return function()
		if not active then
			return
		end

		active = false
		if onStop then
			task.spawn(onStop)
		end
	end
end

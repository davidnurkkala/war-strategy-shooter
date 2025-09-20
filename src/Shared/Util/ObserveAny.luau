type EventHandler = (...any) -> ()

type Connection = {
	Disconnect: (Connection) -> (),
}

type Event = {
	Connect: (Event, EventHandler) -> Connection,
}

type PredicatedEvent = {
	Event: Event,
	Predicate: (...any) -> boolean,
}

function observeAny(events: { Event | PredicatedEvent }, handler: (...any) -> (() -> ())?): () -> ()
	local cleanUp = nil

	local function onChanged()
		if cleanUp ~= nil then
			cleanUp()
			cleanUp = nil
		end

		cleanUp = handler()
	end

	local connections: { Connection } = {}
	for _, event in events do
		local connection

		-- connect events without predicates
		if event.Connect ~= nil then
			connection = event:Connect(onChanged)

		-- connect predicated events
		elseif (event.Event ~= nil) and (event.Predicate ~= nil) then
			local predicate = event.Predicate
			connection = event.Event:Connect(function(...)
				if predicate(...) == false then
					return
				end

				onChanged()
			end)
		else
			error(`Unexpected event {event}`)
		end

		table.insert(connections, connection)
	end

	onChanged()

	return function()
		for _, connection in connections do
			connection:Disconnect()
		end

		if cleanUp ~= nil then
			cleanUp()
			cleanUp = nil
		end
	end
end

return observeAny

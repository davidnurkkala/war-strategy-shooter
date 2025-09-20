local Subscriptions = {}

local EventStream = {}

function EventStream.Subscribe(eventType: string, handler: (...any) -> ())
	local handlers = Subscriptions[eventType]

	if handlers == nil then
		handlers = {}
		Subscriptions[eventType] = handlers
	end

	table.insert(handlers, handler)

	return function()
		local index = table.find(handlers, handler)
		table.remove(handlers, index)
		if #handlers == 0 then
			Subscriptions[eventType] = nil
		end
	end
end

function EventStream.Broadcast(eventType: string, ...)
	local handlers = Subscriptions[eventType]
	if handlers == nil then
		return
	end

	for _, handler in handlers do
		task.spawn(handler, ...)
	end
end

return EventStream

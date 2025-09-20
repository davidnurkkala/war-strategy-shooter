return function(model: Model, collisionGroup: string): () -> ()
	-- parallel arrays
	local parts = {}
	local originalGroups = {}

	local function check(object: Instance)
		if not object:IsA("BasePart") then
			return
		end

		table.insert(parts, object)
		table.insert(originalGroups, object.CollisionGroup)
		object.CollisionGroup = collisionGroup
	end

	local conn = model.DescendantAdded:Connect(check)
	for _, object in model:GetDescendants() do
		check(object)
	end

	return function()
		conn:Disconnect()

		for index, part in parts do
			part.CollisionGroup = originalGroups[index]
		end
	end
end

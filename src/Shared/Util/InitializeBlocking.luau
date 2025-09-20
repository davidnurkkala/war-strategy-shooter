return function(parent: Instance)
	local modules = {}

	for _, source in parent:GetChildren() do
		assert(source:IsA("ModuleScript"), `Children of parent must be ModuleScripts`)
		table.insert(modules, require(source))
	end

	table.sort(modules, function(a, b)
		return (a.Priority or 0) > (b.Priority or 0)
	end)

	for _, module in modules do
		if module.InitializeBlocking ~= nil then
			module:InitializeBlocking()
		end
	end

	for _, module in modules do
		if module.Start then
			task.spawn(module.Start, module)
		end
	end
end

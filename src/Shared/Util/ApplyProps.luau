--- Applies props to instance and returns a function that undoes the changes
return function(instance: Instance, props: { [string]: any })
	local restoredProps = {}

	for key, val in props do
		restoredProps[key] = instance[key]
		instance[key] = val
	end

	return function()
		for key, val in restoredProps do
			instance[key] = val
		end
	end
end

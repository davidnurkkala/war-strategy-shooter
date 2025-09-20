local function fromObject(object: Instance, props: { [string]: any }?, children: { Instance }?)
	local parent = nil

	if props ~= nil then
		parent = props.Parent
		if parent ~= nil then
			props.Parent = nil
		end

		for key, val in props do
			object[key] = val
		end
	end
	if children ~= nil then
		for _, child in children do
			child.Parent = object
		end
	end

	if parent ~= nil then
		object.Parent = parent
	end

	return object
end

local function fromClass(className: string, props: { [string]: any }?, children: { Instance }?)
	local object = Instance.new(className)
	return fromObject(object, props, children)
end

return function(classNameOrObject: string | Instance, props: { [string]: any }, children: { Instance }?): Instance
	if typeof(classNameOrObject) == "string" then
		return fromClass(classNameOrObject, props, children)
	elseif typeof(classNameOrObject) == "Instance" then
		return fromObject(classNameOrObject, props, children)
	end
	error(`Not a string or Instance`)
end

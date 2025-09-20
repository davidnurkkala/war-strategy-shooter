return function(instance: Instance, name: string, updater: (any) -> any)
	instance:SetAttribute(name, updater(instance:GetAttribute(name)))
end

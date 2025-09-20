return function(registry)
	registry:RegisterType("example", registry.Cmdr.Util.MakeEnumType("Example", { "A", "B", "C" }))
end

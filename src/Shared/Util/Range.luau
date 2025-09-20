return function(n)
	local list = {}
	for number = 1, n do
		table.insert(list, number)
	end
	return list
end

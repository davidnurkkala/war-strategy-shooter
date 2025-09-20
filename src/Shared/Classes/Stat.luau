local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sift = require(ReplicatedStorage.Packages.Sift)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Trove = require(ReplicatedStorage.Packages.Trove)

local Stat = {}
Stat.__index = Stat

function Stat.new(baseValue: number)
	local trove = Trove.new()

	local self = setmetatable({
		Trove = trove,
		BaseValue = baseValue,
		Mods = {
			PreFactor = {},
			Factor = {},
			PostFactor = {},
		},
		Changed = trove:Construct(Signal),
	}, Stat)

	return self
end

function Stat:Observe(callback)
	local cleanUp = nil

	local function onChanged(value)
		if cleanUp then
			cleanUp()
			cleanUp = nil
		end

		cleanUp = callback(value)
	end

	local connection = self.Changed:Connect(onChanged)
	onChanged(self:Get())

	local function stopObserving()
		connection:Disconnect()

		if cleanUp then
			cleanUp()
			cleanUp = nil
		end
	end

	self.Trove:Add(stopObserving)

	return function()
		self.Trove:Remove(stopObserving)
	end
end

function Stat:CalculateMod(name: string)
	return Sift.Array.reduce(self.Mods[name], function(acc, value)
		if typeof(value) == "function" then
			return value(acc)
		elseif typeof(value) == "number" then
			return acc + value
		else
			error("Unexpected mod type")
		end
	end, 0)
end

function Stat:Mod(name: "PreFactor" | "Factor" | "PostFactor", value: number | (number) -> number): () -> ()
	local list = self.Mods[name]
	assert(list, `No mod list of name {name}`)

	table.insert(list, value)
	self.Changed:Fire(self:Get())

	return function()
		table.remove(list, table.find(list, value))
		self.Changed:Fire(self:Get())
	end
end

function Stat:Get()
	local preFactor = self:CalculateMod("PreFactor")
	local factor = self:CalculateMod("Factor")
	local postFactor = self:CalculateMod("PostFactor")
	return (self.BaseValue + preFactor) * (1 + factor) + postFactor
end

function Stat:GetBaseValue()
	return self.BaseValue
end

function Stat:SetBaseValue(value)
	self.BaseValue = value
	self.Changed:Fire(self:Get())
end

function Stat:Destroy()
	self.Trove:Clean()
end

return Stat

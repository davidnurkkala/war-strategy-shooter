local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Flipper = require(ReplicatedStorage.Packages.Flipper)
local Promise = require(ReplicatedStorage.Packages.Promise)
local React = require(ReplicatedStorage.Packages.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local EffectClient = require(ReplicatedStorage.Shared.Clients.EffectClient)
local Container = require(ReplicatedStorage.Shared.React.Common.Container)
local Label = require(ReplicatedStorage.Shared.React.Common.Label)
local VerticalList = require(ReplicatedStorage.Shared.React.Common.VerticalList)
local UseEvent = require(ReplicatedStorage.Shared.React.Hooks.UseEvent)
local UseMotor = require(ReplicatedStorage.Shared.React.Hooks.UseMotor)
local Guid = require(ReplicatedStorage.Shared.Util.Guid)
local PromiseMotorGoal = require(ReplicatedStorage.Shared.Util.PromiseMotorGoal)

local e = React.createElement

local function toast(props: {
	Text: string,
	LayoutOrder: number,
	OnFinished: () -> (),
})
	local height = 30
	local padding = 2
	local y, yMotor = UseMotor(500)
	local w, wMotor = UseMotor(1)

	React.useEffect(function()
		PromiseMotorGoal(yMotor, Flipper.Spring.new(0, { frequency = 1 }), function(value)
				return value <= 0
			end)
			:andThenCall(Promise.delay, 2)
			:andThenCall(PromiseMotorGoal, wMotor, Flipper.Spring.new(0, { frequency = 1 }), function(value)
				return value <= 0.01
			end)
			:andThenCall(props.OnFinished)
	end, { yMotor, wMotor, props.OnFinished })

	return e(Container, {
		Native = {
			LayoutOrder = props.LayoutOrder,
			Size = React.joinBindings({ y, w }):map(function(values)
				local yValue, wValue = table.unpack(values)

				return UDim2.new(wValue, 0, 0, math.max(0, (height + padding * 2) - yValue))
			end),
			ClipsDescendants = w:map(function(value)
				return value < 1
			end),
		},
	}, {
		Label = e(Label, {
			Native = {
				Position = y:map(function(value)
					return UDim2.fromOffset(0, math.max(0, value - height - padding))
				end),
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, 0, 0, height),
				TextSize = height,
				Text = props.Text,
			},
		}),
	})
end

return function()
	local messages, setMessages = React.useState({})
	local queue = React.useRef({})

	UseEvent(EffectClient.EffectRequested, function(_, args: { Message: string })
		local wasEmpty = #queue.current == 0
		table.insert(queue.current, args.Message)

		if wasEmpty then
			task.spawn(function()
				while queue.current[1] do
					setMessages(function(old)
						return Sift.Array.append(old, {
							Id = Guid(),
							Text = queue.current[1],
						})
					end)
					task.wait(1)
					table.remove(queue.current, 1)
				end
			end)
		end
	end, function(effectName)
		return effectName == "Toast"
	end)

	return e(Container, {
		Native = {
			Size = UDim2.fromOffset(200, 0),
			Position = UDim2.fromScale(0.05, 0.6),
		},
	}, {
		Layout = e(VerticalList, {
			Native = {
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
			},
		}),
		Entries = e(
			React.Fragment,
			nil,
			Sift.Dictionary.map(messages, function(message, index)
				return e(toast, {
					LayoutOrder = index,
					Text = message.Text,
					OnFinished = function()
						setMessages(function(old)
							return Sift.Array.removeValue(old, message)
						end)
					end,
				}),
					message.Id
			end)
		),
	})
end

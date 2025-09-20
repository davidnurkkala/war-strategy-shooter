local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Button = require(ReplicatedStorage.Shared.React.Common.Button)
local Container = require(ReplicatedStorage.Shared.React.Common.Container)
local HorizontalList = require(ReplicatedStorage.Shared.React.Common.HorizontalList)
local Label = require(ReplicatedStorage.Shared.React.Common.Label)
local PopupContext = require(ReplicatedStorage.Shared.React.Popup.PopupContext)

local e = React.createElement

return function(props: {
	Text: string,
	Options: { { Text: string, Callback: (() -> ())? } },
})
	local popup = React.useContext(PopupContext)

	return e(React.Fragment, nil, {
		Content = e(Label, {
			Native = {
				Size = UDim2.fromScale(1, 0.8),
				Text = props.Text,
				TextSize = 35,
				TextWrapped = true,
			},
		}),
		Buttons = e(Container, {
			Native = {
				Size = UDim2.fromScale(1, 0.2),
				Position = UDim2.fromScale(0, 0.8),
			},
		}, {
			Layout = e(HorizontalList, {
				Native = {
					Padding = UDim.new(0, 10),
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
				},
			}),
			Buttons = e(
				React.Fragment,
				nil,
				Sift.Array.map(props.Options, function(option, order)
					return e(Button, {
						Native = {
							LayoutOrder = order,
							Size = UDim2.fromScale(0, 1),
							[React.Event.Activated] = function()
								popup.Close()
								if option.Callback then
									option.Callback()
								end
							end,
						},
						TextProps = {
							Text = option.Text,
							TextSize = 35,
						},
					})
				end)
			),
		}),
	})
end

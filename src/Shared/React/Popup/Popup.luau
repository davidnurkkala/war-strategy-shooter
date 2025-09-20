local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local Panel = require(ReplicatedStorage.Shared.React.Common.Panel)
local PopupContext = require(ReplicatedStorage.Shared.React.Popup.PopupContext)

local e = React.createElement

return function()
	local popup = React.useContext(PopupContext)

	if popup.Render == nil then
		return
	end

	return e("ImageButton", {
		Size = UDim2.fromScale(3, 3),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.new(0, 0, 0),
		AutoButtonColor = false,
		Image = "",
		[React.Event.Activated] = popup.Close,
	}, {
		Panel = e(Panel, {
			Padding = UDim.new(0, 10),
			Corner = UDim.new(0, 10),
			Native = {
				Size = UDim2.fromOffset(500, 280),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
			},
		}, {
			Stroke = e("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 2,
			}),
			Content = popup.Render(),
		}),
	})
end

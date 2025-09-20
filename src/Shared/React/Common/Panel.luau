local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local PaddingAll = require(ReplicatedStorage.Shared.React.Common.PaddingAll)

local e = React.createElement

return function(props: {
	Padding: UDim?,
	Corner: UDim?,
	Native: any,
	children: any,
})
	return e(
		"Frame",
		Sift.Dictionary.merge({
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
		}, props.Native),
		{
			Padding = e(PaddingAll, { Padding = props.Padding or UDim.new(0, 4) }),
			Corner = e("UICorner", { CornerRadius = props.Corner or UDim.new(0, 4) }),
			Children = e(React.Fragment, nil, props.children),
		}
	)
end

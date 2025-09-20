local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Image = require(ReplicatedStorage.Shared.React.Common.Image)
local Label = require(ReplicatedStorage.Shared.React.Common.Label)
local PaddingAll = require(ReplicatedStorage.Shared.React.Common.PaddingAll)

local e = React.createElement
local merge = Sift.Dictionary.merge

return function(props: {
	Native: any,
	TextProps: any,
	ImageProps: any,
	StrokeProps: any,
	Padding: number?,
	children: any,
})
	local padding = props.Padding or 5

	return e(
		"ImageButton",
		merge({
			AutoButtonColor = false,
			Image = "",
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		}, props.Native),
		{
			Corner = e("UICorner", {
				CornerRadius = UDim.new(0, padding),
			}),
			Padding = e(PaddingAll, {
				Padding = UDim.new(0, padding),
			}),
			Stroke = e(
				"UIStroke",
				merge({
					Color = Color3.new(1, 1, 1),
					Thickness = 2,
				}, props.StrokeProps)
			),
			Label = (props.TextProps ~= nil) and e(Label, {
				Native = props.TextProps,
			}),
			Image = (props.ImageProps ~= nil) and e(Image, {
				Native = props.ImageProps,
			}),
			Children = e(React.Fragment, nil, props.children),
		}
	)
end

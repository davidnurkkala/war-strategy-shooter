local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Panel = require(ReplicatedStorage.Shared.React.Common.Panel)

local e = React.createElement

return function(props: {
	Percent: number,
	BackgroundNative: any,
	ForegroundNative: any,
	ForegroundChildren: any,
})
	return e(Panel, {
		Native = props.BackgroundNative,
	}, {
		Foreground = e(Panel, {
			Native = Sift.Dictionary.merge({
				Size = UDim2.fromScale(math.clamp(props.Percent, 0, 1), 1),
			}, props.ForegroundNative),
		}, props.ForegroundChildren),
	})
end

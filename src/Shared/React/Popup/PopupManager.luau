local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local PopupContext = require(ReplicatedStorage.Shared.React.Popup.PopupContext)

local e = React.createElement

return function(props: {
	children: any,
})
	local render, setRender = React.useState(nil)

	return e(PopupContext.Provider, {
		value = {
			Render = render,
			Open = function(renderIn)
				setRender(function()
					return renderIn
				end)
			end,
			Close = function()
				setRender(nil)
			end,
		},
	}, props.children)
end

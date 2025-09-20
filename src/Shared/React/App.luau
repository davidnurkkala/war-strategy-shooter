local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local Popup = require(ReplicatedStorage.Shared.React.Popup.Popup)
local PopupManager = require(ReplicatedStorage.Shared.React.Popup.PopupManager)

local e = React.createElement

local function managerStack(props: {
	children: any,
})
	--[[
		Wrap other context managers around this one, for example:

		return e(OtherContextManager, nil, {
			PopupManager = e(PopupManager, nil, props.children)
		})

		and further:

		return e(ThirdContextManager, nil, {
			OtherContextManager = e(OtherContextManager, nil, {
				PopupManager = e(PopupManager, nil, props.children)
			})
		})

		etc.
	]]
	return e(PopupManager, nil, props.children)
end

local function App()
	return e(managerStack, nil, {
		Popup = e(Popup),
		-- all of your content goes here!
	})
end

return App

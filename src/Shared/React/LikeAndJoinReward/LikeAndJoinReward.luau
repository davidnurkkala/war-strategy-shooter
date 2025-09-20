local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Observers = require(ReplicatedStorage.Packages.Observers)
local Promise = require(ReplicatedStorage.Packages.Promise)
local React = require(ReplicatedStorage.Packages.React)
local Trove = require(ReplicatedStorage.Packages.Trove)
local LikeAndJoinClient = require(ReplicatedStorage.Shared.Clients.LikeAndJoinClient)
local FontDefs = require(ReplicatedStorage.Shared.Defs.FontDefs)
local Button = require(ReplicatedStorage.Shared.React.Common.Button)
local Container = require(ReplicatedStorage.Shared.React.Common.Container)
local HorizontalList = require(ReplicatedStorage.Shared.React.Common.HorizontalList)
local Image = require(ReplicatedStorage.Shared.React.Common.Image)
local Label = require(ReplicatedStorage.Shared.React.Common.Label)
local VerticalList = require(ReplicatedStorage.Shared.React.Common.VerticalList)
local PopupContext = require(ReplicatedStorage.Shared.React.Popup.PopupContext)

local e = React.createElement

local function checkingLabel(props: {
	OnFinished: () -> (),
})
	local number, setNumber = React.useBinding(0)

	React.useEffect(function()
		local promise = Promise.new(function(resolve, _, onCancel)
			for n = 3, 1, -1 do
				setNumber(n)
				task.wait(1)
				if onCancel() then
					return
				end
			end

			resolve()
		end):andThen(props.OnFinished)

		return function()
			promise:cancel()
		end
	end, {})

	return e(Label, {
		Native = {
			Text = number:map(function(value)
				return `Checking... {value}`
			end),
		},
	})
end

local function popupContent()
	local checking, setChecking = React.useState(false)
	local isClaimed, setIsClaimed = React.useState(false)
	local buttonText, setButtonText = React.useState("CLAIM")

	React.useEffect(function()
		local conn = LikeAndJoinClient.IsClaimedProperty:Observe(setIsClaimed)

		return function()
			conn:Disconnect()
		end
	end, {})

	return e(React.Fragment, nil, {
		Layout = e(VerticalList, {
			Native = {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 0),
			},
		}),
		Title = e(Label, {
			Native = {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 35),
				Text = if isClaimed and not checking then "UNLOCKED" else "UNLOCK REWARD",
				TextSize = 35,
				FontFace = FontDefs.Bold,
			},
		}),
		Instructions = e(Container, {
			Native = {
				Visible = (not isClaimed) or checking,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 25),
			},
		}, {
			Layout = e(HorizontalList, {
				Native = {
					Padding = UDim.new(0, 20),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				},
			}),
			LikeGame = e(Label, {
				Native = {
					LayoutOrder = 1,
					Size = UDim2.fromScale(0.4, 1),
					Text = "Like the game 👍",
					TextSize = 20,
					TextXAlignment = Enum.TextXAlignment.Right,
				},
			}),
			JoinGroup = e(Label, {
				Native = {
					LayoutOrder = 2,
					Size = UDim2.fromScale(0.4, 1),
					Text = "Join the group 🔒",
					TextSize = 20,
					TextXAlignment = Enum.TextXAlignment.Left,
				},
			}),
		}),
		Image = e(Image, {
			Native = {
				LayoutOrder = 3,
				Size = UDim2.fromScale(1, 0.5),
				Image = "",
				ScaleType = Enum.ScaleType.Fit,
			},
		}),
		Label = e(Label, {
			Native = {
				LayoutOrder = 4,
				Size = UDim2.new(1, 0, 0, 35),
				TextSize = 25,
				Text = `Flame Thrower`,
			},
		}),
		BottomSection = e(Container, {
			Native = {
				LayoutOrder = 5,
				Size = UDim2.fromScale(1, 0),
			},
		}, {
			Flex = e("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
			Thanks = e(Label, {
				Native = {
					Visible = isClaimed and not checking,
					Text = "Thank you!",
					TextSize = 30,
				},
			}),
			CheckingLabel = checking and e(checkingLabel, {
				OnFinished = function()
					setChecking(false)
				end,
			}),
			Claim = e(Button, {
				Native = {
					Visible = (not isClaimed) and not checking,
					LayoutOrder = 5,
					Size = UDim2.fromScale(0.33, 1),
					Position = UDim2.fromScale(0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0),
					[React.Event.Activated] = function()
						setChecking(true)
						setButtonText("TRY AGAIN")
						LikeAndJoinClient.Claimed:Fire()
					end,
				},
				TextProps = {
					FontFace = FontDefs.Bold,
					Text = buttonText,
					TextSize = 30,
				},
			}),
		}),
	})
end

return function()
	local popup = React.useContext(PopupContext)

	React.useEffect(function()
		return Observers.observeTag("LikeAndJoinReward", function(model)
			local trove = Trove.new()

			local prompt = trove:Construct(Instance, "ProximityPrompt")
			prompt.Name = "LikeAndJoinReward"
			prompt.Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally
			prompt.RequiresLineOfSight = false
			prompt.MaxActivationDistance = 6
			prompt.Parent = model.PrimaryPart

			trove:Connect(prompt.Triggered, function()
				popup.Open(function()
					return e(popupContent)
				end)
			end)

			return trove:WrapClean()
		end, { Workspace })
	end, { popup })
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)
local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local App = require(ReplicatedStorage.Shared.React.App)

local GuiClient = {}

function GuiClient:InitializeBlocking()
	self.Comm = Comm.ClientComm.new(ReplicatedStorage, true, "GuiService")
	self.EffectRequested = self.Comm:GetSignal("EffectRequested")
end

function GuiClient:Start()
	local gui = Instance.new("ScreenGui")
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Name = "GameGui"
	gui.Parent = Players.LocalPlayer.PlayerGui

	local root = ReactRoblox.createRoot(gui)
	root:render(React.createElement(App))
end

return GuiClient

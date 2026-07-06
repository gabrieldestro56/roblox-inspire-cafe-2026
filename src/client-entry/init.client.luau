local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local App = require(ReplicatedStorage.Client.App)

require(ReplicatedStorage.Client)

local root = ReactRoblox.createRoot(Players.LocalPlayer:WaitForChild("PlayerGui"))
root:render(React.createElement(App))

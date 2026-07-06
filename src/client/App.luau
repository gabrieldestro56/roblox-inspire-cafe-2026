local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local CoinDisplay = require(ReplicatedStorage.Client.Components.CoinDisplay)
local QuestDisplay = require(ReplicatedStorage.Client.Components.QuestDisplay)

local e = React.createElement

local function App()
	return e("ScreenGui", {
		Name = "App",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, {
		CoinDisplay = e(CoinDisplay),
		QuestDisplay = e(QuestDisplay),
	})
end

return App

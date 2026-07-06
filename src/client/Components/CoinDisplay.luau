local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local coinAtom = require(ReplicatedStorage.Client.Stores.CoinStore)

local e = React.createElement

local function CoinDisplay()
	local coins = ReactCharm.useAtom(coinAtom)

	return e("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(148, 44),
		BackgroundColor3 = Color3.fromRGB(20, 20, 20),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
	}, {
		Corner = e("UICorner", {
			CornerRadius = UDim.new(0, 10),
		}),
		Padding = e("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
		Layout = e("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
		Icon = e("TextLabel", {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
			Text = "🪙",
			TextScaled = true,
		}),
		Count = e("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(1, -32, 1, 0),
			BackgroundTransparency = 1,
			Text = tostring(coins),
			TextColor3 = Color3.fromRGB(255, 215, 0),
			TextScaled = true,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
	})
end

return CoinDisplay

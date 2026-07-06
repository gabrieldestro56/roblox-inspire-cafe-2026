local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRipple = require(ReplicatedStorage.Packages.ReactRipple)

local questAtom = require(ReplicatedStorage.Client.Stores.QuestStore)
local QUEST = require(ReplicatedStorage.Shared.Configs.QUEST)

local e = React.createElement

local BAR_COLOR_DEFAULT = Color3.fromRGB(90, 200, 110)
local BAR_COLOR_COMPLETE = Color3.fromRGB(255, 210, 50)

local function QuestCard(props: { questId: string, data: { progress: number, completed: boolean } })
	local questId = props.questId
	local data = props.data
	local config = QUEST.QUEST_CONFIG[questId]

	if not config then
		return nil
	end

	local target = config.target
	local progress = data.progress
	local completed = data.completed

	local progressBinding, progressSpring = ReactRipple.useSpring(0)
	local colorBinding, colorSpring = ReactRipple.useSpring(BAR_COLOR_DEFAULT)

	React.useEffect(function()
		progressSpring:setGoal(progress / target)
	end, { progress })

	React.useEffect(function()
		colorSpring:setGoal(if completed then BAR_COLOR_COMPLETE else BAR_COLOR_DEFAULT)
	end, { completed })

	return e("Frame", {
		Size = UDim2.fromOffset(224, 90),
		BackgroundColor3 = Color3.fromRGB(18, 18, 18),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
	}, {
		Corner = e("UICorner", {
			CornerRadius = UDim.new(0, 12),
		}),
		Padding = e("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
		}),
		Layout = e("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
		Title = e("TextLabel", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Text = if completed then "Quest Complete! ✨" else config.displayName,
			TextColor3 = if completed then Color3.fromRGB(255, 210, 50) else Color3.fromRGB(240, 240, 240),
			Font = Enum.Font.GothamBold,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		ProgressText = e("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			Text = progress .. " / " .. target,
			TextColor3 = Color3.fromRGB(160, 160, 160),
			Font = Enum.Font.Gotham,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		ProgressBarBG = e("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundColor3 = Color3.fromRGB(40, 40, 40),
			BorderSizePixel = 0,
		}, {
			Corner = e("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			Fill = e("Frame", {
				Size = progressBinding:map(function(v)
					return UDim2.new(math.clamp(v, 0, 1), 0, 1, 0)
				end),
				BackgroundColor3 = colorBinding,
				BorderSizePixel = 0,
			}, {
				Corner = e("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
			}),
		}),
	})
end

local function QuestDisplay()
	local quests = ReactCharm.useAtom(questAtom)

	if next(quests) == nil then
		return nil
	end

	local children = {}
	children["Layout"] = e("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.Name,
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
	})
	for questId, data in quests do
		children[questId] = e(QuestCard, { questId = questId, data = data })
	end

	return e("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(224, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, children)
end

return QuestDisplay

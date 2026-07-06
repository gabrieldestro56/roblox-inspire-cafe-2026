local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Quest = require(ReplicatedStorage.Shared.Model.Quest)
local QUEST = require(ReplicatedStorage.Shared.Configs.QUEST)

local QUEST_ID = "ChestCollect"
local QUEST_CONFIG = QUEST.QUEST_CONFIG[QUEST_ID]

local ChestCollectQuest = setmetatable({}, { __index = Quest })
ChestCollectQuest.__index = ChestCollectQuest

function ChestCollectQuest.new(data: Quest.QuestData?): Quest.Quest
	local self = Quest.new(QUEST_ID, QUEST_CONFIG.target, QUEST_CONFIG.reward)
	setmetatable(self, ChestCollectQuest)

	self.triggerEvent = QUEST_CONFIG.triggerEvent

	if data then
		self.progress = data.progress
		self.completed = data.completed
	end

	return self
end

Quest.register(QUEST_ID, ChestCollectQuest.new)

return ChestCollectQuest

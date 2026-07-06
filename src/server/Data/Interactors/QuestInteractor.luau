local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Quest = require(ReplicatedStorage.Shared.Model.Quest)
local QUEST = require(ReplicatedStorage.Shared.Configs.QUEST)

-- Require quest types to register them in the Quest registry
require(ReplicatedStorage.Shared.Model.Quests.ChestCollectQuest)

local QuestRepository = require(ServerScriptService.Server.Data.Repositories.QuestRepository)
local CoinInteractor = require(ServerScriptService.Server.Data.Interactors.CoinInteractor)

type QuestResult = {
	quest: Quest.Quest,
	didComplete: boolean,
}

local QuestInteractor = {}

local function initializeQuest(player: Player, questId: string)
	if QuestRepository.get(player, questId) then
		return
	end
	local quest = Quest.fromData({ questId = questId, progress = 0, completed = false })
	if not quest then
		return
	end
	QuestRepository.set(player, quest)
end

local function isValidQuest(eventType: string, quest: Quest.Quest)
	if not quest then
		return
	end

	if quest:IsComplete() then
		return
	end

	if quest.triggerEvent ~= eventType then
		return
	end

	return true
end

function QuestInteractor.initializePlayer(player: Player)
	for _, questId in QUEST.DEFAULT_QUEST_IDS do
		initializeQuest(player, questId)
	end
end
function QuestInteractor.onGameEvent(player: Player, eventType: string, amount: number?): { QuestResult }
	local allData = QuestRepository.getAll(player)
	local affectedQuests: { QuestResult } = {}

	for _, data in allData do
		local quest = Quest.fromData(data) :: Quest.Quest
		if not isValidQuest(eventType, quest) then
			continue
		end

		quest:increment(amount)
		QuestRepository.set(player, quest)

		local hasBeenCompleted = quest:IsComplete()
		if hasBeenCompleted then
			CoinInteractor.reward(player, quest.reward)
		end

		table.insert(affectedQuests, { quest = quest, didComplete = hasBeenCompleted })
	end

	return affectedQuests
end

function QuestInteractor.resetQuest(player: Player, questId: string): Quest.Quest?
	local quest = Quest.fromData({
		questId = questId,
		progress = 0,
		completed = false,
	})
	if quest then
		QuestRepository.set(player, quest)
	end
	return quest
end

return QuestInteractor

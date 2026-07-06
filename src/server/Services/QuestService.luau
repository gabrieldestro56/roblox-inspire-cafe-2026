local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local QUEST = require(ReplicatedStorage.Shared.Configs.QUEST)
local ChestService = require(script.Parent.ChestService)
local QuestInteractor = require(ServerScriptService.Server.Data.Interactors.QuestInteractor)
local QuestNetwork = require(script.Parent.Parent.Network.QuestNetwork)
local CoinNetwork = require(script.Parent.Parent.Network.CoinNetwork)

local QuestService = {}

local function QuestCompleted(player, result)
	local config = QUEST.QUEST_CONFIG[result.quest.questId]
	if not config or not config.repeatable then
		return
	end
	task.delay(config.resetDelay, function()
		local fresh = QuestInteractor.resetQuest(player, result.quest.questId)
		if not fresh then
			return
		end
		QuestNetwork.replicateQuest(player, fresh:Serialize())
	end)
end

local function onChestClaimed(player: Player, _chestId: number)
	local affectedQuests = QuestInteractor.onGameEvent(player, "ChestCollected")
	for _, quest in affectedQuests do
		QuestNetwork.replicateQuest(player, quest.quest:Serialize())
		if not quest.didComplete then
			continue
		end

		CoinNetwork.replicatePlayer(player)
		QuestCompleted(player, quest)
	end
end

function QuestService.Initialize()
	ChestService.ChestClaimed:Connect(onChestClaimed)
end

return QuestService

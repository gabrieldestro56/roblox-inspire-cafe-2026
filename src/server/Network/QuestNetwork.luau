local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameplayNetwork = require(ReplicatedStorage.Shared.Network.Gameplay)
local QuestRepository = require(ServerScriptService.Server.Data.Repositories.QuestRepository)

local QuestNetwork = {}

function QuestNetwork.replicatePlayer(player: Player)
	for _, questData in QuestRepository.getAll(player) do
		GameplayNetwork.packets.QuestReplicate.sendTo({
			questId = questData.questId,
			progress = questData.progress,
			completed = questData.completed,
		}, player)
	end
end

function QuestNetwork.replicateQuest(player: Player, questData: { questId: string, progress: number, completed: boolean })
	GameplayNetwork.packets.QuestReplicate.sendTo({
		questId = questData.questId,
		progress = questData.progress,
		completed = questData.completed,
	}, player)
end

return QuestNetwork

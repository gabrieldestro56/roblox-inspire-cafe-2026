local ServerScriptService = game:GetService("ServerScriptService")

local DataManager = require(ServerScriptService.Server.Data.DataManager)

local Quest = require(game:GetService("ReplicatedStorage").Shared.Model.Quest)

local QuestRepository = {}

function QuestRepository.getAll(player: Player): { [string]: Quest.QuestData }
	local data = DataManager.GetData(player)
	return if data then data.Quests else {}
end

function QuestRepository.get(player: Player, questId: string): Quest.QuestData?
	local data = DataManager.GetData(player)
	if not data then
		return nil
	end
	return data.Quests[questId]
end

function QuestRepository.set(player: Player, quest: Quest.Quest)
	local data = DataManager.GetData(player)
	if not data then
		return
	end
	data.Quests[quest.questId] = quest:Serialize()
end

return QuestRepository

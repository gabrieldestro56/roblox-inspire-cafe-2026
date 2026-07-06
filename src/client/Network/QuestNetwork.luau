local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameplayNetwork = require(ReplicatedStorage.Shared.Network.Gameplay)
local questAtom = require(ReplicatedStorage.Client.Stores.QuestStore)
local QuestEvents = require(ReplicatedStorage.Client.Events.QuestEvents)

local function UpdateLocalQuestState(data)
	local updated = table.clone(questAtom())
	updated[data.questId] = {
		questId = data.questId,
		progress = data.progress,
		completed = data.completed,
	}
	questAtom(updated)
end

local function HandleClientQuestProgress(data)
	UpdateLocalQuestState(data)
	QuestEvents.QuestUpdated:Fire(data)
end

GameplayNetwork.packets.QuestReplicate.listen(HandleClientQuestProgress)

return {}

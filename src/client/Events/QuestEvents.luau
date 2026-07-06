local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Packages.Signal)

local Quest = require(ReplicatedStorage.Shared.Model.Quest)

return {
	QuestUpdated = Signal.new() :: Signal.Signal<Quest.QuestData>,
}

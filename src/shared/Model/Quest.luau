local Quest = {}
Quest.__index = Quest

export type QuestData = {
	questId: string,
	progress: number,
	completed: boolean,
}

export type Quest = typeof(setmetatable(
	{} :: {
		questId: string,
		progress: number,
		completed: boolean,
		target: number,
		reward: number,
		triggerEvent: string,
	},
	Quest
))

local registry: { [string]: (data: QuestData?) -> Quest } = {}

function Quest.new(questId: string, target: number, reward: number): Quest
	local self = setmetatable({}, Quest)
	self.questId = questId
	self.target = target
	self.reward = reward
	self.progress = 0
	self.completed = false
	self.triggerEvent = ""
	return self
end

function Quest.register(questId: string, constructor: (data: QuestData?) -> Quest)
	registry[questId] = constructor
end

function Quest.fromData(data: QuestData): Quest?
	local constructor = registry[data.questId]
	if not constructor then
		warn("[Quest] No registered constructor for questId:", data.questId)
		return nil
	end
	return constructor(data)
end

function Quest.increment(self: Quest, amount: number?): boolean
	if self.completed then
		return false
	end
	self.progress += (amount or 1)
	if self.progress >= self.target then
		self.completed = true
	end
	return true
end

function Quest.IsComplete(self: Quest): boolean
	return self.completed
end

function Quest.Serialize(self: Quest): QuestData
	return {
		questId = self.questId,
		progress = self.progress,
		completed = self.completed,
	}
end

return Quest

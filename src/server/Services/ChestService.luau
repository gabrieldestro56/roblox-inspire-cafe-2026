local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Chest = require(script.Parent.Parent.Model.Chest)
local GameAssets = require(ReplicatedStorage.Shared.Utils.GameAssets)
local CHEST = require(ReplicatedStorage.Shared.Configs.CHEST)
local Signal = require(ReplicatedStorage.Packages.Signal)

local MAX_CHESTS = CHEST.MAX_CHESTS
local RESPAWN_INTERVAL = CHEST.RESPAWN_INTERVAL

type ActiveEntry = {
	chest: { id: number, isClaimed: boolean },
	attachmentIndex: number,
}

type ChestInstance = typeof(Chest.new())

local registry: { [number]: ChestInstance } = {}
local activeChests: { [number]: ActiveEntry } = {}
local attachments: { Attachment } = {}
local occupiedIndices: { [number]: boolean } = {}

local function getAvailableIndices(): { number }
	local result = {}
	for i in ipairs(attachments) do
		if not occupiedIndices[i] then
			table.insert(result, i)
		end
	end
	return result
end

local function trySpawnChest()
	local available = getAvailableIndices()
	if #available == 0 then
		return
	end

	local idx = available[math.random(#available)]
	local attachment = attachments[idx]

	local chest = Chest.new()
	chest:Spawn(attachment.WorldCFrame)

	registry[chest.id] = chest
	occupiedIndices[idx] = true
	activeChests[chest.id] = { chest = chest, attachmentIndex = idx }
end

local function removeClaimedChests()
	local toRemove = {}
	for id, entry in activeChests do
		if entry.chest.isClaimed then
			occupiedIndices[entry.attachmentIndex] = nil
			table.insert(toRemove, id)
		end
	end
	for _, id in toRemove do
		registry[id] = nil
		activeChests[id] = nil
	end
end

local function countActive(): number
	local count = 0
	for _ in activeChests do
		count += 1
	end
	return count
end

local ChestService = {}
ChestService.ChestClaimed = Signal.new()

function ChestService.getById(id: number): ChestInstance?
	return registry[id]
end

function ChestService.getAll(): { [number]: ChestInstance }
	return registry
end

local function LoadSpawnPoints()
	for _, descendant in GameAssets.CHEST_SPAWN_FOLDER:GetDescendants() do
		if descendant:IsA("Attachment") then
			table.insert(attachments, descendant)
		end
	end
end

local function SpawnInitialChests()
	for _ = 1, math.min(MAX_CHESTS, #attachments) do
		trySpawnChest()
	end
end

local function StartRespawnLoop()
	task.spawn(function()
		while true do
			task.wait(RESPAWN_INTERVAL)
			removeClaimedChests()
			local needed = MAX_CHESTS - countActive()
			for _ = 1, needed do
				trySpawnChest()
			end
		end
	end)
end

function ChestService.Initialize()
	LoadSpawnPoints()

	if #attachments == 0 then
		warn("[ChestService] No Attachment instances found in ChestSpawns folder.")
		return
	end

	SpawnInitialChests()
	StartRespawnLoop()
end

return ChestService

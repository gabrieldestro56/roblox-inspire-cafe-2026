local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameplayNetwork = require(ReplicatedStorage.Shared.Network.Gameplay)
local ChestEvents = require(ReplicatedStorage.Client.Events.ChestEvents)
local ClientChest = require(ReplicatedStorage.Client.Model.ClientChest)

local chestRegistry: { [number]: ClientChest.ClientChest } = {}

GameplayNetwork.packets.ChestSpawned.listen(function(data)
	local chest = ClientChest.new(data.id, data.position)
	chestRegistry[data.id] = chest
	ChestEvents.ChestSpawned:Fire(data)
end)

GameplayNetwork.packets.ChestClaimed.listen(function(data)
	local chest = chestRegistry[data.id]
	if chest then
		chest:Destroy()
		chestRegistry[data.id] = nil
	end
	ChestEvents.ChestClaimed:Fire(data)
end)

return {}

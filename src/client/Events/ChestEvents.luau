local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Packages.Signal)

export type ChestSpawnedPayload = {
	id: number,
	position: CFrame,
}

export type ChestClaimedPayload = {
	id: number,
}

return {
	ChestSpawned = Signal.new() :: Signal.Signal<ChestSpawnedPayload>,
	ChestClaimed = Signal.new() :: Signal.Signal<ChestClaimedPayload>,
}

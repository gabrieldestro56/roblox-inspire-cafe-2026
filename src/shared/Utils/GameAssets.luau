local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ASSETS = ReplicatedStorage:WaitForChild("Assets")

return {
	-- Paths
	CHEST_SPAWN_FOLDER = workspace:WaitForChild("ChestSpawns"),
	CHEST_SPAWNED_FOLDER = workspace:WaitForChild("SpawnedChests"),

	-- Assets
	CHEST = ASSETS:WaitForChild("Chest"),
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameplayNetwork = require(ReplicatedStorage.Shared.Network.Gameplay)
local ChestService = require(script.Parent.Parent.Services.ChestService)
local CoinInteractor = require(script.Parent.Parent.Data.Interactors.CoinInteractor)
local CHEST = require(ReplicatedStorage.Shared.Configs.CHEST)

GameplayNetwork.packets.ClaimRequest.listen(function(data, player)
	local chest = ChestService.getById(data.id)
	if not chest then
		return
	end

	local claimed = chest:Claim(player)
	if claimed then
		local _, newCoins = CoinInteractor.reward(player, CHEST.COINS_REWARD)
		GameplayNetwork.packets.CoinReplicate.sendTo({ coins = newCoins }, player)
		ChestService.ChestClaimed:Fire(player, chest.id)
	end
end)

local function replicateChestsToPlayer(player)
	for _, chest in ChestService.getAll() do
		GameplayNetwork.packets.ChestSpawned.sendTo({
			id = chest.id,
			position = chest.cframe,
		}, player)
	end
end

return {
	replicateChestsToPlayer = replicateChestsToPlayer,
}

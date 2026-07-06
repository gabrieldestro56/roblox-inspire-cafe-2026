local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameplayNetwork = require(ReplicatedStorage.Shared.Network.Gameplay)
local DataManager = require(script.Parent.Parent.Data.DataManager)

local CoinNetwork = {}

function CoinNetwork.replicatePlayer(player: Player)
	local data = DataManager.GetData(player)
	if data then
		GameplayNetwork.packets.CoinReplicate.sendTo({ coins = data.Coins }, player)
	end
end

return CoinNetwork

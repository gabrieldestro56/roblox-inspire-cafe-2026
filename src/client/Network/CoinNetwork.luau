local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameplayNetwork = require(ReplicatedStorage.Shared.Network.Gameplay)
local coinAtom = require(ReplicatedStorage.Client.Stores.CoinStore)

GameplayNetwork.packets.CoinReplicate.listen(function(data)
	coinAtom(data.coins)
end)

return {}

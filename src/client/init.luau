local function RegisterNetworkHandlers()
	require(script.Network.ChestNetwork)
	require(script.Network.CoinNetwork)
	require(script.Network.QuestNetwork)
end

local function Initialize()
	RegisterNetworkHandlers()
end

Initialize()

return {}

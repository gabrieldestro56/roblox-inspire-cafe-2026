local ServerScriptService = game:GetService("ServerScriptService")
local DataManager = require(ServerScriptService.Server.Data.DataManager)

local CoinRepository = {}

function CoinRepository.get(player: Player): number
	local data = DataManager.GetData(player)
	return if data then data.Coins else 0
end

function CoinRepository.set(player: Player, amount: number)
	local data = DataManager.GetData(player)
	if data then
		data.Coins = amount
	end
end

function CoinRepository.add(player: Player, delta: number): number
	local data = DataManager.GetData(player)
	if not data then
		return 0
	end
	data.Coins += delta
	return data.Coins
end

return CoinRepository

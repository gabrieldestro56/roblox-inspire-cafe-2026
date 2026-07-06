local ServerScriptService = game:GetService("ServerScriptService")
local CoinRepository = require(ServerScriptService.Server.Data.Repositories.CoinRepository)

local CoinInteractor = {}

function CoinInteractor.reward(player: Player, amount: number): (boolean, number)
	if amount <= 0 then
		return false, CoinRepository.get(player)
	end
	local newAmount = CoinRepository.add(player, amount)
	return true, newAmount
end

function CoinInteractor.deduct(player: Player, amount: number): (boolean, number)
	if amount <= 0 then
		return false, CoinRepository.get(player)
	end
	local current = CoinRepository.get(player)
	if current < amount then
		return false, current
	end
	local newAmount = CoinRepository.add(player, -amount)
	return true, newAmount
end

return CoinInteractor

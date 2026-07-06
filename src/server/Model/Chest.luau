local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CHEST = require(ReplicatedStorage.Shared.Configs.CHEST)
local Elapsed = require(ReplicatedStorage.Shared.Utils.Elapsed)
local GameplayNetwork = require(ReplicatedStorage.Shared.Network.Gameplay)

local Chest = {}
Chest.__index = Chest

local nextId = 0

type self = {
	id: number,
	position: Vector3,
	cframe: CFrame,

	isClaimed: boolean,
	claimedAt: number,
}

type Chest = typeof(setmetatable({} :: self, Chest))

function Chest.new(): Chest
	local self = setmetatable({} :: self, Chest)

	nextId += 1
	self.id = nextId
	self.isClaimed = false
	self.claimedAt = 0

	return self
end

function Chest.Spawn(self: Chest, position: CFrame)
	self.position = position.Position
	self.cframe = position

	GameplayNetwork.packets.ChestSpawned.sendToAll({
		id = self.id,
		position = position,
	})
end

function Chest.Claim(self: Chest, player: Player): boolean
	if not self:isClaimable() then
		return false
	end

	local character = player.Character
	if not character then
		return false
	end

	local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return false
	end

	if (hrp.Position - self.position).Magnitude > CHEST.CLAIM_DISTANCE then
		return false
	end

	self.isClaimed = true
	self.claimedAt = os.clock()

	GameplayNetwork.packets.ChestClaimed.sendToAll({
		id = self.id,
	})

	return true
end

function Chest.isClaimable(self: Chest)
	return (not self.isClaimed) and Elapsed(self.claimedAt) >= CHEST.CLAIM_COOLDOWN
end

return Chest

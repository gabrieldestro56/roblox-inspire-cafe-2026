local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Janitor = require(ReplicatedStorage.Packages.Janitor)
local GameAssets = require(ReplicatedStorage.Shared.Utils.GameAssets)
local GameplayNetwork = require(ReplicatedStorage.Shared.Network.Gameplay)
local CHEST = require(ReplicatedStorage.Shared.Configs.CHEST)

local SPAWN_DURATION = CHEST.SPAWN_ANIM_DURATION
local DESPAWN_DURATION = CHEST.DESPAWN_ANIM_DURATION
local SPAWN_TURNS = 2
local DESPAWN_TURNS = 1

local ClientChest = {}
ClientChest.__index = ClientChest

type self = {
	id: number,
	Model: Model,
	_Janitor: typeof(Janitor.new()),
	_destroyed: boolean,
	_spawnTween: Tween?,
}

export type ClientChest = typeof(setmetatable({} :: self, ClientChest))

function ClientChest.new(id: number, position: CFrame): ClientChest
	local self = setmetatable({} :: self, ClientChest)

	self.id = id
	self._Janitor = Janitor.new()
	self._destroyed = false
	self._spawnTween = nil

	local model = GameAssets.CHEST:Clone() :: Model
	model:ScaleTo(0.001)
	model:PivotTo(position)
	model.Parent = GameAssets.CHEST_SPAWNED_FOLDER
	self.Model = model

	self._Janitor:Add(model)

	local spawnValue = Instance.new("NumberValue")
	spawnValue.Value = 0
	self._Janitor:Add(spawnValue)

	local spawnTween = TweenService:Create(
		spawnValue,
		TweenInfo.new(SPAWN_DURATION, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Value = 1 }
	)
	self._spawnTween = spawnTween

	self._Janitor:Add(spawnValue.Changed:Connect(function(v)
		if self._destroyed then return end
		model:ScaleTo(math.max(v, 0.001))
		model:PivotTo(position * CFrame.Angles(0, math.pi * 2 * SPAWN_TURNS * math.clamp(v, 0, 1), 0))
	end))

	spawnTween.Completed:Connect(function()
		if self._destroyed then return end
		model:ScaleTo(1)
		model:PivotTo(position)
	end)

	spawnTween:Play()

	local function onTouched(part: BasePart)
		if self._destroyed then return end
		local character = Players.LocalPlayer.Character
		if not character or not part:IsDescendantOf(character) then return end
		GameplayNetwork.packets.ClaimRequest.send({ id = self.id })
	end

	local basePart = model:FindFirstChild("Chest") :: BasePart?
	if basePart then
		self._Janitor:Add(basePart.Touched:Connect(onTouched))
	end

	return self
end

function ClientChest.Destroy(self: ClientChest)
	if self._destroyed then return end
	self._destroyed = true

	local spawnTween = self._spawnTween
	if spawnTween then
		spawnTween:Cancel()
	end

	local model = self.Model
	local startCFrame = model:GetPivot()
	local startScale = model:GetScale()
	local janitor = self._Janitor

	local despawnValue = Instance.new("NumberValue")
	despawnValue.Value = startScale

	local despawnTween = TweenService:Create(
		despawnValue,
		TweenInfo.new(DESPAWN_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Value = 0.001 }
	)

	despawnValue.Changed:Connect(function(v)
		if not model.Parent then return end
		model:ScaleTo(math.max(v, 0.001))
		local progress = if startScale > 0 then (1 - v / startScale) else 1
		model:PivotTo(startCFrame * CFrame.Angles(0, math.pi * 2 * DESPAWN_TURNS * progress, 0))
	end)

	despawnTween.Completed:Connect(function()
		despawnValue:Destroy()
		janitor:Destroy()
	end)

	despawnTween:Play()
end

return ClientChest

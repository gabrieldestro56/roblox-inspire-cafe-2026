local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Schema = require(script.Parent.Settings.Schema)

local DATA_STORE_NAME = "PlayerData"

local PlayerStore = ProfileStore.New(DATA_STORE_NAME, Schema)
local Profiles = {}
local ReleasingProfiles = {}

local DataManager = {}

function DataManager.LoadPlayerData(player)
	local existingProfile = Profiles[player]
	if existingProfile ~= nil then
		return existingProfile
	end

	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		player:Kick("Profile load failed. Please rejoin.")
		return nil
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()

	profile.OnSessionEnd:Connect(function()
		Profiles[player] = nil

		local shouldKick = player.Parent == Players and not ReleasingProfiles[player]
		ReleasingProfiles[player] = nil

		if shouldKick then
			player:Kick("Profile session ended. Please rejoin.")
		end
	end)

	if player.Parent ~= Players then
		ReleasingProfiles[player] = true
		profile:EndSession()
		return nil
	end

	Profiles[player] = profile
	return profile
end

function DataManager.SavePlayerData(player)
	local profile = Profiles[player]
	if profile == nil then
		return false
	end

	ReleasingProfiles[player] = true
	Profiles[player] = nil
	profile:EndSession()

	return true
end

function DataManager.GetProfile(player)
	return Profiles[player]
end

function DataManager.GetData(player)
	local profile = Profiles[player]
	if profile == nil then
		return nil
	end

	return profile.Data
end

return DataManager

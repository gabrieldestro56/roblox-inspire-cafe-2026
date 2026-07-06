local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataManager = require(script.Data.DataManager)
local Observers = require(ReplicatedStorage.Packages.Observers)

local ChestNetwork = require(script.Network.ChestNetwork)
local CoinNetwork = require(script.Network.CoinNetwork)
local QuestNetwork = require(script.Network.QuestNetwork)
local QuestInteractor = require(script.Data.Interactors.QuestInteractor)

local function PlayerRemoving(player)
	DataManager.SavePlayerData(player)
end

local function PlayerAdded(player)
	DataManager.LoadPlayerData(player)
	QuestInteractor.initializePlayer(player)
	CoinNetwork.replicatePlayer(player)
	ChestNetwork.replicateChestsToPlayer(player)
	QuestNetwork.replicatePlayer(player)

	return function()
		PlayerRemoving(player)
	end
end

local function InitializeServices()
	require(script.Services.ChestService).Initialize()
	require(script.Services.QuestService).Initialize()
end

local function ObservePlayers()
	Observers.observePlayer(PlayerAdded)
end

local function Initialize()
	InitializeServices()
	ObservePlayers()
end

Initialize()

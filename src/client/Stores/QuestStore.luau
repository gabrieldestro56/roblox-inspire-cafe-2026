local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Quest = require(ReplicatedStorage.Shared.Model.Quest)

export type QuestAtom = { [string]: Quest.QuestData }

return Charm.atom({} :: QuestAtom)

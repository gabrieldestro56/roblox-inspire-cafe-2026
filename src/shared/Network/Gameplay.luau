local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ByteNet = require(ReplicatedStorage.Packages.BytenetMax)

return ByteNet.defineNamespace("Gameplay", function()
	return {
		packets = {
			ChestSpawned = ByteNet.definePacket({
				value = ByteNet.struct({
					id = ByteNet.uint32,
					position = ByteNet.cframe,
				}),
				reliabilityType = "reliable",
			}),
			ChestClaimed = ByteNet.definePacket({
				value = ByteNet.struct({
					id = ByteNet.uint32,
				}),
				reliabilityType = "reliable",
			}),
			ClaimRequest = ByteNet.definePacket({
				value = ByteNet.struct({
					id = ByteNet.uint32,
				}),
				reliabilityType = "reliable",
			}),
			CoinReplicate = ByteNet.definePacket({
				value = ByteNet.struct({
					coins = ByteNet.uint32,
				}),
				reliabilityType = "reliable",
			}),
			QuestReplicate = ByteNet.definePacket({
				value = ByteNet.struct({
					questId = ByteNet.string,
					progress = ByteNet.uint32,
					completed = ByteNet.bool,
				}),
				reliabilityType = "reliable",
			}),
		},
	}
end)

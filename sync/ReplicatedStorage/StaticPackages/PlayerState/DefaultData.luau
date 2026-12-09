return {
	Coins = 0,

	Settings = {
		MuteSounds = false,
		MuteMusic = false,
	},

	-- Non-persistent data. Does not save on leave.
	session = {
		isReady = false,
	},

	ProcessedReceipts = {},

	-- Server-only data. Saves normally, but never replicates to clients.
	Server = {},

	-- Data displayed on the leaderboard
	leaderstats = {
		["Coins"] = "Coins",
	},
}

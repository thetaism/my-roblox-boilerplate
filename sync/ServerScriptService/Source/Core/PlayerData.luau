--!strict

--[[
████████╗██╗  ██╗███████╗████████╗ █████╗       ██╗██████╗
╚══██╔══╝██║  ██║██╔════╝╚══██╔══╝██╔══██╗     ██╔╝╚════██╗
   ██║   ███████║█████╗     ██║   ███████║    ██╔╝  █████╔╝
   ██║   ██╔══██║██╔══╝     ██║   ██╔══██║    ╚██╗  ╚═══██╗
   ██║   ██║  ██║███████╗   ██║   ██║  ██║     ╚██╗██████╔╝
   ╚═╝   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝      ╚═╝╚═════╝
]]

const Signal = require("@game/ReplicatedStorage/StaticPackages/Signal")
const PlayerStateServer = require("@game/ReplicatedStorage/StaticPackages/PlayerState/PlayerStateServer")
const Functions = require("@game/ReplicatedStorage/Common/Functions")

const PlayerData = {}

PlayerData.PlayerReady = Signal.new() :: Signal.Signal<Player>

const function onPlayerAdded(player: Player): ()
	const success = PlayerStateServer.Init(player)

	if success then
		Functions.StudioPrint(`[PlayerStateServer] Initialized data for {player.Name}`)
		PlayerStateServer.SetPath(player, "session.isReady", true)
		PlayerData.PlayerReady:Fire(player)
	else
		warn(`[PlayerStateServer] Failed to initialize data for {player.Name}`)
	end
end

const function onCharacterAdded(_character: Model, _player: Player): ()
	-- Dispatch character-bound server setup here
end

function PlayerData.Setup(): ()
	Functions.BindPlayer(onPlayerAdded)
	Functions.BindCharacter(onCharacterAdded)
end

return PlayerData

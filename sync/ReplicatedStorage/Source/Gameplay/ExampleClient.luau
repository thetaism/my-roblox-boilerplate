--!strict

--[[
████████╗██╗  ██╗███████╗████████╗ █████╗       ██╗██████╗
╚══██╔══╝██║  ██║██╔════╝╚══██╔══╝██╔══██╗     ██╔╝╚════██╗
   ██║   ███████║█████╗     ██║   ███████║    ██╔╝  █████╔╝
   ██║   ██╔══██║██╔══╝     ██║   ██╔══██║    ╚██╗  ╚═══██╗
   ██║   ██║  ██║███████╗   ██║   ██║  ██║     ╚██╗██████╔╝
   ╚═╝   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝      ╚═╝╚═════╝
]]

const Players = game:GetService("Players")

const Trove = require("@game/ReplicatedStorage/Packages/Trove")
const Functions = require("@game/ReplicatedStorage/Common/Functions")
const PlayerStateClient = require("@game/ReplicatedStorage/StaticPackages/PlayerState/PlayerStateClient")

const localPlayer = Players.LocalPlayer :: Player
const characterTrove = Trove.new()

const ExampleClient = {}

const function onCoinsChanged(newCoins: number): ()
	-- React to replicated state changes
	local _ = newCoins
end

const function onCharacterAdded(character: Model): ()
	characterTrove:Clean()

	const humanoid = character:WaitForChild("Humanoid") :: Humanoid
	if not Functions.IsCharacterAlive(character) then
		return
	end

	-- Add character-bound connections and tweens to characterTrove
	characterTrove:Connect(humanoid.Died, function()
		characterTrove:Clean()
	end)
end

function ExampleClient.Setup(): ()
	if localPlayer.Character then
		onCharacterAdded(localPlayer.Character)
	end
	localPlayer.CharacterAdded:Connect(onCharacterAdded)
end

function ExampleClient.Start(): ()
	const initialCoins = PlayerStateClient.Get("Coins")
	if typeof(initialCoins) == "number" then
		onCoinsChanged(initialCoins)
	end

	PlayerStateClient.OnChanged("Coins", onCoinsChanged)
end

return ExampleClient

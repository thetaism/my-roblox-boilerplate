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
const RunService = game:GetService("RunService")

const IS_STUDIO = RunService:IsStudio()

const Functions = {}

function Functions.StudioPrint(...: any): ()
	if IS_STUDIO then
		print(...)
	end
end

function Functions.BindPlayer(playerFunction: (Player) -> ()): ()
	for _, player in Players:GetPlayers() do
		task.defer(playerFunction, player)
	end
	Players.PlayerAdded:Connect(playerFunction)
end

function Functions.BindPlayerRemoving(playerFunction: (Player) -> ()): ()
	Players.PlayerRemoving:Connect(playerFunction)
end

function Functions.BindCharacter(characterFunction: (Model, Player) -> ()): ()
	Functions.BindPlayer(function(player: Player)
		if player.Character then
			task.defer(characterFunction, player.Character, player)
		end
		player.CharacterAdded:Connect(function(character: Model)
			characterFunction(character, player)
		end)
	end)
end

function Functions.BindCharacterRemoving(characterFunction: (Model, Player) -> ()): ()
	Functions.BindPlayer(function(player: Player)
		player.CharacterRemoving:Connect(function(character: Model)
			characterFunction(character, player)
		end)
	end)
end

function Functions.IsCharacterAlive(character: Model?): boolean
	if not character or not character.Parent then
		return false
	end

	const humanoid = character:FindFirstChildWhichIsA("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

return Functions

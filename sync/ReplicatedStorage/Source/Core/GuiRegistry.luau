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

export type GuiRegistryImpl = {
	Setup: () -> (),
	PlayerGui: PlayerGui,
	MainGui: ScreenGui?,
}

const localPlayer = Players.LocalPlayer :: Player

const GuiRegistry = {} :: GuiRegistryImpl

function GuiRegistry.Setup(): ()
	const self: GuiRegistryImpl = GuiRegistry
	self.PlayerGui = localPlayer:WaitForChild("PlayerGui") :: PlayerGui
	self.MainGui = self.PlayerGui:FindFirstChild("Main") :: ScreenGui?
end

return GuiRegistry

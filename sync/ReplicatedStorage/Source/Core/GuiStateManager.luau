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

const GuiStateManager = {}

GuiStateManager.ActiveMenuChanged = Signal.new() :: Signal.Signal<string?>

local activeMenu: string? = nil

function GuiStateManager.GetActiveMenu(): string?
	return activeMenu
end

function GuiStateManager.SetActiveMenu(menuName: string?): ()
	if activeMenu == menuName then
		return
	end

	activeMenu = menuName
	GuiStateManager.ActiveMenuChanged:Fire(activeMenu)
end

function GuiStateManager.Start(): ()
	-- Bind menu open/close transitions here
end

return GuiStateManager

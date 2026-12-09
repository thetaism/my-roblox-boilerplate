--!strict

--[[
████████╗██╗  ██╗███████╗████████╗ █████╗       ██╗██████╗
╚══██╔══╝██║  ██║██╔════╝╚══██╔══╝██╔══██╗     ██╔╝╚════██╗
   ██║   ███████║█████╗     ██║   ███████║    ██╔╝  █████╔╝
   ██║   ██╔══██║██╔══╝     ██║   ██╔══██║    ╚██╗  ╚═══██╗
   ██║   ██║  ██║███████╗   ██║   ██║  ██║     ╚██╗██████╔╝
   ╚═╝   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝      ╚═╝╚═════╝
]]

const Constants = require("@game/ReplicatedStorage/Common/Constants")
const PlayerStateServer = require("@game/ReplicatedStorage/StaticPackages/PlayerState/PlayerStateServer")
const Remotes = require("@game/ServerStorage/Common/Remotes")

const PurchaseReceipt = require("@game/ServerScriptService/Source/Core/PurchaseReceipt")

const ExampleServer = {}

const function onExampleAction(player: Player, payload: string): ()
	if typeof(payload) ~= "string" or #payload == 0 then
		return
	end

	-- Atomic check -> mutate with zero yields in between
	const coins = PlayerStateServer.Get(player, "Coins") or 0
	if coins < 0 then
		return
	end

	PlayerStateServer.Increment(player, "Coins", 1)
end

function ExampleServer.Setup(): ()
	-- Independent initialization only
end

function ExampleServer.Start(): ()
	Remotes.ExampleAction.OnServerEvent:Connect(onExampleAction)

	PurchaseReceipt.RegisterHandler(
		Constants.Monetization.Products.ExampleProduct,
		function(_receiptInfo: any, player: Player): boolean
			PlayerStateServer.Increment(player, "Coins", 100)
			return true
		end
	)
end

return ExampleServer

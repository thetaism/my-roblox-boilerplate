--!strict

--[[
████████╗██╗  ██╗███████╗████████╗ █████╗       ██╗██████╗
╚══██╔══╝██║  ██║██╔════╝╚══██╔══╝██╔══██╗     ██╔╝╚════██╗
   ██║   ███████║█████╗     ██║   ███████║    ██╔╝  █████╔╝
   ██║   ██╔══██║██╔══╝     ██║   ██╔══██║    ╚██╗  ╚═══██╗
   ██║   ██║  ██║███████╗   ██║   ██║  ██║     ╚██╗██████╔╝
   ╚═╝   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝      ╚═╝╚═════╝
]]

const MarketplaceService = game:GetService("MarketplaceService")
const Players = game:GetService("Players")

const PlayerStateServer = require("@game/ReplicatedStorage/StaticPackages/PlayerState/PlayerStateServer")
const Remotes = require("@game/ServerStorage/Common/Remotes")

export type ReceiptHandler = (receiptInfo: any, player: Player) -> boolean

const PurchaseReceipt = {}

const processedReceipts: { [string]: boolean } = {}
const processingReceipts: { [string]: boolean } = {}
const handlers: { [number]: ReceiptHandler } = {}

const function hasProcessedReceipt(player: Player, receiptId: string): boolean
	const processed = PlayerStateServer.Get(player, "ProcessedReceipts")
	if typeof(processed) == "table" and processed[receiptId] then
		processedReceipts[receiptId] = true
		return true
	end

	return false
end

function PurchaseReceipt.RegisterHandler(productId: number, handler: ReceiptHandler): ()
	handlers[productId] = handler
end

function PurchaseReceipt.Setup(): ()
	MarketplaceService.ProcessReceipt = function(receiptInfo: any): Enum.ProductPurchaseDecision
		const receiptId = tostring(receiptInfo.PurchaseId or `{receiptInfo.PlayerId}:{receiptInfo.ProductId}`)

		if processedReceipts[receiptId] then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end

		const player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
		if not player then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		if hasProcessedReceipt(player, receiptId) then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end

		if processingReceipts[receiptId] then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		processingReceipts[receiptId] = true

		const handler = handlers[receiptInfo.ProductId]
		if not handler then
			processingReceipts[receiptId] = nil
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		const success, result = pcall(handler, receiptInfo, player)
		processingReceipts[receiptId] = nil

		if not success then
			warn(`[PurchaseReceipt] Handler error for product {receiptInfo.ProductId}: {tostring(result)}`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		if result == true then
			const existing = PlayerStateServer.Get(player, "ProcessedReceipts")
			const processed = if typeof(existing) == "table" then table.clone(existing) else {}
			processed[receiptId] = true
			PlayerStateServer.Set(player, "ProcessedReceipts", processed)

			processedReceipts[receiptId] = true

			Remotes.Notification:FireClient(player, "Purchase success!", "Green", 5)
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end

		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
end

return PurchaseReceipt

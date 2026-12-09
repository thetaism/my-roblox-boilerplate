--!strict

--[[
████████╗██╗  ██╗███████╗████████╗ █████╗       ██╗██████╗
╚══██╔══╝██║  ██║██╔════╝╚══██╔══╝██╔══██╗     ██╔╝╚════██╗
   ██║   ███████║█████╗     ██║   ███████║    ██╔╝  █████╔╝
   ██║   ██╔══██║██╔══╝     ██║   ██╔══██║    ╚██╗  ╚═══██╗
   ██║   ██║  ██║███████╗   ██║   ██║  ██║     ╚██╗██████╔╝
   ╚═╝   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝      ╚═╝╚═════╝
]]

const QuickNet = require("@game/ReplicatedStorage/StaticPackages/QuickNet")

type NetworkEvent<A... = ()> = QuickNet.NetworkEvent<A...>
const Data = QuickNet.Data

const Remotes = {
	ExampleAction = QuickNet:register("ExampleAction", Data.String) :: NetworkEvent<string>,
	Notification = QuickNet:register("Notification", Data.String, Data.String, Data.NumberF16) :: NetworkEvent<
		string,
		string,
		number
	>,
}

return Remotes

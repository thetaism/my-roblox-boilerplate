--!strict

--[[
████████╗██╗  ██╗███████╗████████╗ █████╗       ██╗██████╗
╚══██╔══╝██║  ██║██╔════╝╚══██╔══╝██╔══██╗     ██╔╝╚════██╗
   ██║   ███████║█████╗     ██║   ███████║    ██╔╝  █████╔╝
   ██║   ██╔══██║██╔══╝     ██║   ██╔══██║    ╚██╗  ╚═══██╗
   ██║   ██║  ██║███████╗   ██║   ██║  ██║     ╚██╗██████╔╝
   ╚═╝   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝      ╚═╝╚═════╝
]]

export type ConstantsImpl = {
	Visuals: {
		ButtonTweenInfo: TweenInfo,
		MenuTweenInfo: TweenInfo,
	},
	Monetization: {
		Products: { [string]: number },
		Passes: { [string]: number },
	},
}

const Constants: ConstantsImpl = {
	Visuals = {
		ButtonTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
		MenuTweenInfo = TweenInfo.new(0.75, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
	},
	Monetization = {
		Products = {
			ExampleProduct = 0,
		},
		Passes = {
			ExamplePass = 0,
		},
	},
}

return Constants

--!strict

--[[
████████╗██╗  ██╗███████╗████████╗ █████╗       ██╗██████╗
╚══██╔══╝██║  ██║██╔════╝╚══██╔══╝██╔══██╗     ██╔╝╚════██╗
   ██║   ███████║█████╗     ██║   ███████║    ██╔╝  █████╔╝
   ██║   ██╔══██║██╔══╝     ██║   ██╔══██║    ╚██╗  ╚═══██╗
   ██║   ██║  ██║███████╗   ██║   ██║  ██║     ╚██╗██████╔╝
   ╚═╝   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝      ╚═╝╚═════╝
]]

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")
const ServerScriptService = game:GetService("ServerScriptService")

const Promise = require("@game/ReplicatedStorage/StaticPackages/LeanPromise")
const Signal = require("@game/ReplicatedStorage/StaticPackages/Signal")

const config = {
	ATTEMPT_LIMIT = 3,
	RETRY_DELAY = 1,
	Debug = false,
}

type Promise<T> = Promise.Promise<T>

type ModuleEntry = {
	name: string,
	module: { [any]: any },
	priority: number,
}

const isServer = RunService:IsServer()
const rootDirectory = if isServer then ServerScriptService else ReplicatedStorage
const moduleDirectory = if isServer
	then (rootDirectory :: ServerScriptService):WaitForChild("Source") :: Folder
	else (rootDirectory :: ReplicatedStorage):WaitForChild("Source") :: Folder

const ModuleLoader = {}

ModuleLoader.GameReadySignal = Signal.new() :: Signal.Signal<>

local function log(message: string, isWarning: "warn"?): ()
	const prefix = `{script.Name}`
	const source, line, funcName = debug.info(2, "sln")
	const formattedSource = `{string.match(source, "@(.*)") or source}`
	const logHeader = `{prefix} [{funcName or formattedSource}:{line}]`

	if isWarning == "warn" then
		warn(`{logHeader} {message}`)
	elseif config.Debug then
		print(`{logHeader} {message}`)
	end
end

local function retryWithPromise(methodName: string, methodFunc: () -> (), attempts: number): Promise<any>
	return Promise.new(function(resolve, reject)
		local function executeAttempt(remainingAttempts: number)
			if remainingAttempts <= 0 then
				return reject(`Max retry attempts reached for {methodName}.`)
			end

			const success, result = pcall(methodFunc)

			if success then
				resolve(result)
				return
			end

			if remainingAttempts > 1 then
				log(`{methodName} lifecycle failed. Retrying in {config.RETRY_DELAY}s...\nError: {tostring(result)}`, "warn")
				Promise.delay(config.RETRY_DELAY):andThen(function()
					executeAttempt(remainingAttempts - 1)
				end)
			else
				reject(`Max retry attempts reached for {methodName}. Final Error: {tostring(result)}`)
			end
		end

		executeAttempt(attempts)
	end)
end

local function getModulePriority(moduleScript: ModuleScript, module: { [any]: any }): number
	if typeof(module.Priority) == "number" then
		return module.Priority
	end

	-- Core modules initialize before feature modules by default
	if moduleScript.Parent and moduleScript.Parent.Name == "Core" then
		return 100
	end

	return 0
end

local function runPhaseByPriority(entries: { ModuleEntry }, phaseName: "Setup" | "Start"): Promise<any>
	const tiers: { [number]: { ModuleEntry } } = {}
	const sortedPriorities: { number } = {}

	for _, entry in entries do
		if typeof(entry.module[phaseName]) ~= "function" then
			continue
		end

		if not tiers[entry.priority] then
			tiers[entry.priority] = {}
			table.insert(sortedPriorities, entry.priority)
		end

		table.insert(tiers[entry.priority], entry)
	end

	-- Run highest priority tiers first, awaiting each tier before starting the next
	table.sort(sortedPriorities, function(a, b)
		return a > b
	end)

	local chain: Promise<any> = Promise.resolve()

	for _, priority in sortedPriorities do
		const tierEntries = tiers[priority]
		chain = chain:andThen(function()
			const promises: { Promise<any> } = {}
			for _, entry in tierEntries do
				const fn = entry.module[phaseName] :: () -> ()
				table.insert(promises, retryWithPromise(`{entry.name}:{phaseName}`, fn, config.ATTEMPT_LIMIT))
			end
			return Promise.all(promises)
		end)
	end

	return chain
end

function ModuleLoader.Init(): ()
	log("Bootstrapping framework...")

	const discoveredEntries: { ModuleEntry } = {}

	for _, moduleScript in moduleDirectory:GetDescendants() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end
		if moduleScript.Name == script.Name then
			continue
		end

		const success, module = pcall(require, moduleScript)

		if not success then
			log(`Failed to require '{moduleScript.Name}': {tostring(module)}`, "warn")
			continue
		end

		if typeof(module) == "table" then
			table.insert(discoveredEntries, {
				name = moduleScript.Name,
				module = module,
				priority = getModulePriority(moduleScript, module),
			})
		end
	end

	runPhaseByPriority(discoveredEntries, "Setup")
		:andThen(function()
			log("Setup phase complete. Proceeding to Start phase.")
			return runPhaseByPriority(discoveredEntries, "Start")
		end)
		:andThen(function()
			log("All modules have been loaded and started.")
			ModuleLoader.GameReadySignal:Fire()
		end)
		:catch(function(err)
			log(`Critical framework boot failure: {tostring(err)}`, "warn")
		end)
end

return ModuleLoader

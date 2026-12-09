# AGENTS.md

## Roblox Skills & Verification

Before changing, fixing, reviewing, or planning anything in this Roblox project:

1. Load every `roblox-*` skill that matches the task (installed globally from `TabooHarmony/roblox-brain` in `~/.agents/skills/` / `~/.gemini/config/skills/`, or locally in `.agents/skills/` — for example `roblox-luau`, `roblox-architecture`, `roblox-ui`, `roblox-data`, `roblox-networking`, `roblox-studio-mcp`). If the `roblox-*` skills are missing, install them globally with `npx skills add TabooHarmony/roblox-brain -g -y` (never commit `.agents/skills/` or `skills-lock.json`).
2. Read the entire `SKILL.md` before taking action. Prefer the skills and official Roblox documentation over memory for Roblox APIs, and note which skills you loaded.
3. Verify changes in Roblox Studio via the `roblox_studio` MCP server (inspecting the tree, reading scripts, and running playtests when appropriate). Prefer editing Studio scripts via `roblox_studio` MCP tools (`multi_edit`) when connected to Studio so Studio and `sync/` stay consistent.

## Project Layout & Tooling

- **Bootstrapping:** `ServerScriptService/ServerStart.server.luau` and `StarterPlayer/StarterPlayerScripts/ClientStart.client.luau` both invoke `ReplicatedStorage/ModuleLoader.luau` (`Setup()` -> `Start()` via `LeanPromise` with 3 retries and `GameReadySignal`).
- **Server (`ServerScriptService/Source/`):**
  - `Core/PlayerData.luau`: Initializes `PlayerStateServer` and dispatches player/character lifecycle hooks.
  - `Core/PurchaseReceipt.luau`: `MarketplaceService.ProcessReceipt` registry (`RegisterHandler`) persisting receipts in `ProcessedReceipts`.
  - Feature modules organized in domain subfolders (e.g., `Gameplay/`, `Progression/`).
- **Client (`ReplicatedStorage/Source/`):**
  - `Core/GuiRegistry.luau` & `Core/GuiStateManager.luau`: Centralized UI references and menu state transitions.
  - Feature modules organized in domain subfolders (e.g., `Gameplay/`, `UI/`).
- **Shared & Networking:** `ReplicatedStorage/Common/` (`Constants`, `Functions`, `Types`), `ServerStorage/Common/Remotes.luau` (`QuickNet`), `StaticPackages/` (`PlayerState`, `QuickNet`), and `Packages/` (`pesde.toml`).
- **Sync & Linting:** Synced to `sync/` and `sourcemap.json` via Rojo (`pesde.toml` `scripts_rojo` / Lune). Keep all code clean against `selene.toml` (`std = "roblox"`).

## Single-Script Lifecycle & Scaling

1. **`Module.Setup(): ()`**: Synchronous, independent initialization (bind hooks, cache UI in `GuiRegistry`). Never call another module's `Setup()` from inside your own.
2. **`Module.Start(): ()`**: Connect `QuickNet` remotes, subscribe to `PlayerState` changes, register `PurchaseReceipt` handlers, and run cross-module logic.
3. **Priority & `Start()` ordering:** `ModuleLoader` runs `Setup()` and `Start()` in descending `Module.Priority` tiers (default `100` for `Source/Core/` modules, `0` for feature modules), awaiting each tier before starting the next. Set `Module.Priority` or wait on a readiness `Signal` (e.g., `PlayerData.PlayerReady`) when a specific order is needed.

## Luau Style & Formatting

- **Strict mode:** Start every module with `--!strict`.
- **Watermark:** Place the project watermark block after `--!strict` (separated by a blank line) at the top of every first-party `.luau` script and module (`ServerStart.server.luau`, `ClientStart.client.luau`, `ModuleLoader.luau`, `Common/`, `Source/`, `Remotes.luau`). Never add it to third-party/vendored packages (`StaticPackages/`, `Packages/`) or non-Luau files:

```luau
--[[
████████╗██╗  ██╗███████╗████████╗ █████╗       ██╗██████╗
╚══██╔══╝██║  ██║██╔════╝╚══██╔══╝██╔══██╗     ██╔╝╚════██╗
   ██║   ███████║█████╗     ██║   ███████║    ██╔╝  █████╔╝
   ██║   ██╔══██║██╔══╝     ██║   ██╔══██║    ╚██╗  ╚═══██╗
   ██║   ██║  ██║███████╗   ██║   ██║  ██║     ╚██╗██████╔╝
   ╚═╝   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝      ╚═╝╚═════╝
]]
```
- **Immutability:** Use `const` for all non-reassigned bindings (services, requires, constants, `const function` helpers, and single-assignment locals). Reserve `local` strictly for mutable variables.
- **Require-by-string:** Always use strictly top-down string requires starting from `@game/...` (e.g., `require("@game/ReplicatedStorage/Common/Constants")`, `require("@game/ServerScriptService/Source/Core/PurchaseReceipt")`). Never use dot-notation (`require(script.Parent...)`) or relative (`./`, `../`) requires.
- **Singleton vs. class:** Name singleton modules directly after their domain or feature without `"Manager"`, `"Service"`, or `"Controller"` suffixes (e.g., `PlayerData`, `PurchaseReceipt`, `HUD`, `ExampleServer`), using dot-notation (`Module.Method(player, ...)`). Extract a `.new(...)` class with `:Destroy()` for multi-instance entities.
- **Type annotations & Naming:** Explicitly annotate parameters, return types, and instance casts (`:: BasePart`). Use `PascalCase` for modules/exports/remotes, `camelCase` for locals/helpers, `SCREAMING_SNAKE_CASE` for constants, tabs for indentation, and early guard clauses.

## Patterns & Boundaries

- **State:** Read and mutate replicated data through `PlayerStateServer` / `PlayerStateClient`. Store persistent data at the root (`ProcessedReceipts`, `Coins`) and ephemeral runtime state under `session.*`. Always handle initial `nil` state on the client and drive updates via `OnChanged`.
- **Atomicity:** Keep check-then-mutate currency/purchase logic synchronous with zero yields in between, and re-validate player/character existence after any yield.
- **Cleanup:** Use `Trove` (or `Janitor`) for character-bound connections and tweens, cleaning up on `Died` or `CharacterAdded`.

# Roblox Boilerplate

This is my personal Roblox Luau project template, extracted and refined from my previous commission codebases. It uses a single-script `ModuleLoader` (`Setup()` → `Start()`) architecture with `--!strict` typing, `const` bindings, and top-down `@game/...` string requires.

## Notable Features & Where to Look

- **`sync/ReplicatedStorage/ModuleLoader.luau`** — Priority-tiered, `LeanPromise`-gated `Setup()` and `Start()` bootstrapper (`Source/Core/` defaults to priority `100`, feature modules to `0`).
- **`sync/ServerScriptService/Source/Core/`** — `PlayerData.luau` (initializes `PlayerStateServer` + `PlayerReady` signal) and `PurchaseReceipt.luau` (`ProcessReceipt` registry with persistent `ProcessedReceipts`).
- **`sync/ReplicatedStorage/Source/Core/`** — `GuiRegistry.luau` (centralized UI references) and `GuiStateManager.luau` (menu state transitions).
- **`sync/ReplicatedStorage/StaticPackages/PlayerState/`** — Edit `DefaultData.luau` for your save schema and `PlayerStateConfig.luau` for `DataStore` scope (`"Testing"` → `"Production"`) and `Leaderboard.TrackedStats`.
- **`sync/ServerStorage/Common/Remotes.luau` & `sync/ReplicatedStorage/Common/`** — Typed `QuickNet` remotes, shared `Constants` (product/pass IDs), `Functions`, and `Types`.
- **`sync/ServerScriptService/Source/Gameplay/` & `sync/ReplicatedStorage/Source/Gameplay/`** — `ExampleServer.luau` and `ExampleClient.luau` showing atomic remote checks, `PurchaseReceipt.RegisterHandler`, and `Trove` character cleanup.
- **`AGENTS.md`** — Full conventions and architecture rules for AI-assisted development.

## Setup & Notes

1. Generate `sourcemap.json` via Azul/Rojo first — Luau LSP will show `Unknown require: .../@game/...` errors until a `sourcemap.json` exists.
2. Run `pesde install` to populate `Packages/` (`Signal`, `Trove`, Rojo scripts) — `ExampleClient.luau` depends on `Packages/Trove`.
3. Update `pesde.toml` (`name`), `Constants.luau` (placeholder `0` product/pass IDs), `DefaultData.luau`, and `GuiRegistry.luau` (`Main` `ScreenGui`).
4. `PlayerStateConfig.luau` defaults to `Scope = "Production"` and `TrackedStats = { "Coins" }` — adjust if you want a mock test scope.
5. Replace or remove `ExampleServer.luau` and `ExampleClient.luau` before shipping.
6. *(Optional, for AI agents)* Install `roblox-brain` globally so skills stay out of git and stay up to date via `npx skills update -g`: `npx skills add TabooHarmony/roblox-brain -g -y`.

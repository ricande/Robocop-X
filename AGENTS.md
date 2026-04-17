# AGENTS.md — Robocop X (LÖVE2D)

**Repository language is English** (docs, comments, UI strings). The maintainer may chat in Swedish; keep the repo itself in English. Update this file when architecture changes so the next agent does not have to guess.

## Discovery (read this first)

| Signal | Value |
|--------|--------|
| **GitHub** | https://github.com/ricande/Robocop-X |
| **Repo name** | `Robocop-X` (hyphen) |
| **LÖVE identity** | `robocop_x` (`conf.lua`) |
| **Stack** | Lua, LÖVE2D 11.4 (`conf.lua` `t.version`) |
| **Typical folder name** | `Robocop X (Lua Love)` — contains **parentheses** |
| **Search terms** | `Robocop-X`, `robocop_x`, `love2d`, `industrial tileset`, `sheet_animator`, `src/core/config.lua` |

**Quick entry:** `main.lua` → `require("core.game")` → `src/core/game.lua`. Gameplay & assets: `src/core/config.lua`. Physics: `src/core/constants.lua`.

## Run

```powershell
Set-Location -LiteralPath "path\to\Robocop X (Lua Love)"
love .
```

`love.filesystem.setRequirePath` points at `src/?.lua` (see `main.lua`).

## Architecture (short)

- **`Game`**: holds `config`, `assets`, `input`, `entities`, `map`, `collision`, `timer`, `camera`, `states`, HUD, debug.
- **State stack** (`src/core/state.lua`): `push` / `pop` / `switch`; **every state on the stack is drawn** (pause on top of gameplay).
- **`config.lua`**: input, asset paths, sprite grids, tile placeholders, parallax, animation defs, play level, HUD/debug flags.
- **`constants.lua`**: `TILE_SIZE`, gravity, movement speeds — shared by simulation.
- **Entities needing config:** `Player`, `RobotEnemy`, `Bullet` require `opts.config` (otherwise `error`).
- **`AssetManager.new(config)`** + `loadIndustrialPack()` — no hard-coded asset paths outside config.
- **Entity types:** register in `src/entities/registry.lua`, spawn with `EntityRegistry.spawn(game, "robot", opts)`.
- **Animation:** `src/animation/sheet_animator.lua` + `config.animation`; `systems/animation_system.lua` updates `entity.spriteAnimator`.
- **Input:** `InputManager:endFrame()` must run **last** in `Game:update` so `wasPressed` matches the same frame as `love.keypressed`.
- **Map:** `map_manager:loadTiledMap` is a **stub** for future Tiled/LDtk.
- **Level editor:** `Play` holds `levelData`; **F1** toggles `EditorManager` (`src/editor/*`). Serialization: `editor/map_serializer.lua`. Apply to world: `levels/level_loader.lua`. See `docs/level_editor.md`.

## Where to change what

| Goal | File |
|------|------|
| Keys, level size, spawn, parallax, debug, assets, animation rate | `src/core/config.lua` |
| Gravity, speeds, `TILE_SIZE` | `src/core/constants.lua` |
| New enemy | `src/entities/<name>.lua` + `registry.lua` + spawn from `states/play.lua` |
| New sheet animation | `config.animation` + `config.assets.spriteGrids` + optionally `sheet_animator.lua` |
| Tilemap import | `src/managers/map_manager.lua` (`loadTiledMap`) |
| LÖVE callbacks | `main.lua` → `src/core/game.lua` |

## Easy-to-miss behaviour

- **`Boot`:** `enter` immediately switches to **menu** — heavy init is in `Game:load` (`loadIndustrialPack`).
- **`movement_system`:** player sets `vx` from input; ground friction there is mainly for future props.
- **Runtime assets:** use `assets/graphics/industrial/`; the zip under `assets/graphics/` is not required to run the game.

## Assets / licence

Industrial tileset pack (free). Attribution: `assets/graphics/industrial/CREDITS.txt`.

## Maintainer preferences (Cursor / agent)

- Run terminal commands when possible; do not only suggest commands without verifying.
- Code citations for the user: `` ```startLine:endLine:path``` `` with the opening fence on its own line.
- Keep changes focused; avoid drive-by refactors.
- PowerShell: use `-LiteralPath` for paths that contain parentheses.

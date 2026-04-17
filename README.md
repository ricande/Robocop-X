# Robocop X

A **2D action platformer** in **Lua** using **[LÖVE2D](https://love2d.org/)** (tested with `t.version = "11.4"` in `conf.lua`). It uses a free **industrial / sci-fi tileset** and a **modular** codebase: `require`-based modules, clear separation between `update` and `draw`, and minimal global state beyond LÖVE itself.

**For AI assistants / Cursor:** project memory and orientation live in **[`AGENTS.md`](AGENTS.md)** (keywords, repo URL, file map, pitfalls). Update that file when something important changes so the next session does not start from scratch.

## Repository

- **GitHub:** [ricande/Robocop-X](https://github.com/ricande/Robocop-X)

```bash
git clone https://github.com/ricande/Robocop-X.git
cd Robocop-X
love .
```

## Running the game

1. Install [LÖVE](https://love2d.org/) (11.x matches `conf.lua`).
2. Open the project folder (the one containing `main.lua`) with LÖVE, or from a terminal:

```bash
love "C:\path\to\Robocop X (Lua Love)"
```

On Windows with `love` on your `PATH`: `cd` into the folder that contains `main.lua`, then run `love .`. If you must pass a full path (e.g. from another directory) and the folder name contains **parentheses**, use `-LiteralPath` in PowerShell:

```powershell
Set-Location -LiteralPath "C:\your\folder\Robocop X (Lua Love)"
love .
```

If you are already in the project directory, `love .` is enough.

`main.lua` sets `love.filesystem.setRequirePath` so `require("core.game")` resolves to `src/core/game.lua`.

## Controls (default)

Configured in [`src/core/config.lua`](src/core/config.lua) under `input.bindings`. Defaults:

| Action | Keys |
|--------|------|
| Move | Arrows, **WASD** |
| Jump | **Space**, **W** |
| Fire | **X** |
| Pause | **Esc**, **P** |
| Confirm (menu) | **Enter**, **Space** |
| Debug overlay | **F3** (`debug_overlay`) |

Debug overlay toggle uses `config.debug.toggleAction`, bound as above.

## Project layout

```
main.lua
conf.lua
README.md
AGENTS.md
src/
  animation/       # Generic spritesheet playback
  core/            # Game, state stack, timer, camera, constants, config
  entities/        # Player, enemies, bullets + spawn registry
  managers/        # Assets, input, entities, collision, map
  states/          # boot, menu, play, pause
  systems/         # physics, animation, combat, movement (stubs where noted)
  ui/              # HUD, debug overlay
  utils/           # helpers, mathx, sprite_grid
assets/
  graphics/
    industrial/    # Organised runtime art (see below)
    [FREE] Industrial Tileset.zip   # Original download (optional in repo)
  audio/
  fonts/
  maps/
src/lib/           # Reserved for third-party libs (e.g. sti, bump)
```

## Architecture (short)

- **`Game`** ([`src/core/game.lua`](src/core/game.lua)): owns `config`, `assets`, `input`, `entities`, `map`, `collision`, `timer`, `camera`, `states`, UI. LÖVE callbacks delegate here.
- **State stack** ([`src/core/state.lua`](src/core/state.lua)): `push` / `pop` / `switch`. **The whole stack is drawn** so pause can overlay gameplay.
- **`config.lua`**: gameplay tuning, keys, asset paths, sprite grid specs, tile placeholder indices, parallax, animation definitions, bullet/HUD/debug flags. **First place to tweak feel.**
- **`constants.lua`**: physics (`GRAVITY`, speeds, friction), `TILE_SIZE`, layer ids — shared by simulation code.
- **Entities**: receive `opts.config` (injected `Game.config`) where needed; no hidden global “current game”.
- **Entity registry** ([`src/entities/registry.lua`](src/entities/registry.lua)): register new enemy types in `types`, spawn with `spawn(game, typeId, opts)` without changing `entity_manager` or `Game`.
- **Animation** ([`src/animation/sheet_animator.lua`](src/animation/sheet_animator.lua)): `static` / `loop` / `clamp` sequences from `config.animation`; `animation_system` only ticks `entity.spriteAnimator` when present.
- **Map** ([`src/managers/map_manager.lua`](src/managers/map_manager.lua)): placeholder grid; `loadTiledMap` is a **stub** for future Tiled/LDtk import.
- **Input** ([`src/managers/input_manager.lua`](src/managers/input_manager.lua)): `wasPressed` works the same frame as `love.keypressed` because `endFrame()` runs **last** in `Game:update`.

## Graphics and assets

- Uses the free **Industrial Tileset** pack (Atomic Realm et al.). **Attribution:** [`assets/graphics/industrial/CREDITS.txt`](assets/graphics/industrial/CREDITS.txt) (copy of the original readme).
- Runtime art lives under **`assets/graphics/industrial/`** (`tiles/main.png`, `tiles/parallax_mid.png`, `robot/walk.png`, `robot/jump.png`); paths are driven by `config.assets`.

## Level editor (in-game)

- Toggle with **F1** while playing (`config.editor.toggleAction` / `config.input.bindings.editor_toggle`).
- Saves to **`config.editor.defaultSaveFile`** (default `assets/maps/playtest.lua`) with **F5**, reload file with **F9**.
- See **[`docs/level_editor.md`](docs/level_editor.md)** for module layout and how to add tiles / object types.

## Next steps (ideas)

- Wire **`map_manager:loadTiledMap`** to Tiled export + optional `sti`/`bump` under `src/lib/`.
- Add enemy types in **`entities/registry.lua`**.
- Extend **`config.animation`** and **`config.assets`** for new animations.

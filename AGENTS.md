# AGENTS.md — Robocop X (LÖVE2D)

*Svensk användare; kod/kommentarer oftast engelska. Uppdatera denna fil när arkitekturen ändras så nästa agent slipper gissa.*

## Discovery (sök här först)

| Signal | Värde |
|--------|--------|
| **GitHub-repo** | https://github.com/ricande/Robocop-X |
| **Repo-namn** | `Robocop-X` (bindestreck) |
| **LÖVE identity** | `robocop_x` (`conf.lua`) |
| **Stack** | Lua, LÖVE2D 11.4 (`conf.lua` `t.version`) |
| **Typiska mappnamn** | `Robocop X (Lua Love)` — innehåller **parenteser** |
| **Sökord** | `Robocop-X`, `robocop_x`, `love2d`, `industrial tileset`, `sheet_animator`, `src/core/config.lua` |

**Snabbstart:** `main.lua` → `require("core.game")` → `src/core/game.lua`. Spelläge & assets: `src/core/config.lua`. Fysik: `src/core/constants.lua`.

## Köra

```powershell
Set-Location -LiteralPath "path\to\Robocop X (Lua Love)"
love .
```

`love.filesystem.setRequirePath` pekar på `src/?.lua` (se `main.lua`).

## Arkitektur (kort)

- **`Game`**: håller `config`, `assets`, `input`, `entities`, `map`, `collision`, `timer`, `camera`, `states`, HUD, debug.
- **State stack** (`src/core/state.lua`): `push` / `pop` / `switch`; **alla states på stacken ritas** (paus ovanpå spelet).
- **`config.lua`**: input, asset paths, sprite grids, tiles placeholder, parallax, animation defs, play level, HUD/debug flags.
- **`constants.lua`**: `TILE_SIZE`, gravitation, rörelsehastigheter — delat av simulation.
- **Entiteter** som behöver config: `Player`, `RobotEnemy`, `Bullet` kräver `opts.config` (annars `error`).
- **`AssetManager.new(config)`** + `loadIndustrialPack()` — inga hårdkodade paths utanför config.
- **Entity-typer**: registrera i `src/entities/registry.lua`, spawn med `EntityRegistry.spawn(game, "robot", opts)`.
- **Animation**: `src/animation/sheet_animator.lua` + `config.animation`; `systems/animation_system.lua` uppdaterar `entity.spriteAnimator`.
- **Input**: `InputManager:endFrame()` måste köras **sist** i `Game:update` så `wasPressed` fungerar samma frame som `love.keypressed`.
- **Karta**: `map_manager:loadTiledMap` är **stub** för framtida Tiled/LDtk.

## Var man ändrar vad

| Mål | Fil |
|-----|-----|
| Tangenter, nivå, spawn, parallax, debug, assets, animationstakt | `src/core/config.lua` |
| Gravitation, hastighet, `TILE_SIZE` | `src/core/constants.lua` |
| Ny fiende | `src/entities/<name>.lua` + `registry.lua` + spawn från `states/play.lua` |
| Ny sheet-animation | `config.animation` + `config.assets.spriteGrids` + ev. `sheet_animator.lua` |
| Tilemap-import | `src/managers/map_manager.lua` (`loadTiledMap`) |
| LÖVE-callbacks | `main.lua` → `src/core/game.lua` |

## Beteenden som lätt missas

- **`Boot`**: `enter` byter direkt till **menu** — tung init ligger i `Game:load` (`loadIndustrialPack`).
- **`movement_system`**: spelaren sätter `vx` från input; markfriktion där är mer för framtida props.
- **Assets runtime**: använder `assets/graphics/industrial/`; zip i `assets/graphics/` behövs inte för att köra spelet.

## Assets / licens

Industrial tileset-pack (gratis). Attribution: `assets/graphics/industrial/CREDITS.txt`.

## Användarpreferenser (Cursor / agent)

- Kör kommandon i terminalen när det är möjligt; ge inte bara instruktioner utan att verifiera.
- Kodcitat till användaren: format `` ```start:end:path``` `` med staket på egen rad.
- Håll ändringar fokuserade; undvik refaktor utanför uppdraget.
- PowerShell: använd `-LiteralPath` för sökvägar med parenteser.

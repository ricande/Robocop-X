# Robocop X

Ett **2D action/plattformsspel** byggt i **Lua** med **[LÖVE2D](https://love2d.org/)** (här testat mot `love.conf` med `t.version = "11.4"`). Projektet använder ett **industriellt / sci-fi-tileset** (gratispaket) och en **modulär kodbas** med `require`, tydlig separation mellan `update` och `draw`, samt minimal global state utöver LÖVE självt.

**För AI-assistenter / Cursor:** all projekt‑”minnes‑” och orienteringsinfo samlas i **[`AGENTS.md`](AGENTS.md)** (sökord, repo‑URL, filkartor, fallgropar) — uppdatera den filen när något viktigt ändras så nästa session slipper bygga hjulet på nytt.

## Repository

- **GitHub:** [ricande/Robocop-X](https://github.com/ricande/Robocop-X)

```bash
git clone https://github.com/ricande/Robocop-X.git
cd Robocop-X
love .
```

## Köra spelet

1. Installera [LÖVE](https://love2d.org/) (11.x rekommenderas utifrån `conf.lua`).
2. Öppna projektmappen (den som innehåller `main.lua`) med LÖVE, eller från terminal:

```bash
love "C:\sökväg\till\Robocop X (Lua Love)"
```

På Windows med `love` i `PATH`: stå i mappen som innehåller `main.lua` och kör `love .`. Om du måste ange full sökväg (t.ex. från en annan katalog) och mappnamnet innehåller **parenteser**, använd `-LiteralPath` i PowerShell:

```powershell
Set-Location -LiteralPath "C:\din\mapp\Robocop X (Lua Love)"
love .
```

Om du redan är i projektkatalogen räcker `love .` utan absolut sökväg.

`main.lua` sätter `love.filesystem.setRequirePath` så att `require("core.game")` mappar till `src/core/game.lua`.

## Styrning (standard)

Konfigureras i [`src/core/config.lua`](src/core/config.lua) under `input.bindings`. Standard:

| Åtgärd | Tangenter |
|--------|------------|
| Rörelse | Pilar, **WASD** |
| Hopp | **Mellanslag**, **W** |
| Skjut | **X** |
| Paus | **Esc**, **P** |
| Bekräfta (meny) | **Enter**, **Mellanslag** |
| Debug-overlay | **F3** (`debug_overlay`) |

Debugläget togglas via `config.debug.toggleAction` (kopplat till samma binding).

## Projektstruktur

```
main.lua
conf.lua
README.md
src/
  animation/       # Generisk spritesheet-uppspelning
  core/            # Game, state stack, timer, kamera, constants, config
  entities/        # Player, fiender, skott + registry för spawn-typer
  managers/        # Assets, input, entiteter, kollision, karta
  states/          # boot, menu, play, pause
  systems/         # fysik, animation, combat, movement (stubbar där så är)
  ui/              # HUD, debug overlay
  utils/           # helpers, mathx, sprite_grid
assets/
  graphics/
    industrial/    # Organiserade assets (se nedan)
    [FREE] Industrial Tileset.zip   # Original (valfritt kvar)
  audio/
  fonts/
  maps/
src/lib/           # Reserverat för tredjepart (t.ex. sti, bump)
```

## Arkitektur (kort)

- **`Game`** ([`src/core/game.lua`](src/core/game.lua)): skapar `config`, `assets`, `input`, `entities`, `map`, `collision`, `timer`, `camera`, `states`, UI. LÖVE-callbacks delegeras hit.
- **State stack** ([`src/core/state.lua`](src/core/state.lua)): `push` / `pop` / `switch`. **Hela stacken ritas** så att t.ex. paus kan lägga overlay ovanpå spelet.
- **`config.lua`**: spelläge, tangenter, asset-sökvägar, spritegrid-definitioner, tile-placeholder-index, parallax, animationsscheman, bullet/HUD/debug-flaggor. **Ändra spelkänsla här i första hand.**
- **`constants.lua`**: fysik (`GRAVITY`, hastigheter, friktion), `TILE_SIZE`, lagerkonstanter — värden som simulationssystem delar.
- **Entiteter**: får `opts.config` (injicerad `Game.config`) där det behövs; ingen dold global “current game”.
- **Entity registry** ([`src/entities/registry.lua`](src/entities/registry.lua)): nya fiendetyper registreras i `types` och spawnas med `spawn(game, typeId, opts)` utan att ändra `entity_manager` eller `Game`.
- **Animation** ([`src/animation/sheet_animator.lua`](src/animation/sheet_animator.lua)): sekvenser (`static` / `loop` / `clamp`) styrs av `config.animation`; `animation_system` uppdaterar bara `entity.spriteAnimator` om den finns.
- **Karta** ([`src/managers/map_manager.lua`](src/managers/map_manager.lua)): placeholder-rutnät; `loadTiledMap` är en **stub** för framtida Tiled/LDtk-import.
- **Input** ([`src/managers/input_manager.lua`](src/managers/input_manager.lua)): `wasPressed` fungerar samma frame som `love.keypressed` eftersom `endFrame()` körs **sist** i `Game:update`.

## Grafik och assets

- Det fria paketet **Industrial Tileset** (Atomic Realm m.fl.) används. **Attribution**: se [`assets/graphics/industrial/CREDITS.txt`](assets/graphics/industrial/CREDITS.txt) (kopia av original read me).
- Aktiva filer ligger under **`assets/graphics/industrial/`** (`tiles/main.png`, `tiles/parallax_mid.png`, `robot/walk.png`, `robot/jump.png`) så att sökvägar blir korta och stabila; detaljer styrs av `config.assets`.

## Vidare utveckling (idéer)

- Koppla **`map_manager:loadTiledMap`** till Tiled-export + ev. `sti`/`bump` under `src/lib/`.
- Lägg fiendetyper i **`entities/registry.lua`**.
- Nya animationer: utöka **`config.animation`** + ev. fler bilder i `config.assets`.

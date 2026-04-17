# Robocop X

Ett **2D action/plattformsspel** byggt i **Lua** med **[LÖVE2D](https://love2d.org/)** (här testat mot `love.conf` med `t.version = "11.4"`). Projektet använder ett **industriellt / sci-fi-tileset** (gratispaket) och en **modulär kodbas** med `require`, tydlig separation mellan `update` och `draw`, samt minimal global state utöver LÖVE självt.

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

---

## Anteckningar för assistenten (nästa session)

Använd denna sektion som **persistens** för vad som är viktigt att minnas; uppdatera den när arkitekturen ändras.

### Repo och miljö

- **Remote:** `https://github.com/ricande/Robocop-X` (publikt repo, standardgren `master`).
- **Workspace-sökväg** innehåller parenteser: `Robocop X (Lua Love)`. I PowerShell använd **`-LiteralPath`** vid `Set-Location`, `Copy-Item`, etc., annars kan sökvägen misslyckas.
- **Språk i repo**: modul-/filnamn och kodkommentarer är oftast **engelska**; användaren kan skriva på **svenska** i issues/chatt.
- **LÖVE**: `conf.lua` anger `t.version = "11.4"` och `t.identity = "robocop_x"`.

### Var man ändrar vad

| Om du vill… | Börja här |
|-------------|-----------|
| Tangenter, nivåstorlek, spawn, parallax, debug-rader, asset-sökvägar, animation FPS/räknare | `src/core/config.lua` |
| Gravitation, max fallhastighet, spelarhastighet, `TILE_SIZE` | `src/core/constants.lua` |
| Ny fiende-typ utan att röra entity_manager | `src/entities/<typ>.lua` + registrera i `src/entities/registry.lua`, spawn från `states/play.lua` (eller framtida nivåladdare) |
| Ny spritesheet-animation | `config.animation` + quad-lista i `config.assets.spriteGrids` + `animation/sheet_animator.lua` (lägg till lägen om det behövs) |
| Tilemap senare | `map_manager:loadTiledMap` + ev. collision-lager; `config.tiles` kan utökas med GID→quad/collision |
| LÖVE-callbacks | `main.lua` → `core/game.lua` |

### Beteenden som lätt missas

- **`Boot`-state** (`states/boot.lua`): i `enter` anropas direkt `switch` till **meny** — ingen asset preload i boot ännu; tung init sker i `Game:load` (`loadIndustrialPack`).
- **`StateStack:draw`** ritar **alla** states på stacken (underliggande + paus).
- **`Player` / `RobotEnemy` / `Bullet`** kräver **`opts.config`** — annars `error` med tydlig text.
- **`AssetManager.new(config)`** — paths och grids kommer **enbart** från `config.assets`; ingen separat `asset_paths.lua` längre.
- **`movement_system`**: friktion används inte för spelaren i nuvarande play-loop (spelaren sätter `vx` direkt från input); finns för framtida “props”.

### Kodstil / preferenser (från användaren)

- Följ användarens regler: **kör kommandon själv** där det är möjligt, **ingen plan-fil** editeras om de säger det, **markdown-länkar** med full URL/sökväg när det är relevant.
- **Kodcitationer** i svar: formatet `` startLine:endLine:path `` med staket på egen rad.
- Håll diffar **fokuserade**; undvik refaktor utanför uppdraget.

### Snabb sanity-check

```powershell
Set-Location -LiteralPath "…\Robocop X (Lua Love)"
love .
```

Om assets saknas: kontrollera att `assets/graphics/industrial/...` finns (zip kan ligga kvar bredvid; spelet använder **inte** zip-filen i runtime).

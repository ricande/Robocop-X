# Level editor (v1)

## Structure

| Module | Responsibility |
|--------|----------------|
| [`src/levels/level_data.lua`](../src/levels/level_data.lua) | Plain `LevelData` tables: dimensions, `tiles[][]`, `objects[]` — no LÖVE calls |
| [`src/levels/level_loader.lua`](../src/levels/level_loader.lua) | Load file / default, **apply** data to `game.map` + entities (gameplay reads data here) |
| [`src/editor/map_serializer.lua`](../src/editor/map_serializer.lua) | Save/load Lua `return { ... }` chunks via `love.filesystem` |
| [`src/editor/editor_manager.lua`](../src/editor/editor_manager.lua) | Orchestration: modes, palette selection, input → brushes / loader |
| [`src/editor/grid.lua`](../src/editor/grid.lua) | World-space grid overlay drawing |
| [`src/editor/tile_brush.lua`](../src/editor/tile_brush.lua) | Tile paint / erase on `LevelData` |
| [`src/editor/object_brush.lua`](../src/editor/object_brush.lua) | Object markers `{ type, tx, ty }` |
| [`src/editor/palette.lua`](../src/editor/palette.lua) | Tile IDs and object type list for the UI |
| [`src/editor/editor_ui.lua`](../src/editor/editor_ui.lua) | Screen-space debug panel |
| [`src/editor/selection_tool.lua`](../src/editor/selection_tool.lua) | Stub for future selection / drag |

`Play` owns `levelData`, toggles editor with **F1** (`config.editor.toggleAction`), forwards mouse/keys, and calls `EditorManager` for presentation + tools.

Default save path: `config.editor.defaultSaveFile` → `assets/maps/playtest.lua`.

## Controls (editor)

- **F1** — toggle editor (closes with full `applyToGame` sync)
- **LMB** — place tile or object (tile mode / object mode)
- **RMB** — erase tile, or remove object at cell
- **Tab** — switch tile ↔ object mode
- **1–4** — palette slot (tiles or objects depending on mode)
- **F5** — save level to `defaultSaveFile`
- **F9** — reload level from that file

## Adding a new tile type for painting

1. Ensure the tile **quad index** exists on your tileset (same indexing as `map_manager` uses today).
2. Add an entry to **`palette.tiles`** in [`src/editor/palette.lua`](../src/editor/palette.lua) `{ id = <quadIndex>, label = "..." }`.
3. If you need more than four hotkeys, extend **`editor_manager.lua`** `keypressed` to read extra keys (or add UI buttons later).

## Adding a new placeable object type

1. **Spawn:** implement an entity (e.g. under `src/entities/`) with `update` / `draw` and collision flags consistent with the rest of the game.
2. **Registry:** register the type in [`src/entities/registry.lua`](../src/entities/registry.lua) (`M.types`).
3. **Loader:** handle `obj.type == "your_type"` in [`src/levels/level_loader.lua`](../src/levels/level_loader.lua) inside the `objects` loop (spawn position from `tx, ty` via `LevelData.tileToWorldTopLeft`).
4. **Palette:** add `{ type = "your_type", label = "..." }` to **`palette.objects`** in [`src/editor/palette.lua`](../src/editor/palette.lua).
5. **Object brush:** if the type must be unique per map (like `player_spawn`), extend **`object_brush.lua`** `removeType` logic.

## Future work (TODOs in code)

- `selection_tool.lua`, `editor_manager.lua`: multi-select, drag, fill bucket, multi-layer maps, undo/redo.

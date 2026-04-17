--[[
	Editor orchestration: input routing, tool mode, calls brushes / serializer.
	Does not own LevelData — Play holds it and passes references.

	TODO: undo/redo stack (clone LevelData snapshots)
	TODO: multi-layer tile data + layer visibility toggles
	TODO: fill tool (flood) in tile_brush
	TODO: wire selection_tool for move/copy
]]

local Grid = require("editor.grid")
local TileBrush = require("editor.tile_brush")
local ObjectBrush = require("editor.object_brush")
local EditorUI = require("editor.editor_ui")
local MapSerializer = require("editor.map_serializer")
local LevelData = require("levels.level_data")
local LevelLoader = require("levels.level_loader")
local Palette = require("editor.palette")

local EditorManager = {}
EditorManager.__index = EditorManager

function EditorManager.new()
	return setmetatable({
		mode = "tile",
		selectedTileId = Palette.tiles[2].id,
		selectedObjectType = Palette.objects[1].type,
		_paletteIndex = 2,
	}, EditorManager)
end

function EditorManager:_syncMapFromTiles(game, levelData)
	game.map:applyFromLevelData(levelData)
end

function EditorManager:_fullRespawn(game, play)
	local res = LevelLoader.applyToGame(game, play.levelData)
	play._robots = res.robots
	play._bullets = {}
end

function EditorManager:mousepressed(game, play, sx, sy, button)
	local wx, wy = game.camera:screenToWorld(sx, sy)
	local tx, ty = LevelData.worldToTile(wx, wy)
	if tx < 1 or ty < 1 or tx > play.levelData.width or ty > play.levelData.height then
		return
	end
	if self.mode == "tile" then
		TileBrush.apply(play.levelData, tx, ty, self.selectedTileId, button)
		self:_syncMapFromTiles(game, play.levelData)
	else
		ObjectBrush.apply(play.levelData, tx, ty, self.selectedObjectType, button)
		self:_fullRespawn(game, play)
	end
end

function EditorManager:keypressed(key, game, play)
	local cfg = game.config.editor
	if key == "tab" then
		self.mode = self.mode == "tile" and "object" or "tile"
		return true
	end
	if key == "f5" then
		love.filesystem.createDirectory("assets")
		love.filesystem.createDirectory("assets/maps")
		local ok, err = MapSerializer.save(play.levelData, cfg.defaultSaveFile)
		if not ok then
			print("[editor] save failed:", err)
		end
		return true
	end
	if key == "f9" then
		local data = MapSerializer.load(cfg.defaultSaveFile)
		if data then
			play.levelData = LevelData.clone(data)
			self:_fullRespawn(game, play)
			self:_syncMapFromTiles(game, play.levelData)
		else
			print("[editor] load failed or missing file")
		end
		return true
	end
	local n = tonumber(key)
	if n and n >= 1 and n <= 4 then
		if self.mode == "tile" and Palette.tiles[n] then
			self._paletteIndex = n
			self.selectedTileId = Palette.tiles[n].id
		elseif self.mode == "object" and Palette.objects[n] then
			self.selectedObjectType = Palette.objects[n].type
		end
		return true
	end
	return false
end

function EditorManager:update(dt, game, play)
end

function EditorManager:drawWorld(game, play)
	game.camera:attach()
	Grid.drawWorldGrid(game.config.editor.gridAlpha, play.levelData.width, play.levelData.height)
	game.camera:detach()
end

function EditorManager:drawUi(game, play)
	EditorUI.draw(game, {
		mode = self.mode,
		selectedTileId = self.selectedTileId,
		selectedObjectType = self.selectedObjectType,
	})
end

return EditorManager

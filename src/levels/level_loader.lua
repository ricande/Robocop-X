--[[
	Applies LevelData to the live game: map tiles + entity spawning.
	Gameplay reads level data here — not the other way around.
]]

local constants = require("core.constants")
local Player = require("entities.player")
local EntityRegistry = require("entities.registry")
local MapSerializer = require("editor.map_serializer")

local M = {}

function M.loadFromFile(path)
	return MapSerializer.load(path)
end

function M.loadOrDefault(game, path)
	local data = MapSerializer.load(path)
	if data then
		return data
	end
	local LevelData = require("levels.level_data")
	return LevelData.buildDefaultFromConfig(game.config)
end

function M.applyToGame(game, levelData)
	local LevelData = require("levels.level_data")
	local ok, err = LevelData.validate(levelData)
	if not ok then
		error("level_loader.applyToGame: invalid level: " .. tostring(err))
	end

	game.map:loadEmpty(levelData.width, levelData.height)
	game.map:applyFromLevelData(levelData)

	game.entities:clear()
	game.player = nil

	local cfg = game.config
	local ts = constants.TILE_SIZE
	local robots = {}

	for _, obj in ipairs(levelData.objects or {}) do
		local wx, wy = LevelData.tileToWorldTopLeft(obj.tx, obj.ty)
		if obj.type == "player_spawn" then
			game.player = Player.new({
				x = wx,
				y = wy,
				config = cfg,
			})
			game.entities:add(game.player)
		elseif obj.type == "enemy_spawn" then
			local bot = EntityRegistry.spawn(game, "robot", {
				x = wx,
				y = wy,
				config = cfg,
			})
			table.insert(robots, bot)
		elseif obj.type == "barrel" then
			EntityRegistry.spawn(game, "barrel", {
				x = wx,
				y = wy + (ts - 44),
				config = cfg,
			})
		elseif obj.type == "crate" then
			EntityRegistry.spawn(game, "crate", {
				x = wx + 1,
				y = wy + (ts - 30),
				config = cfg,
			})
		end
	end

	if not game.player then
		game.player = Player.new({
			x = ts * cfg.play.playerStart.tileX,
			y = ts * cfg.play.playerStart.tileY,
			config = cfg,
		})
		game.entities:add(game.player)
	end

	return { robots = robots }
end

return M

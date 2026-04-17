--[[
	LevelData: plain tables only — no gameplay logic.
	Serialized shape matches map_serializer output.
]]

local constants = require("core.constants")

local M = {}

local function deepCopyTiles(src, w, h)
	local out = {}
	for y = 1, h do
		out[y] = {}
		for x = 1, w do
			out[y][x] = src[y] and src[y][x] or 0
		end
	end
	return out
end

function M.newEmpty(widthTiles, heightTiles)
	local tiles = {}
	for y = 1, heightTiles do
		tiles[y] = {}
		for x = 1, widthTiles do
			tiles[y][x] = 0
		end
	end
	return {
		version = 1,
		width = widthTiles,
		height = heightTiles,
		tiles = tiles,
		objects = {},
	}
end

function M.buildDefaultFromConfig(cfg)
	local w = cfg.play.levelWidthTiles
	local h = cfg.play.levelHeightTiles
	local ld = M.newEmpty(w, h)
	local tg = cfg.tiles.placeholder.groundQuadIndex
	local tw = cfg.tiles.placeholder.wallQuadIndex
	for x = 1, w do
		ld.tiles[h][x] = tg
		ld.tiles[h - 1][x] = tg
	end
	for y = 1, h do
		ld.tiles[y][1] = tw
		ld.tiles[y][w] = tw
	end
	table.insert(ld.objects, { type = "player_spawn", tx = cfg.play.playerStart.tileX, ty = cfg.play.playerStart.tileY })
	table.insert(ld.objects, { type = "enemy_spawn", tx = cfg.play.robotStart.tileX, ty = cfg.play.robotStart.tileY })
	return ld
end

function M.validate(data)
	if type(data) ~= "table" then
		return false, "not a table"
	end
	if type(data.width) ~= "number" or type(data.height) ~= "number" then
		return false, "missing width/height"
	end
	if type(data.tiles) ~= "table" then
		return false, "missing tiles"
	end
	if type(data.objects) ~= "table" then
		return false, "missing objects"
	end
	for y = 1, data.height do
		local row = data.tiles[y]
		if type(row) ~= "table" then
			return false, "invalid tiles row"
		end
		for x = 1, data.width do
			if row[x] == nil then
				return false, "hole in tiles"
			end
		end
	end
	return true
end

function M.clone(data)
	local ok = M.validate(data)
	if not ok then
		error("level_data.clone: invalid data")
	end
	return {
		version = data.version or 1,
		width = data.width,
		height = data.height,
		tiles = deepCopyTiles(data.tiles, data.width, data.height),
		objects = M.cloneObjects(data.objects),
	}
end

function M.cloneObjects(objects)
	local out = {}
	for _, o in ipairs(objects or {}) do
		table.insert(out, { type = o.type, tx = o.tx, ty = o.ty })
	end
	return out
end

function M.setTile(data, tx, ty, id)
	if ty >= 1 and ty <= data.height and tx >= 1 and tx <= data.width then
		data.tiles[ty][tx] = id
	end
end

function M.tileAt(data, tx, ty)
	if ty < 1 or ty > data.height or tx < 1 or tx > data.width then
		return nil
	end
	return data.tiles[ty][tx]
end

function M.worldToTile(wx, wy)
	local ts = constants.TILE_SIZE
	return math.floor(wx / ts) + 1, math.floor(wy / ts) + 1
end

function M.tileToWorldTopLeft(tx, ty)
	local ts = constants.TILE_SIZE
	return (tx - 1) * ts, (ty - 1) * ts
end

return M

local constants = require("core.constants")

local MapManager = {}
MapManager.__index = MapManager

function MapManager.new(assetManager)
	return setmetatable({
		assets = assetManager,
		width = 0,
		height = 0,
		tiles = {},
	}, MapManager)
end

function MapManager:loadEmpty(widthTiles, heightTiles)
	self.width = widthTiles
	self.height = heightTiles
	self.tiles = {}
	if widthTiles <= 0 or heightTiles <= 0 then
		return
	end
	for y = 1, heightTiles do
		self.tiles[y] = {}
		for x = 1, widthTiles do
			self.tiles[y][x] = 0
		end
	end
end

function MapManager:tileAtWorld(wx, wy)
	local tx = math.floor(wx / constants.TILE_SIZE) + 1
	local ty = math.floor(wy / constants.TILE_SIZE) + 1
	return self:tileAt(tx, ty)
end

function MapManager:tileAt(tx, ty)
	if ty < 1 or ty > self.height or tx < 1 or tx > self.width then
		return nil
	end
	return self.tiles[ty][tx]
end

function MapManager:setTile(tx, ty, id)
	if ty >= 1 and ty <= self.height and tx >= 1 and tx <= self.width then
		self.tiles[ty][tx] = id
	end
end

function MapManager:applyFromLevelData(levelData)
	if not levelData or not levelData.tiles then
		return
	end
	self:loadEmpty(levelData.width, levelData.height)
	for y = 1, levelData.height do
		for x = 1, levelData.width do
			self.tiles[y][x] = levelData.tiles[y][x] or 0
		end
	end
end

function MapManager:draw()
	if self.width == 0 then
		return
	end
	local img = self.assets and self.assets:getImage("industrial_tiles_main")
	local quads = self.assets and self.assets:getTilesetQuadsMain()
	for y = 1, self.height do
		for x = 1, self.width do
			local id = self.tiles[y][x]
			if id ~= 0 then
				local px = (x - 1) * constants.TILE_SIZE
				local py = (y - 1) * constants.TILE_SIZE
				local q = quads and quads[id]
				if img and q then
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(img, q, px, py)
				else
					love.graphics.setColor(0.15, 0.18, 0.22, 1)
					love.graphics.rectangle("fill", px, py, constants.TILE_SIZE, constants.TILE_SIZE)
				end
			end
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function MapManager:loadTiledMap(_path, _format)
	--[[
		Placeholder for Tiled / LDtk / custom tilemap pipeline.
		When implemented, populate self.tiles, width/height, and optional collision layers.
		Returns false until wired up.
	]]
	return false
end

return MapManager

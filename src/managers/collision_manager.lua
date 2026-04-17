local helpers = require("utils.helpers")
local constants = require("core.constants")

local CollisionManager = {}
CollisionManager.__index = CollisionManager

function CollisionManager.new(mapManager)
	return setmetatable({
		map = mapManager,
	}, CollisionManager)
end

function CollisionManager:setMapManager(mapManager)
	self.map = mapManager
end

function CollisionManager:aabb(ax, ay, aw, ah, bx, by, bw, bh)
	return helpers.aabb(ax, ay, aw, ah, bx, by, bw, bh)
end

function CollisionManager:solidAtWorld(wx, wy)
	if not self.map or self.map.width == 0 then
		return false
	end
	local id = self.map:tileAtWorld(wx, wy)
	return id ~= nil and id ~= 0
end

local function foreachSolidTile(self, x, y, w, h, cb)
	if not self.map or self.map.width == 0 then
		return
	end
	local ts = constants.TILE_SIZE
	local tx0 = math.floor(x / ts) + 1
	local ty0 = math.floor(y / ts) + 1
	local tx1 = math.floor((x + w - 0.001) / ts) + 1
	local ty1 = math.floor((y + h - 0.001) / ts) + 1
	for ty = ty0, ty1 do
		for tx = tx0, tx1 do
			local id = self.map:tileAt(tx, ty)
			if id and id ~= 0 then
				cb(tx, ty, id)
			end
		end
	end
end

local function hasSolidOverlap(self, x, y, w, h)
	local hit = false
	foreachSolidTile(self, x, y, w, h, function()
		hit = true
	end)
	return hit
end

function CollisionManager:resolveEntity(entity, dt)
	if not self.map or self.map.width == 0 or entity.skipTileCollision then
		entity.x = entity.x + entity.vx * dt
		entity.y = entity.y + entity.vy * dt
		return
	end

	entity.onGround = false

	entity.x = entity.x + entity.vx * dt
	if hasSolidOverlap(self, entity.x, entity.y, entity.w, entity.h) then
		if entity.vx > 0 then
			local minLeft = math.huge
			foreachSolidTile(self, entity.x, entity.y, entity.w, entity.h, function(tx)
				minLeft = math.min(minLeft, (tx - 1) * constants.TILE_SIZE)
			end)
			if minLeft < math.huge then
				entity.x = minLeft - entity.w
			end
			entity.vx = 0
		elseif entity.vx < 0 then
			local maxRight = -math.huge
			foreachSolidTile(self, entity.x, entity.y, entity.w, entity.h, function(tx, ty)
				maxRight = math.max(maxRight, tx * constants.TILE_SIZE)
			end)
			if maxRight > -math.huge then
				entity.x = maxRight
			end
			entity.vx = 0
		else
			entity.x = entity.x - entity.vx * dt
		end
	end

	entity.y = entity.y + entity.vy * dt
	if hasSolidOverlap(self, entity.x, entity.y, entity.w, entity.h) then
		if entity.vy > 0 then
			local bestTop = 1e9
			foreachSolidTile(self, entity.x, entity.y, entity.w, entity.h, function(tx, ty)
				local top = (ty - 1) * constants.TILE_SIZE
				bestTop = math.min(bestTop, top)
			end)
			if bestTop < 1e8 then
				entity.y = bestTop - entity.h
				entity.vy = 0
				entity.onGround = true
			end
		elseif entity.vy < 0 then
			local bestBottom = -1e9
			foreachSolidTile(self, entity.x, entity.y, entity.w, entity.h, function(tx, ty)
				local bottom = ty * constants.TILE_SIZE
				bestBottom = math.max(bestBottom, bottom)
			end)
			if bestBottom > -1e8 then
				entity.y = bestBottom
				entity.vy = 0
			end
		else
			entity.y = entity.y - entity.vy * dt
		end
	end
end

return CollisionManager

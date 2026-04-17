--[[
	Spawn extension point: register new entity types here without changing entity_manager or Game.
]]

local RobotEnemy = require("entities.robot_enemy")
local PlaceableProp = require("entities.placeable_prop")

local M = {}

M.types = {
	robot = RobotEnemy,
	barrel = function(opts)
		return PlaceableProp.new({
			x = opts.x,
			y = opts.y,
			placeableKind = "barrel",
		})
	end,
	crate = function(opts)
		return PlaceableProp.new({
			x = opts.x,
			y = opts.y,
			placeableKind = "crate",
		})
	end,
}

function M.spawn(game, typeId, opts)
	local ctor = M.types[typeId]
	if not ctor then
		error(("entities.registry: unknown type '%s'"):format(tostring(typeId)))
	end
	local entity
	if typeId == "barrel" or typeId == "crate" then
		entity = ctor(opts)
	else
		entity = ctor.new(opts)
	end
	game.entities:add(entity)
	return entity
end

return M

--[[
	Spawn extension point: register new entity types here without changing entity_manager or Game.
]]

local RobotEnemy = require("entities.robot_enemy")

local M = {}

M.types = {
	robot = RobotEnemy,
}

function M.spawn(game, typeId, opts)
	local ctor = M.types[typeId]
	if not ctor then
		error(("entities.registry: unknown type '%s'"):format(tostring(typeId)))
	end
	local entity = ctor.new(opts)
	game.entities:add(entity)
	return entity
end

return M

local constants = require("core.constants")

local M = {}

function M.applyGravity(entity, dt)
	if entity.affectedByGravity == false then
		return
	end
	entity.vy = math.min(entity.vy + constants.GRAVITY * dt, constants.MAX_FALL_SPEED)
end

return M

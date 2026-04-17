local constants = require("core.constants")
local mathx = require("utils.mathx")

local M = {}

function M.applyGroundFriction(entity, dt)
	if not entity.onGround then
		return
	end
	entity.vx = mathx.approach(entity.vx, 0, constants.GROUND_FRICTION * dt)
end

return M

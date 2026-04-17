--[[
	Animation tick: entities opt in via `entity.spriteAnimator` (see animation.sheet_animator).
	Core systems stay unaware of concrete entity types.
]]

local M = {}

function M.update(entity, dt)
	if entity.spriteAnimator then
		entity.spriteAnimator:update(dt, entity)
	end
end

return M

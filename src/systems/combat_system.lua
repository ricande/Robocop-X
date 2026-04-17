local helpers = require("utils.helpers")

local M = {}

function M.bulletHitsEntity(bullet, entity)
	if bullet.dead or entity.dead then
		return false
	end
	if bullet.owner == entity then
		return false
	end
	return helpers.aabb(bullet.x, bullet.y, bullet.w, bullet.h, entity.x, entity.y, entity.w, entity.h)
end

function M.resolveBulletImpacts(bullets, targets)
	for _, b in ipairs(bullets) do
		if not b.dead then
			for _, t in ipairs(targets) do
				if M.bulletHitsEntity(b, t) then
					if t.takeDamage then
						t:takeDamage(b.damage)
					end
					b.dead = true
					break
				end
			end
		end
	end
end

return M

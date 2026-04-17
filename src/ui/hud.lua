local helpers = require("utils.helpers")

local Hud = {}
Hud.__index = Hud

function Hud.new()
	return setmetatable({}, Hud)
end

function Hud:draw(game)
	if not game.player then
		return
	end
	love.graphics.setColor(0.1, 0.12, 0.14, 0.65)
	love.graphics.rectangle("fill", 12, 12, 220, 36, 6, 6)
	local maxHp = game.config.hud.hpBarMax
	local hpRatio = helpers.clamp(game.player.hp / maxHp, 0, 1)
	love.graphics.setColor(0.2, 0.85, 0.45, 1)
	love.graphics.rectangle("fill", 20, 22, 200 * hpRatio, 16, 4, 4)
	love.graphics.setColor(0.92, 0.94, 0.97, 1)
	love.graphics.print(("HP %d"):format(game.player.hp), 22, 16)
	love.graphics.setColor(1, 1, 1, 1)
end

return Hud

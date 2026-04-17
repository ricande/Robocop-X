--[[
	World grid overlay rendering (editor presentation).
]]

local constants = require("core.constants")

local M = {}

function M.drawWorldGrid(alpha, levelWidth, levelHeight)
	alpha = alpha or 0.35
	local ts = constants.TILE_SIZE
	love.graphics.setColor(1, 1, 1, alpha)
	for x = 0, levelWidth do
		local wx = x * ts
		love.graphics.line(wx, 0, wx, levelHeight * ts)
	end
	for y = 0, levelHeight do
		local wy = y * ts
		love.graphics.line(0, wy, levelWidth * ts, wy)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return M

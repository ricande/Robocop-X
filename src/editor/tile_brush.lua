--[[
	Tile painting logic (editor logic) — mutates LevelData only.
]]

local LevelData = require("levels.level_data")

local M = {}

function M.apply(levelData, tx, ty, tileId, button)
	if button == 1 then
		LevelData.setTile(levelData, tx, ty, tileId)
	elseif button == 2 then
		LevelData.setTile(levelData, tx, ty, 0)
	end
end

return M

--[[
	Object placement logic (editor logic) — mutates LevelData.objects only.
]]

local M = {}

local function removeType(list, objType)
	for i = #list, 1, -1 do
		if list[i].type == objType then
			table.remove(list, i)
		end
	end
end

function M.apply(levelData, tx, ty, objectType, button)
	local objs = levelData.objects
	if button == 1 then
		if objectType == "player_spawn" or objectType == "enemy_spawn" then
			removeType(objs, objectType)
		end
		table.insert(objs, { type = objectType, tx = tx, ty = ty })
	elseif button == 2 then
		for i = #objs, 1, -1 do
			local o = objs[i]
			if o.tx == tx and o.ty == ty then
				table.remove(objs, i)
			end
		end
	end
end

return M

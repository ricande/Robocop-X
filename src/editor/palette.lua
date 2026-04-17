--[[
	Editor palette definitions — add new tile IDs or object types here.
]]

local M = {}

M.tiles = {
	{ id = 0, label = "air" },
	{ id = 7, label = "wall" },
	{ id = 20, label = "ground" },
	{ id = 13, label = "detail" },
}

M.objects = {
	{ type = "player_spawn", label = "player_spawn" },
	{ type = "enemy_spawn", label = "enemy_spawn" },
	{ type = "barrel", label = "barrel" },
	{ type = "crate", label = "crate" },
}

return M

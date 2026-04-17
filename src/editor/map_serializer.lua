--[[
	Serialization only — no editor UI, no gameplay.
	Writes a Lua chunk: return { ... } loadable via love.filesystem.load.
]]

local LevelData = require("levels.level_data")

local M = {}

function M.serializeToString(ld)
	local buf = {
		"return {\n",
		"  version = ",
		tostring(ld.version or 1),
		",\n",
		"  width = ",
		tostring(ld.width),
		",\n",
		"  height = ",
		tostring(ld.height),
		",\n",
		"  tiles = {\n",
	}
	for y = 1, ld.height do
		buf[#buf + 1] = "    {"
		for x = 1, ld.width do
			if x > 1 then
				buf[#buf + 1] = ", "
			end
			buf[#buf + 1] = tostring(ld.tiles[y][x] or 0)
		end
		buf[#buf + 1] = "},\n"
	end
	buf[#buf + 1] = "  },\n  objects = {\n"
	for _, o in ipairs(ld.objects or {}) do
		buf[#buf + 1] = ("    { type = %q, tx = %d, ty = %d },\n"):format(o.type, o.tx, o.ty)
	end
	buf[#buf + 1] = "  },\n}\n"
	return table.concat(buf)
end

function M.save(levelData, path)
	local chunk = M.serializeToString(levelData)
	local ok, err = love.filesystem.write(path, chunk)
	if not ok then
		return false, err
	end
	return true
end

function M.load(path)
	if not love.filesystem.getInfo(path) then
		return nil
	end
	local chunk, err = love.filesystem.load(path)
	if not chunk then
		return nil, err
	end
	local ok, data = pcall(chunk)
	if not ok or type(data) ~= "table" then
		return nil, "invalid chunk"
	end
	if type(data.objects) ~= "table" then
		data.objects = {}
	end
	local valid, verr = LevelData.validate(data)
	if not valid then
		return nil, verr
	end
	return data
end

return M

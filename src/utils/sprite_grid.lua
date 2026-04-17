local M = {}

function M.quadGrid(image, cellW, cellH)
	local iw, ih = image:getDimensions()
	local cols = math.floor(iw / cellW)
	local rows = math.floor(ih / cellH)
	local quads = {}
	for ry = 0, rows - 1 do
		for rx = 0, cols - 1 do
			table.insert(
				quads,
				love.graphics.newQuad(rx * cellW, ry * cellH, cellW, cellH, iw, ih)
			)
		end
	end
	return quads
end

return M

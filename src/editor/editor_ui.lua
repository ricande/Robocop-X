--[[
	Simple editor HUD (screen space, call after camera:detach).
]]

local M = {}

function M.draw(game, editorState)
	local lines = {
		"EDITOR (F1 close)",
		"mode: " .. editorState.mode,
		editorState.mode == "tile" and ("tile id: " .. tostring(editorState.selectedTileId)) or ("object: " .. tostring(editorState.selectedObjectType)),
		"LMB place / RMB erase",
		"Tab: tile <-> object",
		"1-4: palette slot",
		"F5: save  F9: reload file",
		"file: " .. tostring(game.config.editor.defaultSaveFile),
	}

	love.graphics.setColor(0, 0, 0, 0.65)
	love.graphics.rectangle("fill", 8, 8, 280, 16 + #lines * 16, 4, 4)
	love.graphics.setColor(0.95, 0.98, 1, 1)
	for i, line in ipairs(lines) do
		love.graphics.print(line, 16, 12 + (i - 1) * 16)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return M

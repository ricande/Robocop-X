--[[
	Selection tool — not used in v1.

	TODO: rectangular selection of tiles / objects
	TODO: drag-selected objects
	TODO: copy / paste selection
	TODO: integrate with editor_manager tool state machine
]]

local SelectionTool = {}
SelectionTool.__index = SelectionTool

function SelectionTool.new()
	return setmetatable({
		active = false,
	}, SelectionTool)
end

function SelectionTool:clear()
	self.active = false
end

return SelectionTool

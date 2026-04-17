local InputManager = {}
InputManager.__index = InputManager

function InputManager.new(bindings)
	if not bindings then
		error("input_manager: bindings required (pass core.config.input.bindings)")
	end
	return setmetatable({
		bindings = bindings,
		_down = {},
		_pressed = {},
		_released = {},
	}, InputManager)
end

function InputManager:endFrame()
	self._pressed = {}
	self._released = {}
end

function InputManager:onKeyPressed(key, scancode, isrepeat)
	self._down[key] = true
	self._pressed[key] = true
end

function InputManager:onKeyReleased(key, scancode)
	self._down[key] = nil
	self._released[key] = true
end

function InputManager:isActionDown(action)
	local keys = self.bindings[action]
	if not keys then
		return false
	end
	for _, k in ipairs(keys) do
		if self._down[k] or love.keyboard.isDown(k) then
			return true
		end
	end
	return false
end

function InputManager:wasPressed(action)
	local keys = self.bindings[action]
	if not keys then
		return false
	end
	for _, k in ipairs(keys) do
		if self._pressed[k] then
			return true
		end
	end
	return false
end

function InputManager:wasReleased(action)
	local keys = self.bindings[action]
	if not keys then
		return false
	end
	for _, k in ipairs(keys) do
		if self._released[k] then
			return true
		end
	end
	return false
end

return InputManager

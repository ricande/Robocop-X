local StateStack = {}
StateStack.__index = StateStack

function StateStack.new(game)
	return setmetatable({
		game = game,
		_stack = {},
	}, StateStack)
end

function StateStack:current()
	return self._stack[#self._stack]
end

function StateStack:push(state)
	table.insert(self._stack, state)
	if state.enter then
		state:enter(self.game)
	end
end

function StateStack:pop()
	local state = table.remove(self._stack)
	if state and state.exit then
		state:exit(self.game)
	end
	return state
end

function StateStack:switch(state)
	while #self._stack > 0 do
		self:pop()
	end
	self:push(state)
end

function StateStack:update(dt)
	local s = self:current()
	if s and s.update then
		s:update(dt, self.game)
	end
end

function StateStack:draw()
	for i = 1, #self._stack do
		local s = self._stack[i]
		if s.draw then
			s:draw(self.game)
		end
	end
end

return StateStack

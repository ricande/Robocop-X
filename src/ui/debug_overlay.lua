local DebugOverlay = {}
DebugOverlay.__index = DebugOverlay

function DebugOverlay.new()
	return setmetatable({
		_enabled = false,
	}, DebugOverlay)
end

function DebugOverlay:toggle()
	self._enabled = not self._enabled
end

function DebugOverlay:isEnabled()
	return self._enabled
end

function DebugOverlay:draw(game)
	local dbg = game.config.debug
	local lines = {}
	if dbg.overlayShowsFps then
		table.insert(lines, ("FPS: %.1f"):format(love.timer.getFPS()))
	end
	if dbg.overlayShowsEntityCount then
		table.insert(lines, ("Entities: %d"):format(game.entities:count()))
	end
	if dbg.overlayShowsBulletCount then
		table.insert(lines, ("Bullets: %d"):format(game._debugBulletCount or 0))
	end

	local w = love.graphics.getWidth()
	love.graphics.setColor(0, 0, 0, 0.55)
	love.graphics.rectangle("fill", w - 220, 10, 210, 22 + #lines * 18, 4, 4)
	love.graphics.setColor(0.85, 1, 0.85, 1)
	for i, line in ipairs(lines) do
		love.graphics.print(line, w - 212, 16 + (i - 1) * 18)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return DebugOverlay

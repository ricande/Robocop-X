local Pause = {}
Pause.__index = Pause

function Pause.new()
	return setmetatable({}, Pause)
end

function Pause:enter(game)
end

function Pause:exit(game)
end

function Pause:update(dt, game)
	if game.input:wasPressed("pause") or game.input:wasPressed("confirm") then
		game.states:pop()
	end
end

function Pause:draw(game)
	local w, h = love.graphics.getDimensions()
	love.graphics.setColor(0, 0, 0, 0.45)
	love.graphics.rectangle("fill", 0, 0, w, h)
	love.graphics.setColor(0.95, 0.96, 0.98, 1)
	love.graphics.printf("PAUSED\n\nP / Enter / Space — resume", 0, h * 0.4, w, "center")
	love.graphics.setColor(1, 1, 1, 1)
end

return Pause

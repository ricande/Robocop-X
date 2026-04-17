local PlayState = require("states.play")

local Menu = {}
Menu.__index = Menu

function Menu.new()
	return setmetatable({}, Menu)
end

function Menu:enter(game)
end

function Menu:exit(game)
end

function Menu:update(dt, game)
	if game.input:wasPressed("confirm") then
		game.states:switch(PlayState.new())
	end
end

function Menu:draw(game)
	love.graphics.clear(0.06, 0.07, 0.09, 1)
	love.graphics.setColor(0.85, 0.88, 0.92, 1)
	love.graphics.printf(
		"ROBOCOP X\n\nPress Enter or Space to play\n\nArrows / WASD — move\nSpace / W — jump\nX — fire\nP / Esc — pause\nF1 — level editor (in game)\nF3 — debug overlay",
		0,
		120,
		love.graphics.getWidth(),
		"center"
	)
	love.graphics.setColor(1, 1, 1, 1)
end

function Menu:keypressed(key, scancode, isrepeat, game)
end

return Menu

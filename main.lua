love.filesystem.setRequirePath("src/?.lua;src/?/init.lua;" .. love.filesystem.getRequirePath())

local Game = require("core.game")
local game

function love.load()
	game = Game.new()
	game:load()
end

function love.update(dt)
	game:update(dt)
end

function love.draw()
	game:draw()
end

function love.keypressed(key, scancode, isrepeat)
	if game and game.keypressed then
		game:keypressed(key, scancode, isrepeat)
	end
end

function love.keyreleased(key, scancode)
	if game and game.keyreleased then
		game:keyreleased(key, scancode)
	end
end

function love.resize(w, h)
	if game and game.resize then
		game:resize(w, h)
	end
end

function love.mousepressed(x, y, button)
	if game and game.mousepressed then
		game:mousepressed(x, y, button)
	end
end

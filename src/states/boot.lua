local MenuState = require("states.menu")

local Boot = {}
Boot.__index = Boot

function Boot.new()
	return setmetatable({}, Boot)
end

function Boot:enter(game)
	game.states:switch(MenuState.new())
end

function Boot:exit(game)
end

function Boot:update(dt, game)
end

function Boot:draw(game)
end

return Boot

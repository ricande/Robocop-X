local config = require("core.config")
local AssetManager = require("managers.asset_manager")
local InputManager = require("managers.input_manager")
local EntityManager = require("managers.entity_manager")
local CollisionManager = require("managers.collision_manager")
local MapManager = require("managers.map_manager")
local Timer = require("core.timer")
local Camera = require("core.camera")
local StateStack = require("core.state")
local DebugOverlay = require("ui.debug_overlay")
local Hud = require("ui.hud")
local BootState = require("states.boot")

local Game = {}
Game.__index = Game

function Game.new()
	return setmetatable({}, Game)
end

function Game:load()
	self.config = config
	self.assets = AssetManager.new(self.config)
	self.assets:loadIndustrialPack()
	self.input = InputManager.new(self.config.input.bindings)
	self.entities = EntityManager.new()
	self.map = MapManager.new(self.assets)
	self.collision = CollisionManager.new(self.map)
	self.timer = Timer.new()
	self.camera = Camera.new()
	self.states = StateStack.new(self)
	self.hud = Hud.new()
	self.debugOverlay = DebugOverlay.new()
	self._debugBulletCount = 0

	self.states:switch(BootState.new())
end

function Game:update(dt)
	self.timer:update(dt)
	self.states:update(dt)

	if self.input:wasPressed(self.config.debug.toggleAction) then
		self.debugOverlay:toggle()
	end

	self.input:endFrame()
end

function Game:draw()
	self.states:draw()
	if self.debugOverlay:isEnabled() then
		self.debugOverlay:draw(self)
	end
end

function Game:keypressed(key, scancode, isrepeat)
	self.input:onKeyPressed(key, scancode, isrepeat)
	local s = self.states:current()
	if s and s.keypressed then
		s:keypressed(key, scancode, isrepeat, self)
	end
end

function Game:keyreleased(key, scancode)
	self.input:onKeyReleased(key, scancode)
	local s = self.states:current()
	if s and s.keyreleased then
		s:keyreleased(key, scancode, self)
	end
end

function Game:resize(w, h)
	local s = self.states:current()
	if s and s.resize then
		s:resize(w, h, self)
	end
end

function Game:mousepressed(x, y, button)
	local s = self.states:current()
	if s and s.mousepressed then
		s:mousepressed(x, y, button, self)
	end
end

return Game

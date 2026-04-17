--[[
	PlayState: orchestrates one play session only.
	Simulation (update) and presentation (draw) are kept in separate methods intentionally.
	Level content comes from LevelData (see levels/ + editor/map_serializer).
]]

local Bullet = require("entities.bullet")
local PhysicsSystem = require("systems.physics_system")
local CombatSystem = require("systems.combat_system")
local AnimationSystem = require("systems.animation_system")
local PauseState = require("states.pause")
local LevelLoader = require("levels.level_loader")
local EditorManager = require("editor.editor_manager")

local Play = {}
Play.__index = Play

function Play.new()
	return setmetatable({
		_bullets = {},
		_robots = {},
		levelData = nil,
		_editorOpen = false,
		_editorManager = nil,
	}, Play)
end

function Play:enter(game)
	local cfg = game.config
	self._bullets = {}
	self._robots = {}
	self._editorOpen = false
	self._editorManager = EditorManager.new()

	self.levelData = LevelLoader.loadOrDefault(game, cfg.editor.defaultSaveFile)
	local res = LevelLoader.applyToGame(game, self.levelData)
	self._robots = res.robots
end

function Play:exit(game)
	self._robots = {}
	self._bullets = {}
	self.levelData = nil
	self._editorManager = nil
	game.player = nil
	game.entities:clear()
	game.map:loadEmpty(0, 0)
end

function Play:_updateSimulation(dt, game)
	local cfg = game.config

	if game.input:wasPressed(cfg.editor.toggleAction) then
		self._editorOpen = not self._editorOpen
		if not self._editorOpen then
			local res = LevelLoader.applyToGame(game, self.levelData)
			self._robots = res.robots
			self._bullets = {}
		end
	end

	if self._editorOpen then
		self._editorManager:update(dt, game, self)
		return false
	end

	if game.input:wasPressed("pause") then
		game.states:push(PauseState.new())
		return true
	end

	game.entities:update(dt, game)

	if game.player then
		game.player:applyInput(game.input)
	end

	game.entities:each(function(e)
		if e ~= game.player and e.affectedByGravity ~= false then
			PhysicsSystem.applyGravity(e, dt)
		end
	end)

	if game.player then
		PhysicsSystem.applyGravity(game.player, dt)
	end

	if game.player then
		game.collision:resolveEntity(game.player, dt)
	end
	game.entities:each(function(e)
		if e ~= game.player and not e.skipTileCollision then
			game.collision:resolveEntity(e, dt)
		end
	end)

	local bcfg = game.config.play.bullet
	if game.player and game.input:wasPressed("fire") then
		local dir = game.player.facing
		local offRight = bcfg.spawnOffsetXWhenFacingRight or game.player.w
		local bx = game.player.x + (dir > 0 and offRight or bcfg.spawnOffsetXWhenFacingLeft)
		local by = game.player.y + game.player.h * bcfg.spawnOffsetYFactor
		local bullet = Bullet.new({
			config = game.config,
			x = bx,
			y = by,
			vx = dir * bcfg.speed,
			owner = game.player,
		})
		table.insert(self._bullets, bullet)
	end

	for i = #self._bullets, 1, -1 do
		local b = self._bullets[i]
		b:update(dt, game)
		if b.dead then
			table.remove(self._bullets, i)
		end
	end

	local targets = {}
	for _, r in ipairs(self._robots) do
		if not r.dead then
			table.insert(targets, r)
		end
	end
	if #targets > 0 then
		CombatSystem.resolveBulletImpacts(self._bullets, targets)
	end
	for i = #self._robots, 1, -1 do
		if self._robots[i].dead then
			game.entities:remove(self._robots[i])
			table.remove(self._robots, i)
		end
	end
	game.entities:flushPendingRemovals()

	if game.player then
		AnimationSystem.update(game.player, dt)
	end
	for _, r in ipairs(self._robots) do
		if not r.dead then
			AnimationSystem.update(r, dt)
		end
	end

	if game.player then
		local cx = game.player.x + game.player.w * 0.5
		local cy = game.player.y + game.player.h * 0.5
		game.camera:setPosition(cx, cy)
	end

	game._debugBulletCount = #self._bullets
	return false
end

function Play:update(dt, game)
	if self:_updateSimulation(dt, game) then
		return
	end
end

function Play:_drawPresentation(game)
	local cfg = game.config
	local par = cfg.parallax
	local img = game.assets:getImage(par.imageKey)
	if not img then
		return
	end
	local iw, ih = img:getDimensions()
	local ww, hh = love.graphics.getDimensions()
	local ox = (game.camera.x * par.scrollFactorX) % iw
	local oy = (game.camera.y * par.scrollFactorY) % ih
	love.graphics.setColor(par.tint[1], par.tint[2], par.tint[3], par.tint[4] or 1)
	for x = -iw, ww + iw, iw do
		for y = -ih, hh + ih, ih do
			love.graphics.draw(img, x - ox, y - oy)
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function Play:draw(game)
	love.graphics.clear(0.05, 0.06, 0.08, 1)

	self:_drawPresentation(game)

	game.camera:attach()
	game.map:draw()
	game.entities:draw(game)
	for _, b in ipairs(self._bullets) do
		b:draw(game)
	end
	if self._editorOpen and self._editorManager then
		self._editorManager:drawWorld(game, self)
	end
	game.camera:detach()

	game.hud:draw(game)
	if self._editorOpen and self._editorManager then
		self._editorManager:drawUi(game, self)
	end
end

function Play:keypressed(key, scancode, isrepeat, game)
	if self._editorOpen and self._editorManager then
		if self._editorManager:keypressed(key, game, self) then
			return
		end
	end
end

function Play:mousepressed(x, y, button, game)
	if self._editorOpen and self._editorManager then
		self._editorManager:mousepressed(game, self, x, y, button)
	end
end

function Play:resize(w, h, game)
end

return Play

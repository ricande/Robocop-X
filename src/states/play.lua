--[[
	PlayState: orchestrates one play session only.
	Simulation (update) and presentation (draw) are kept in separate methods intentionally.
]]

local constants = require("core.constants")
local Player = require("entities.player")
local Bullet = require("entities.bullet")
local PhysicsSystem = require("systems.physics_system")
local CombatSystem = require("systems.combat_system")
local AnimationSystem = require("systems.animation_system")
local EntityRegistry = require("entities.registry")
local PauseState = require("states.pause")

local Play = {}
Play.__index = Play

function Play.new()
	return setmetatable({
		_bullets = {},
		_robot = nil,
	}, Play)
end

function Play:enter(game)
	local cfg = game.config
	game.entities:clear()
	self._bullets = {}

	game.map:loadEmpty(cfg.play.levelWidthTiles, cfg.play.levelHeightTiles)
	local tg = cfg.tiles.placeholder.groundQuadIndex
	local tw = cfg.tiles.placeholder.wallQuadIndex
	for x = 1, game.map.width do
		game.map:setTile(x, game.map.height, tg)
		game.map:setTile(x, game.map.height - 1, tg)
	end
	for y = 1, game.map.height do
		game.map:setTile(1, y, tw)
		game.map:setTile(game.map.width, y, tw)
	end

	local ts = constants.TILE_SIZE
	local px = ts * cfg.play.playerStart.tileX
	local py = ts * cfg.play.playerStart.tileY
	game.player = Player.new({ x = px, y = py, config = cfg })
	game.entities:add(game.player)

	self._robot = EntityRegistry.spawn(game, "robot", {
		x = ts * cfg.play.robotStart.tileX,
		y = ts * cfg.play.robotStart.tileY,
		config = cfg,
	})
end

function Play:exit(game)
	self._robot = nil
	self._bullets = {}
	game.player = nil
	game.entities:clear()
	game.map:loadEmpty(0, 0)
end

function Play:_updateSimulation(dt, game)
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
	if self._robot then
		game.collision:resolveEntity(self._robot, dt)
	end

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

	if self._robot then
		CombatSystem.resolveBulletImpacts(self._bullets, { self._robot })
		if self._robot.dead then
			game.entities:remove(self._robot)
			game.entities:flushPendingRemovals()
			self._robot = nil
		end
	end

	if game.player then
		AnimationSystem.update(game.player, dt)
	end
	if self._robot then
		AnimationSystem.update(self._robot, dt)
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
	game.camera:detach()

	game.hud:draw(game)
end

function Play:keypressed(key, scancode, isrepeat, game)
end

function Play:resize(w, h, game)
end

return Play

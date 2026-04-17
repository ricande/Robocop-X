local EnemyBase = require("entities.enemy_base")
local SheetAnimator = require("animation.sheet_animator")

local RobotEnemy = {}
RobotEnemy.__index = RobotEnemy
setmetatable(RobotEnemy, { __index = EnemyBase })

function RobotEnemy.new(opts)
	opts = opts or {}
	local cfg = opts.config
	if not cfg then
		error("entities.robot_enemy: opts.config is required")
	end

	local self = EnemyBase.new({
		x = opts.x,
		y = opts.y,
		w = opts.w,
		h = opts.h,
		hp = opts.hp or cfg.enemy.defaultHp,
	})
	setmetatable(self, RobotEnemy)

	self._patrolDir = 1
	self._patrolSpeed = opts.patrolSpeed or cfg.enemy.defaultPatrolSpeed
	self.facing = 1
	self.spriteTint = { 1, 0.78, 0.78 }
	self.spriteAnimator = SheetAnimator.new(cfg.animation.robotCharacter)
	return self
end

function RobotEnemy:updateAI(dt, game)
	self.vx = self._patrolDir * self._patrolSpeed
	self.facing = self._patrolDir >= 0 and 1 or -1
	if game and game.collision then
		local dir = self._patrolDir
		local probeX = self.x + self.w * 0.5 + dir * (self.w * 0.5 + 2)
		local probeY = self.y + self.h + 2
		local aheadSolid = game.collision:solidAtWorld(probeX, self.y + self.h * 0.5)
		local floorAhead = game.collision:solidAtWorld(probeX, probeY)
		if aheadSolid or not floorAhead then
			self._patrolDir = -self._patrolDir
		end
	end
end

function RobotEnemy:draw(game)
	if self.dead then
		return
	end
	if not game then
		return
	end
	self.spriteAnimator:draw(self, game.assets, game.config.render)
end

return RobotEnemy

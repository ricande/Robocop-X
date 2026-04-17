local EnemyBase = {}
EnemyBase.__index = EnemyBase

function EnemyBase.new(opts)
	opts = opts or {}
	local self = setmetatable({
		x = opts.x or 0,
		y = opts.y or 0,
		w = opts.w or 28,
		h = opts.h or 44,
		vx = 0,
		vy = 0,
		hp = opts.hp or 10,
		dead = false,
	}, EnemyBase)
	return self
end

function EnemyBase:updateAI(dt, game)
end

function EnemyBase:update(dt, game)
	if self.dead then
		return
	end
	self:updateAI(dt, game)
end

function EnemyBase:draw(game)
	if self.dead then
		return
	end
	love.graphics.setColor(0.85, 0.35, 0.35, 1)
	love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)
	love.graphics.setColor(1, 1, 1, 1)
end

function EnemyBase:takeDamage(amount)
	self.hp = self.hp - (amount or 0)
	if self.hp <= 0 then
		self.dead = true
	end
end

return EnemyBase

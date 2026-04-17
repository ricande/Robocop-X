local Bullet = {}
Bullet.__index = Bullet

function Bullet.new(opts)
	opts = opts or {}
	local cfg = opts.config
	if not cfg then
		error("entities.bullet: opts.config is required")
	end
	local bcfg = cfg.play.bullet

	return setmetatable({
		_config = cfg,
		x = opts.x or 0,
		y = opts.y or 0,
		w = opts.w or 6,
		h = opts.h or 4,
		vx = opts.vx or 0,
		vy = opts.vy or 0,
		lifetime = opts.lifetime or bcfg.lifetime,
		dead = false,
		damage = opts.damage or bcfg.damage,
		owner = opts.owner,
		affectedByGravity = false,
		skipTileCollision = true,
	}, Bullet)
end

function Bullet:update(dt, game)
	if self.dead then
		return
	end
	self.lifetime = self.lifetime - dt
	if self.lifetime <= 0 then
		self.dead = true
		return
	end

	self.x = self.x + self.vx * dt
	self.y = self.y + self.vy * dt

	if game and game.collision then
		local cx = self.x + self.w * 0.5
		local cy = self.y + self.h * 0.5
		if game.collision:solidAtWorld(cx, cy) then
			self.dead = true
			return
		end
	end
end

function Bullet:draw(game)
	if self.dead then
		return
	end
	local cfg = self._config
	local assets = game and game.assets
	local img = assets and assets:getImage("industrial_tiles_main")
	local quads = assets and assets:getTilesetQuadsMain()
	local r = cfg.render.bullet
	local q = quads and quads[r.tileQuadIndex]
	if img and q then
		love.graphics.setColor(r.tint[1], r.tint[2], r.tint[3], r.tint[4] or 1)
		love.graphics.draw(
			img,
			q,
			self.x + self.w * 0.5,
			self.y + self.h * 0.5,
			0,
			r.scale,
			r.scale,
			r.quadOrigin,
			r.quadOrigin
		)
	else
		love.graphics.setColor(1, 0.92, 0.35, 1)
		love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Bullet

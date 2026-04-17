local PlaceableProp = {}
PlaceableProp.__index = PlaceableProp

local KINDS = {
	barrel = { w = 28, h = 44, color = { 0.55, 0.35, 0.15, 1 } },
	crate = { w = 30, h = 30, color = { 0.42, 0.4, 0.36, 1 } },
}

function PlaceableProp.new(opts)
	opts = opts or {}
	local kind = opts.placeableKind or "crate"
	local def = KINDS[kind] or KINDS.crate
	return setmetatable({
		x = opts.x or 0,
		y = opts.y or 0,
		w = def.w,
		h = def.h,
		vx = 0,
		vy = 0,
		onGround = false,
		_color = def.color,
		placeableKind = kind,
	}, PlaceableProp)
end

function PlaceableProp:update(dt, game)
end

function PlaceableProp:draw(game)
	love.graphics.setColor(self._color[1], self._color[2], self._color[3], self._color[4])
	love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)
	love.graphics.setColor(1, 1, 1, 1)
end

return PlaceableProp

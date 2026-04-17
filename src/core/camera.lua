local Camera = {}
Camera.__index = Camera

function Camera.new()
	return setmetatable({
		x = 0,
		y = 0,
		scale = 1,
		rotation = 0,
	}, Camera)
end

function Camera:setPosition(x, y)
	self.x = x or self.x
	self.y = y or self.y
end

function Camera:setScale(s)
	self.scale = s or 1
end

function Camera:attach()
	love.graphics.push()
	love.graphics.translate(
		math.floor(love.graphics.getWidth() * 0.5 + 0.5),
		math.floor(love.graphics.getHeight() * 0.5 + 0.5)
	)
	love.graphics.rotate(self.rotation)
	love.graphics.scale(self.scale, self.scale)
	love.graphics.translate(-math.floor(self.x + 0.5), -math.floor(self.y + 0.5))
end

function Camera:detach()
	love.graphics.pop()
end

function Camera:screenToWorld(sx, sy)
	local ww, hh = love.graphics.getDimensions()
	local cx = ww * 0.5
	local cy = hh * 0.5
	local s = self.scale
	local wx = (sx - cx) / s + self.x
	local wy = (sy - cy) / s + self.y
	return wx, wy
end

return Camera

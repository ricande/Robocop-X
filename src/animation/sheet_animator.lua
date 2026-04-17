--[[
	Generic spritesheet playback from config-driven sequence definitions.
	Does not load images — uses AssetManager + quad list keys from config.
]]

local SheetAnimator = {}
SheetAnimator.__index = SheetAnimator

local function resolvePhase(entity, def)
	if not entity.onGround then
		return "air"
	end
	if math.abs(entity.vx or 0) > def.walkVelocityThreshold then
		return "walk"
	end
	return "idle"
end

function SheetAnimator.new(characterDef)
	return setmetatable({
		_def = characterDef,
		_phase = "idle",
		_timeInPhase = 0,
	}, SheetAnimator)
end

function SheetAnimator:update(dt, entity)
	local phase = resolvePhase(entity, self._def)
	if phase ~= self._phase then
		self._phase = phase
		self._timeInPhase = 0
	else
		self._timeInPhase = self._timeInPhase + dt
	end
end

local function pickFrame(seq, t)
	if seq.mode == "static" then
		return seq.frameIndex or 1
	end
	if seq.mode == "loop" then
		return (math.floor(t * seq.fps) % seq.frameCount) + 1
	end
	if seq.mode == "clamp" then
		return math.min(seq.frameCount, math.floor(t * seq.fps) + 1)
	end
	return 1
end

function SheetAnimator:draw(entity, assets, renderConfig)
	renderConfig = renderConfig or {}
	local origin = renderConfig.robotSprite or { originX = 16, originY = 32 }
	local seq = self._def.sequences[self._phase]
	if not seq or not assets then
		love.graphics.setColor(0.35, 0.75, 0.95, 1)
		love.graphics.rectangle("fill", entity.x, entity.y, entity.w, entity.h)
		love.graphics.setColor(1, 1, 1, 1)
		return
	end

	local image = assets:getImage(seq.sheetKey)
	local quads = assets:getQuadList(seq.quadListKey)
	local frame = pickFrame(seq, self._timeInPhase)
	local q = quads and quads[frame]

	if not q or not image then
		love.graphics.setColor(0.35, 0.75, 0.95, 1)
		love.graphics.rectangle("fill", entity.x, entity.y, entity.w, entity.h)
		love.graphics.setColor(1, 1, 1, 1)
		return
	end

	local footX = entity.x + entity.w * 0.5
	local footY = entity.y + entity.h
	local facing = entity.facing or 1

	if entity.spriteTint then
		local t = entity.spriteTint
		love.graphics.setColor(t[1], t[2], t[3], 1)
	else
		love.graphics.setColor(1, 1, 1, 1)
	end

	love.graphics.draw(image, q, footX, footY, 0, facing, 1, origin.originX, origin.originY)
	love.graphics.setColor(1, 1, 1, 1)
end

return SheetAnimator

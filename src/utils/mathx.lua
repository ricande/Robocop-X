local M = {}

function M.lerp(a, b, t)
	return a + (b - a) * t
end

function M.sign(x)
	if x < 0 then
		return -1
	end
	if x > 0 then
		return 1
	end
	return 0
end

function M.approach(x, target, maxDelta)
	if x < target then
		return math.min(x + maxDelta, target)
	end
	if x > target then
		return math.max(x - maxDelta, target)
	end
	return x
end

return M

local Timer = {}
Timer.__index = Timer

function Timer.new()
	return setmetatable({
		_time = 0,
		_after = {},
		_every = {},
	}, Timer)
end

function Timer:update(dt)
	self._time = self._time + dt

	for i = #self._after, 1, -1 do
		local job = self._after[i]
		job.t = job.t - dt
		if job.t <= 0 then
			job.fn()
			table.remove(self._after, i)
		end
	end

	for _, job in ipairs(self._every) do
		job.acc = job.acc + dt
		while job.acc >= job.period do
			job.acc = job.acc - job.period
			job.fn()
		end
	end
end

function Timer:clear()
	self._after = {}
	self._every = {}
end

function Timer:after(delay, fn)
	table.insert(self._after, { t = delay, fn = fn })
end

function Timer:every(period, fn)
	table.insert(self._every, { period = period, acc = 0, fn = fn })
end

function Timer:now()
	return self._time
end

return Timer

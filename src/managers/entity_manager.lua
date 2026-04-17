local EntityManager = {}
EntityManager.__index = EntityManager

function EntityManager.new()
	return setmetatable({
		_entities = {},
		_pendingRemove = {},
	}, EntityManager)
end

function EntityManager:add(entity)
	table.insert(self._entities, entity)
	return entity
end

function EntityManager:remove(entity)
	self._pendingRemove[entity] = true
end

function EntityManager:flushPendingRemovals()
	self:_flushRemoves()
end

function EntityManager:clear()
	self._entities = {}
	self._pendingRemove = {}
end

function EntityManager:_flushRemoves()
	if next(self._pendingRemove) == nil then
		return
	end
	local nextList = {}
	for _, e in ipairs(self._entities) do
		if not self._pendingRemove[e] then
			table.insert(nextList, e)
		elseif e.destroy then
			e:destroy()
		end
	end
	self._entities = nextList
	self._pendingRemove = {}
end

function EntityManager:update(dt, game)
	for _, e in ipairs(self._entities) do
		if e.update and not self._pendingRemove[e] then
			e:update(dt, game)
		end
	end
	self:_flushRemoves()
end

function EntityManager:draw(game)
	for _, e in ipairs(self._entities) do
		if e.draw and not self._pendingRemove[e] then
			e:draw(game)
		end
	end
end

function EntityManager:each(fn)
	for _, e in ipairs(self._entities) do
		fn(e)
	end
end

function EntityManager:count()
	return #self._entities
end

return EntityManager

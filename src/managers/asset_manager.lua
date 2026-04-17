local spriteGrid = require("utils.sprite_grid")

local AssetManager = {}
AssetManager.__index = AssetManager

function AssetManager.new(config)
	return setmetatable({
		_config = config,
		_images = {},
		_sounds = {},
		_quadLists = {},
	}, AssetManager)
end

function AssetManager:loadIndustrialPack()
	local images = self._config.assets.images
	for key, path in pairs(images) do
		self:loadImage(path, key)
	end

	for listKey, spec in pairs(self._config.assets.spriteGrids) do
		local img = self:getImage(spec.imageKey)
		self._quadLists[listKey] = spriteGrid.quadGrid(img, spec.cellW, spec.cellH)
	end
end

function AssetManager:getQuadList(name)
	return self._quadLists[name]
end

function AssetManager:getTilesetQuadsMain()
	return self._quadLists.tilesMain
end

function AssetManager:loadImage(path, key)
	key = key or path
	if self._images[key] then
		return self._images[key]
	end
	local ok, img = pcall(love.graphics.newImage, path)
	if not ok then
		error(("asset_manager: failed to load image '%s': %s"):format(path, tostring(img)))
	end
	img:setFilter("nearest", "nearest")
	self._images[key] = img
	return img
end

function AssetManager:getImage(key)
	return self._images[key]
end

function AssetManager:loadSound(path, key, static)
	key = key or path
	if self._sounds[key] then
		return self._sounds[key]
	end
	local t = static and "static" or "stream"
	local ok, src = pcall(love.audio.newSource, path, t)
	if not ok then
		error(("asset_manager: failed to load sound '%s': %s"):format(path, tostring(src)))
	end
	self._sounds[key] = src
	return src
end

function AssetManager:getSound(key)
	return self._sounds[key]
end

return AssetManager

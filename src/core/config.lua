--[[
	Game configuration (tuning, paths, feature flags).
	Physics / tile size live in core.constants — keep that file numeric & stable for systems.
]]

local M = {}

M.debug = {
	toggleAction = "debug_overlay",
	overlayShowsFps = true,
	overlayShowsEntityCount = true,
	overlayShowsBulletCount = true,
}

M.input = {
	bindings = {
		left = { "left", "a" },
		right = { "right", "d" },
		up = { "up", "w" },
		down = { "down", "s" },
		jump = { "space", "w" },
		fire = { "x" },
		pause = { "escape", "p" },
		confirm = { "return", "space" },
		debug_overlay = { "f3" },
		editor_toggle = { "f1" },
	},
}

M.assets = {
	images = {
		industrial_tiles_main = "assets/graphics/industrial/tiles/main.png",
		industrial_parallax_mid = "assets/graphics/industrial/tiles/parallax_mid.png",
		robot_walk_sheet = "assets/graphics/industrial/robot/walk.png",
		robot_jump_sheet = "assets/graphics/industrial/robot/jump.png",
	},
	spriteGrids = {
		tilesMain = { imageKey = "industrial_tiles_main", cellW = 32, cellH = 32 },
		robotWalk = { imageKey = "robot_walk_sheet", cellW = 32, cellH = 32 },
		robotJump = { imageKey = "robot_jump_sheet", cellW = 32, cellH = 32 },
	},
}

M.tiles = {
	emptyId = 0,
	placeholder = {
		groundQuadIndex = 20,
		wallQuadIndex = 7,
	},
	--[[
		Future: Tiled / external maps should map layer tile GIDs → quads or collision flags.
		Until then, map cells store quad indices directly for the industrial placeholder sheet.
	]]
}

M.parallax = {
	imageKey = "industrial_parallax_mid",
	scrollFactorX = 0.14,
	scrollFactorY = 0.1,
	tint = { 0.55, 0.58, 0.64, 1 },
}

M.play = {
	levelWidthTiles = 48,
	levelHeightTiles = 28,
	playerStart = { tileX = 4, tileY = 10 },
	robotStart = { tileX = 20, tileY = 10 },
	bullet = {
		speed = 520,
		lifetime = 1.5,
		damage = 5,
		-- nil = use player hitbox width when facing right
		spawnOffsetXWhenFacingRight = nil,
		spawnOffsetXWhenFacingLeft = -6,
		spawnOffsetYFactor = 0.45,
	},
}

M.animation = {
	robotCharacter = {
		walkVelocityThreshold = 35,
		sequences = {
			idle = {
				sheetKey = "robot_walk_sheet",
				quadListKey = "robotWalk",
				mode = "static",
				frameIndex = 1,
			},
			walk = {
				sheetKey = "robot_walk_sheet",
				quadListKey = "robotWalk",
				mode = "loop",
				fps = 10,
				frameCount = 6,
			},
			air = {
				sheetKey = "robot_jump_sheet",
				quadListKey = "robotJump",
				mode = "clamp",
				fps = 14,
				frameCount = 8,
			},
		},
	},
}

M.render = {
	robotSprite = {
		originX = 16,
		originY = 32,
	},
	bullet = {
		tileQuadIndex = 3,
		scale = 0.5,
		quadOrigin = 16,
		tint = { 1, 0.94, 0.55, 1 },
	},
}

M.enemy = {
	defaultPatrolSpeed = 60,
	defaultHp = 10,
}

M.player = {
	defaultHp = 100,
}

M.hud = {
	hpBarMax = 100,
}

M.editor = {
	defaultSaveFile = "assets/maps/playtest.lua",
	gridAlpha = 0.28,
	toggleAction = "editor_toggle",
}

return M

local constants = require("core.constants")
local SheetAnimator = require("animation.sheet_animator")

local Player = {}
Player.__index = Player

function Player.new(opts)
	opts = opts or {}
	local cfg = opts.config
	if not cfg then
		error("entities.player: opts.config is required (inject Game.config)")
	end

	return setmetatable({
		x = opts.x or 0,
		y = opts.y or 0,
		w = opts.w or 28,
		h = opts.h or 52,
		vx = 0,
		vy = 0,
		onGround = false,
		hp = opts.hp or cfg.player.defaultHp,
		facing = 1,
		spriteAnimator = SheetAnimator.new(cfg.animation.robotCharacter),
	}, Player)
end

function Player:update(dt, game)
end

function Player:applyInput(input)
	local move = 0
	if input:isActionDown("left") then
		move = move - 1
	end
	if input:isActionDown("right") then
		move = move + 1
	end
	if move ~= 0 then
		self.facing = move > 0 and 1 or -1
	end
	self.vx = move * constants.PLAYER_MOVE_SPEED

	if self.onGround and input:wasPressed("jump") then
		self.vy = -constants.PLAYER_JUMP_SPEED
		self.onGround = false
	end
end

function Player:draw(game)
	if not game then
		return
	end
	self.spriteAnimator:draw(self, game.assets, game.config.render)
end

return Player

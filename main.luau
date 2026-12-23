--!strict
-- Quick Swap (README.md).
--
-- Three things make a swap slow in Going Commando:
--   * a weapon does not fire until it has been in Ratchet's hand for 0.4 s (`ready`, below);
--   * some weapons also start with a wait of their own;
--   * a weapon that is still firing or recovering locks the hand, and the game drops a swap asked for
--     meanwhile rather than doing it late.
-- This mod skips the first two, and asks for a dropped swap again as soon as the shot is out.

-- What differs between the discs: where things are in game memory (the same in every level), and times
-- in ticks, of which PAL has 50 a second and NTSC 60.
type Disc = {
	level: number, -- i32, the current level, below 0 on the title screen
	ammo: number, -- i32 by item
	hero: number,
	ready: number, -- ticks in the hand from which a weapon fires
	fast: number, -- where that count starts with "Fast"
	remember: number, -- ticks a swap asked for too early is kept
	throw: number, -- from the ammo being spent until a glove lets go
	throw_decoy: number, -- the Decoy Glove's
}
local DISCS: { [string]: Disc } = {
	ntsc = { level = 0x1A79F0, ammo = 0x139688, hero = 0x189E20, ready = 23, fast = 13, remember = 45, throw = 20, throw_decoy = 12 }, -- v1.01
	ntsc2 = { level = 0x1A79F8, ammo = 0x139688, hero = 0x189E20, ready = 23, fast = 13, remember = 45, throw = 20, throw_decoy = 12 }, -- v2.00
	pal = { level = 0x1A7A78, ammo = 0x139708, hero = 0x189EA0, ready = 19, fast = 11, remember = 38, throw = 17, throw_decoy = 10 },
}
local disc = DISCS[openrac.version]
if disc == nil then
	error(`Quick Swap does not know this disc ({openrac.version})`)
end

local CURRENT_LEVEL = disc.level
local AMMO = disc.ammo
local HERO = disc.hero
local HERO_MOBY = HERO + 0x2290 -- u32, 0 while there is no hero
local HERO_MOVE = HERO + 0x2294 -- i32
local HAND_MOBY = HERO + 0x1220 -- u32, the item's own object
local HAND_LOCK = HERO + 0x1239 -- u8, kept above 0 by a weapon that is firing or recovering
local HAND_TICKS = HERO + 0x1240 -- i32, how long the item has been in his hand
local HAND_STATE = HERO + 0x1244 -- i32
local HAND_ITEM = HERO + 0x1248 -- i32
local REQUEST = HERO + 0x22C8 -- i32, the item to swap to, 0 for none
local WANTED = HERO + 0x22E4 -- i32, the last item asked for
local LOADING = HERO + 0x2338 -- i32, a swap waiting for the item's model

local IN_HAND = 2 -- HAND_STATE
local READY = disc.ready
local MOVE_CHOPPER = 131 -- throwing the Chopper's stars; the game takes no swap until it ends
local MOBY_DATA = 0x68 -- in an object, u32: the address of its own data
local REMEMBER = disc.remember

-- The items with ammo; the wrench, the gadgets and what he wears keep the game's timing.
local WEAPONS: { [number]: boolean } = {}
for _, item in { 12, 14, 17, 18, 22, 23, 24, 25, 26, 27, 28, 29, 30, 32, 37, 41, 42, 43, 44, 65 } do
	WEAPONS[item] = true
end

-- Ticks from the ammo being spent until the shot leaves the weapon; a swap before that loses it.
local RELEASE: { [number]: number } = {
	[12] = disc.throw, [17] = disc.throw, [41] = disc.throw, [32] = disc.throw_decoy, -- the gloves
	[28] = 9, -- the Plasma Coil: this and the next are the same count on every disc
	[23] = 2, [25] = 2, [26] = 2,
}

-- The Tesla Claw's own wait, in its data: i32, ticks.
local TESLA_CLAW = 18
local TESLA_CLAW_WAIT = 0x2C

-- Where in its data a weapon counts down to its next shot: f32, seconds.
local COOLDOWNS: { [number]: number } = {
	[23] = 0x04, [24] = 0x00, [25] = 0x08, [26] = 0x00, [27] = 0x00,
	[28] = 0x00, [30] = 0x0C, [42] = 0x20, [43] = 0x00, [44] = 0x00,
}

local START = ({ instant = READY, fast = disc.fast, game = 0 })[openrac.setting("raise") :: string] or READY
local CANCEL = openrac.setting("cancel") :: boolean

local held = 0 -- the item in his hand at the last tick
local shells = 0 -- its ammo at the last tick
local leaving = 0 -- ticks until its shot has left
local loaded = 0 -- its ammo when its hand lock began: less now means that the shot is out
local waiting = 0 -- ticks since a swap was dropped
local ours = false -- it was dropped because this mod held the hand for the shot

local function forget()
	held, shells, leaving, loaded, waiting, ours = 0, 0, 0, 0, 0, false
end

openrac.on_frame(function()
	if openrac.read("i32", CURRENT_LEVEL) < 0 or openrac.read("u32", HERO_MOBY) == 0 then
		forget()
		return
	end
	local item = openrac.read("i32", HAND_ITEM)
	if openrac.read("i32", HAND_STATE) ~= IN_HAND or not WEAPONS[item]
		or openrac.read("u32", HAND_MOBY) == 0
	then
		forget()
		return
	end

	local moby = openrac.read("u32", HAND_MOBY)
	local drawn = item ~= held -- it came out in this tick
	held = item
	if drawn and START == READY then
		local data = openrac.read("u32", moby + MOBY_DATA)
		local cooldown = COOLDOWNS[item]
		if cooldown ~= nil and openrac.read("f32", data + cooldown) > 0 then
			openrac.write("f32", data + cooldown, 0)
		end
		if item == TESLA_CLAW and openrac.read("i32", data + TESLA_CLAW_WAIT) > 1 then
			openrac.write("i32", data + TESLA_CLAW_WAIT, 1)
		end
	end
	if openrac.read("i32", HAND_TICKS) < START then
		openrac.write("i32", HAND_TICKS, START)
	end

	if not CANCEL then
		return
	end
	local ammo = openrac.read("i32", AMMO + item * 4)
	if drawn then
		leaving = 0
	elseif ammo < shells then
		leaving = RELEASE[item] or 0
	elseif leaving > 0 then
		leaving -= 1
	end
	shells = ammo
	if leaving > 0 then
		openrac.write("u8", HAND_LOCK, 2) -- as the other weapons do while they fire
	end
	local locked = openrac.read("u8", HAND_LOCK) > 0
	if drawn or not locked then
		loaded = ammo
	end

	-- A dropped swap leaves the item asked for in WANTED, and nothing under way. One to the wrench or a
	-- gadget is asked for again only if the game itself would have taken it.
	local wanted = openrac.read("i32", WANTED)
	if wanted == item or wanted <= 0
		or openrac.read("i32", REQUEST) ~= 0
		or openrac.read("i32", LOADING) ~= 0
	then
		waiting, ours = 0, false
		return
	end
	ours = ours or leaving > 0
	if not WEAPONS[wanted] and not ours then
		return
	end
	waiting += 1
	if waiting > REMEMBER then
		return
	end
	local shot_out = ammo < loaded and openrac.read("i32", HERO_MOVE) ~= MOVE_CHOPPER
	if leaving > 0 or (locked and not shot_out) then
		return
	end
	openrac.write("u8", HAND_LOCK, 0)
	openrac.write("i32", WANTED, item) -- the game ignores a request for what it was last asked for
	openrac.write("i32", REQUEST, wanted)
	waiting, ours = 0, false
end)

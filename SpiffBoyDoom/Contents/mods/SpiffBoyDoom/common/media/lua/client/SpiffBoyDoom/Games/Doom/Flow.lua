-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Data/Info"
require "SpiffBoyDoom/Games/Doom/Data/InfoStateNames"
require "SpiffBoyDoom/Games/Doom/Data/InfoStates"
require "SpiffBoyDoom/Games/Doom/Input"
require "SpiffBoyDoom/Games/Doom/Data/Content/Texts"

local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local Input = SpiffBoyDoom.Doom.Input

local Flow = {}
SpiffBoyDoom.Doom.Flow = Flow

local floor = math.floor

Flow.PST_LIVE = 0
Flow.PST_DEAD = 1
Flow.PST_REBORN = 2
Flow.SLOTS = 6
Flow.SKILL_NIGHTMARE = 4
Flow.VOLUMES = { "music", "weapons", "monsters", "player", "world" }
Flow.VOLUME_STEPS = 10

local NUMWEAPONS = 9
local NUMAMMO = 4
local NUMPOWERS = 6
local NUMCARDS = 6
local WP_FIST = 0
local WP_PISTOL = 1
local AM_CLIP = 0
local MAXAMMO = { [0] = 200, 50, 300, 50 }
local EPISODES = 4
local MAPS_PER_EPISODE = 9
local SECRET_RETURN = { 3, 5, 6, 2 }
local FAST_STATES_FIRST = "S_SARG_RUN1"
local FAST_STATES_LAST = "S_SARG_PAIN2"
local FAST_MISSILES = { "MT_BRUISERSHOT", "MT_HEADSHOT", "MT_TROOPSHOT" }
local FAST_MISSILE_SPEED = 20

local normalTics = nil
local normalSpeeds = nil
local fastApplied = false

--- Returns a fresh engine state, before the cache is ready and any game starts.
function Flow.newState()
    return {
        gamestate = "boot",
        gameskill = 2,
        gameepisode = 1,
        gamemap = 1,
        gameaction = false,
        secretexit = false,
        usergame = false,
        respawnmonsters = false,
        fastparm = false,
        nomonsters = false,
        rndindex = 0,
        prndindex = 0,
        ticAccum = 0,
        gametic = 0,
        levelstarttic = 0,
        automapactive = false,
        showMessages = true,
        player = Flow.newPlayer(),
        level = nil,
        levelStart = nil,
        wminfo = nil,
        input = Input.newState(),
        options = Flow.defaultOptions(),
        optionsChanged = false,
    }
end

--- Returns a list of the given size from index 0, every entry set to the given value.
local function filled(count, value)
    local list = {}
    for i = 0, count - 1 do
        list[i] = value
    end
    return list
end

--- Returns a player_t of DOOM with every field cleared, as memset does.
function Flow.newPlayer()
    return {
        mo = nil,
        playerstate = Flow.PST_LIVE,
        cmd = { forwardmove = 0, sidemove = 0, angleturn = 0, buttons = 0 },
        viewz = 0, viewheight = 0, deltaviewheight = 0, bob = 0,
        health = 0, armorpoints = 0, armortype = 0,
        powers = filled(NUMPOWERS, 0),
        cards = filled(NUMCARDS, false),
        backpack = false,
        frags = filled(4, 0),
        readyweapon = WP_FIST, pendingweapon = WP_FIST,
        weaponowned = filled(NUMWEAPONS, false),
        ammo = filled(NUMAMMO, 0),
        maxammo = filled(NUMAMMO, 0),
        attackdown = false, usedown = false,
        cheats = 0, refire = 0,
        killcount = 0, itemcount = 0, secretcount = 0,
        message = nil,
        damagecount = 0, bonuscount = 0,
        attacker = nil,
        extralight = 0, fixedcolormap = 0, colormap = 0,
        psprites = { { tics = 0, sx = 0, sy = 0 }, { tics = 0, sx = 0, sy = 0 } },
        didsecret = false,
    }
end

--- Clears a player in place and gives the start of a life: full health, fist and pistol, 50 bullets; keeps the counts of the level, as G_PlayerReborn.
function P.G_PlayerReborn()
    local player = P.game.player
    local killcount, itemcount, secretcount = player.killcount, player.itemcount, player.secretcount
    local fresh = Flow.newPlayer()
    for key in pairs(player) do
        player[key] = nil
    end
    for key, value in pairs(fresh) do
        player[key] = value
    end
    player.killcount = killcount
    player.itemcount = itemcount
    player.secretcount = secretcount
    player.usedown = true
    player.attackdown = true
    player.playerstate = Flow.PST_LIVE
    player.health = P.MAXHEALTH
    player.readyweapon = WP_PISTOL
    player.pendingweapon = WP_PISTOL
    player.weaponowned[WP_FIST] = true
    player.weaponowned[WP_PISTOL] = true
    player.ammo[AM_CLIP] = 50
    for i = 0, NUMAMMO - 1 do
        player.maxammo[i] = MAXAMMO[i]
    end
end

--- Halves the tics of the demon states and speeds up three missiles on nightmare, and puts them back on the other skills, as G_InitNew.
function P.G_ApplySkillSpeeds(skill)
    local fast = skill == Flow.SKILL_NIGHTMARE
    if normalTics == nil then
        normalTics = {}
        for s = Info[FAST_STATES_FIRST], Info[FAST_STATES_LAST] do
            normalTics[s] = Info.stateTics[s]
        end
        normalSpeeds = {}
        for i = 1, #FAST_MISSILES do
            local t = Info[FAST_MISSILES[i]]
            normalSpeeds[t] = Info.mobjinfo[t].speed
        end
    end
    if fast == fastApplied then
        return
    end
    fastApplied = fast
    for s = Info[FAST_STATES_FIRST], Info[FAST_STATES_LAST] do
        if fast then
            Info.stateTics[s] = floor(normalTics[s] / 2)
        else
            Info.stateTics[s] = normalTics[s]
        end
    end
    for t, speed in pairs(normalSpeeds) do
        if fast then
            Info.mobjinfo[t].speed = FAST_MISSILE_SPEED
        else
            Info.mobjinfo[t].speed = speed
        end
    end
end

--- Sets the skill, the episode and the map of a new game, clears the random tables and the automap, as the first half of G_InitNew.
local function startGame(skill, episode, map)
    local game = P.game
    if skill > Flow.SKILL_NIGHTMARE then
        skill = Flow.SKILL_NIGHTMARE
    end
    if skill < 0 then
        skill = 0
    end
    if episode < 1 then
        episode = 1
    end
    if episode > EPISODES then
        episode = EPISODES
    end
    if map < 1 then
        map = 1
    end
    if map > MAPS_PER_EPISODE then
        map = MAPS_PER_EPISODE
    end
    game.rndindex = 0
    game.prndindex = 0
    game.respawnmonsters = skill == Flow.SKILL_NIGHTMARE
    P.G_ApplySkillSpeeds(skill)
    game.usergame = true
    game.automapactive = false
    game.gameepisode = episode
    game.gamemap = map
    game.gameskill = skill
    game.gameaction = false
    game.secretexit = false
end

--- Starts a new game on the given skill, episode and map with a reborn player, as G_InitNew.
function P.G_InitNew(skill, episode, map)
    startGame(skill, episode, map)
    P.game.player = Flow.newPlayer()
    P.game.player.playerstate = Flow.PST_REBORN
    P.G_DoLoadLevel()
end

--- Returns the inventory of the player at the start of the level, the part of the game a saved game keeps.
local function levelStartOf(game)
    local player = game.player
    local start = {
        episode = game.gameepisode, map = game.gamemap, skill = game.gameskill,
        health = player.health, armor = player.armorpoints, armortype = player.armortype,
        ready = player.readyweapon, backpack = player.backpack,
        weapons = {}, ammo = {}, maxammo = {},
    }
    for i = 0, NUMWEAPONS - 1 do
        start.weapons[i + 1] = player.weaponowned[i] and true or false
    end
    for i = 0, NUMAMMO - 1 do
        start.ammo[i + 1] = player.ammo[i]
        start.maxammo[i + 1] = player.maxammo[i]
    end
    return start
end

--- Loads the current map of the game, spawns its things and the player, clears the message line, starts the view again at its finest level of detail and starts its music, as G_DoLoadLevel and HU_Start.
function P.G_DoLoadLevel()
    local game = P.game
    game.levelstarttic = game.gametic
    game.gamestate = "level"
    if game.player.playerstate == Flow.PST_DEAD then
        game.player.playerstate = Flow.PST_REBORN
    end
    for i = 0, 3 do
        game.player.frags[i] = 0
    end
    P.P_SetupLevel(game.gameepisode, game.gamemap, game.gameskill)
    P.bind(game)
    game.gameaction = false
    game.automapactive = false
    game.hud = nil
    game.viewLevel, game.viewHold, game.viewFails, game.viewTried = nil, nil, nil, nil
    game.player.message = nil
    Input.clear(game)
    game.levelStart = levelStartOf(game)
    P.S_ChangeMusic("e" .. game.gameepisode .. "m" .. game.gamemap, true)
end

--- Asks for the end of the level by its normal exit, as G_ExitLevel.
function P.G_ExitLevel()
    P.game.secretexit = false
    P.game.gameaction = "completed"
end

--- Asks for the end of the level by its secret exit, as G_SecretExitLevel.
function P.G_SecretExitLevel()
    P.game.secretexit = true
    P.game.gameaction = "completed"
end

--- Takes from the player what does not cross levels: powers, keys, invisibility, flashes and palette counts, as G_PlayerFinishLevel.
function P.G_PlayerFinishLevel()
    local player = P.game.player
    for i = 0, NUMPOWERS - 1 do
        player.powers[i] = 0
    end
    for i = 0, NUMCARDS - 1 do
        player.cards[i] = false
    end
    local mo = player.mo
    if mo and floor(mo.flags / P.MF_SHADOW) % 2 == 1 then
        mo.flags = mo.flags - P.MF_SHADOW
    end
    player.extralight = 0
    player.fixedcolormap = 0
    player.damagecount = 0
    player.bonuscount = 0
end

--- Ends the level: the finale after E1M8, otherwise the intermission toward the next map, the secret map or back from it, as G_DoCompleted.
function P.G_DoCompleted()
    local game = P.game
    game.gameaction = false
    P.G_PlayerFinishLevel()
    game.automapactive = false
    if game.level then
        game.prndindex = game.level.prndindex
    end
    if game.gamemap == 8 then
        SpiffBoyDoom.Doom.Screens.Finale.start(game)
        return
    end
    if game.gamemap == 9 then
        game.player.didsecret = true
    end
    local nextMap
    if game.secretexit then
        nextMap = 8
    elseif game.gamemap == 9 then
        nextMap = SECRET_RETURN[game.gameepisode]
    else
        nextMap = game.gamemap
    end
    local level = game.level
    local player = game.player
    game.wminfo = {
        didsecret = player.didsecret,
        epsd = game.gameepisode - 1,
        last = game.gamemap - 1,
        next = nextMap,
        maxkills = level.totalkills,
        maxitems = level.totalitems,
        maxsecret = level.totalsecrets,
        partime = 35 * SpiffBoyDoom.Doom.Content.pars[game.gameepisode][game.gamemap],
        skills = player.killcount,
        sitems = player.itemcount,
        ssecret = player.secretcount,
        stime = level.leveltime,
    }
    game.gamestate = "intermission"
    SpiffBoyDoom.Doom.Screens.Intermission.start(game, game.wminfo)
end

--- Asks for the next level once the intermission ends, marking the secret visit, as G_WorldDone.
function P.G_WorldDone()
    local game = P.game
    game.gameaction = "worlddone"
    if game.secretexit then
        game.player.didsecret = true
    end
end

--- Loads the map the intermission announced, as G_DoWorldDone.
function P.G_DoWorldDone()
    local game = P.game
    game.gamestate = "level"
    game.gamemap = game.wminfo.next + 1
    P.G_DoLoadLevel()
    game.gameaction = false
end

--- Handles what a game tic of a level asked for: the reborn of a dead player, the end of the level.
function Flow.afterTic(game)
    if game.player.playerstate == Flow.PST_REBORN then
        if game.level then
            game.prndindex = game.level.prndindex
        end
        P.G_DoLoadLevel()
        return
    end
    if game.gameaction == "completed" then
        P.G_DoCompleted()
    end
end

--- Handles what a game tic of the intermission asked for: the next level.
function Flow.afterIntermissionTic(game)
    if game.gameaction == "worlddone" then
        P.G_DoWorldDone()
    end
end

--- Returns true when the value is a whole number from low to high.
local function isWhole(value, low, high)
    return type(value) == "number" and value == floor(value) and value >= low and value <= high
end

--- Returns the options of a new cartridge: messages shown and every volume at its last step.
function Flow.defaultOptions()
    local options = { messages = true }
    for i = 1, #Flow.VOLUMES do
        options[Flow.VOLUMES[i]] = Flow.VOLUME_STEPS
    end
    return options
end

--- Returns the options of the cartridge read from its save, checked.
function Flow.readOptions(save)
    local options = Flow.defaultOptions()
    local saved = save.options
    if type(saved) ~= "table" then
        return options
    end
    if type(saved.messages) == "boolean" then
        options.messages = saved.messages
    end
    for i = 1, #Flow.VOLUMES do
        local key = Flow.VOLUMES[i]
        if isWhole(saved[key], 0, Flow.VOLUME_STEPS) then
            options[key] = saved[key]
        end
    end
    return options
end

--- Returns true when two sets of options hold the same values.
function Flow.sameOptions(a, b)
    if a.messages ~= b.messages then
        return false
    end
    for i = 1, #Flow.VOLUMES do
        if a[Flow.VOLUMES[i]] ~= b[Flow.VOLUMES[i]] then
            return false
        end
    end
    return true
end

--- Writes the options of the game into the save.
function Flow.writeOptions(save, options)
    local saved = { messages = options.messages }
    for i = 1, #Flow.VOLUMES do
        saved[Flow.VOLUMES[i]] = options[Flow.VOLUMES[i]]
    end
    save.options = saved
end

--- Returns the saved game of a slot read from the save and checked, or nil when the slot is empty or broken.
function Flow.readSlot(save, slot)
    local slots = save.slots
    if type(slots) ~= "table" then
        return nil
    end
    local saved = slots[slot]
    if type(saved) ~= "table" then
        return nil
    end
    if not (isWhole(saved.episode, 1, EPISODES) and isWhole(saved.map, 1, MAPS_PER_EPISODE) and isWhole(saved.skill, 0, Flow.SKILL_NIGHTMARE)) then
        return nil
    end
    if not (isWhole(saved.health, 1, 200) and isWhole(saved.armor, 0, 200) and isWhole(saved.armortype, 0, 2) and isWhole(saved.ready, 0, NUMWEAPONS - 1)) then
        return nil
    end
    if type(saved.backpack) ~= "boolean" or type(saved.weapons) ~= "table" or type(saved.ammo) ~= "table" or type(saved.maxammo) ~= "table" then
        return nil
    end
    local slotData = {
        episode = 1, map = saved.map, skill = saved.skill, health = saved.health, armor = saved.armor,
        armortype = saved.armortype, ready = saved.ready, backpack = saved.backpack,
        weapons = {}, ammo = {}, maxammo = {},
    }
    for i = 1, NUMWEAPONS do
        if type(saved.weapons[i]) ~= "boolean" then
            return nil
        end
        slotData.weapons[i] = saved.weapons[i]
    end
    for i = 1, NUMAMMO do
        local maxammo = saved.maxammo[i]
        if not isWhole(maxammo, 0, MAXAMMO[i - 1] * 2) or not isWhole(saved.ammo[i], 0, maxammo) then
            return nil
        end
        slotData.maxammo[i] = maxammo
        slotData.ammo[i] = saved.ammo[i]
    end
    if not slotData.weapons[slotData.ready + 1] then
        return nil
    end
    return slotData
end

--- Writes the start of the current level into a slot of the save.
function Flow.writeSlot(save, slot, start)
    if type(save.slots) ~= "table" then
        save.slots = {}
    end
    local weapons, ammo, maxammo = {}, {}, {}
    for i = 1, NUMWEAPONS do
        weapons[i] = start.weapons[i]
    end
    for i = 1, NUMAMMO do
        ammo[i] = start.ammo[i]
        maxammo[i] = start.maxammo[i]
    end
    save.slots[slot] = {
        episode = start.episode, map = start.map, skill = start.skill,
        health = start.health, armor = start.armor, armortype = start.armortype,
        ready = start.ready, backpack = start.backpack,
        weapons = weapons, ammo = ammo, maxammo = maxammo,
    }
end

--- Returns the name a slot shows: its map, such as E1M3.
function Flow.slotName(slotData)
    return "E" .. slotData.episode .. "M" .. slotData.map
end

--- Starts the level a saved game holds, with the player it holds, as loading a game.
function Flow.loadSlot(game, slotData)
    P.bind(game)
    startGame(slotData.skill, slotData.episode, slotData.map)
    local player = Flow.newPlayer()
    game.player = player
    player.playerstate = Flow.PST_LIVE
    player.health = slotData.health
    player.armorpoints = slotData.armor
    player.armortype = slotData.armortype
    player.backpack = slotData.backpack
    for i = 0, NUMWEAPONS - 1 do
        player.weaponowned[i] = slotData.weapons[i + 1]
    end
    for i = 0, NUMAMMO - 1 do
        player.ammo[i] = slotData.ammo[i + 1]
        player.maxammo[i] = slotData.maxammo[i + 1]
    end
    player.readyweapon = slotData.ready
    player.pendingweapon = slotData.ready
    player.usedown = true
    player.attackdown = true
    P.G_DoLoadLevel()
end

--- Ends the game and goes back to the title pages, as D_StartTitle.
function Flow.startTitle(game)
    game.usergame = false
    game.gameaction = false
    game.automapactive = false
    game.level = nil
    P.bind(game)
    SpiffBoyDoom.Doom.Screens.Pages.start(game)
end

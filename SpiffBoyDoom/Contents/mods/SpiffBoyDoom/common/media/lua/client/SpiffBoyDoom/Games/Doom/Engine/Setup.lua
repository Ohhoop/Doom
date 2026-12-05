-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"
require "SpiffBoyDoom/Games/Doom/Engine/Maps"

local P = SpiffBoyDoom.Doom.P
local Maps = SpiffBoyDoom.Doom.Maps

--- Returns the dynamic sectors of a level, copied from the static values of its map.
local function dynamicSectors(map)
    local list = {}
    for i = 1, #map.sectors do
        local s = map.sectors[i]
        list[i] = {
            index = i,
            floorheight = s.floorheight,
            ceilingheight = s.ceilingheight,
            floorpic = s.floorpic,
            ceilingpic = s.ceilingpic,
            lightlevel = s.lightlevel,
            special = s.special,
            tag = s.tag,
            specialdata = nil,
            soundtarget = nil,
            soundtraversed = 0,
            validcount = 0,
        }
    end
    return list
end

--- Builds the level of the given episode, map and skill: dynamic sectors, lines and sides, things, player and specials.
function P.P_SetupLevel(episode, mapnumber, skill)
    local game = P.game
    local name = "E" .. tostring(episode) .. "M" .. tostring(mapnumber)
    local map = Maps.get(name)
    game.gameskill = skill
    game.gameepisode = episode
    game.gamemap = mapnumber
    local player = game.player
    player.killcount = 0
    player.secretcount = 0
    player.itemcount = 0
    player.viewz = 1
    local level = {
        mapName = name,
        leveltime = 0,
        prndindex = game.prndindex,
        sectors = dynamicSectors(map),
        lineSpecial = {},
        lineMapped = {},
        sideTop = {},
        sideMid = {},
        sideBottom = {},
        mobjs = {},
        thinkers = {},
        buttons = {},
        activeceilings = {},
        activeplats = {},
        player = player,
        totalkills = 0,
        totalitems = 0,
        totalsecrets = 0,
        validcount = 0,
        nextMobjId = 1,
    }
    for i = 1, #map.lines do
        level.lineSpecial[i] = map.lines[i].special
    end
    for i = 1, #map.sides do
        local side = map.sides[i]
        level.sideTop[i] = side.toptexture
        level.sideMid[i] = side.midtexture
        level.sideBottom[i] = side.bottomtexture
    end
    game.level = level
    P.level = level
    P.map = map
    P.P_RebuildLinks()
    for i = 1, #map.things do
        local mthing = map.things[i]
        if P.P_IsRegisteredOnlyThing(mthing.type) then
            break
        end
        P.P_SpawnMapThing(mthing)
    end
    P.P_SpawnSpecials()
end

-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"

local P = SpiffBoyDoom.Doom.P
local floor = math.floor

P.thinkerFunctions = P.thinkerFunctions or {}

local mobjSnapshot = {}

--- Adds a thinker table (door, plat, floor, ceiling, light) to the level; it runs every tic until removed.
function P.P_AddThinker(thinker)
    thinker.removed = false
    local thinkers = P.level.thinkers
    thinkers[#thinkers + 1] = thinker
end

--- Marks a thinker table as removed; the next run of the thinkers drops it.
function P.P_RemoveThinker(thinker)
    thinker.removed = true
end

--- Runs every live thinker through the function of its kind and drops the removed ones.
function P.P_RunThinkers()
    local thinkers = P.level.thinkers
    local functions = P.thinkerFunctions
    local i = 1
    while i <= #thinkers do
        local thinker = thinkers[i]
        if thinker.removed then
            table.remove(thinkers, i)
        else
            functions[thinker.kind](thinker)
            i = i + 1
        end
    end
end

--- Runs one tic of every mobj of the level, in list order, skipping the ones removed meanwhile and the resting ones on which P_MobjThinker would do nothing.
local function runMobjs()
    local mobjs = P.level.mobjs
    local count = #mobjs
    for i = 1, count do
        mobjSnapshot[i] = mobjs[i]
    end
    for i = count + 1, #mobjSnapshot do
        mobjSnapshot[i] = nil
    end
    local respawn = P.game.respawnmonsters
    local skullfly = P.MF_SKULLFLY
    for i = 1, count do
        local mo = mobjSnapshot[i]
        if not mo.removed and (respawn or mo.tics ~= -1 or mo.momx ~= 0 or mo.momy ~= 0 or mo.momz ~= 0
            or mo.z ~= mo.floorz or (floor(mo.flags / skullfly) % 2 == 1)) then
            P.P_MobjThinker(mo)
        end
    end
    for i = 1, count do
        mobjSnapshot[i] = nil
    end
end

--- Runs one gametic of the level: the player, the thinkers, the mobjs, the animated specials and the level clock.
function P.P_Ticker()
    P.P_EnsureLinks()
    P.P_PlayerThink(P.level.player)
    P.P_RunThinkers()
    runMobjs()
    P.P_UpdateSpecials()
    P.level.leveltime = P.level.leveltime + 1
end

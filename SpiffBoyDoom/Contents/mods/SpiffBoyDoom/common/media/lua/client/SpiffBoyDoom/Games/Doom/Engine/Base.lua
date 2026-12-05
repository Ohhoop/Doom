-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Data/Info"
require "SpiffBoyDoom/Games/Doom/Data/InfoStates"
require "SpiffBoyDoom/Games/Doom/Data/InfoStateNames"
require "SpiffBoyDoom/Games/Doom/Data/Random"

local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local floor = math.floor

P.FRACUNIT = 1
P.TWO32 = 4294967296
P.TWO31 = 2147483648
P.ANG45 = 536870912
P.ANG90 = 1073741824
P.ANG180 = 2147483648
P.ANG270 = 3221225472
P.ANGLE_MAX = 4294967295
P.FINEANGLES = 8192
P.FINEMASK = 8191
P.ANGLETOFINESHIFT = 19
P.ANGLETOFINE = 524288
P.TICRATE = 35
P.MAXRADIUS = 32
P.MAPBLOCKUNITS = 128
P.MAPBLOCKSIZE = 128
P.MAXHEALTH = 100
P.VIEWHEIGHT = 41
P.ONFLOORZ = -2147483648
P.ONCEILINGZ = 2147483647
P.MELEERANGE = 64
P.MISSILERANGE = 2048
P.USERANGE = 64
P.GRAVITY = 1
P.MAXMOVE = 30
P.FLOATSPEED = 4
P.STOPSPEED = 4096 / 65536
P.FRICTION = 59392 / 65536
P.BASETHRESHOLD = 100

for name, value in pairs(Info.flags) do
    P[name] = value
end

P.finesine = {}
P.finecosine = {}
for i = 0, P.FINEANGLES - 1 do
    local radians = (i + 0.5) * 2 * math.pi / P.FINEANGLES
    P.finesine[i] = floor(math.sin(radians) * 65536 + 0.5) / 65536
    P.finecosine[i] = floor(math.cos(radians) * 65536 + 0.5) / 65536
end

--- Returns an angle brought back into [0, 2^32).
function P.angWrap(a)
    return a - floor(a / 4294967296) * 4294967296
end

--- Returns an angle as the signed 32 bit number C reads with (int)angle.
function P.angSigned(a)
    a = a - floor(a / 4294967296) * 4294967296
    if a >= 2147483648 then
        return a - 4294967296
    end
    return a
end

--- Returns the fine table index of an angle.
function P.fineIndex(a)
    a = a - floor(a / 4294967296) * 4294967296
    return floor(a / 524288)
end

--- Returns the sine of a BAM angle from the fine table.
function P.sine(a)
    return P.finesine[P.fineIndex(a)]
end

--- Returns the cosine of a BAM angle from the fine table.
function P.cosine(a)
    return P.finecosine[P.fineIndex(a)]
end

--- Returns the BAM angle of the vector from (x1, y1) to (x2, y2).
function P.R_PointToAngle2(x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    if dx == 0 and dy == 0 then
        return 0
    end
    local turns = math.atan2(dy, dx) / (2 * math.pi)
    return P.angWrap(floor(turns * 4294967296))
end

--- Returns the approximate distance of a vector, as DOOM computes it.
function P.P_AproxDistance(dx, dy)
    if dx < 0 then
        dx = -dx
    end
    if dy < 0 then
        dy = -dy
    end
    if dx < dy then
        return dx + dy - dx / 2
    end
    return dx + dy - dy / 2
end

--- Returns the next value of the play random table, advancing the index of the level.
function P.P_Random()
    local level = P.level
    level.prndindex = (level.prndindex + 1) - floor((level.prndindex + 1) / 256) * 256
    return SpiffBoyDoom.Doom.rndtable[level.prndindex]
end

--- Returns the next value of the menu random table, advancing the index of the game.
function P.M_Random()
    local game = P.game
    game.rndindex = (game.rndindex + 1) - floor((game.rndindex + 1) / 256) * 256
    return SpiffBoyDoom.Doom.rndtable[game.rndindex]
end

--- Returns the difference of two play random values, as P_Random() - P_Random() in C.
function P.P_RandomDiff()
    local a = P.P_Random()
    return a - P.P_Random()
end

--- Points the engine at the state of the given game, before a tick or a draw.
function P.bind(doom)
    P.game = doom
    P.level = doom.level
    if doom.level then
        P.map = SpiffBoyDoom.Doom.Maps.get(doom.level.mapName)
    else
        P.map = nil
    end
end

--- Drops every pointer of the engine into the state of a game, after a tick or a draw, so the state is only reached through the game.
function P.unbind()
    P.game = nil
    P.level = nil
    P.map = nil
    P.sequencer = nil
    P.linetarget = nil
    P.soundtarget = nil
    P.ceilingline = nil
end

--- Returns the whole number part of a value toward zero, as a C cast to int.
function P.trunc(value)
    if value < 0 then
        return -floor(-value)
    end
    return floor(value)
end

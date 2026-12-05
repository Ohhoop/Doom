-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/Spec"

local P = SpiffBoyDoom.Doom.P
local floor = math.floor

local GLOWSPEED = 8
local STROBEBRIGHT = 5
local SLOWDARK = 35

--- Returns the bitwise AND of two whole numbers from 0 to 255.
local function bitAnd(a, b)
    local result, bit = 0, 1
    for _ = 1, 8 do
        if a % 2 == 1 and b % 2 == 1 then
            result = result + bit
        end
        a, b, bit = floor(a / 2), floor(b / 2), bit * 2
    end
    return result
end

--- Flickers the light of a sector like a fire, one tic.
function P.T_FireFlicker(flick)
    flick.count = flick.count - 1
    if flick.count ~= 0 then
        return
    end
    local sector = P.level.sectors[flick.sector]
    local amount = bitAnd(P.P_Random(), 3) * 16
    if sector.lightlevel - amount < flick.minlight then
        sector.lightlevel = flick.minlight
    else
        sector.lightlevel = flick.maxlight - amount
    end
    flick.count = 4
end

P.thinkerFunctions.fireflicker = P.T_FireFlicker

--- Spawns the fire flicker of a sector.
function P.P_SpawnFireFlicker(secnum)
    local sector = P.level.sectors[secnum]
    sector.special = 0
    local flick = { kind = "fireflicker", sector = secnum, maxlight = sector.lightlevel, minlight = P.P_FindMinSurroundingLight(secnum, sector.lightlevel) + 16, count = 4 }
    P.P_AddThinker(flick)
end

--- Flashes the light of a sector at random intervals, one tic.
function P.T_LightFlash(flash)
    flash.count = flash.count - 1
    if flash.count ~= 0 then
        return
    end
    local sector = P.level.sectors[flash.sector]
    if sector.lightlevel == flash.maxlight then
        sector.lightlevel = flash.minlight
        flash.count = bitAnd(P.P_Random(), flash.mintime) + 1
    else
        sector.lightlevel = flash.maxlight
        flash.count = bitAnd(P.P_Random(), flash.maxtime) + 1
    end
end

P.thinkerFunctions.lightflash = P.T_LightFlash

--- Spawns the random light flash of a sector.
function P.P_SpawnLightFlash(secnum)
    local sector = P.level.sectors[secnum]
    sector.special = 0
    local flash = { kind = "lightflash", sector = secnum, maxlight = sector.lightlevel, minlight = P.P_FindMinSurroundingLight(secnum, sector.lightlevel), maxtime = 64, mintime = 7, count = 0 }
    P.P_AddThinker(flash)
    flash.count = bitAnd(P.P_Random(), flash.maxtime) + 1
end

--- Strobes the light of a sector between its bright and dark levels, one tic.
function P.T_StrobeFlash(flash)
    flash.count = flash.count - 1
    if flash.count ~= 0 then
        return
    end
    local sector = P.level.sectors[flash.sector]
    if sector.lightlevel == flash.minlight then
        sector.lightlevel = flash.maxlight
        flash.count = flash.brighttime
    else
        sector.lightlevel = flash.minlight
        flash.count = flash.darktime
    end
end

P.thinkerFunctions.strobe = P.T_StrobeFlash

--- Spawns the strobe of a sector, dark for the given tics, started at once when in sync.
function P.P_SpawnStrobeFlash(secnum, fastOrSlow, inSync)
    local sector = P.level.sectors[secnum]
    local flash = { kind = "strobe", sector = secnum, darktime = fastOrSlow, brighttime = STROBEBRIGHT, maxlight = sector.lightlevel, minlight = P.P_FindMinSurroundingLight(secnum, sector.lightlevel), count = 1 }
    P.P_AddThinker(flash)
    if flash.minlight == flash.maxlight then
        flash.minlight = 0
    end
    sector.special = 0
    if not inSync then
        flash.count = bitAnd(P.P_Random(), 7) + 1
    end
end

--- Starts a slow strobe in every free sector tagged like the line.
function P.EV_StartLightStrobing(line)
    local sectors = P.level.sectors
    local secnum = 0
    while true do
        secnum = P.P_FindSectorFromLineTag(line, secnum)
        if secnum < 0 then
            break
        end
        if not sectors[secnum].specialdata then
            P.P_SpawnStrobeFlash(secnum, SLOWDARK, false)
        end
    end
end

--- Turns the sectors tagged like the line down to the darkest light around them.
function P.EV_TurnTagLightsOff(line)
    local sectors = P.level.sectors
    for j = 1, #sectors do
        local sector = sectors[j]
        if sector.tag == line.tag then
            local min = sector.lightlevel
            local lines = P.map.sectors[j].lines
            for i = 1, #lines do
                local other = P.getNextSector(lines[i], j)
                if other and sectors[other].lightlevel < min then
                    min = sectors[other].lightlevel
                end
            end
            sector.lightlevel = min
        end
    end
end

--- Turns the sectors tagged like the line up to the given light, or to the brightest light around each when it is 0.
function P.EV_LightTurnOn(line, bright)
    local sectors = P.level.sectors
    for i = 1, #sectors do
        local sector = sectors[i]
        if sector.tag == line.tag then
            if bright == 0 then
                local lines = P.map.sectors[i].lines
                for j = 1, #lines do
                    local other = P.getNextSector(lines[j], i)
                    if other and sectors[other].lightlevel > bright then
                        bright = sectors[other].lightlevel
                    end
                end
            end
            sector.lightlevel = bright
        end
    end
end

--- Makes the light of a sector glow up and down, one tic.
function P.T_Glow(g)
    local sector = P.level.sectors[g.sector]
    if g.direction == -1 then
        sector.lightlevel = sector.lightlevel - GLOWSPEED
        if sector.lightlevel <= g.minlight then
            sector.lightlevel = sector.lightlevel + GLOWSPEED
            g.direction = 1
        end
    elseif g.direction == 1 then
        sector.lightlevel = sector.lightlevel + GLOWSPEED
        if sector.lightlevel >= g.maxlight then
            sector.lightlevel = sector.lightlevel - GLOWSPEED
            g.direction = -1
        end
    end
end

P.thinkerFunctions.glow = P.T_Glow

--- Spawns the glowing light of a sector.
function P.P_SpawnGlowingLight(secnum)
    local sector = P.level.sectors[secnum]
    local g = { kind = "glow", sector = secnum, minlight = P.P_FindMinSurroundingLight(secnum, sector.lightlevel), maxlight = sector.lightlevel, direction = -1 }
    P.P_AddThinker(g)
    sector.special = 0
end

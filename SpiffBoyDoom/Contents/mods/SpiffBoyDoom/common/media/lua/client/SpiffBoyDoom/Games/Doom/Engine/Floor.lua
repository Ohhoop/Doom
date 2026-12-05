-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/Spec"
require "SpiffBoyDoom/Games/Doom/Engine/Textures"

local P = SpiffBoyDoom.Doom.P
local Textures = SpiffBoyDoom.Doom.Textures

local FLOORSPEED = 1
local MAXINT = 2147483647

--- Returns the height of a wall texture by name; the name "-" counts as texture 0, as R_TextureNumForName gives it in C.
function P.R_TextureHeight(name)
    if name == "-" then
        name = Textures.zeroName()
    end
    local texture = Textures.get(string.upper(name))
    if not texture then
        error("R_TextureHeight: " .. tostring(name) .. " not found")
    end
    return texture.height
end

--- Moves the floor (0) or the ceiling (1) of a sector toward a destination, undoing a move that would crush things unless crushing; returns "ok", "crushed" or "pastdest".
function P.T_MovePlane(secnum, speed, dest, crush, floorOrCeiling, direction)
    local sector = P.level.sectors[secnum]
    if floorOrCeiling == 0 then
        if direction == -1 then
            if sector.floorheight - speed < dest then
                local lastpos = sector.floorheight
                sector.floorheight = dest
                if P.P_ChangeSector(sector, crush) then
                    sector.floorheight = lastpos
                    P.P_ChangeSector(sector, crush)
                end
                return "pastdest"
            end
            local lastpos = sector.floorheight
            sector.floorheight = sector.floorheight - speed
            if P.P_ChangeSector(sector, crush) then
                sector.floorheight = lastpos
                P.P_ChangeSector(sector, crush)
                return "crushed"
            end
        elseif direction == 1 then
            if sector.floorheight + speed > dest then
                local lastpos = sector.floorheight
                sector.floorheight = dest
                if P.P_ChangeSector(sector, crush) then
                    sector.floorheight = lastpos
                    P.P_ChangeSector(sector, crush)
                end
                return "pastdest"
            end
            local lastpos = sector.floorheight
            sector.floorheight = sector.floorheight + speed
            if P.P_ChangeSector(sector, crush) then
                if crush == true then
                    return "crushed"
                end
                sector.floorheight = lastpos
                P.P_ChangeSector(sector, crush)
                return "crushed"
            end
        end
    elseif floorOrCeiling == 1 then
        if direction == -1 then
            if sector.ceilingheight - speed < dest then
                local lastpos = sector.ceilingheight
                sector.ceilingheight = dest
                if P.P_ChangeSector(sector, crush) then
                    sector.ceilingheight = lastpos
                    P.P_ChangeSector(sector, crush)
                end
                return "pastdest"
            end
            local lastpos = sector.ceilingheight
            sector.ceilingheight = sector.ceilingheight - speed
            if P.P_ChangeSector(sector, crush) then
                if crush == true then
                    return "crushed"
                end
                sector.ceilingheight = lastpos
                P.P_ChangeSector(sector, crush)
                return "crushed"
            end
        elseif direction == 1 then
            if sector.ceilingheight + speed > dest then
                local lastpos = sector.ceilingheight
                sector.ceilingheight = dest
                if P.P_ChangeSector(sector, crush) then
                    sector.ceilingheight = lastpos
                    P.P_ChangeSector(sector, crush)
                end
                return "pastdest"
            end
            sector.ceilingheight = sector.ceilingheight + speed
            P.P_ChangeSector(sector, crush)
        end
    end
    return "ok"
end

--- Moves a floor one tic and ends it at its destination, changing the floor picture and special when its type asks.
function P.T_MoveFloor(floorMove)
    local level = P.level
    local sector = level.sectors[floorMove.sector]
    local soundorg = P.sectorSoundOrg(floorMove.sector)
    local res = P.T_MovePlane(floorMove.sector, floorMove.speed, floorMove.floordestheight, floorMove.crush, 0, floorMove.direction)
    if level.leveltime % 8 == 0 then
        P.S_StartSound(soundorg, "sfx_stnmov")
    end
    if res == "pastdest" then
        sector.specialdata = nil
        if floorMove.direction == 1 then
            if floorMove.type == "donutRaise" then
                sector.special = floorMove.newspecial
                sector.floorpic = floorMove.texture
            end
        elseif floorMove.direction == -1 then
            if floorMove.type == "lowerAndChange" then
                sector.special = floorMove.newspecial
                sector.floorpic = floorMove.texture
            end
        end
        P.P_RemoveThinker(floorMove)
        P.S_StartSound(soundorg, "sfx_pstop")
    end
end

P.thinkerFunctions.floor = P.T_MoveFloor

--- Returns the smallest height of the lower textures on both sides of the two sided lines of a sector.
local function shortestLowerTexture(secnum)
    local level = P.level
    local lines = P.map.sectors[secnum].lines
    local minsize = MAXINT
    for i = 1, #lines do
        if P.twoSided(secnum, i) then
            for s = 0, 1 do
                local height = P.R_TextureHeight(level.sideBottom[P.getSide(secnum, i, s)])
                if height < minsize then
                    minsize = height
                end
            end
        end
    end
    return minsize
end

--- Fills a lowering floor with the picture and special of the neighbour whose floor is at its destination.
local function takeNeighbourFloor(floorMove, secnum)
    local sectors = P.level.sectors
    local lines = P.map.sectors[secnum].lines
    for i = 1, #lines do
        if P.twoSided(secnum, i) then
            local other
            if P.getSector(secnum, i, 0) == secnum then
                other = sectors[P.getSector(secnum, i, 1)]
            else
                other = sectors[P.getSector(secnum, i, 0)]
            end
            if other.floorheight == floorMove.floordestheight then
                floorMove.texture = other.floorpic
                floorMove.newspecial = other.special
                return
            end
        end
    end
end

--- Starts a floor move of the given type in every free sector tagged like the line; returns true when one started. Types: lowerFloor, lowerFloorToLowest, turboLower, raiseFloor, raiseFloorToNearest, raiseToTexture, lowerAndChange, raiseFloor24, raiseFloor24AndChange, raiseFloorCrush, raiseFloorTurbo, donutRaise, raiseFloor512.
function P.EV_DoFloor(line, floortype)
    local sectors = P.level.sectors
    local rtn = false
    local secnum = 0
    while true do
        secnum = P.P_FindSectorFromLineTag(line, secnum)
        if secnum < 0 then
            break
        end
        local sec = sectors[secnum]
        if not sec.specialdata then
            rtn = true
            local floorMove = { kind = "floor", type = floortype, crush = false, sector = secnum, direction = 1, speed = FLOORSPEED, floordestheight = sec.floorheight, newspecial = 0, texture = sec.floorpic }
            P.P_AddThinker(floorMove)
            sec.specialdata = floorMove
            if floortype == "lowerFloor" then
                floorMove.direction = -1
                floorMove.floordestheight = P.P_FindHighestFloorSurrounding(secnum)
            elseif floortype == "lowerFloorToLowest" then
                floorMove.direction = -1
                floorMove.floordestheight = P.P_FindLowestFloorSurrounding(secnum)
            elseif floortype == "turboLower" then
                floorMove.direction = -1
                floorMove.speed = FLOORSPEED * 4
                floorMove.floordestheight = P.P_FindHighestFloorSurrounding(secnum)
                if floorMove.floordestheight ~= sec.floorheight then
                    floorMove.floordestheight = floorMove.floordestheight + 8
                end
            elseif floortype == "raiseFloorCrush" or floortype == "raiseFloor" then
                if floortype == "raiseFloorCrush" then
                    floorMove.crush = true
                end
                floorMove.direction = 1
                floorMove.floordestheight = P.P_FindLowestCeilingSurrounding(secnum)
                if floorMove.floordestheight > sec.ceilingheight then
                    floorMove.floordestheight = sec.ceilingheight
                end
                if floortype == "raiseFloorCrush" then
                    floorMove.floordestheight = floorMove.floordestheight - 8
                end
            elseif floortype == "raiseFloorTurbo" then
                floorMove.direction = 1
                floorMove.speed = FLOORSPEED * 4
                floorMove.floordestheight = P.P_FindNextHighestFloor(secnum, sec.floorheight)
            elseif floortype == "raiseFloorToNearest" then
                floorMove.direction = 1
                floorMove.floordestheight = P.P_FindNextHighestFloor(secnum, sec.floorheight)
            elseif floortype == "raiseFloor24" then
                floorMove.direction = 1
                floorMove.floordestheight = sec.floorheight + 24
            elseif floortype == "raiseFloor512" then
                floorMove.direction = 1
                floorMove.floordestheight = sec.floorheight + 512
            elseif floortype == "raiseFloor24AndChange" then
                floorMove.direction = 1
                floorMove.floordestheight = sec.floorheight + 24
                local front = sectors[line.frontsector]
                sec.floorpic = front.floorpic
                sec.special = front.special
            elseif floortype == "raiseToTexture" then
                floorMove.direction = 1
                floorMove.floordestheight = sec.floorheight + shortestLowerTexture(secnum)
            elseif floortype == "lowerAndChange" then
                floorMove.direction = -1
                floorMove.floordestheight = P.P_FindLowestFloorSurrounding(secnum)
                floorMove.texture = sec.floorpic
                takeNeighbourFloor(floorMove, secnum)
            end
        end
    end
    return rtn
end

--- Builds the stairs that start in the sectors tagged like the line, step by step through neighbours of the same floor picture; returns true when one started. Types: build8, turbo16.
function P.EV_BuildStairs(line, stairType)
    local sectors = P.level.sectors
    local rtn = false
    local start = 0
    while true do
        start = P.P_FindSectorFromLineTag(line, start)
        if start < 0 then
            break
        end
        local secnum = start
        local sec = sectors[secnum]
        if not sec.specialdata then
            rtn = true
            local speed, stairsize
            if stairType == "build8" then
                speed = FLOORSPEED / 4
                stairsize = 8
            else
                speed = FLOORSPEED * 4
                stairsize = 16
            end
            local height = sec.floorheight + stairsize
            local floorMove = { kind = "floor", type = "buildStair", crush = false, direction = 1, sector = secnum, speed = speed, floordestheight = height, newspecial = 0, texture = sec.floorpic }
            P.P_AddThinker(floorMove)
            sec.specialdata = floorMove
            local texture = sec.floorpic
            local ok = true
            while ok do
                ok = false
                local lines = P.map.sectors[secnum].lines
                for i = 1, #lines do
                    local check = lines[i]
                    if math.floor(check.flags / P.ML_TWOSIDED) % 2 == 1 and check.frontsector == secnum then
                        local newsecnum = check.backsector
                        local tsec = sectors[newsecnum]
                        if tsec.floorpic == texture then
                            height = height + stairsize
                            if not tsec.specialdata then
                                secnum = newsecnum
                                local step = { kind = "floor", type = "buildStair", crush = false, direction = 1, sector = secnum, speed = speed, floordestheight = height, newspecial = 0, texture = tsec.floorpic }
                                P.P_AddThinker(step)
                                tsec.specialdata = step
                                ok = true
                                break
                            end
                        end
                    end
                end
            end
            start = secnum
        end
    end
    return rtn
end

-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/Spec"

local P = SpiffBoyDoom.Doom.P

local PLATWAIT = 3
local PLATSPEED = 1

P.MAXPLATS = 30
P.PLAT_UP = 0
P.PLAT_DOWN = 1
P.PLAT_WAITING = 2
P.PLAT_IN_STASIS = 3

--- Moves a platform one tic: up, down, waiting or held in stasis.
function P.T_PlatRaise(plat)
    local level = P.level
    local sector = level.sectors[plat.sector]
    local soundorg = P.sectorSoundOrg(plat.sector)
    local status = plat.status
    if status == P.PLAT_UP then
        local res = P.T_MovePlane(plat.sector, plat.speed, plat.high, plat.crush, 0, 1)
        if plat.type == "raiseAndChange" or plat.type == "raiseToNearestAndChange" then
            if level.leveltime % 8 == 0 then
                P.S_StartSound(soundorg, "sfx_stnmov")
            end
        end
        if res == "crushed" and not plat.crush then
            plat.count = plat.wait
            plat.status = P.PLAT_DOWN
            P.S_StartSound(soundorg, "sfx_pstart")
        elseif res == "pastdest" then
            plat.count = plat.wait
            plat.status = P.PLAT_WAITING
            P.S_StartSound(soundorg, "sfx_pstop")
            local platType = plat.type
            if platType == "blazeDWUS" or platType == "downWaitUpStay" or platType == "raiseAndChange" or platType == "raiseToNearestAndChange" then
                P.P_RemoveActivePlat(plat)
            end
        end
    elseif status == P.PLAT_DOWN then
        local res = P.T_MovePlane(plat.sector, plat.speed, plat.low, false, 0, -1)
        if res == "pastdest" then
            plat.count = plat.wait
            plat.status = P.PLAT_WAITING
            P.S_StartSound(soundorg, "sfx_pstop")
        end
    elseif status == P.PLAT_WAITING then
        plat.count = plat.count - 1
        if plat.count == 0 then
            if sector.floorheight == plat.low then
                plat.status = P.PLAT_UP
            else
                plat.status = P.PLAT_DOWN
            end
            P.S_StartSound(soundorg, "sfx_pstart")
        end
    end
end

P.thinkerFunctions.plat = P.T_PlatRaise

--- Starts a platform of the given type in every free sector tagged like the line; returns true when one started.
function P.EV_DoPlat(line, platType, amount)
    local level = P.level
    local sectors = level.sectors
    local rtn = false
    if platType == "perpetualRaise" then
        P.P_ActivateInStasis(line.tag)
    end
    local secnum = 0
    while true do
        secnum = P.P_FindSectorFromLineTag(line, secnum)
        if secnum < 0 then
            break
        end
        local sec = sectors[secnum]
        if not sec.specialdata then
            rtn = true
            local plat = { kind = "plat", type = platType, sector = secnum, crush = false, tag = line.tag, speed = PLATSPEED, low = 0, high = 0, wait = 0, count = 0, status = P.PLAT_UP, oldstatus = P.PLAT_UP }
            P.P_AddThinker(plat)
            sec.specialdata = plat
            local soundorg = P.sectorSoundOrg(secnum)
            if platType == "raiseToNearestAndChange" then
                plat.speed = PLATSPEED / 2
                sec.floorpic = sectors[P.map.sides[line.sidenum[1]].sector].floorpic
                plat.high = P.P_FindNextHighestFloor(secnum, sec.floorheight)
                plat.wait = 0
                plat.status = P.PLAT_UP
                sec.special = 0
                P.S_StartSound(soundorg, "sfx_stnmov")
            elseif platType == "raiseAndChange" then
                plat.speed = PLATSPEED / 2
                sec.floorpic = sectors[P.map.sides[line.sidenum[1]].sector].floorpic
                plat.high = sec.floorheight + amount
                plat.wait = 0
                plat.status = P.PLAT_UP
                P.S_StartSound(soundorg, "sfx_stnmov")
            elseif platType == "downWaitUpStay" or platType == "blazeDWUS" then
                if platType == "downWaitUpStay" then
                    plat.speed = PLATSPEED * 4
                else
                    plat.speed = PLATSPEED * 8
                end
                plat.low = P.P_FindLowestFloorSurrounding(secnum)
                if plat.low > sec.floorheight then
                    plat.low = sec.floorheight
                end
                plat.high = sec.floorheight
                plat.wait = 35 * PLATWAIT
                plat.status = P.PLAT_DOWN
                P.S_StartSound(soundorg, "sfx_pstart")
            elseif platType == "perpetualRaise" then
                plat.speed = PLATSPEED
                plat.low = P.P_FindLowestFloorSurrounding(secnum)
                if plat.low > sec.floorheight then
                    plat.low = sec.floorheight
                end
                plat.high = P.P_FindHighestFloorSurrounding(secnum)
                if plat.high < sec.floorheight then
                    plat.high = sec.floorheight
                end
                plat.wait = 35 * PLATWAIT
                plat.status = P.P_Random() % 2
                P.S_StartSound(soundorg, "sfx_pstart")
            end
            P.P_AddActivePlat(plat)
        end
    end
    return rtn
end

--- Wakes the platforms of a tag held in stasis, back to the status they had.
function P.P_ActivateInStasis(tag)
    local plats = P.level.activeplats
    for i = 1, P.MAXPLATS do
        local plat = plats[i]
        if plat and plat.tag == tag and plat.status == P.PLAT_IN_STASIS then
            plat.status = plat.oldstatus
        end
    end
end

--- Holds the moving platforms tagged like the line in stasis.
function P.EV_StopPlat(line)
    local plats = P.level.activeplats
    for i = 1, P.MAXPLATS do
        local plat = plats[i]
        if plat and plat.status ~= P.PLAT_IN_STASIS and plat.tag == line.tag then
            plat.oldstatus = plat.status
            plat.status = P.PLAT_IN_STASIS
        end
    end
end

--- Puts a platform in the first free slot of the active platforms, or raises an error when all are taken.
function P.P_AddActivePlat(plat)
    local plats = P.level.activeplats
    for i = 1, P.MAXPLATS do
        if not plats[i] then
            plats[i] = plat
            return
        end
    end
    error("P_AddActivePlat: no more plats!")
end

--- Takes a platform out of the active platforms, frees its sector and removes its thinker.
function P.P_RemoveActivePlat(plat)
    local level = P.level
    local plats = level.activeplats
    for i = 1, P.MAXPLATS do
        if plats[i] == plat then
            level.sectors[plat.sector].specialdata = nil
            P.P_RemoveThinker(plat)
            plats[i] = false
            return
        end
    end
    error("P_RemoveActivePlat: can't find plat!")
end

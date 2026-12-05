-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/Spec"

local P = SpiffBoyDoom.Doom.P

local CEILSPEED = 1

P.MAXCEILINGS = 30
P.CEILSPEED = CEILSPEED

--- Moves a ceiling one tic: up, down, or held in stasis when its direction is 0.
function P.T_MoveCeiling(ceiling)
    local level = P.level
    local soundorg = P.sectorSoundOrg(ceiling.sector)
    local direction = ceiling.direction
    if direction == 1 then
        local res = P.T_MovePlane(ceiling.sector, ceiling.speed, ceiling.topheight, false, 1, ceiling.direction)
        if level.leveltime % 8 == 0 and ceiling.type ~= "silentCrushAndRaise" then
            P.S_StartSound(soundorg, "sfx_stnmov")
        end
        if res == "pastdest" then
            local ceilingType = ceiling.type
            if ceilingType == "raiseToHighest" then
                P.P_RemoveActiveCeiling(ceiling)
            elseif ceilingType == "silentCrushAndRaise" then
                P.S_StartSound(soundorg, "sfx_pstop")
                ceiling.direction = -1
            elseif ceilingType == "fastCrushAndRaise" or ceilingType == "crushAndRaise" then
                ceiling.direction = -1
            end
        end
    elseif direction == -1 then
        local res = P.T_MovePlane(ceiling.sector, ceiling.speed, ceiling.bottomheight, ceiling.crush, 1, ceiling.direction)
        if level.leveltime % 8 == 0 and ceiling.type ~= "silentCrushAndRaise" then
            P.S_StartSound(soundorg, "sfx_stnmov")
        end
        local ceilingType = ceiling.type
        if res == "pastdest" then
            if ceilingType == "silentCrushAndRaise" then
                P.S_StartSound(soundorg, "sfx_pstop")
                ceiling.speed = CEILSPEED
                ceiling.direction = 1
            elseif ceilingType == "crushAndRaise" then
                ceiling.speed = CEILSPEED
                ceiling.direction = 1
            elseif ceilingType == "fastCrushAndRaise" then
                ceiling.direction = 1
            elseif ceilingType == "lowerAndCrush" or ceilingType == "lowerToFloor" then
                P.P_RemoveActiveCeiling(ceiling)
            end
        elseif res == "crushed" then
            if ceilingType == "silentCrushAndRaise" or ceilingType == "crushAndRaise" or ceilingType == "lowerAndCrush" then
                ceiling.speed = CEILSPEED / 8
            end
        end
    end
end

P.thinkerFunctions.ceiling = P.T_MoveCeiling

--- Starts a ceiling move of the given type in every free sector tagged like the line; returns true when one started. Types: lowerToFloor, raiseToHighest, lowerAndCrush, crushAndRaise, fastCrushAndRaise, silentCrushAndRaise.
function P.EV_DoCeiling(line, ceilingType)
    local sectors = P.level.sectors
    local rtn = false
    if ceilingType == "fastCrushAndRaise" or ceilingType == "silentCrushAndRaise" or ceilingType == "crushAndRaise" then
        P.P_ActivateInStasisCeiling(line)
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
            local ceiling = { kind = "ceiling", sector = secnum, crush = false, type = ceilingType, topheight = sec.ceilingheight, bottomheight = sec.floorheight, speed = CEILSPEED, direction = 0, olddirection = 0, tag = sec.tag }
            P.P_AddThinker(ceiling)
            sec.specialdata = ceiling
            if ceilingType == "fastCrushAndRaise" then
                ceiling.crush = true
                ceiling.topheight = sec.ceilingheight
                ceiling.bottomheight = sec.floorheight + 8
                ceiling.direction = -1
                ceiling.speed = CEILSPEED * 2
            elseif ceilingType == "silentCrushAndRaise" or ceilingType == "crushAndRaise" or ceilingType == "lowerAndCrush" or ceilingType == "lowerToFloor" then
                if ceilingType == "silentCrushAndRaise" or ceilingType == "crushAndRaise" then
                    ceiling.crush = true
                    ceiling.topheight = sec.ceilingheight
                end
                ceiling.bottomheight = sec.floorheight
                if ceilingType ~= "lowerToFloor" then
                    ceiling.bottomheight = ceiling.bottomheight + 8
                end
                ceiling.direction = -1
                ceiling.speed = CEILSPEED
            elseif ceilingType == "raiseToHighest" then
                ceiling.topheight = P.P_FindHighestCeilingSurrounding(secnum)
                ceiling.direction = 1
                ceiling.speed = CEILSPEED
            end
            P.P_AddActiveCeiling(ceiling)
        end
    end
    return rtn
end

--- Puts a ceiling in the first free slot of the active ceilings.
function P.P_AddActiveCeiling(ceiling)
    local ceilings = P.level.activeceilings
    for i = 1, P.MAXCEILINGS do
        if not ceilings[i] then
            ceilings[i] = ceiling
            return
        end
    end
end

--- Takes a ceiling out of the active ceilings, frees its sector and removes its thinker.
function P.P_RemoveActiveCeiling(ceiling)
    local level = P.level
    local ceilings = level.activeceilings
    for i = 1, P.MAXCEILINGS do
        if ceilings[i] == ceiling then
            level.sectors[ceiling.sector].specialdata = nil
            P.P_RemoveThinker(ceiling)
            ceilings[i] = false
            return
        end
    end
end

--- Starts again the crushing ceilings tagged like the line that were held in stasis.
function P.P_ActivateInStasisCeiling(line)
    local ceilings = P.level.activeceilings
    for i = 1, P.MAXCEILINGS do
        local ceiling = ceilings[i]
        if ceiling and ceiling.tag == line.tag and ceiling.direction == 0 then
            ceiling.direction = ceiling.olddirection
        end
    end
end

--- Holds the moving ceilings tagged like the line in stasis; returns true when one stopped.
function P.EV_CeilingCrushStop(line)
    local ceilings = P.level.activeceilings
    local rtn = false
    for i = 1, P.MAXCEILINGS do
        local ceiling = ceilings[i]
        if ceiling and ceiling.tag == line.tag and ceiling.direction ~= 0 then
            ceiling.olddirection = ceiling.direction
            ceiling.direction = 0
            rtn = true
        end
    end
    return rtn
end

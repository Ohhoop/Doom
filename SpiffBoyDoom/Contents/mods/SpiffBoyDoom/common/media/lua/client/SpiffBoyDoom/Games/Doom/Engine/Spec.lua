-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"

local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local floor = math.floor

local ML_TWOSIDED = 4
local MAXINT = 2147483647
local MAX_ADJOINING_SECTORS = 20
local PW_IRONFEET = 3
local CF_GODMODE = 2
local FASTDARK = 15
local SLOWDARK = 35

P.ML_TWOSIDED = ML_TWOSIDED
P.FLOORSPEED = 1

P.thinkerFunctions = P.thinkerFunctions or {}

--- Returns true when the bit of the given value is set in the flags.
local function hasBit(flags, bit)
    return floor(flags / bit) % 2 == 1
end

--- Returns true when a power or a count of the player is active, as a non zero int in C.
local function active(value)
    return value ~= nil and value ~= false and value ~= 0
end

--- Returns the static line of the given index of the current map.
function P.lineOf(index)
    return P.map.lines[index]
end

--- Returns the sound origin of a sector given by its index.
function P.sectorSoundOrg(secnum)
    return P.map.sectors[secnum].soundorg
end

--- Returns the index of the side of the given line of a sector, 1 for the front side and 2 for the back side.
function P.getSide(secnum, lineNumber, side)
    local line = P.map.sectors[secnum].lines[lineNumber]
    return line.sidenum[side + 1]
end

--- Returns the sector index of the given side of the given line of a sector, side 0 front and 1 back.
function P.getSector(secnum, lineNumber, side)
    return P.map.sides[P.getSide(secnum, lineNumber, side)].sector
end

--- Returns true when the given line of a sector is two sided.
function P.twoSided(secnum, lineNumber)
    local line = P.map.sectors[secnum].lines[lineNumber]
    return hasBit(line.flags, ML_TWOSIDED)
end

--- Returns the index of the sector on the other side of a line from the given sector, or nil when the line is one sided.
function P.getNextSector(line, secnum)
    if not hasBit(line.flags, ML_TWOSIDED) then
        return nil
    end
    if line.frontsector == secnum then
        return line.backsector
    end
    return line.frontsector
end

--- Returns the lowest floor height of the sectors around a sector, its own floor included.
function P.P_FindLowestFloorSurrounding(secnum)
    local sectors = P.level.sectors
    local lines = P.map.sectors[secnum].lines
    local height = sectors[secnum].floorheight
    for i = 1, #lines do
        local other = P.getNextSector(lines[i], secnum)
        if other and sectors[other].floorheight < height then
            height = sectors[other].floorheight
        end
    end
    return height
end

--- Returns the highest floor height of the sectors around a sector, at least -500.
function P.P_FindHighestFloorSurrounding(secnum)
    local sectors = P.level.sectors
    local lines = P.map.sectors[secnum].lines
    local height = -500
    for i = 1, #lines do
        local other = P.getNextSector(lines[i], secnum)
        if other and sectors[other].floorheight > height then
            height = sectors[other].floorheight
        end
    end
    return height
end

--- Returns the lowest floor height above the given height among the sectors around a sector, or the given height when none is higher.
function P.P_FindNextHighestFloor(secnum, currentheight)
    local sectors = P.level.sectors
    local lines = P.map.sectors[secnum].lines
    local heightlist = {}
    for i = 1, #lines do
        local other = P.getNextSector(lines[i], secnum)
        if other then
            if sectors[other].floorheight > currentheight then
                heightlist[#heightlist + 1] = sectors[other].floorheight
            end
            if #heightlist >= MAX_ADJOINING_SECTORS then
                break
            end
        end
    end
    if #heightlist == 0 then
        return currentheight
    end
    local min = heightlist[1]
    for i = 2, #heightlist do
        if heightlist[i] < min then
            min = heightlist[i]
        end
    end
    return min
end

--- Returns the lowest ceiling height of the sectors around a sector.
function P.P_FindLowestCeilingSurrounding(secnum)
    local sectors = P.level.sectors
    local lines = P.map.sectors[secnum].lines
    local height = MAXINT
    for i = 1, #lines do
        local other = P.getNextSector(lines[i], secnum)
        if other and sectors[other].ceilingheight < height then
            height = sectors[other].ceilingheight
        end
    end
    return height
end

--- Returns the highest ceiling height of the sectors around a sector, at least 0.
function P.P_FindHighestCeilingSurrounding(secnum)
    local sectors = P.level.sectors
    local lines = P.map.sectors[secnum].lines
    local height = 0
    for i = 1, #lines do
        local other = P.getNextSector(lines[i], secnum)
        if other and sectors[other].ceilingheight > height then
            height = sectors[other].ceilingheight
        end
    end
    return height
end

--- Returns the index of the next sector after the given index whose tag is the tag of the line, or -1; start with 0.
function P.P_FindSectorFromLineTag(line, start)
    local sectors = P.level.sectors
    for i = start + 1, #sectors do
        if sectors[i].tag == line.tag then
            return i
        end
    end
    return -1
end

--- Returns the lowest light level of the sectors around a sector, at most the given maximum.
function P.P_FindMinSurroundingLight(secnum, max)
    local sectors = P.level.sectors
    local lines = P.map.sectors[secnum].lines
    local min = max
    for i = 1, #lines do
        local other = P.getNextSector(lines[i], secnum)
        if other and sectors[other].lightlevel < min then
            min = sectors[other].lightlevel
        end
    end
    return min
end

local MONSTER_CROSS = { [39] = true, [97] = true, [125] = true, [126] = true, [4] = true, [10] = true, [88] = true }

--- Returns true when a thing of the given type never triggers line specials: missiles.
local function isMissileType(thingType)
    return thingType == Info.MT_ROCKET or thingType == Info.MT_PLASMA or thingType == Info.MT_BFG
        or thingType == Info.MT_TROOPSHOT or thingType == Info.MT_HEADSHOT or thingType == Info.MT_BRUISERSHOT
end

local CROSS_ONCE = {
    [2] = function(line) P.EV_DoDoor(line, "open") end,
    [3] = function(line) P.EV_DoDoor(line, "close") end,
    [4] = function(line) P.EV_DoDoor(line, "normal") end,
    [5] = function(line) P.EV_DoFloor(line, "raiseFloor") end,
    [6] = function(line) P.EV_DoCeiling(line, "fastCrushAndRaise") end,
    [8] = function(line) P.EV_BuildStairs(line, "build8") end,
    [10] = function(line) P.EV_DoPlat(line, "downWaitUpStay", 0) end,
    [12] = function(line) P.EV_LightTurnOn(line, 0) end,
    [13] = function(line) P.EV_LightTurnOn(line, 255) end,
    [16] = function(line) P.EV_DoDoor(line, "close30ThenOpen") end,
    [17] = function(line) P.EV_StartLightStrobing(line) end,
    [19] = function(line) P.EV_DoFloor(line, "lowerFloor") end,
    [22] = function(line) P.EV_DoPlat(line, "raiseToNearestAndChange", 0) end,
    [25] = function(line) P.EV_DoCeiling(line, "crushAndRaise") end,
    [30] = function(line) P.EV_DoFloor(line, "raiseToTexture") end,
    [35] = function(line) P.EV_LightTurnOn(line, 35) end,
    [36] = function(line) P.EV_DoFloor(line, "turboLower") end,
    [37] = function(line) P.EV_DoFloor(line, "lowerAndChange") end,
    [38] = function(line) P.EV_DoFloor(line, "lowerFloorToLowest") end,
    [39] = function(line, side, thing) P.EV_Teleport(line, side, thing) end,
    [40] = function(line)
        P.EV_DoCeiling(line, "raiseToHighest")
        P.EV_DoFloor(line, "lowerFloorToLowest")
    end,
    [44] = function(line) P.EV_DoCeiling(line, "lowerAndCrush") end,
    [53] = function(line) P.EV_DoPlat(line, "perpetualRaise", 0) end,
    [54] = function(line) P.EV_StopPlat(line) end,
    [56] = function(line) P.EV_DoFloor(line, "raiseFloorCrush") end,
    [57] = function(line) P.EV_CeilingCrushStop(line) end,
    [58] = function(line) P.EV_DoFloor(line, "raiseFloor24") end,
    [59] = function(line) P.EV_DoFloor(line, "raiseFloor24AndChange") end,
    [100] = function(line) P.EV_BuildStairs(line, "turbo16") end,
    [104] = function(line) P.EV_TurnTagLightsOff(line) end,
    [108] = function(line) P.EV_DoDoor(line, "blazeRaise") end,
    [109] = function(line) P.EV_DoDoor(line, "blazeOpen") end,
    [110] = function(line) P.EV_DoDoor(line, "blazeClose") end,
    [119] = function(line) P.EV_DoFloor(line, "raiseFloorToNearest") end,
    [121] = function(line) P.EV_DoPlat(line, "blazeDWUS", 0) end,
    [130] = function(line) P.EV_DoFloor(line, "raiseFloorTurbo") end,
    [141] = function(line) P.EV_DoCeiling(line, "silentCrushAndRaise") end,
}

local CROSS_AGAIN = {
    [72] = function(line) P.EV_DoCeiling(line, "lowerAndCrush") end,
    [73] = function(line) P.EV_DoCeiling(line, "crushAndRaise") end,
    [74] = function(line) P.EV_CeilingCrushStop(line) end,
    [75] = function(line) P.EV_DoDoor(line, "close") end,
    [76] = function(line) P.EV_DoDoor(line, "close30ThenOpen") end,
    [77] = function(line) P.EV_DoCeiling(line, "fastCrushAndRaise") end,
    [79] = function(line) P.EV_LightTurnOn(line, 35) end,
    [80] = function(line) P.EV_LightTurnOn(line, 0) end,
    [81] = function(line) P.EV_LightTurnOn(line, 255) end,
    [82] = function(line) P.EV_DoFloor(line, "lowerFloorToLowest") end,
    [83] = function(line) P.EV_DoFloor(line, "lowerFloor") end,
    [84] = function(line) P.EV_DoFloor(line, "lowerAndChange") end,
    [86] = function(line) P.EV_DoDoor(line, "open") end,
    [87] = function(line) P.EV_DoPlat(line, "perpetualRaise", 0) end,
    [88] = function(line) P.EV_DoPlat(line, "downWaitUpStay", 0) end,
    [89] = function(line) P.EV_StopPlat(line) end,
    [90] = function(line) P.EV_DoDoor(line, "normal") end,
    [91] = function(line) P.EV_DoFloor(line, "raiseFloor") end,
    [92] = function(line) P.EV_DoFloor(line, "raiseFloor24") end,
    [93] = function(line) P.EV_DoFloor(line, "raiseFloor24AndChange") end,
    [94] = function(line) P.EV_DoFloor(line, "raiseFloorCrush") end,
    [95] = function(line) P.EV_DoPlat(line, "raiseToNearestAndChange", 0) end,
    [96] = function(line) P.EV_DoFloor(line, "raiseToTexture") end,
    [97] = function(line, side, thing) P.EV_Teleport(line, side, thing) end,
    [98] = function(line) P.EV_DoFloor(line, "turboLower") end,
    [105] = function(line) P.EV_DoDoor(line, "blazeRaise") end,
    [106] = function(line) P.EV_DoDoor(line, "blazeOpen") end,
    [107] = function(line) P.EV_DoDoor(line, "blazeClose") end,
    [120] = function(line) P.EV_DoPlat(line, "blazeDWUS", 0) end,
    [126] = function(line, side, thing)
        if not thing.player then
            P.EV_Teleport(line, side, thing)
        end
    end,
    [128] = function(line) P.EV_DoFloor(line, "raiseFloorToNearest") end,
    [129] = function(line) P.EV_DoFloor(line, "raiseFloorTurbo") end,
}

--- Triggers the special of the line of the given index that a thing is about to cross from the given side.
function P.P_CrossSpecialLine(linenum, side, thing)
    local level = P.level
    local line = P.map.lines[linenum]
    local special = level.lineSpecial[linenum]
    if not thing.player then
        if isMissileType(thing.type) then
            return
        end
        if not MONSTER_CROSS[special] then
            return
        end
    end
    if special == 52 then
        P.G_ExitLevel()
        return
    end
    if special == 124 then
        P.G_SecretExitLevel()
        return
    end
    if special == 125 then
        if not thing.player then
            P.EV_Teleport(line, side, thing)
            level.lineSpecial[linenum] = 0
        end
        return
    end
    local once = CROSS_ONCE[special]
    if once then
        once(line, side, thing)
        level.lineSpecial[linenum] = 0
        return
    end
    local again = CROSS_AGAIN[special]
    if again then
        again(line, side, thing)
    end
end

--- Triggers the special of a line hit by a shot of a thing.
function P.P_ShootSpecialLine(thing, line)
    local special = P.level.lineSpecial[line.index]
    if not thing.player and special ~= 46 then
        return
    end
    if special == 24 then
        P.EV_DoFloor(line, "raiseFloor")
        P.P_ChangeSwitchTexture(line, false)
    elseif special == 46 then
        P.EV_DoDoor(line, "open")
        P.P_ChangeSwitchTexture(line, true)
    elseif special == 47 then
        P.EV_DoPlat(line, "raiseToNearestAndChange", 0)
        P.P_ChangeSwitchTexture(line, false)
    end
end

--- Applies the special of the sector the player stands on: damage floors, secrets and the exit floor.
function P.P_PlayerInSpecialSector(player)
    local level = P.level
    local secnum = P.map.subsectors[player.mo.subsector].sector
    local sector = level.sectors[secnum]
    if player.mo.z ~= sector.floorheight then
        return
    end
    local special = sector.special
    if special == 0 then
        return
    end
    local tickHit = level.leveltime % 32 == 0
    if special == 5 then
        if not active(player.powers[PW_IRONFEET]) and tickHit then
            P.P_DamageMobj(player.mo, nil, nil, 10)
        end
    elseif special == 7 then
        if not active(player.powers[PW_IRONFEET]) and tickHit then
            P.P_DamageMobj(player.mo, nil, nil, 5)
        end
    elseif special == 16 or special == 4 then
        if not active(player.powers[PW_IRONFEET]) or P.P_Random() < 5 then
            if tickHit then
                P.P_DamageMobj(player.mo, nil, nil, 20)
            end
        end
    elseif special == 9 then
        player.secretcount = player.secretcount + 1
        sector.special = 0
    elseif special == 11 then
        if hasBit(player.cheats, CF_GODMODE) then
            player.cheats = player.cheats - CF_GODMODE
        end
        if tickHit then
            P.P_DamageMobj(player.mo, nil, nil, 20)
        end
        if player.health <= 10 then
            P.G_ExitLevel()
        end
    else
        error("P_PlayerInSpecialSector: unknown special " .. tostring(special))
    end
end

--- Counts down the switches that pop back, restoring their texture and playing their sound.
function P.P_UpdateSpecials()
    local level = P.level
    local buttons = level.buttons
    for i = 1, P.MAXBUTTONS do
        local button = buttons[i]
        if button and button.btimer > 0 then
            button.btimer = button.btimer - 1
            if button.btimer == 0 then
                local sidenum = P.map.lines[button.line].sidenum[1]
                if button.where == "top" then
                    level.sideTop[sidenum] = button.btexture
                elseif button.where == "middle" then
                    level.sideMid[sidenum] = button.btexture
                else
                    level.sideBottom[sidenum] = button.btexture
                end
                P.S_StartSound(P.sectorSoundOrg(button.soundsector), "sfx_swtchn")
                buttons[i] = false
            end
        end
    end
end

--- Starts the donut of the tagged sectors: the inner floor lowers and the ring rises to the outer floor; returns true when one started.
function P.EV_DoDonut(line)
    local level = P.level
    local sectors = level.sectors
    local rtn = false
    local secnum = 0
    while true do
        secnum = P.P_FindSectorFromLineTag(line, secnum)
        if secnum < 0 then
            break
        end
        local s1 = sectors[secnum]
        if not s1.specialdata then
            rtn = true
            local s2num = P.getNextSector(P.map.sectors[secnum].lines[1], secnum)
            local s2lines = P.map.sectors[s2num].lines
            for i = 1, #s2lines do
                local check = s2lines[i]
                if check.backsector ~= secnum then
                    local s3 = sectors[check.backsector]
                    local ring = {
                        kind = "floor", type = "donutRaise", crush = false, direction = 1, sector = s2num,
                        speed = P.FLOORSPEED / 2, texture = s3.floorpic, newspecial = 0, floordestheight = s3.floorheight,
                    }
                    P.P_AddThinker(ring)
                    sectors[s2num].specialdata = ring
                    local inner = {
                        kind = "floor", type = "lowerFloor", crush = false, direction = -1, sector = secnum,
                        speed = P.FLOORSPEED / 2, floordestheight = s3.floorheight,
                    }
                    P.P_AddThinker(inner)
                    s1.specialdata = inner
                    break
                end
            end
        end
    end
    return rtn
end

--- Spawns the thinkers of the sector specials of a new level and resets the lists of moving ceilings, platforms and switches.
function P.P_SpawnSpecials()
    local level = P.level
    local sectors = level.sectors
    for i = 1, #sectors do
        local sector = sectors[i]
        local special = sector.special
        if special == 1 then
            P.P_SpawnLightFlash(i)
        elseif special == 2 then
            P.P_SpawnStrobeFlash(i, FASTDARK, false)
        elseif special == 3 then
            P.P_SpawnStrobeFlash(i, SLOWDARK, false)
        elseif special == 4 then
            P.P_SpawnStrobeFlash(i, FASTDARK, false)
            sector.special = 4
        elseif special == 8 then
            P.P_SpawnGlowingLight(i)
        elseif special == 9 then
            level.totalsecrets = level.totalsecrets + 1
        elseif special == 10 then
            P.P_SpawnDoorCloseIn30(i)
        elseif special == 12 then
            P.P_SpawnStrobeFlash(i, SLOWDARK, true)
        elseif special == 13 then
            P.P_SpawnStrobeFlash(i, FASTDARK, true)
        elseif special == 14 then
            P.P_SpawnDoorRaiseIn5Mins(i, i)
        elseif special == 17 then
            P.P_SpawnFireFlicker(i)
        end
    end
    level.activeceilings = {}
    level.activeplats = {}
    level.buttons = {}
    for i = 1, P.MAXCEILINGS do
        level.activeceilings[i] = false
    end
    for i = 1, P.MAXPLATS do
        level.activeplats[i] = false
    end
    for i = 1, P.MAXBUTTONS do
        level.buttons[i] = false
    end
end

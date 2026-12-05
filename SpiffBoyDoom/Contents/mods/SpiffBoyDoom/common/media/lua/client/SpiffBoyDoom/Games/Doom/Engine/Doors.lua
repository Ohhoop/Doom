-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/Spec"
require "SpiffBoyDoom/Games/Doom/Data/Strings"

local P = SpiffBoyDoom.Doom.P
local Strings = SpiffBoyDoom.Doom.Strings

local VDOORSPEED = 2
local VDOORWAIT = 150
local IT_BLUECARD = 0
local IT_YELLOWCARD = 1
local IT_REDCARD = 2
local IT_BLUESKULL = 3
local IT_YELLOWSKULL = 4
local IT_REDSKULL = 5

P.VDOORSPEED = VDOORSPEED
P.VDOORWAIT = VDOORWAIT

--- Returns true when the player holds the card or the skull key of a colour.
local function hasKey(player, card, skull)
    local cards = player.cards
    local function held(value)
        return value ~= nil and value ~= false and value ~= 0
    end
    return held(cards[card]) or held(cards[skull])
end

--- Ends a door: frees its sector and removes its thinker.
local function finishDoor(door)
    P.level.sectors[door.sector].specialdata = nil
    P.P_RemoveThinker(door)
end

--- Moves a vertical door one tic: waits, opens, closes, bounces off things, and ends at its destination.
function P.T_VerticalDoor(door)
    local sectors = P.level.sectors
    local soundorg = P.sectorSoundOrg(door.sector)
    local direction = door.direction
    if direction == 0 then
        door.topcountdown = door.topcountdown - 1
        if door.topcountdown == 0 then
            if door.type == "blazeRaise" then
                door.direction = -1
                P.S_StartSound(soundorg, "sfx_bdcls")
            elseif door.type == "normal" then
                door.direction = -1
                P.S_StartSound(soundorg, "sfx_dorcls")
            elseif door.type == "close30ThenOpen" then
                door.direction = 1
                P.S_StartSound(soundorg, "sfx_doropn")
            end
        end
    elseif direction == 2 then
        door.topcountdown = door.topcountdown - 1
        if door.topcountdown == 0 then
            if door.type == "raiseIn5Mins" then
                door.direction = 1
                door.type = "normal"
                P.S_StartSound(soundorg, "sfx_doropn")
            end
        end
    elseif direction == -1 then
        local res = P.T_MovePlane(door.sector, door.speed, sectors[door.sector].floorheight, false, 1, door.direction)
        if res == "pastdest" then
            local doorType = door.type
            if doorType == "blazeRaise" or doorType == "blazeClose" then
                finishDoor(door)
                P.S_StartSound(soundorg, "sfx_bdcls")
            elseif doorType == "normal" or doorType == "close" then
                finishDoor(door)
            elseif doorType == "close30ThenOpen" then
                door.direction = 0
                door.topcountdown = 35 * 30
            end
        elseif res == "crushed" then
            if door.type ~= "blazeClose" and door.type ~= "close" then
                door.direction = 1
                P.S_StartSound(soundorg, "sfx_doropn")
            end
        end
    elseif direction == 1 then
        local res = P.T_MovePlane(door.sector, door.speed, door.topheight, false, 1, door.direction)
        if res == "pastdest" then
            local doorType = door.type
            if doorType == "blazeRaise" or doorType == "normal" then
                door.direction = 0
                door.topcountdown = door.topwait
            elseif doorType == "close30ThenOpen" or doorType == "blazeOpen" or doorType == "open" then
                finishDoor(door)
            end
        end
    end
end

P.thinkerFunctions.door = P.T_VerticalDoor

--- Opens a door of a switch locked by a key: refuses with a message when the player lacks the key; returns true when a door started.
function P.EV_DoLockedDoor(line, doorType, thing)
    local player = thing.player
    if not player then
        return false
    end
    local special = P.level.lineSpecial[line.index]
    if special == 99 or special == 133 then
        if not hasKey(player, IT_BLUECARD, IT_BLUESKULL) then
            player.message = Strings.PD_BLUEO
            P.S_StartSound(nil, "sfx_oof")
            return false
        end
    elseif special == 134 or special == 135 then
        if not hasKey(player, IT_REDCARD, IT_REDSKULL) then
            player.message = Strings.PD_REDO
            P.S_StartSound(nil, "sfx_oof")
            return false
        end
    elseif special == 136 or special == 137 then
        if not hasKey(player, IT_YELLOWCARD, IT_YELLOWSKULL) then
            player.message = Strings.PD_YELLOWO
            P.S_StartSound(nil, "sfx_oof")
            return false
        end
    end
    return P.EV_DoDoor(line, doorType)
end

--- Starts a door of the given type in every free sector tagged like the line; returns true when one started.
function P.EV_DoDoor(line, doorType)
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
            local door = { kind = "door", sector = secnum, type = doorType, topwait = VDOORWAIT, speed = VDOORSPEED, direction = 0, topheight = 0, topcountdown = 0 }
            P.P_AddThinker(door)
            sec.specialdata = door
            local soundorg = P.sectorSoundOrg(secnum)
            if doorType == "blazeClose" then
                door.topheight = P.P_FindLowestCeilingSurrounding(secnum) - 4
                door.direction = -1
                door.speed = VDOORSPEED * 4
                P.S_StartSound(soundorg, "sfx_bdcls")
            elseif doorType == "close" then
                door.topheight = P.P_FindLowestCeilingSurrounding(secnum) - 4
                door.direction = -1
                P.S_StartSound(soundorg, "sfx_dorcls")
            elseif doorType == "close30ThenOpen" then
                door.topheight = sec.ceilingheight
                door.direction = -1
                P.S_StartSound(soundorg, "sfx_dorcls")
            elseif doorType == "blazeRaise" or doorType == "blazeOpen" then
                door.direction = 1
                door.topheight = P.P_FindLowestCeilingSurrounding(secnum) - 4
                door.speed = VDOORSPEED * 4
                if door.topheight ~= sec.ceilingheight then
                    P.S_StartSound(soundorg, "sfx_bdopn")
                end
            elseif doorType == "normal" or doorType == "open" then
                door.direction = 1
                door.topheight = P.P_FindLowestCeilingSurrounding(secnum) - 4
                if door.topheight ~= sec.ceilingheight then
                    P.S_StartSound(soundorg, "sfx_doropn")
                end
            end
        end
    end
    return rtn
end

--- Opens or reverses the door behind a line a thing uses directly, checking the keys of locked doors.
function P.EV_VerticalDoor(line, thing)
    local level = P.level
    local player = thing.player
    local special = level.lineSpecial[line.index]
    if special == 26 or special == 32 then
        if not player then
            return
        end
        if not hasKey(player, IT_BLUECARD, IT_BLUESKULL) then
            player.message = Strings.PD_BLUEK
            P.S_StartSound(nil, "sfx_oof")
            return
        end
    elseif special == 27 or special == 34 then
        if not player then
            return
        end
        if not hasKey(player, IT_YELLOWCARD, IT_YELLOWSKULL) then
            player.message = Strings.PD_YELLOWK
            P.S_StartSound(nil, "sfx_oof")
            return
        end
    elseif special == 28 or special == 33 then
        if not player then
            return
        end
        if not hasKey(player, IT_REDCARD, IT_REDSKULL) then
            player.message = Strings.PD_REDK
            P.S_StartSound(nil, "sfx_oof")
            return
        end
    end
    local secnum = P.map.sides[line.sidenum[2]].sector
    local sec = level.sectors[secnum]
    local soundorg = P.sectorSoundOrg(secnum)
    if sec.specialdata then
        local door = sec.specialdata
        if special == 1 or special == 26 or special == 27 or special == 28 or special == 117 then
            if door.direction == -1 then
                door.direction = 1
            else
                if not thing.player then
                    return
                end
                door.direction = -1
            end
            return
        end
    end
    if special == 117 or special == 118 then
        P.S_StartSound(soundorg, "sfx_bdopn")
    else
        P.S_StartSound(soundorg, "sfx_doropn")
    end
    local door = { kind = "door", sector = secnum, direction = 1, speed = VDOORSPEED, topwait = VDOORWAIT, type = "normal", topheight = 0, topcountdown = 0 }
    P.P_AddThinker(door)
    sec.specialdata = door
    if special == 1 or special == 26 or special == 27 or special == 28 then
        door.type = "normal"
    elseif special == 31 or special == 32 or special == 33 or special == 34 then
        door.type = "open"
        level.lineSpecial[line.index] = 0
    elseif special == 117 then
        door.type = "blazeRaise"
        door.speed = VDOORSPEED * 4
    elseif special == 118 then
        door.type = "blazeOpen"
        level.lineSpecial[line.index] = 0
        door.speed = VDOORSPEED * 4
    end
    door.topheight = P.P_FindLowestCeilingSurrounding(secnum) - 4
end

--- Spawns the door of a sector that closes 30 seconds after the level starts.
function P.P_SpawnDoorCloseIn30(secnum)
    local sec = P.level.sectors[secnum]
    local door = { kind = "door", sector = secnum, direction = 0, type = "normal", speed = VDOORSPEED, topcountdown = 30 * 35, topwait = 0, topheight = 0 }
    P.P_AddThinker(door)
    sec.specialdata = door
    sec.special = 0
end

--- Spawns the door of a sector that opens 5 minutes after the level starts.
function P.P_SpawnDoorRaiseIn5Mins(secnum, unusedSecnum)
    local sec = P.level.sectors[secnum]
    local door = {
        kind = "door", sector = secnum, direction = 2, type = "raiseIn5Mins", speed = VDOORSPEED,
        topheight = P.P_FindLowestCeilingSurrounding(secnum) - 4, topwait = VDOORWAIT, topcountdown = 5 * 60 * 35,
    }
    P.P_AddThinker(door)
    sec.specialdata = door
    sec.special = 0
end

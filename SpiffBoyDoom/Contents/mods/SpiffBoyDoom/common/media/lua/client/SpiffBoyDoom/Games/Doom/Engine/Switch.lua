-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/Spec"

local P = SpiffBoyDoom.Doom.P
local floor = math.floor

local ML_SECRET = 32
local BUTTONTIME = 35
local SWITCH_EPISODE = 2

P.MAXBUTTONS = 16
P.BUTTONTIME = BUTTONTIME

P.alphSwitchList = {
    { "SW1BRCOM", "SW2BRCOM", 1 }, { "SW1BRN1", "SW2BRN1", 1 }, { "SW1BRN2", "SW2BRN2", 1 }, { "SW1BRNGN", "SW2BRNGN", 1 },
    { "SW1BROWN", "SW2BROWN", 1 }, { "SW1COMM", "SW2COMM", 1 }, { "SW1COMP", "SW2COMP", 1 }, { "SW1DIRT", "SW2DIRT", 1 },
    { "SW1EXIT", "SW2EXIT", 1 }, { "SW1GRAY", "SW2GRAY", 1 }, { "SW1GRAY1", "SW2GRAY1", 1 }, { "SW1METAL", "SW2METAL", 1 },
    { "SW1PIPE", "SW2PIPE", 1 }, { "SW1SLAD", "SW2SLAD", 1 }, { "SW1STARG", "SW2STARG", 1 }, { "SW1STON1", "SW2STON1", 1 },
    { "SW1STON2", "SW2STON2", 1 }, { "SW1STONE", "SW2STONE", 1 }, { "SW1STRTN", "SW2STRTN", 1 },
    { "SW1BLUE", "SW2BLUE", 2 }, { "SW1CMT", "SW2CMT", 2 }, { "SW1GARG", "SW2GARG", 2 }, { "SW1GSTON", "SW2GSTON", 2 },
    { "SW1HOT", "SW2HOT", 2 }, { "SW1LION", "SW2LION", 2 }, { "SW1SATYR", "SW2SATYR", 2 }, { "SW1SKIN", "SW2SKIN", 2 },
    { "SW1VINE", "SW2VINE", 2 }, { "SW1WOOD", "SW2WOOD", 2 },
    { "SW1PANEL", "SW2PANEL", 3 }, { "SW1ROCK", "SW2ROCK", 3 }, { "SW1MET2", "SW2MET2", 3 }, { "SW1WDMET", "SW2WDMET", 3 },
    { "SW1BRIK", "SW2BRIK", 3 }, { "SW1MOD1", "SW2MOD1", 3 }, { "SW1ZIM", "SW2ZIM", 3 }, { "SW1STON6", "SW2STON6", 3 },
    { "SW1TEK", "SW2TEK", 3 }, { "SW1MARB", "SW2MARB", 3 }, { "SW1SKULL", "SW2SKULL", 3 },
}

--- Builds the list of switch texture names of the registered game, each pair kept side by side: on, off, on, off.
function P.P_InitSwitchList()
    local list = {}
    for i = 1, #P.alphSwitchList do
        local entry = P.alphSwitchList[i]
        if entry[3] <= SWITCH_EPISODE then
            list[#list + 1] = entry[1]
            list[#list + 1] = entry[2]
        end
    end
    P.switchlist = list
end

P.P_InitSwitchList()

--- Starts the timer of a switch that pops back, unless that line already has one; raises an error when no slot is free.
function P.P_StartButton(line, where, texture, time)
    local buttons = P.level.buttons
    for i = 1, P.MAXBUTTONS do
        local button = buttons[i]
        if button and button.btimer > 0 and button.line == line.index then
            return
        end
    end
    for i = 1, P.MAXBUTTONS do
        local button = buttons[i]
        if not button or button.btimer == 0 then
            buttons[i] = { line = line.index, where = where, btexture = texture, btimer = time, soundsector = line.frontsector }
            return
        end
    end
    error("P_StartButton: no button slots left!")
end

--- Returns the sound origin of the first switch slot, as C plays switch sounds from buttonlist[0].
local function firstButtonOrigin()
    local button = P.level.buttons[1]
    if button then
        return P.sectorSoundOrg(button.soundsector)
    end
    return nil
end

--- Flips the switch texture of the front side of a line, clearing its special unless it can be used again, and starts the pop back timer when it can.
function P.P_ChangeSwitchTexture(line, useAgain)
    local level = P.level
    if not useAgain then
        level.lineSpecial[line.index] = 0
    end
    local sidenum = line.sidenum[1]
    local texTop = level.sideTop[sidenum]
    local texMid = level.sideMid[sidenum]
    local texBot = level.sideBottom[sidenum]
    local sound = "sfx_swtchn"
    if level.lineSpecial[line.index] == 11 then
        sound = "sfx_swtchx"
    end
    local list = P.switchlist
    for i = 1, #list do
        local other = list[i + 1]
        if i % 2 == 0 then
            other = list[i - 1]
        end
        if list[i] == texTop then
            P.S_StartSound(firstButtonOrigin(), sound)
            level.sideTop[sidenum] = other
            if useAgain then
                P.P_StartButton(line, "top", list[i], BUTTONTIME)
            end
            return
        elseif list[i] == texMid then
            P.S_StartSound(firstButtonOrigin(), sound)
            level.sideMid[sidenum] = other
            if useAgain then
                P.P_StartButton(line, "middle", list[i], BUTTONTIME)
            end
            return
        elseif list[i] == texBot then
            P.S_StartSound(firstButtonOrigin(), sound)
            level.sideBottom[sidenum] = other
            if useAgain then
                P.P_StartButton(line, "bottom", list[i], BUTTONTIME)
            end
            return
        end
    end
end

local DOOR_USE = { [1] = true, [26] = true, [27] = true, [28] = true, [31] = true, [32] = true, [33] = true, [34] = true, [117] = true, [118] = true }

local USE_ONCE = {
    [7] = function(line) return P.EV_BuildStairs(line, "build8") end,
    [9] = function(line) return P.EV_DoDonut(line) end,
    [14] = function(line) return P.EV_DoPlat(line, "raiseAndChange", 32) end,
    [15] = function(line) return P.EV_DoPlat(line, "raiseAndChange", 24) end,
    [18] = function(line) return P.EV_DoFloor(line, "raiseFloorToNearest") end,
    [20] = function(line) return P.EV_DoPlat(line, "raiseToNearestAndChange", 0) end,
    [21] = function(line) return P.EV_DoPlat(line, "downWaitUpStay", 0) end,
    [23] = function(line) return P.EV_DoFloor(line, "lowerFloorToLowest") end,
    [29] = function(line) return P.EV_DoDoor(line, "normal") end,
    [41] = function(line) return P.EV_DoCeiling(line, "lowerToFloor") end,
    [71] = function(line) return P.EV_DoFloor(line, "turboLower") end,
    [49] = function(line) return P.EV_DoCeiling(line, "crushAndRaise") end,
    [50] = function(line) return P.EV_DoDoor(line, "close") end,
    [55] = function(line) return P.EV_DoFloor(line, "raiseFloorCrush") end,
    [101] = function(line) return P.EV_DoFloor(line, "raiseFloor") end,
    [102] = function(line) return P.EV_DoFloor(line, "lowerFloor") end,
    [103] = function(line) return P.EV_DoDoor(line, "open") end,
    [111] = function(line) return P.EV_DoDoor(line, "blazeRaise") end,
    [112] = function(line) return P.EV_DoDoor(line, "blazeOpen") end,
    [113] = function(line) return P.EV_DoDoor(line, "blazeClose") end,
    [122] = function(line) return P.EV_DoPlat(line, "blazeDWUS", 0) end,
    [127] = function(line) return P.EV_BuildStairs(line, "turbo16") end,
    [131] = function(line) return P.EV_DoFloor(line, "raiseFloorTurbo") end,
    [133] = function(line, thing) return P.EV_DoLockedDoor(line, "blazeOpen", thing) end,
    [135] = function(line, thing) return P.EV_DoLockedDoor(line, "blazeOpen", thing) end,
    [137] = function(line, thing) return P.EV_DoLockedDoor(line, "blazeOpen", thing) end,
    [140] = function(line) return P.EV_DoFloor(line, "raiseFloor512") end,
}

local USE_AGAIN = {
    [42] = function(line) return P.EV_DoDoor(line, "close") end,
    [43] = function(line) return P.EV_DoCeiling(line, "lowerToFloor") end,
    [45] = function(line) return P.EV_DoFloor(line, "lowerFloor") end,
    [60] = function(line) return P.EV_DoFloor(line, "lowerFloorToLowest") end,
    [61] = function(line) return P.EV_DoDoor(line, "open") end,
    [62] = function(line) return P.EV_DoPlat(line, "downWaitUpStay", 1) end,
    [63] = function(line) return P.EV_DoDoor(line, "normal") end,
    [64] = function(line) return P.EV_DoFloor(line, "raiseFloor") end,
    [66] = function(line) return P.EV_DoPlat(line, "raiseAndChange", 24) end,
    [67] = function(line) return P.EV_DoPlat(line, "raiseAndChange", 32) end,
    [65] = function(line) return P.EV_DoFloor(line, "raiseFloorCrush") end,
    [68] = function(line) return P.EV_DoPlat(line, "raiseToNearestAndChange", 0) end,
    [69] = function(line) return P.EV_DoFloor(line, "raiseFloorToNearest") end,
    [70] = function(line) return P.EV_DoFloor(line, "turboLower") end,
    [114] = function(line) return P.EV_DoDoor(line, "blazeRaise") end,
    [115] = function(line) return P.EV_DoDoor(line, "blazeOpen") end,
    [116] = function(line) return P.EV_DoDoor(line, "blazeClose") end,
    [123] = function(line) return P.EV_DoPlat(line, "blazeDWUS", 0) end,
    [132] = function(line) return P.EV_DoFloor(line, "raiseFloorTurbo") end,
    [99] = function(line, thing) return P.EV_DoLockedDoor(line, "blazeOpen", thing) end,
    [134] = function(line, thing) return P.EV_DoLockedDoor(line, "blazeOpen", thing) end,
    [136] = function(line, thing) return P.EV_DoLockedDoor(line, "blazeOpen", thing) end,
}

--- Triggers the special of a line a thing uses from the given side (0 front, 1 back); returns false when the line refuses that thing or side.
function P.P_UseSpecialLine(thing, line, side)
    local special = P.level.lineSpecial[line.index]
    if side ~= 0 and special ~= 124 then
        return false
    end
    if not thing.player then
        if floor(line.flags / ML_SECRET) % 2 == 1 then
            return false
        end
        if special ~= 1 and special ~= 32 and special ~= 33 and special ~= 34 then
            return false
        end
    end
    if DOOR_USE[special] then
        P.EV_VerticalDoor(line, thing)
    elseif special == 11 then
        P.P_ChangeSwitchTexture(line, false)
        P.G_ExitLevel()
    elseif special == 51 then
        P.P_ChangeSwitchTexture(line, false)
        P.G_SecretExitLevel()
    elseif special == 138 then
        P.EV_LightTurnOn(line, 255)
        P.P_ChangeSwitchTexture(line, true)
    elseif special == 139 then
        P.EV_LightTurnOn(line, 35)
        P.P_ChangeSwitchTexture(line, true)
    elseif USE_ONCE[special] then
        if USE_ONCE[special](line, thing) then
            P.P_ChangeSwitchTexture(line, false)
        end
    elseif USE_AGAIN[special] then
        if USE_AGAIN[special](line, thing) then
            P.P_ChangeSwitchTexture(line, true)
        end
    end
    return true
end

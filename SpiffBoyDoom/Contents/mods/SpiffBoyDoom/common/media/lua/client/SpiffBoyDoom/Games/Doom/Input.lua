-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"

local Input = {}
SpiffBoyDoom.Doom.Input = Input

local FORWARD_MOVE = 45
local SIDE_MOVE = 36
local TURN_FAST = 1152
local TURN_SLOW = 320
local SLOW_TURN_TICS = 6
local USE_TAP_TICKS = 15
local BT_ATTACK = 1
local BT_USE = 2
local BT_CHANGE = 4
local BT_WEAPON_STEP = 8
local WEAPON_CYCLE = { 0, 7, 1, 2, 3, 4, 5, 6 }

--- Returns the fresh input state kept in the game: buttons seen, the timing of B and the latched one tic actions.
function Input.newState()
    return {
        up = false, down = false, left = false, right = false, a = false, b = false,
        bDown = false, bTicks = 0, bUsed = false,
        turnheld = 0, useLatch = false, weaponLatch = false,
    }
end

--- Reads the buttons of one console tick: holds the directions, times B and latches use and weapon changes for the next tic.
function Input.update(doom, input)
    local state = doom.input
    local held = input.held
    local pressed = input.pressed
    state.up = held.up or pressed.up
    state.down = held.down or pressed.down
    state.left = held.left or pressed.left
    state.right = held.right or pressed.right
    state.a = held.a or pressed.a
    local bNow = held.b or pressed.b
    if bNow then
        if not state.bDown then
            state.bDown = true
            state.bTicks = 0
            state.bUsed = false
        end
        state.bTicks = state.bTicks + 1
        if state.left or state.right or pressed.down then
            state.bUsed = true
        end
        if pressed.down then
            state.weaponLatch = true
        end
        if not held.b then
            state.bDown = false
            if state.bTicks < USE_TAP_TICKS and not state.bUsed then
                state.useLatch = true
            end
        end
    elseif state.bDown then
        state.bDown = false
        if state.bTicks < USE_TAP_TICKS and not state.bUsed then
            state.useLatch = true
        end
    end
    state.b = bNow and true or false
end

--- Returns what Start does on this tick: "automap" with B held, "menu" alone, nil when Start was not pressed.
function Input.startAction(doom, input)
    if not input.pressed.start then
        return nil
    end
    if doom.input.b then
        doom.input.bUsed = true
        return "automap"
    end
    return "menu"
end

--- Returns the next weapon the player owns after the ready one, in the order of the weapon keys of DOOM, or nil.
local function nextWeapon(player)
    local current = player.readyweapon
    local at = 1
    for i = 1, #WEAPON_CYCLE do
        if WEAPON_CYCLE[i] == current then
            at = i
            break
        end
    end
    for step = 1, #WEAPON_CYCLE - 1 do
        local index = (at - 1 + step) - math.floor((at - 1 + step) / #WEAPON_CYCLE) * #WEAPON_CYCLE + 1
        local weapon = WEAPON_CYCLE[index]
        if player.weaponowned[weapon] then
            return weapon
        end
    end
    return nil
end

--- Fills the ticcmd of the player for one game tic from the buttons held and the latched actions, as G_BuildTiccmd does for the keyboard.
function Input.buildCmd(doom, player)
    local state = doom.input
    local cmd = player.cmd
    local forward, side, turn, buttons = 0, 0, 0, 0
    if (state.left or state.right) and not state.b then
        state.turnheld = state.turnheld + 1
    else
        state.turnheld = 0
    end
    local speed = TURN_FAST
    if state.turnheld < SLOW_TURN_TICS then
        speed = TURN_SLOW
    end
    if state.b then
        if state.right then
            side = side + SIDE_MOVE
        end
        if state.left then
            side = side - SIDE_MOVE
        end
    else
        if state.right then
            turn = turn - speed
        end
        if state.left then
            turn = turn + speed
        end
    end
    if state.up then
        forward = forward + FORWARD_MOVE
    end
    if state.down and not state.b then
        forward = forward - FORWARD_MOVE
    end
    if state.a then
        buttons = buttons + BT_ATTACK
    end
    if state.useLatch then
        state.useLatch = false
        buttons = buttons + BT_USE
    end
    if state.weaponLatch then
        state.weaponLatch = false
        local weapon = nextWeapon(player)
        if weapon then
            buttons = buttons + BT_CHANGE + weapon * BT_WEAPON_STEP
        end
    end
    cmd.forwardmove = forward
    cmd.sidemove = side
    cmd.angleturn = turn
    cmd.buttons = buttons
end

--- Clears the held buttons and latched actions, when play starts again after a menu or a new level.
function Input.clear(doom)
    doom.input = Input.newState()
end

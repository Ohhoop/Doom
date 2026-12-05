-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Render/StatusBar"

local Render = SpiffBoyDoom.Doom.Render

local Hud = {}
Render.Hud = Hud

local MSGTIMEOUT = 4 * 35
local MESSAGE = { lines = 2, width = 176, margin = 2, raise = 2 }
local hudOps = {}

--- Advances the message line by one gametic, as HU_Ticker does: counts the shown message down and takes a new message of the player into doom.hud.
function Hud.tick(doom)
    local hud = doom.hud
    if hud and hud.tics > 0 then
        hud.tics = hud.tics - 1
        if hud.tics == 0 then
            doom.hud = nil
        end
    end
    local player = doom.player
    if player and player.message then
        if doom.showMessages ~= false then
            doom.hud = { text = player.message, tics = MSGTIMEOUT }
        end
        player.message = nil
    end
end

--- Returns the operations of the message line: the message in the pixel font of the console on a dark band at the top of the screen, wrapped to the width of the screen and cut to at most two lines.
function Hud.build(screen, doom)
    local ops = hudOps
    for i = #ops, 1, -1 do
        ops[i] = nil
    end
    local hud = doom.hud
    if not hud then
        return ops
    end
    local wrapped = screen:wrapText(hud.text, MESSAGE.width)
    local count = #wrapped < MESSAGE.lines and #wrapped or MESSAGE.lines
    local longest = 0
    for i = 1, count do
        local w = screen:textWidth(wrapped[i])
        if w > longest then
            longest = w
        end
    end
    local step = screen:lineHeight()
    Render.StatusBar.addRect(ops, 0, 0, longest + 2 * MESSAGE.margin, count * step + MESSAGE.margin, 1)
    for i = 1, count do
        Render.StatusBar.addText(ops, wrapped[i], MESSAGE.margin, MESSAGE.margin + (i - 1) * step - MESSAGE.raise, "left", 4)
    end
    return ops
end

--- Draws the message line at the top left of the screen; returns the calls spent.
function Hud.draw(screen, doom)
    return Render.StatusBar.drawOps(screen, Hud.build(screen, doom))
end

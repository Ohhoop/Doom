-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Render/StatusBar"

local Render = SpiffBoyDoom.Doom.Render

local Hud = {}
Render.Hud = Hud

local MSGTIMEOUT = 4 * 35
local MESSAGE = { chars = 34, lines = 2, charWidth = 5, margin = 2, lineStep = 11, raise = 2 }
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

--- Returns the operations of the message line: the message in the pixel font of the console on a dark band at the top of the screen, cut into at most two lines.
function Hud.build(doom)
    local ops = hudOps
    for i = #ops, 1, -1 do
        ops[i] = nil
    end
    local hud = doom.hud
    if not hud then
        return ops
    end
    local text = hud.text
    local lines = {}
    while string.len(text) > 0 and #lines < MESSAGE.lines do
        if string.len(text) <= MESSAGE.chars then
            lines[#lines + 1] = text
            text = ""
        else
            local cut = MESSAGE.chars
            while cut > 1 and string.sub(text, cut, cut) ~= " " do
                cut = cut - 1
            end
            if cut <= 1 then
                cut = MESSAGE.chars
            end
            lines[#lines + 1] = string.sub(text, 1, cut - 1)
            text = string.sub(text, cut + 1)
        end
    end
    local longest = 0
    for i = 1, #lines do
        if string.len(lines[i]) > longest then
            longest = string.len(lines[i])
        end
    end
    local width = longest * MESSAGE.charWidth + 2 * MESSAGE.margin
    if width > 180 then
        width = 180
    end
    Render.StatusBar.addRect(ops, 0, 0, width, #lines * MESSAGE.lineStep + MESSAGE.margin, 1)
    for i = 1, #lines do
        Render.StatusBar.addText(ops, lines[i], MESSAGE.margin, MESSAGE.margin + (i - 1) * MESSAGE.lineStep - MESSAGE.raise, "left", 4)
    end
    return ops
end

--- Draws the message line at the top left of the screen; returns the calls spent.
function Hud.draw(screen, doom)
    return Render.StatusBar.drawOps(screen, Hud.build(doom))
end

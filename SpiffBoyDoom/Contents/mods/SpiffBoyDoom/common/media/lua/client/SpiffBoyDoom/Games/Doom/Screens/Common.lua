-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Data/Strings"
require "SpiffBoyDoom/Games/Doom/Render/Pictures"

local Common = {}
SpiffBoyDoom.Doom.Screens.Common = Common

local floor = math.floor
local gameText = SpiffBoyDoomGame.gameText
local SHADES = SpiffBoyDoomGame.SHADES
local Pictures = SpiffBoyDoom.Doom.Render.Pictures

Common.SCALE_X = 0.5625
Common.SCALE_Y = 0.6
Common.SCREEN_W = 180
Common.SCREEN_H = 120

--- Returns the three colour values of a shade of the screen.
function Common.ink(index)
    local shade = SHADES[index]
    return shade.r, shade.g, shade.b
end

--- Returns the picture of the content of the given name at its display size: its width, height and offsets on the console screen.
function Common.picture(name)
    return Pictures.single(name)
end

--- Returns the screen position of the top left corner of a picture placed at a position of the 320x200 DOOM screen with its offsets.
function Common.patchCorner(name, x, y)
    local picture = Pictures.single(name)
    return floor(x * Common.SCALE_X + 0.5) - picture.ox, floor(y * Common.SCALE_Y + 0.5) - picture.oy
end

--- Draws a picture placed at a position of the 320x200 DOOM screen with its offsets, at its display size on the console screen.
function Common.patch(screen, name, x, y)
    local left, top = Common.patchCorner(name, x, y)
    Pictures.draw(screen, Pictures.single(name), left, top, 0)
end

--- Draws a picture with its top left corner at a position of the console screen, at its display size.
function Common.patchScreen(screen, name, x, y)
    Pictures.draw(screen, Pictures.single(name), x, y, 0)
end

--- Draws a full screen page: a text page in the pixel font of the console, or a picture over the whole console screen.
function Common.page(screen, name)
    local TextPages = SpiffBoyDoom.Doom.Screens.TextPages
    if TextPages.has(name) then
        TextPages.draw(screen, name)
        return
    end
    Pictures.draw(screen, Pictures.single(name), 0, 0, 0)
end

--- Returns the number of characters of a text in UTF-8.
function Common.length(text)
    local count = 0
    for i = 1, string.len(text) do
        local b = string.byte(text, i)
        if b < 128 or b > 191 then
            count = count + 1
        end
    end
    return count
end

--- Returns the first characters of a text in UTF-8, never cutting a character in two.
function Common.prefix(text, count)
    local seen = 0
    for i = 1, string.len(text) do
        local b = string.byte(text, i)
        if b < 128 or b > 191 then
            if seen == count then
                return string.sub(text, 1, i - 1)
            end
            seen = seen + 1
        end
    end
    return text
end

--- Splits a text on its line breaks and wraps every line to the given width, keeping empty lines.
function Common.wrapLines(screen, text, width)
    local lines = {}
    local start = 1
    while true do
        local stop = string.find(text, "\n", start, true)
        local part
        if stop then
            part = string.sub(text, start, stop - 1)
        else
            part = string.sub(text, start)
        end
        if part == "" then
            lines[#lines + 1] = ""
        else
            local wrapped = screen:wrapText(part, width)
            for i = 1, #wrapped do
                lines[#lines + 1] = wrapped[i]
            end
        end
        if not stop then
            break
        end
        start = stop + 1
    end
    while #lines > 0 and lines[#lines] == "" do
        lines[#lines] = nil
    end
    return lines
end

--- Draws a centred message box holding a DOOM text followed by the prompt of the buttons that answer it, as the menu of DOOM prints its messages.
function Common.message(screen, text, prompt)
    local lines = Common.wrapLines(screen, text .. "\n\n" .. prompt, Common.SCREEN_W - 12)
    local step = screen:lineHeight()
    local height = #lines * step + 6
    local top = floor((Common.SCREEN_H - height) / 2)
    screen:rect(2, top, Common.SCREEN_W - 4, height, Common.ink(1))
    for i = 1, #lines do
        if lines[i] ~= "" then
            screen:textCentre(lines[i], Common.SCREEN_W / 2, top + 3 + (i - 1) * step, Common.ink(4))
        end
    end
end

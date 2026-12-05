-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Screens/Common"

local Common = SpiffBoyDoom.Doom.Screens.Common
local gameText = SpiffBoyDoomGame.gameText
local floor = math.floor

local TextPages = {}
SpiffBoyDoom.Doom.Screens.TextPages = TextPages

local MARGIN = 6
local HELP_ROWS = {
    { "KeysUpDown", "ActMove" }, { "KeysLeftRight", "ActTurn" }, { "KeysA", "ActFire" }, { "KeysB", "ActUse" },
    { "KeysBLeftRight", "ActStrafe" }, { "KeysBDown", "ActWeapon" }, { "KeysBStart", "ActMap" }, { "KeysStart", "ActMenu" },
}
local CREDIT_LINES = {
    { "CreditTitle", 4 }, { "CreditContentLabel", 3 }, { "CreditContent", 4 }, { "CreditEngineLabel", 3 },
    { "CreditEngine", 4 }, { "CreditPortLabel", 3 }, { "CreditPort", 4 },
}
local PAGES = {}

--- Draws the controls of the cartridge, the buttons on the left and what they do on the right, one row each, the rows closer together when the lines of the language are too tall for all of them to fit the screen.
function PAGES.help(screen)
    screen:clear(Common.ink(1))
    local line = screen:lineHeight()
    local step = line
    if step * #HELP_ROWS > Common.SCREEN_H then
        step = floor((Common.SCREEN_H - line) / (#HELP_ROWS - 1))
    end
    local top = floor((Common.SCREEN_H - (#HELP_ROWS - 1) * step - line) / 2)
    for i = 1, #HELP_ROWS do
        local y = top + (i - 1) * step
        screen:text(gameText(HELP_ROWS[i][1]), MARGIN, y, Common.ink(4))
        screen:textRight(gameText(HELP_ROWS[i][2]), Common.SCREEN_W - MARGIN, y, Common.ink(3))
    end
end

--- Draws who made the cartridge and its content, centred, each label above its name.
function PAGES.credits(screen)
    screen:clear(Common.ink(1))
    local step = screen:lineHeight()
    local top = floor((Common.SCREEN_H - #CREDIT_LINES * step) / 2)
    for i = 1, #CREDIT_LINES do
        local line = CREDIT_LINES[i]
        screen:textCentre(gameText(line[1]), Common.SCREEN_W / 2, top + (i - 1) * step, Common.ink(line[2]))
    end
end

--- Returns true when a page name is one of the text pages.
function TextPages.has(name)
    return PAGES[name] ~= nil
end

--- Draws a text page by name.
function TextPages.draw(screen, name)
    PAGES[name](screen)
end

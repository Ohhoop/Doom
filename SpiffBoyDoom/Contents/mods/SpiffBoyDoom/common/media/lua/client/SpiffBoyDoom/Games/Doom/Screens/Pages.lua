-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Screens/Common"
require "SpiffBoyDoom/Games/Doom/Screens/TextPages"

local P = SpiffBoyDoom.Doom.P
local Common = SpiffBoyDoom.Doom.Screens.Common

local Pages = {}
SpiffBoyDoom.Doom.Screens.Pages = Pages

local SEQUENCE = {
    { name = "TITLEPIC", tics = 170, music = "intro" },
    { name = "credits", tics = 200 },
    { name = "help", tics = 200 },
}

--- Opens the title pages from their first page, as D_StartTitle.
function Pages.start(doom)
    doom.gamestate = "title"
    doom.pages = { sequence = 0, tic = 0, name = SEQUENCE[1].name }
    Pages.advance(doom)
end

--- Shows the next page of the cycle and starts the title music on the title picture, as D_DoAdvanceDemo without its demos.
function Pages.advance(doom)
    local pages = doom.pages
    pages.sequence = pages.sequence - math.floor(pages.sequence / #SEQUENCE) * #SEQUENCE + 1
    local page = SEQUENCE[pages.sequence]
    pages.tic = page.tics
    pages.name = page.name
    if page.music then
        P.S_ChangeMusic(page.music, false)
    end
end

--- Counts down the page shown for one game tic and moves to the next page when its time is over, as D_PageTicker.
function Pages.ticker(doom)
    local pages = doom.pages
    pages.tic = pages.tic - 1
    if pages.tic < 0 then
        Pages.advance(doom)
    end
end

--- Draws the page shown, over the whole screen.
function Pages.draw(screen, doom)
    screen:clear(Common.ink(1))
    Common.page(screen, doom.pages.name)
end

--- Draws the title picture of DOOM, the page the menus open over whatever page the cycle shows.
function Pages.drawTitle(screen)
    screen:clear(Common.ink(1))
    Common.page(screen, "TITLEPIC")
end

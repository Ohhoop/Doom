-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Data/Strings"
require "SpiffBoyDoom/Games/Doom/Screens/Common"
require "SpiffBoyDoom/Games/Doom/Screens/TextPages"
require "SpiffBoyDoom/Games/Doom/Engine/Textures"
require "SpiffBoyDoom/Games/Doom/Render/Pictures"

local P = SpiffBoyDoom.Doom.P
local Common = SpiffBoyDoom.Doom.Screens.Common
local Pictures = SpiffBoyDoom.Doom.Render.Pictures
local gameText = SpiffBoyDoomGame.gameText

local Finale = {}
SpiffBoyDoom.Doom.Screens.Finale = Finale

local floor = math.floor
local TEXTSPEED = 3
local TEXTWAIT = 250
local TEXT_START = 10
local MARGIN = 4
local MAX_LINES = 7
local EPISODES = {
    { flat = "FLOOR4_8", text = "E1TEXT", page = "credits" },
    { flat = "SFLR6_1", text = "E2TEXT", page = "VICTORY2" },
    { flat = "MFLR8_4", text = "E3TEXT", bunny = true },
    { flat = "MFLR8_3", text = "E4TEXT", page = "ENDPIC" },
}
local BUNNY = { scrollStart = 230, theEnd = 1130, stages = 1180, stageTics = 5, lastStage = 6, endRight = 6, endBottom = 4, width = 320 }

--- Starts the end of episode text of the episode just finished, as F_StartFinale.
function Finale.start(doom)
    doom.gameaction = false
    doom.gamestate = "finale"
    doom.automapactive = false
    local episode = EPISODES[doom.gameepisode]
    doom.finale = { stage = 0, count = 0, episode = doom.gameepisode, flat = episode.flat, text = episode.text, laststage = 0 }
    P.S_ChangeMusic("victor", true)
end

--- Runs one game tic of the finale: types the text, then shows the end of the episode once it is all written and read, as F_Ticker; the rabbit scroll of episode 3 plays its own music and a shot for each letter of its last words.
function Finale.ticker(doom)
    local finale = doom.finale
    finale.count = finale.count + 1
    if finale.stage == 0 then
        local text = SpiffBoyDoom.Doom.Strings[finale.text]
        if finale.count > string.len(text) * TEXTSPEED + TEXTWAIT then
            finale.count = 0
            finale.stage = 1
            if EPISODES[finale.episode].bunny then
                P.S_StartMusic("bunny")
            end
        end
    elseif EPISODES[finale.episode].bunny and finale.count >= BUNNY.stages then
        local stage = floor((finale.count - BUNNY.stages) / BUNNY.stageTics)
        if stage > BUNNY.lastStage then
            stage = BUNNY.lastStage
        end
        if stage > finale.laststage then
            P.S_StartSound(nil, "sfx_pistol")
            finale.laststage = stage
        end
    end
end

--- Returns true when the finale shows the end of the episode and waits for a press to go back to the title.
function Finale.atEnd(doom)
    return doom.finale.stage == 1
end

--- Draws the typed part of the text over the shade of the flat, the last lines kept on screen, as F_TextWrite.
local function drawText(screen, finale)
    local shade = SpiffBoyDoom.Doom.Textures.flatShade(finale.flat)
    screen:clear(Common.ink(shade))
    local ink = 1
    if shade <= 2 then
        ink = 4
    end
    local text = SpiffBoyDoom.Doom.Strings[finale.text]
    local count = floor((finale.count - TEXT_START) / TEXTSPEED)
    if count <= 0 then
        return
    end
    local typed = string.upper(string.sub(text, 1, count))
    local lines = Common.wrapLines(screen, typed, Common.SCREEN_W - 2 * MARGIN)
    local first = 1
    if #lines > MAX_LINES then
        first = #lines - MAX_LINES + 1
    end
    local step = screen:lineHeight()
    for i = first, #lines do
        if lines[i] ~= "" then
            screen:text(lines[i], MARGIN, MARGIN + (i - first) * step, Common.ink(ink))
        end
    end
end

--- Draws the two pictures of the rabbit scrolling side by side, then THE END written letter by letter in the pixel font of the console, as F_BunnyScroll.
local function drawBunny(screen, finale)
    local scrolled = BUNNY.width - floor((finale.count - BUNNY.scrollStart) / 2)
    if scrolled > BUNNY.width then
        scrolled = BUNNY.width
    elseif scrolled < 0 then
        scrolled = 0
    end
    local shift = floor(scrolled * Common.SCALE_X + 0.5)
    local W, H = Common.SCREEN_W, Common.SCREEN_H
    Pictures.drawPart(screen, Pictures.single("PFUB2"), -shift, 0, 0, 0, 0, W, H)
    Pictures.drawPart(screen, Pictures.single("PFUB1"), W - shift, 0, 0, 0, 0, W, H)
    if finale.count < BUNNY.theEnd then
        return
    end
    local stage = 0
    if finale.count >= BUNNY.stages then
        stage = floor((finale.count - BUNNY.stages) / BUNNY.stageTics)
        if stage > BUNNY.lastStage then
            stage = BUNNY.lastStage
        end
    end
    local text = string.sub(gameText("TheEnd"), 1, stage + 1)
    local width = screen:textWidth(text)
    local y = Common.SCREEN_H - BUNNY.endBottom - screen:lineHeight()
    screen:rect(Common.SCREEN_W - BUNNY.endRight - width - 2, y + 2, width + 4, screen:lineHeight() - 3, Common.ink(1))
    screen:textRight(text, Common.SCREEN_W - BUNNY.endRight, y, Common.ink(4))
end

--- Draws the finale of its current stage, as F_Drawer: the text, then the end picture of the episode or the rabbit scroll.
function Finale.draw(screen, doom)
    local finale = doom.finale
    if finale.stage == 0 then
        drawText(screen, finale)
        return
    end
    screen:clear(Common.ink(1))
    local episode = EPISODES[finale.episode]
    if episode.bunny then
        drawBunny(screen, finale)
    else
        Common.page(screen, episode.page)
    end
end

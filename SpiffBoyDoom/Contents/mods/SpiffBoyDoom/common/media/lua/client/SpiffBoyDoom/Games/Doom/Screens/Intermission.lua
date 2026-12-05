-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Screens/Common"
require "SpiffBoyDoom/Games/Doom/Data/Strings"

local P = SpiffBoyDoom.Doom.P
local Common = SpiffBoyDoom.Doom.Screens.Common

local Intermission = {}
SpiffBoyDoom.Doom.Screens.Intermission = Intermission

local floor = math.floor
local TICRATE = 35
local SHOWNEXTLOCDELAY = 4
local NOSTATE_TICS = 10
local LNODES = {
    [0] = {
        [0] = { 185, 164 }, { 148, 143 }, { 69, 122 }, { 209, 102 }, { 116, 89 },
        { 166, 55 }, { 71, 56 }, { 135, 29 }, { 71, 24 },
    },
    {
        [0] = { 254, 25 }, { 97, 50 }, { 188, 64 }, { 128, 78 }, { 214, 92 },
        { 133, 130 }, { 208, 136 }, { 148, 140 }, { 235, 158 },
    },
    {
        [0] = { 156, 168 }, { 48, 154 }, { 174, 95 }, { 265, 75 }, { 130, 48 },
        { 279, 23 }, { 198, 48 }, { 140, 25 }, { 281, 136 },
    },
}
local MAPPED_EPISODES = 3
local YAH = { "WIURH0", "WIURH1" }
local gameText = SpiffBoyDoomGame.gameText
local PANEL = { margin = 4, left = 14, right = 166, titleShade = 4, labelShade = 3, valueShade = 4 }

--- Returns the whole part of a division of non-negative numbers, as C integer division.
local function idiv(a, b)
    return floor(a / b)
end

--- Starts the intermission of a finished level, as WI_Start with WI_initVariables and WI_initStats for one player.
function Intermission.start(doom, wbs)
    if wbs.maxkills == 0 then
        wbs.maxkills = 1
    end
    if wbs.maxitems == 0 then
        wbs.maxitems = 1
    end
    if wbs.maxsecret == 0 then
        wbs.maxsecret = 1
    end
    doom.wi = {
        state = "stats",
        bcnt = 0,
        acceleratestage = 0,
        sp_state = 1,
        cnt_kills = -1,
        cnt_items = -1,
        cnt_secret = -1,
        cnt_time = -1,
        cnt_par = -1,
        cnt_pause = TICRATE,
        cnt = 0,
        pointeron = false,
    }
end

--- Asks the intermission to skip its counting, as a press of fire or use does in WI_checkForAccelerate.
function Intermission.accelerate(doom)
    doom.wi.acceleratestage = 1
end

--- Starts the screen that shows the next level on the map, as WI_initShowNextLoc.
local function initShowNextLoc(wi)
    wi.state = "nextloc"
    wi.acceleratestage = 0
    wi.cnt = SHOWNEXTLOCDELAY * TICRATE
end

--- Starts the short wait before the next level, as WI_initNoState.
local function initNoState(wi)
    wi.state = "nostate"
    wi.acceleratestage = 0
    wi.cnt = NOSTATE_TICS
    wi.pointeron = true
end

--- Counts the kills, items, secrets and times up one step, as WI_updateStats.
local function updateStats(doom, wi, wbs)
    local kills = idiv(wbs.skills * 100, wbs.maxkills)
    local items = idiv(wbs.sitems * 100, wbs.maxitems)
    local secrets = idiv(wbs.ssecret * 100, wbs.maxsecret)
    local time = idiv(wbs.stime, TICRATE)
    local par = idiv(wbs.partime, TICRATE)
    local tick = wi.bcnt - floor(wi.bcnt / 4) * 4 == 0
    if wi.acceleratestage ~= 0 and wi.sp_state ~= 10 then
        wi.acceleratestage = 0
        wi.cnt_kills = kills
        wi.cnt_items = items
        wi.cnt_secret = secrets
        wi.cnt_time = time
        wi.cnt_par = par
        P.S_StartSound(nil, "sfx_barexp")
        wi.sp_state = 10
    end
    if wi.sp_state == 2 then
        wi.cnt_kills = wi.cnt_kills + 2
        if tick then
            P.S_StartSound(nil, "sfx_pistol")
        end
        if wi.cnt_kills >= kills then
            wi.cnt_kills = kills
            P.S_StartSound(nil, "sfx_barexp")
            wi.sp_state = wi.sp_state + 1
        end
    elseif wi.sp_state == 4 then
        wi.cnt_items = wi.cnt_items + 2
        if tick then
            P.S_StartSound(nil, "sfx_pistol")
        end
        if wi.cnt_items >= items then
            wi.cnt_items = items
            P.S_StartSound(nil, "sfx_barexp")
            wi.sp_state = wi.sp_state + 1
        end
    elseif wi.sp_state == 6 then
        wi.cnt_secret = wi.cnt_secret + 2
        if tick then
            P.S_StartSound(nil, "sfx_pistol")
        end
        if wi.cnt_secret >= secrets then
            wi.cnt_secret = secrets
            P.S_StartSound(nil, "sfx_barexp")
            wi.sp_state = wi.sp_state + 1
        end
    elseif wi.sp_state == 8 then
        if tick then
            P.S_StartSound(nil, "sfx_pistol")
        end
        wi.cnt_time = wi.cnt_time + 3
        if wi.cnt_time >= time then
            wi.cnt_time = time
        end
        wi.cnt_par = wi.cnt_par + 3
        if wi.cnt_par >= par then
            wi.cnt_par = par
            if wi.cnt_time >= time then
                P.S_StartSound(nil, "sfx_barexp")
                wi.sp_state = wi.sp_state + 1
            end
        end
    elseif wi.sp_state == 10 then
        if wi.acceleratestage ~= 0 then
            P.S_StartSound(nil, "sfx_sgcock")
            initShowNextLoc(wi)
        end
    elseif wi.sp_state - floor(wi.sp_state / 2) * 2 == 1 then
        wi.cnt_pause = wi.cnt_pause - 1
        if wi.cnt_pause == 0 then
            wi.sp_state = wi.sp_state + 1
            wi.cnt_pause = TICRATE
        end
    end
end

--- Runs one game tic of the intermission, as WI_Ticker for one player.
function Intermission.ticker(doom)
    local wi = doom.wi
    local wbs = doom.wminfo
    wi.bcnt = wi.bcnt + 1
    if wi.bcnt == 1 then
        P.S_ChangeMusic("inter", true)
    end
    if wi.state == "stats" then
        updateStats(doom, wi, wbs)
    elseif wi.state == "nextloc" then
        wi.cnt = wi.cnt - 1
        if wi.cnt == 0 or wi.acceleratestage ~= 0 then
            initNoState(wi)
        else
            wi.pointeron = wi.cnt - floor(wi.cnt / 32) * 32 < 20
        end
    else
        wi.cnt = wi.cnt - 1
        if wi.cnt == 0 then
            P.G_WorldDone()
        end
    end
end

--- Returns the name of a level of the episode as the automap titles it, in capitals, such as E1M1: HANGAR.
local function levelName(episode, map)
    return string.upper(SpiffBoyDoom.Doom.Strings["HUSTR_E" .. episode .. "M" .. (map + 1)])
end

--- Returns a time in seconds written as minutes and seconds, or the word of the sucks picture past 61 minutes, as WI_drawTime writes it.
local function timeText(t)
    if t > 61 * 59 then
        return gameText("Sucks")
    end
    local minutes = idiv(t, 60)
    local seconds = t - minutes * 60
    if seconds < 10 then
        return minutes .. ":0" .. seconds
    end
    return minutes .. ":" .. seconds
end

--- Draws a dark panel of the given number of lines at the given top and returns the top of its first line.
local function drawPanel(screen, top, lines)
    local step = screen:lineHeight()
    screen:rect(PANEL.margin, top, 180 - 2 * PANEL.margin, lines * step + 2 * PANEL.margin, Common.ink(1))
    return top + PANEL.margin
end

--- Draws the first of the given pictures that fits the screen on the map spot of a level, as WI_drawOnLnode.
local function drawOnLnode(screen, episode, n, names)
    local node = LNODES[episode][n]
    for i = 1, #names do
        local picture = Common.picture(names[i])
        local left, top = Common.patchCorner(names[i], node[1], node[2])
        if left >= 0 and left + picture.w <= Common.SCREEN_W and top >= 0 and top + picture.h <= Common.SCREEN_H then
            Common.patch(screen, names[i], node[1], node[2])
            return
        end
    end
end

--- Draws the counts of the level over the map of the episode in the pixel font of the console, as WI_drawStats lists them: the level finished, kills, items and secrets in percent, time and par.
local function drawStats(screen, wi, wbs)
    local step = screen:lineHeight()
    local y = drawPanel(screen, floor((120 - (6 * step + 2 * PANEL.margin)) / 2), 6)
    screen:textCentre(levelName(wbs.epsd + 1, wbs.last), 90, y, Common.ink(PANEL.titleShade))
    y = y + step
    screen:textCentre(gameText("Finished"), 90, y, Common.ink(PANEL.labelShade))
    y = y + step
    local rows = { { "Kills", wi.cnt_kills }, { "Items", wi.cnt_items }, { "Secret", wi.cnt_secret } }
    for i = 1, #rows do
        screen:text(gameText(rows[i][1]), PANEL.left, y, Common.ink(PANEL.labelShade))
        if rows[i][2] >= 0 then
            screen:textRight(rows[i][2] .. "%", PANEL.right, y, Common.ink(PANEL.valueShade))
        end
        y = y + step
    end
    screen:text(gameText("Time"), PANEL.left, y, Common.ink(PANEL.labelShade))
    if wi.cnt_time >= 0 then
        screen:textRight(timeText(wi.cnt_time), 84, y, Common.ink(PANEL.valueShade))
    end
    if wbs.epsd < MAPPED_EPISODES then
        screen:text(gameText("Par"), 96, y, Common.ink(PANEL.labelShade))
        if wi.cnt_par >= 0 then
            screen:textRight(timeText(wi.cnt_par), PANEL.right, y, Common.ink(PANEL.valueShade))
        end
    end
end

--- Draws the map of the episode with the levels taken, the secret level when visited and the blinking pointer on the next level, as WI_drawShowNextLoc.
local function drawShowNextLoc(screen, wi, wbs)
    local last = wbs.last
    if wbs.last == 8 then
        last = wbs.next - 1
    end
    if wbs.epsd < MAPPED_EPISODES then
        for i = 0, last do
            drawOnLnode(screen, wbs.epsd, i, { "WISPLAT" })
        end
        if wbs.didsecret then
            drawOnLnode(screen, wbs.epsd, 8, { "WISPLAT" })
        end
        if wi.pointeron then
            drawOnLnode(screen, wbs.epsd, wbs.next, YAH)
        end
    end
    local step = screen:lineHeight()
    local y = drawPanel(screen, 2, 2)
    screen:textCentre(gameText("Entering"), 90, y, Common.ink(PANEL.labelShade))
    screen:textCentre(levelName(wbs.epsd + 1, wbs.next), 90, y + step, Common.ink(PANEL.titleShade))
end

--- Draws the intermission screen of its current stage.
function Intermission.draw(screen, doom)
    local wi = doom.wi
    local wbs = doom.wminfo
    screen:clear(Common.ink(1))
    if wbs.epsd < MAPPED_EPISODES then
        Common.page(screen, "WIMAP" .. wbs.epsd)
    else
        Common.page(screen, "INTERPIC")
    end
    if wi.state == "stats" then
        drawStats(screen, wi, wbs)
    else
        drawShowNextLoc(screen, wi, wbs)
    end
end

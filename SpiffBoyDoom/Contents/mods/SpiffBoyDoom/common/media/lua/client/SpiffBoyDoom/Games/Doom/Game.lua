-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Data/Info"
require "SpiffBoyDoom/Games/Doom/Data/InfoStates"
require "SpiffBoyDoom/Games/Doom/Data/InfoStateNames"
require "SpiffBoyDoom/Games/Doom/Data/Random"
require "SpiffBoyDoom/Games/Doom/Data/Strings"
require "SpiffBoyDoom/Games/Doom/Data/Sounds"
require "SpiffBoyDoom/Games/Doom/Engine/Dehacked"
require "SpiffBoyDoom/Games/Doom/Render/Pictures"
require "SpiffBoyDoom/Games/Doom/Music"
require "SpiffBoyDoom/Games/Doom/Sound"
require "SpiffBoyDoom/Games/Doom/Engine/Maps"
require "SpiffBoyDoom/Games/Doom/Engine/Setup"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"
require "SpiffBoyDoom/Games/Doom/Engine/Map"
require "SpiffBoyDoom/Games/Doom/Engine/Mobj"
require "SpiffBoyDoom/Games/Doom/Engine/Sight"
require "SpiffBoyDoom/Games/Doom/Engine/User"
require "SpiffBoyDoom/Games/Doom/Engine/Tick"
require "SpiffBoyDoom/Games/Doom/Engine/Telept"
require "SpiffBoyDoom/Games/Doom/Engine/Enemy"
require "SpiffBoyDoom/Games/Doom/Engine/Pspr"
require "SpiffBoyDoom/Games/Doom/Engine/Inter"
require "SpiffBoyDoom/Games/Doom/Engine/Spec"
require "SpiffBoyDoom/Games/Doom/Engine/Doors"
require "SpiffBoyDoom/Games/Doom/Engine/Plats"
require "SpiffBoyDoom/Games/Doom/Engine/Floor"
require "SpiffBoyDoom/Games/Doom/Engine/Ceiling"
require "SpiffBoyDoom/Games/Doom/Engine/Lights"
require "SpiffBoyDoom/Games/Doom/Engine/Switch"
require "SpiffBoyDoom/Games/Doom/Render/View"
require "SpiffBoyDoom/Games/Doom/Render/StatusBar"
require "SpiffBoyDoom/Games/Doom/Render/Hud"
require "SpiffBoyDoom/Games/Doom/Render/Automap"
require "SpiffBoyDoom/Games/Doom/Input"
require "SpiffBoyDoom/Games/Doom/Flow"
require "SpiffBoyDoom/Games/Doom/Screens/Common"
require "SpiffBoyDoom/Games/Doom/Screens/TextPages"
require "SpiffBoyDoom/Games/Doom/Screens/Pages"
require "SpiffBoyDoom/Games/Doom/Screens/Menu"
require "SpiffBoyDoom/Games/Doom/Screens/Intermission"
require "SpiffBoyDoom/Games/Doom/Screens/Finale"

local P = SpiffBoyDoom.Doom.P
local Render = SpiffBoyDoom.Doom.Render
local Screens = SpiffBoyDoom.Doom.Screens
local Input = SpiffBoyDoom.Doom.Input
local Flow = SpiffBoyDoom.Doom.Flow
local Common = Screens.Common

local TICS_PER_SECOND = 35
local TICKS_PER_SECOND = 60

--- Starts the cartridge: a fresh DOOM state and the options of the save; the title pages start on the first tick.
function SpiffBoyDoomGame:init()
    local doom = Flow.newState()
    doom.options = Flow.readOptions(self.save)
    doom.showMessages = doom.options.messages
    doom.menu = Screens.Menu.newState()
    SpiffBoyDoom.Doom.Strings.localize(SpiffBoyDoomGame.gameText)
    self.doom = doom
    Render.setArt(self.context.art)
    self:applyMusicVolume()
end

--- Sets the level of the music from its volume option, the effects at their full level since each family plays its own copies.
function SpiffBoyDoomGame:applyMusicVolume()
    self.sequencer:setMix(self.doom.options.music / Flow.VOLUME_STEPS, 1)
end

--- Returns true when any button of the console was pressed on this tick.
local function anyPress(pressed)
    return pressed.a or pressed.b or pressed.start or pressed.up or pressed.down or pressed.left or pressed.right
end

--- Runs one game tic of DOOM in the current state of the game, as G_Ticker.
function SpiffBoyDoomGame:gametic()
    local doom = self.doom
    doom.gametic = doom.gametic + 1
    local state = doom.gamestate
    if state == "level" then
        Input.buildCmd(doom, doom.player)
        P.P_Ticker()
        P.S_UpdateFlights()
        Render.StatusBar.tick(doom)
        Render.Hud.tick(doom)
        Flow.afterTic(doom)
    elseif state == "intermission" then
        Screens.Intermission.ticker(doom)
        Flow.afterIntermissionTic(doom)
    elseif state == "finale" then
        Screens.Finale.ticker(doom)
    elseif state == "title" then
        Screens.Pages.ticker(doom)
    end
end

--- Reads the buttons outside the menu: play controls in a level, skipping in the intermission and the finale, any button on the title pages.
function SpiffBoyDoomGame:handleButtons(input)
    local doom = self.doom
    local pressed = input.pressed
    local state = doom.gamestate
    if state == "level" then
        Input.update(doom, input)
        local action = Input.startAction(doom, input)
        if action == "menu" then
            Screens.Menu.open(doom)
        elseif action == "automap" then
            doom.automapactive = not doom.automapactive
        end
    elseif state == "title" then
        if anyPress(pressed) then
            Screens.Menu.open(doom)
        end
    elseif state == "intermission" then
        if pressed.start then
            Screens.Menu.open(doom)
        elseif pressed.a or pressed.b then
            Screens.Intermission.accelerate(doom)
        end
    elseif state == "finale" then
        if pressed.start then
            Screens.Menu.open(doom)
        elseif Screens.Finale.atEnd(doom) and (pressed.a or pressed.b) then
            Flow.startTitle(doom)
        end
    end
end

--- Runs the cartridge for one console tick: the start of the title pages, the menu, the buttons, then the DOOM tics due at 35 per second.
function SpiffBoyDoomGame:runTick(input)
    local doom = self.doom
    if doom.gamestate == "boot" then
        Screens.Pages.start(doom)
        return
    end
    P.G_ApplySkillSpeeds(doom.gameskill)
    if Screens.Menu.isOpen(doom) then
        Screens.Menu.tick(self, input)
        return
    end
    self:handleButtons(input)
    if Screens.Menu.isOpen(doom) then
        return
    end
    doom.ticAccum = doom.ticAccum + TICS_PER_SECOND
    while doom.ticAccum >= TICKS_PER_SECOND do
        doom.ticAccum = doom.ticAccum - TICKS_PER_SECOND
        self:gametic()
        P.bind(doom)
    end
end

--- Runs one tick of the console with the engine bound to the state of the game, then unbinds it so no module keeps the state; first keeps the level of detail the view chose.
function SpiffBoyDoomGame:tick(inputs, tick)
    P.bind(self.doom)
    P.sequencer = self.sequencer
    self:keepViewChoice()
    self:runTick(inputs[1])
    P.unbind()
end

--- Keeps in the state of the game the level of detail the last frame of the view chose for the level being played, with its waiting time before a finer level is tried again and how often such tries failed, so a restored game draws its next frames as the running one does.
function SpiffBoyDoomGame:keepViewChoice()
    local choice = Render.viewChoice
    local doom = self.doom
    if choice.gametic and choice.gametic == doom.gametic and choice.map == doom.level then
        doom.viewLevel = choice.level
        doom.viewHold = choice.hold
        doom.viewFails = choice.fails
        doom.viewTried = choice.tried
    end
end

--- Returns true when the screen under the menu stays drawn: the light screens only, so the menu keeps within the draw calls of a frame.
local function drawUnderMenu(doom)
    local state = doom.gamestate
    if state == "title" or state == "intermission" then
        return true
    end
    return state == "finale" and Screens.Finale.atEnd(doom)
end

--- Draws the screen of the current state of DOOM, then the menu over it when it is open.
function SpiffBoyDoomGame:drawState(screen)
    local doom = self.doom
    local state = doom.gamestate
    if state == "boot" then
        screen:clear(Common.ink(1))
        return
    end
    local menuOpen = Screens.Menu.isOpen(doom)
    if menuOpen and not drawUnderMenu(doom) then
        screen:clear(Common.ink(1))
    elseif state == "level" then
        Render.drawLevel(screen, doom)
    elseif state == "intermission" then
        Screens.Intermission.draw(screen, doom)
    elseif state == "finale" then
        Screens.Finale.draw(screen, doom)
    elseif state == "title" then
        if menuOpen then
            Screens.Pages.drawTitle(screen)
        else
            Screens.Pages.draw(screen, doom)
        end
    end
    if menuOpen then
        Screens.Menu.draw(screen, self)
    end
end

--- Draws the current screen with the art of the renderer loaded and the engine bound to the state of the game, then unbinds it so no module keeps the state.
function SpiffBoyDoomGame:draw(screen)
    Render.setArt(self.context.art)
    P.bind(self.doom)
    self:drawState(screen)
    P.unbind()
end

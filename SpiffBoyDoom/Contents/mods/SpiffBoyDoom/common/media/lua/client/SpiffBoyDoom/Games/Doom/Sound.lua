-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Data/Sounds"
require "SpiffBoyDoom/Games/Doom/Data/Effects"
require "SpiffBoyDoom/Games/Doom/Data/Info"
require "SpiffBoyDoom/Games/Doom/Flow"

local P = SpiffBoyDoom.Doom.P
local Effects = SpiffBoyDoom.Doom.Effects
local Info = SpiffBoyDoom.Doom.Info
local Flow = SpiffBoyDoom.Doom.Flow

local Sound = {}
SpiffBoyDoom.Doom.Sound = Sound

Sound.tunes = {}
Sound.MAX_DISTANCE = 1200
Sound.FLIGHT_STEP = 3
Sound.LAUNCH_TICS = 10
Sound.priorities = {}

local sounds = SpiffBoyDoom.Doom.Sounds.list
for i = 1, #sounds do
    Sound.priorities["sfx_" .. sounds[i].name] = sounds[i].priority
end

--- Returns true when the origin of a sound lies close enough to the player to be heard, or when the sound has no origin.
local function audible(origin)
    if not origin then
        return true
    end
    local player = P.game.player
    if not player or not player.mo then
        return true
    end
    local listener = player.mo
    if origin == listener then
        return true
    end
    return P.P_AproxDistance(origin.x - listener.x, origin.y - listener.y) <= Sound.MAX_DISTANCE
end

--- Returns the effect to play for a DOOM sound at the volume option of its family, or nil when that volume is at 0.
local function atVolume(name)
    local step = P.game.options[Effects.familyOf(name)]
    if step == 0 then
        return nil
    end
    return Effects.stepName(name, step, Flow.VOLUME_STEPS)
end

--- Plays the note of a step of a volume option.
function Sound.playStep(step)
    P.sequencer:effect(Effects.STEP_PREFIX .. step)
end

--- Plays the effect of a DOOM sound through the chip when it was converted, its family is not silenced, its origin is near the player and no more important sound started in the same tic.
function P.S_StartSound(origin, name)
    if not name or not Sound.tunes[name] then
        return
    end
    local effect = atVolume(name)
    if not effect then
        return
    end
    if not audible(origin) then
        return
    end
    local game = P.game
    local priority = Sound.priorities[name]
    if game.soundTic == game.gametic and game.soundPriority and priority and game.soundPriority < priority then
        return
    end
    game.soundTic = game.gametic
    game.soundPriority = priority
    for f = 1, #Effects.FLIGHTS do
        if Effects.FLIGHTS[f].launch == name then
            game.launchTic = game.gametic
        end
    end
    P.sequencer:effect(effect)
end

--- Plays the music of the given DOOM name, such as e1m1 or inter, unless it already plays.
function P.S_ChangeMusic(name, looping)
    local game = P.game
    game.musicName = name
    if game.musicPlaying == name then
        return
    end
    local tune = "mus_" .. name
    if Sound.tunes[tune] then
        game.musicPlaying = name
        P.sequencer:play(tune)
    else
        game.musicPlaying = nil
        P.sequencer:stop()
    end
end

--- Starts the music of the given DOOM name once.
function P.S_StartMusic(name)
    P.S_ChangeMusic(name, false)
end

--- The mobj types whose flight each kind of FLIGHTS of the effects follows, by kind name.
local FLIGHT_TYPES = {
    rocket = { [Info.MT_ROCKET] = true },
    fireball = { [Info.MT_TROOPSHOT] = true, [Info.MT_HEADSHOT] = true, [Info.MT_BRUISERSHOT] = true },
}

--- Returns the level of the roar of a kind of flight at a distance: its loud level close by, down to its quiet level at MAX_DISTANCE.
local function flightLevel(flight, distance)
    local span = flight.loud - flight.quiet
    return flight.loud - math.floor(span * distance / Sound.MAX_DISTANCE + 0.5)
end

--- Keeps the roar of the loudest flying missile, rocket or fireball, every FLIGHT_STEP tics, louder the closer it is, silent beyond MAX_DISTANCE; it waits for a launch to ring out and gives way to any sound started on the same tic.
function P.S_UpdateFlights()
    local game = P.game
    if game.gametic % Sound.FLIGHT_STEP ~= 0 or game.soundTic == game.gametic then
        return
    end
    if game.launchTic and game.gametic - game.launchTic < Sound.LAUNCH_TICS then
        return
    end
    local listener = game.player and game.player.mo
    if not listener then
        return
    end
    local best, bestLevel = nil, 0
    local mobjs = game.level.mobjs
    for i = 1, #mobjs do
        local mo = mobjs[i]
        for f = 1, #Effects.FLIGHTS do
            local flight = Effects.FLIGHTS[f]
            if FLIGHT_TYPES[flight.name][mo.type] then
                local distance = P.P_AproxDistance(mo.x - listener.x, mo.y - listener.y)
                if distance <= Sound.MAX_DISTANCE then
                    local level = flightLevel(flight, distance)
                    if level > bestLevel then
                        best, bestLevel = flight, level
                    end
                end
            end
        end
    end
    if best then
        local effect = atVolume(best.prefix .. bestLevel)
        if effect then
            P.sequencer:effect(effect)
        end
    end
end

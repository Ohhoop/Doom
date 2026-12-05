-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Core"
require "SpiffBoy/Core/Tunes"
require "SpiffBoyDoom/Games/Doom/Sound"
require "SpiffBoyDoom/Games/Doom/Data/Content/Content"
require "SpiffBoyDoom/Games/Doom/Data/Content/Tunes"
require "SpiffBoyDoom/Games/Doom/Data/Pack"
require "SpiffBoyDoom/Games/Doom/Data/Effects"
require "SpiffBoyDoom/Games/Doom/Flow"

local Sound = SpiffBoyDoom.Doom.Sound
local Content = SpiffBoyDoom.Doom.Content
local Pack = SpiffBoyDoom.Doom.Pack
local Effects = SpiffBoyDoom.Doom.Effects
local Flow = SpiffBoyDoom.Doom.Flow

local Music = {}
SpiffBoyDoom.Doom.Music = Music

local tunes = {}
for name, packed in pairs(Content.tunes) do
    tunes[name] = Pack.tune(packed)
    Sound.tunes[name] = true
end
for name, effect in pairs(Effects.list) do
    tunes[name] = effect
    Sound.tunes[name] = true
end

local volumeCopies = {}
for name, tune in pairs(tunes) do
    if string.sub(name, 1, 4) == "sfx_" then
        if not Effects.familyOf(name) then
            error("Doom: the effect " .. name .. " belongs to no family of sounds")
        end
        local full = tune
        if not Effects.isFlight(name) then
            full = Effects.raised(tune)
        end
        volumeCopies[name] = full
        for step = 1, Flow.VOLUME_STEPS - 1 do
            volumeCopies[Effects.stepName(name, step, Flow.VOLUME_STEPS)] = Effects.scaled(full, step / Flow.VOLUME_STEPS)
        end
    end
end
for name, tune in pairs(volumeCopies) do
    tunes[name] = tune
end
for name, tune in pairs(Effects.steps) do
    tunes[name] = tune
end
SpiffBoy.Tunes.register("Doom", tunes)

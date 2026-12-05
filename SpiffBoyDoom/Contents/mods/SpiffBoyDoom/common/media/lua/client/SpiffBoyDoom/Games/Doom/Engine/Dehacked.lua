-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Data/Strings"
require "SpiffBoyDoom/Games/Doom/Data/InfoStates"
require "SpiffBoyDoom/Games/Doom/Data/Content/Content"
require "SpiffBoyDoom/Games/Doom/Data/Content/Texts"

local Content = SpiffBoyDoom.Doom.Content
local Strings = SpiffBoyDoom.Doom.Strings
local Info = SpiffBoyDoom.Doom.Info

for key, text in pairs(Content.strings) do
    Strings[key] = text
end

for state, change in pairs(Content.states) do
    if change.frame then
        Info.stateFrame[state] = change.frame
    end
    if change.tics then
        Info.stateTics[state] = change.tics
    end
end

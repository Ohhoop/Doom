-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Data/Content/Content"
require "SpiffBoyDoom/Games/Doom/Data/Content/Textures"

local Content = SpiffBoyDoom.Doom.Content

local Textures = {}
SpiffBoyDoom.Doom.Textures = Textures

local decoded = {}

--- Returns a wall texture by name: its width, its height, the shade of each of its columns from 0, 0 for a column with no pixel, and the shade most of its columns have; nil for a name the content lacks.
function Textures.get(name)
    local texture = decoded[name]
    if texture then
        return texture
    end
    local text = Content.textures[name]
    if not text then
        return nil
    end
    local width, height, digits = string.match(text, "^(%d+) (%d+) (%d+)$")
    texture = { width = tonumber(width), height = tonumber(height), shades = {}, base = 1 }
    local counts = { 0, 0, 0, 0 }
    for i = 1, string.len(digits) do
        local shade = string.byte(digits, i) - 48
        texture.shades[i - 1] = shade
        if shade > 0 then
            counts[shade] = counts[shade] + 1
        end
    end
    for shade = 2, 4 do
        if counts[shade] > counts[texture.base] then
            texture.base = shade
        end
    end
    decoded[name] = texture
    return texture
end

--- Returns the shade of a flat by name, nil for a name the content lacks.
function Textures.flatShade(name)
    return Content.flats[name]
end

--- Returns the name of texture 0 of the texture lists, the one the name "-" stands for.
function Textures.zeroName()
    return Content.textureZero
end

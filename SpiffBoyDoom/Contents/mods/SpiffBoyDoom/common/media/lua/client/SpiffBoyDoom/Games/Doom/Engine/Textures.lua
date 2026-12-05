-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Data/Content/Content"
require "SpiffBoyDoom/Games/Doom/Data/Content/Textures"

local Content = SpiffBoyDoom.Doom.Content

local Textures = {}
SpiffBoyDoom.Doom.Textures = Textures

local decoded = {}

--- Returns the bands of the opaque shape of a texture read from their text: each its top row, its bottom row excluded and whether each column from 0 is opaque.
local function readBands(text)
    local bands = {}
    for top, bottom, runs in string.gmatch(text, "(%d+)%-(%d+):([%d,%-]+)") do
        local band = { top = tonumber(top), bottom = tonumber(bottom), opaque = {} }
        for first, last in string.gmatch(runs, "(%d+)%-(%d+)") do
            for column = tonumber(first), tonumber(last) do
                band.opaque[column] = true
            end
        end
        bands[#bands + 1] = band
    end
    return bands
end

--- Returns the single band of a texture without holes: its whole height over every column with a pixel.
local function wholeBand(texture)
    local band = { top = 0, bottom = texture.height, opaque = {} }
    for column = 0, texture.width - 1 do
        band.opaque[column] = texture.shades[column] > 0
    end
    return { band }
end

--- Marks each band of a texture that is opaque in every column with a pixel as a rail, and numbers the runs of opaque columns of each band from 1, left to right, with their count.
local function markRails(texture)
    for _, band in ipairs(texture.bands) do
        band.rail = true
        band.run = {}
        band.runs = 0
        for column = 0, texture.width - 1 do
            if texture.shades[column] > 0 and not band.opaque[column] then
                band.rail = false
            end
            if band.opaque[column] then
                if column == 0 or not band.opaque[column - 1] then
                    band.runs = band.runs + 1
                end
                band.run[column] = band.runs
            end
        end
    end
end

--- Returns a wall texture by name: its width, its height, the shade of each of its columns from 0, 0 for a column with no pixel, the shade most of its columns have and the bands of rows of its opaque shape, those crossing it whole marked as rails; nil for a name the content lacks.
function Textures.get(name)
    local texture = decoded[name]
    if texture then
        return texture
    end
    local text = Content.textures[name]
    if not text then
        return nil
    end
    local width, height, digits, shape = string.match(text, "^(%d+) (%d+) (%d+) ?(.*)$")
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
    if shape == "" then
        texture.bands = wholeBand(texture)
    else
        texture.bands = readBands(shape)
    end
    markRails(texture)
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

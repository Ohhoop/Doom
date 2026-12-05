-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Data/Content/Content"
require "SpiffBoyDoom/Games/Doom/Data/Content/Pictures"
require "SpiffBoyDoom/Games/Doom/Data/Pack"

local Content = SpiffBoyDoom.Doom.Content
local Pack = SpiffBoyDoom.Doom.Pack
local floor = math.floor
local log = math.log

local Pictures = {}
SpiffBoyDoom.Doom.Render.Pictures = Pictures

local decoded = {}
local FILL_SHADE = 2
local SILHOUETTE_SHADE = 1
local pages = nil

--- Loads the atlas pages of the pictures through the art function of the console, once.
function Pictures.setArt(art)
    if pages then
        return
    end
    pages = {}
    for i = 1, #Content.pages do
        pages[i] = art(Content.pages[i])
    end
end

--- Returns the variant of a picture written at the given place of its numbers: size, offsets, masks in the atlas pages and the silhouette of a world sprite.
local function decodeVariant(numbers, at)
    local variant = { w = numbers[at], h = numbers[at + 1], ox = numbers[at + 2], oy = numbers[at + 3], masks = {} }
    local count = numbers[at + 4]
    at = at + 5
    for m = 1, count do
        local mask = {
            page = numbers[at], shade = numbers[at + 1], sx = numbers[at + 2], sy = numbers[at + 3],
            w = numbers[at + 4], h = numbers[at + 5], dx = numbers[at + 6], dy = numbers[at + 7],
        }
        if mask.shade == 0 then
            variant.fill = mask
        else
            variant.masks[#variant.masks + 1] = mask
        end
        at = at + 8
    end
    return variant
end

--- Returns the variants of a picture, each with its size, its offsets and its masks in the atlas pages, and for a world sprite the scale it was drawn at; raises an error naming a picture the content lacks.
function Pictures.get(name)
    local picture = decoded[name]
    if picture then
        return picture
    end
    local text = Content.pictures[name]
    if not text then
        error("SpiffBoyDoom: the content has no picture " .. tostring(name))
    end
    local numbers = Pack.words(text)
    picture = {}
    local at = 2
    for v = 1, numbers[1] do
        if numbers[at] == -1 then
            picture[v] = picture[numbers[at + 1]]
            at = at + 2
        else
            picture[v] = decodeVariant(numbers, at)
            at = at + 5 + numbers[at + 4] * 8
        end
    end
    if numbers[1] == #Content.scales then
        for v = 1, numbers[1] do
            picture[v].scale = Content.scales[v]
        end
    end
    decoded[name] = picture
    return picture
end

--- Returns true when the content holds a picture of the given name.
function Pictures.has(name)
    return Content.pictures[name] ~= nil
end

--- Returns the first variant of a picture: the only one of a picture drawn at a single size.
function Pictures.single(name)
    return Pictures.get(name)[1]
end

--- Returns the index of the variant of a world sprite whose scale is nearest to the given one, the largest or the smallest beyond them.
function Pictures.scaleIndex(scale)
    local scales = Content.scales
    if scale >= scales[1] then
        return 1
    end
    local count = #scales
    if scale <= scales[count] then
        return count
    end
    local wanted = log(scale)
    local best, bestGap = 1, math.huge
    for i = 1, count do
        local gap = math.abs(log(scales[i]) - wanted)
        if gap < bestGap then
            best, bestGap = i, gap
        end
    end
    return best
end

--- Returns the draw calls a variant costs: one per shade it holds.
function Pictures.cost(variant)
    return #variant.masks
end

--- Returns the shade a mask of the given shade is drawn in once made darker by a shift, never below the darkest.
local function shifted(shade, shift)
    local target = shade - shift
    if target < 1 then
        return 1
    end
    return target
end

--- Draws a variant at its own size with its top left corner at x, y, each shade made darker by the shift; returns the calls spent.
function Pictures.draw(screen, variant, x, y, shift)
    x, y = floor(x), floor(y)
    local masks = variant.masks
    for i = 1, #masks do
        local mask = masks[i]
        screen:sheet(pages[mask.page], mask.sx, mask.sy, mask.w, mask.h, x + mask.dx, y + mask.dy, 1, shifted(mask.shade, shift))
    end
    return #masks
end

--- Returns the masks a variant is drawn with: all of them, or, with a limit below their count, its silhouette in the fill shade under its darkest masks, the limit counting the silhouette.
local function chosenMasks(variant, limit)
    local masks = variant.masks
    if not limit or limit >= #masks or not variant.fill then
        return masks, #masks, nil
    end
    return masks, limit - 1, variant.fill
end

--- Draws the region of one mask placed at x, y that lies inside a screen rectangle in a shade; returns the calls spent.
local function drawMaskPart(screen, mask, x, y, shade, left, top, right, bottom)
    local mx, my = x + mask.dx, y + mask.dy
    local x0 = mx > left and mx or left
    local y0 = my > top and my or top
    local x1 = mx + mask.w < right and mx + mask.w or right
    local y1 = my + mask.h < bottom and my + mask.h or bottom
    if x1 > x0 and y1 > y0 then
        screen:sheet(pages[mask.page], mask.sx + x0 - mx, mask.sy + y0 - my, x1 - x0, y1 - y0, x0, y0, 1, shade)
        return 1
    end
    return 0
end

--- Returns true when a mask placed at x, y reaches into a screen rectangle.
local function maskInside(mask, x, y, left, top, right, bottom)
    local mx, my = x + mask.dx, y + mask.dy
    return mx < right and my < bottom and mx + mask.w > left and my + mask.h > top
end

--- Draws the part of a variant placed at x, y that lies inside the screen rectangle from left, top to right, bottom excluded, each shade made darker by the shift; with a limit below its masks, its silhouette and its darkest masks only, a silhouette drawn alone in the darkest shade; returns the calls spent.
function Pictures.drawPart(screen, variant, x, y, shift, left, top, right, bottom, limit)
    x, y = floor(x), floor(y)
    local calls = 0
    local masks, count, fill = chosenMasks(variant, limit)
    if fill then
        local shade = count > 0 and FILL_SHADE or SILHOUETTE_SHADE
        calls = calls + drawMaskPart(screen, fill, x, y, shifted(shade, shift), left, top, right, bottom)
    end
    for i = 1, count do
        local mask = masks[i]
        calls = calls + drawMaskPart(screen, mask, x, y, shifted(mask.shade, shift), left, top, right, bottom)
    end
    return calls
end

--- Returns the draw calls drawPart would spend on a variant placed at x, y inside a screen rectangle, with the same limit.
function Pictures.partCost(variant, x, y, left, top, right, bottom, limit)
    x, y = floor(x), floor(y)
    local calls = 0
    local masks, count, fill = chosenMasks(variant, limit)
    if fill and maskInside(fill, x, y, left, top, right, bottom) then
        calls = calls + 1
    end
    for i = 1, count do
        if maskInside(masks[i], x, y, left, top, right, bottom) then
            calls = calls + 1
        end
    end
    return calls
end

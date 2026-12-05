-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/Textures"
require "SpiffBoyDoom/Games/Doom/Render/Pictures"
require "SpiffBoyDoom/Games/Doom/Render/Slopes"
require "SpiffBoyDoom/Games/Doom/Render/StatusBar"
require "SpiffBoyDoom/Games/Doom/Render/Hud"
require "SpiffBoyDoom/Games/Doom/Render/Automap"
require "SpiffBoyDoom/Sort"

local Sort = SpiffBoyDoom.Sort
local Render = SpiffBoyDoom.Doom.Render
local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local Content = SpiffBoyDoom.Doom.Content
local Textures = SpiffBoyDoom.Doom.Textures
local Pictures = Render.Pictures
local Slopes = Render.Slopes
local StatusBar = Render.StatusBar
local Hud = Render.Hud
local Automap = Render.Automap
local SHADES = SpiffBoyDoomGame.SHADES
local floor = math.floor
local atan2 = math.atan2
local tan = math.tan

local VIEW = {
    width = 180, height = 105, centreX = 90, centreY = 52, projection = 90, yProjection = 96,
    minZ = 4, nearZ = 1, frameBudget = 290, levels = {
        { width = 2, rows = 1, stripes = true, edges = true, corners = true },
        { width = 2, rows = 1, stripes = false, edges = true, corners = true },
        { width = 2, rows = 1, stripes = false, edges = true, corners = false },
        { width = 2, rows = 2, stripes = false, edges = true, corners = false },
        { width = 2, rows = 3, stripes = false, edges = true, corners = false },
        { width = 3, rows = 3, stripes = false, edges = true, corners = false },
        { width = 3, rows = 3, stripes = false, edges = false, corners = false },
        { width = 4, rows = 4, stripes = false, edges = false, corners = false },
        { width = 6, rows = 4, stripes = false, edges = false, corners = false },
    }, reserveMasks = 1, finerShare = 0.85, widthHoldFrames = 12, maxBackoff = 4,
    pspriteScaleX = 180 / 320, pspriteScaleY = 105 / 168, baseYCentre = 100.5,
    skyFlat = "F_SKY1",
}
local LIGHT = { ceilingShade = 1, floorShade = 2, wallShade = 3, stripeShade = 2, maskedShade = 2, hazardShade = 4, skyShade = 4, fogShade = 2, fogDistance = 640 }
local HAZARDS = { [4] = true, [5] = true, [7] = true, [11] = true, [16] = true }
local EDGE = { shade = 1, minHeight = 4, minColumns = 4, minDrop = 16 }
local MASK = { barGap = 3, barColumns = 4 }
local ROLE = { seam = 2, liftBand = 16, panelFrom = 0.3, panelTo = 0.7 }
local CLIP_ANGLE = math.atan(VIEW.centreX / VIEW.projection)
local TWO_PI = 2 * math.pi
local PI = math.pi
local FF_FULLBRIGHT = 32768
local SHADOW_SHIFT = 3
local KIND_RECT = 1
local KIND_SPRITE = 2
local KIND_MASKED = 3
local KIND_SLOPE = 4
local KIND_SKY = 5
local SKY_PIXELS_PER_RADIAN = 360 / math.pi
local SKY_TEXTURE_ROWS = 128
local SKY_HORIZON_ROW = 100
local STRAIGHT_TRIES = 2
local STEEP_CHUNK = 8
local FLAT_MIN = 2
local STRIP_COLUMNS = 4
local SPRITE_MASKS = 4
local SPRITE_SLACK = 2
local KEY_SKY = 5
local KEY_EDGE_TOP = 6
local KEY_EDGE_BOTTOM = 7
local KEY_EDGE_LIP = 8
local KEYS = { LIGHT.floorShade, KEY_SKY, LIGHT.ceilingShade, LIGHT.wallShade, LIGHT.hazardShade }
local PAINT_SHADE = { 1, 2, 3, 4, LIGHT.skyShade }
local ANIMATIONS = {
    NUKAGE = 3, FWATER = 4, SWATER = 4, LAVA = 4, BLOOD = 3,
    BLODGR = 4, SLADRIP = 3, BLODRIP = 4, GSTFONT = 3, FIREMAG = 3, FIREBLU = 2, ROCKRED = 3, BFALL = 4, SFALL = 4, DBRAIN = 4,
}
local ANIMATION_TICS = 8
local CHECKCOORD = {
    [0] = { 4, 1, 3, 2 }, { 4, 1, 3, 1 }, { 4, 2, 3, 1 }, { 1, 1, 1, 1 },
    { 3, 1, 3, 2 }, { 1, 1, 1, 1 }, { 4, 2, 4, 1 }, { 1, 1, 1, 1 },
    { 3, 1, 4, 2 }, { 3, 2, 4, 2 }, { 3, 2, 4, 1 },
}
local BOX_KEYS = { "top", "bottom", "left", "right" }

local W = {
    ceilClip = {}, floorClip = {}, solid = {}, solidDepth = {}, visited = {}, colDx = {}, colDy = {},
    histZ = {}, histTop = {}, histBottom = {}, histCount = {},
    maskRuns = {},
    pieceN = {}, pieceTop = {}, pieceBottom = {}, pieceKey = {}, ivN = {}, ivTop = {}, ivBottom = {}, ivKey = {},
    bands = {}, bandCount = 0, openBands = {}, nextBands = {}, cornerList = {}, settled = {}, layers = {}, layerRank = {}, keyArea = {},
    rects = {}, rectCount = 0, edges = {}, edgeCount = 0, masked = {}, maskedCount = 0, sprites = {}, spriteCount = 0,
    tasks = {}, rotations = {},
}
local frame = { gametic = nil, level = nil, automap = nil, items = {}, count = 0, barOps = nil, hudOps = nil, sky = { kind = KIND_SKY } }

Render.seenLines = Render.seenLines or {}
local seenLevel = nil
Render.viewStats = {}
Render.viewChoice = {}

--- Keeps the art function of the game and loads, once, the atlas pages of the pictures, the arrows of the scrolling menus and the icons of the status bar.
function Render.setArt(art)
    Pictures.setArt(art)
    Slopes.setArt(art)
    if Render.icons then
        return
    end
    Render.art = art
    Render.arrows = { up = art("arrow_up"), down = art("arrow_down") }
    Render.icons = {
        lines = art("bar_lines"), labels = art("bar_labels"), digits = art("bar_digits"), key = art("bar_key"),
        big = art("bar_big"), small = art("bar_small"), arms = art("bar_arms"), keys = art("bar_keys"),
    }
end

--- Returns true when the given bit of a flag word is set.
local function hasBit(flags, bit)
    return floor(flags / bit) - floor(flags / (bit * 2)) * 2 == 1
end

--- Returns a C style flag or count as set: neither nil, false nor zero.
local function on(value)
    return value ~= nil and value ~= false and value ~= 0
end

--- Returns an angle in radians brought into [0, 2 pi).
local function wrapRadians(a)
    return a - floor(a / TWO_PI) * TWO_PI
end

--- Returns the row a screen height falls on, on the grid of rows of the level of detail of the frame.
local function row(y)
    local step = W.rowStep
    return floor(y / step + 0.5) * step
end

--- Returns the vertex a line or seg names, by table or by index.
local function vertexOf(v)
    if type(v) == "table" then
        return v
    end
    return W.map.vertexes[v]
end

--- Returns the line a seg names, with its index, by table or by index.
local function lineOf(l)
    if type(l) == "table" then
        return l, l.index
    end
    return W.map.lines[l], l
end

--- Returns the coordinate of a bounding box by its C index: 1 top, 2 bottom, 3 left, 4 right.
local function boxCoord(box, i)
    local value = box[i]
    if value == nil then
        value = box[BOX_KEYS[i]]
    end
    return value
end

--- Returns the screen x of a relative view angle in radians.
local function angleToX(a)
    return VIEW.centreX - tan(a) * VIEW.projection
end

--- Returns the first and last column whose centre lies between two screen x, or nil when none does.
local function columnRange(x1, x2)
    local cw = W.columnWidth
    local first = math.ceil(x1 / cw - 0.5)
    local last = math.ceil(x2 / cw - 0.5) - 1
    if first < 0 then
        first = 0
    end
    if last > W.columns - 1 then
        last = W.columns - 1
    end
    if first > last then
        return nil
    end
    return first, last
end

--- Clips the view angles of the two ends of a span as R_AddLine and R_CheckBBox do; returns the screen x of both ends, or nil when the span is out of view or seen from behind, then whether each end was cut by the edge of the view; nil and true when the span is seen from behind or the view point sits on its line.
local function clipSpan(x1, y1, x2, y2)
    local angle1 = atan2(y1 - W.vy, x1 - W.vx)
    local angle2 = atan2(y2 - W.vy, x2 - W.vx)
    local span = wrapRadians(angle1 - angle2)
    if span >= PI then
        return nil, true
    end
    angle1 = wrapRadians(angle1 - W.va)
    angle2 = wrapRadians(angle2 - W.va)
    local cutLeft, cutRight = false, false
    local tspan = wrapRadians(angle1 + CLIP_ANGLE)
    if tspan > 2 * CLIP_ANGLE then
        tspan = tspan - 2 * CLIP_ANGLE
        if tspan >= span then
            return nil
        end
        angle1 = CLIP_ANGLE
        cutLeft = true
    end
    tspan = wrapRadians(CLIP_ANGLE - angle2)
    if tspan > 2 * CLIP_ANGLE then
        tspan = tspan - 2 * CLIP_ANGLE
        if tspan >= span then
            return nil
        end
        angle2 = -CLIP_ANGLE
        cutRight = true
    end
    if angle1 > PI then
        angle1 = angle1 - TWO_PI
    end
    if angle2 > PI then
        angle2 = angle2 - TWO_PI
    end
    return angleToX(angle1), angleToX(angle2), cutLeft, cutRight
end

--- Returns true when some part of a bounding box may be visible, as R_CheckBBox decides.
local function checkBBox(box)
    local vx, vy = W.vx, W.vy
    local boxx, boxy
    if vx <= boxCoord(box, 3) then
        boxx = 0
    elseif vx < boxCoord(box, 4) then
        boxx = 1
    else
        boxx = 2
    end
    if vy >= boxCoord(box, 1) then
        boxy = 0
    elseif vy > boxCoord(box, 2) then
        boxy = 1
    else
        boxy = 2
    end
    local boxpos = boxy * 4 + boxx
    if boxpos == 5 then
        return true
    end
    local coords = CHECKCOORD[boxpos]
    local sx1, sx2 = clipSpan(boxCoord(box, coords[1]), boxCoord(box, coords[2]), boxCoord(box, coords[3]), boxCoord(box, coords[4]))
    if not sx1 then
        return sx2 == true
    end
    local first = floor(sx1 / W.columnWidth)
    local last = math.ceil(sx2 / W.columnWidth)
    if first < 0 then
        first = 0
    end
    if last > W.columns - 1 then
        last = W.columns - 1
    end
    for c = first, last do
        if not W.solid[c] then
            return true
        end
    end
    return false
end

--- Returns a reused item table of the given list at the given position.
local function itemAt(list, n)
    local item = list[n]
    if not item then
        item = {}
        list[n] = item
    end
    return item
end

--- Adds a rectangle of whole pixels in a shade to the wall list, or to the masked item being built.
local function addRect(x, y, w, h, shade, depth)
    if W.maskTarget then
        local target = W.maskTarget
        target.rectCount = target.rectCount + 1
        local rect = itemAt(target.rects, target.rectCount)
        rect.kind, rect.x, rect.y, rect.w, rect.h, rect.shade = KIND_RECT, x, y, w, h, shade
        return
    end
    W.rectCount = W.rectCount + 1
    local item = itemAt(W.rects, W.rectCount)
    item.kind, item.x, item.y, item.w, item.h, item.shade, item.depth = KIND_RECT, x, y, w, h, shade, depth
end

--- Adds an edge rectangle in the edge shade to the edge list.
local function addEdgeRect(x, y, w, h, depth)
    W.edgeCount = W.edgeCount + 1
    local item = itemAt(W.edges, W.edgeCount)
    item.kind, item.x, item.y, item.w, item.h, item.shade, item.depth = KIND_RECT, x, y, w, h, EDGE.shade, depth
end

--- Adds the vertical edge of a corner of the walls, one pixel wide at the given x, over the rows of a wall piece at least four rows high.
local function addCorner(x, top, bottom, depth)
    if W.drawCorners and x and bottom - top >= EDGE.minHeight then
        addEdgeRect(x, top, 1, bottom - top, depth)
    end
end

--- Covers the columns of a run from first to last with few rectangles, each column from its top row to its bottom row excluded: a rectangle over the rows every column shares, then the parts above and below, level by level.
local function coverRange(run, first, last)
    local tops, bottoms = run.tops, run.bottoms
    local x0 = run.first * W.columnWidth
    local cw = W.columnWidth
    local tasks = W.tasks
    local count = 1
    local task = itemAt(tasks, 1)
    task.i0, task.i1, task.mode, task.limit = first, last, 0, 0
    while count > 0 do
        task = tasks[count]
        local i0, i1, mode, limit = task.i0, task.i1, task.mode, task.limit
        count = count - 1
        local top, bottom
        if mode == 2 then
            top = limit
        else
            top = tops[i0]
            for i = i0 + 1, i1 do
                if tops[i] > top then
                    top = tops[i]
                end
            end
        end
        if mode == 1 then
            bottom = limit
        else
            bottom = bottoms[i0]
            for i = i0 + 1, i1 do
                if bottoms[i] < bottom then
                    bottom = bottoms[i]
                end
            end
        end
        if top < bottom then
            addRect(x0 + (i0 - 1) * cw, top, (i1 - i0 + 1) * cw, bottom - top, run.shade, run.depth / run.n)
            if mode ~= 2 then
                local i = i0
                while i <= i1 do
                    if tops[i] < top then
                        local j = i
                        while j < i1 and tops[j + 1] < top do
                            j = j + 1
                        end
                        count = count + 1
                        local sub = itemAt(tasks, count)
                        sub.i0, sub.i1, sub.mode, sub.limit = i, j, 1, top
                        i = j + 1
                    else
                        i = i + 1
                    end
                end
            end
            if mode ~= 1 then
                local i = i0
                while i <= i1 do
                    if bottoms[i] > bottom then
                        local j = i
                        while j < i1 and bottoms[j + 1] > bottom do
                            j = j + 1
                        end
                        count = count + 1
                        local sub = itemAt(tasks, count)
                        sub.i0, sub.i1, sub.mode, sub.limit = i, j, 2, bottom
                        i = j + 1
                    else
                        i = i + 1
                    end
                end
            end
        elseif i1 > i0 then
            local middle = floor((i0 + i1) / 2)
            count = count + 1
            local left = itemAt(tasks, count)
            left.i0, left.i1, left.mode, left.limit = i0, middle, mode, limit
            count = count + 1
            local right = itemAt(tasks, count)
            right.i0, right.i1, right.mode, right.limit = middle + 1, i1, mode, limit
        end
    end
end

--- Adds a cut of the slope masters in a shade to the wall list, or to the masked item being built.
local function addSlope(sx, sy, w, h, x, y, shade, depth)
    local item
    if W.maskTarget then
        local target = W.maskTarget
        target.rectCount = target.rectCount + 1
        item = itemAt(target.rects, target.rectCount)
    else
        W.rectCount = W.rectCount + 1
        item = itemAt(W.rects, W.rectCount)
    end
    item.kind, item.sx, item.sy, item.w, item.h, item.x, item.y, item.shade, item.depth = KIND_SLOPE, sx, sy, w, h, x, y, shade, depth
end

--- Adds one column group of the part of a run between its edge rows and a limit as a rectangle, or the edge row itself for the kind "line".
local function addSideRect(kind, x, width, value, limit, shade, depth)
    local top, bottom = value, limit
    if kind == "above" then
        top, bottom = limit, value
    elseif kind == "line" then
        top, bottom = value, value + 1
    end
    if bottom > top then
        addRect(x, top, width, bottom - top, shade, depth)
    end
end

--- Covers the columns first to last of the part of a run between its edge rows and a limit with one cut of a slope master when their edge rows make a straight staircase a master draws; returns true when it did.
local function addStraight(run, kind, rows, first, last, limit, shade, depth)
    local count = last - first + 1
    local match = Slopes.find(kind, rows, first, count)
    if not match then
        return false
    end
    local cw = W.columnWidth
    local low, high = rows[first], rows[first]
    for i = first + 1, last do
        if rows[i] < low then
            low = rows[i]
        elseif rows[i] > high then
            high = rows[i]
        end
    end
    local x = (run.first + first - 1) * cw
    local bottom = high
    if kind == "line" then
        bottom = high + 1
    elseif kind == "below" and limit > high then
        addRect(x, high, count * cw, limit - high, shade, depth)
    elseif kind == "above" and limit < low then
        addRect(x, limit, count * cw, low - limit, shade, depth)
    end
    if bottom > low then
        local sx, sy, w, h = Slopes.cut(match, rows[first], low, bottom, count)
        addSlope(sx, sy, w, h, x, low, shade, depth)
    end
    return true
end

--- Covers the part of a run between its edge rows and a row they all reach, columns first to last: each straight stretch of the edge, found where its steps keep two neighbouring heights, with one cut of the slope masters, and the rest with rectangles joined while the row stays the same; kind "below" for the rows from each edge row down to the limit, "above" for the rows from the limit down to each edge row excluded, "line" for the edge rows themselves.
local function coverSide(run, kind, rows, first, last, limit, shade, depth)
    local cw = W.columnWidth
    local chunk = Slopes.chunk()
    local i = first
    while i <= last do
        local j = i
        local low, high = nil, nil
        local reach = chunk
        while j < last and j - i + 1 < reach do
            local step = rows[j + 1] - rows[j]
            local newLow = (low == nil or step < low) and step or low
            local newHigh = (high == nil or step > high) and step or high
            if newHigh - newLow > 1 then
                break
            end
            if newHigh > 1 or newLow < -1 then
                reach = STEEP_CHUNK
                if j - i + 1 >= reach then
                    break
                end
            end
            low, high = newLow, newHigh
            j = j + 1
        end
        local done = false
        if high ~= nil and (high ~= 0 or low ~= 0) then
            local tries = 0
            local e = j
            while not done and e - i + 1 >= Slopes.MIN_LENGTH and tries < STRAIGHT_TRIES do
                if addStraight(run, kind, rows, i, e, limit, shade, depth) then
                    done = true
                    i = e + 1
                end
                e = e - 1
                tries = tries + 1
            end
        end
        if not done then
            local value = rows[i]
            local k = i
            while k < last and rows[k + 1] == value do
                k = k + 1
            end
            addSideRect(kind, (run.first + i - 1) * cw, (k - i + 1) * cw, value, limit, shade, depth)
            i = k + 1
        end
    end
end

--- Returns the last column, from first, of the longest stretch of a run at most a chunk long whose top and bottom rows both keep steps of two neighbouring heights.
local function straightStretch(run, first)
    local tops, bottoms = run.tops, run.bottoms
    local length = Slopes.chunk()
    local last = first
    local topLow, topHigh, bottomLow, bottomHigh = nil, nil, nil, nil
    while last < run.n and last - first + 1 < length do
        local topStep = tops[last + 1] - tops[last]
        local bottomStep = bottoms[last + 1] - bottoms[last]
        local newTopLow = (topLow == nil or topStep < topLow) and topStep or topLow
        local newTopHigh = (topHigh == nil or topStep > topHigh) and topStep or topHigh
        local newBottomLow = (bottomLow == nil or bottomStep < bottomLow) and bottomStep or bottomLow
        local newBottomHigh = (bottomHigh == nil or bottomStep > bottomHigh) and bottomStep or bottomHigh
        if newTopHigh - newTopLow > 1 or newBottomHigh - newBottomLow > 1 then
            break
        end
        if newTopHigh > 1 or newTopLow < -1 or newBottomHigh > 1 or newBottomLow < -1 then
            length = STEEP_CHUNK
            if last - first + 1 >= length then
                break
            end
        end
        topLow, topHigh, bottomLow, bottomHigh = newTopLow, newTopHigh, newBottomLow, newBottomHigh
        last = last + 1
    end
    return last
end

--- Returns the key of the view image that fills, in every column first to last of a band, the rows from its bottom row down to the given row, when one key of an earlier layer does; nil otherwise.
local function keyBelow(band, first, last, limit)
    local key = band.belowKeys[first]
    if not key or W.layerRank[key] >= band.rank then
        return nil
    end
    for i = first, last do
        if band.belowKeys[i] ~= key or band.belowEnds[i] < limit or band.highs[i] ~= band.bottoms[i] then
            return nil
        end
    end
    return key
end

--- Returns the key of the view image that fills, in every column first to last of a band, the rows from the given row down to its top row, when one key of an earlier layer does; nil otherwise.
local function keyAbove(band, first, last, limit)
    local key = band.aboveKeys[first]
    if not key or W.layerRank[key] >= band.rank then
        return nil
    end
    for i = first, last do
        if band.aboveKeys[i] ~= key or band.aboveStarts[i] > limit or band.lows[i] ~= band.tops[i] then
            return nil
        end
    end
    return key
end

--- Paints a thin straight strip of a band, columns first to last, by overdraw when one shade of an earlier layer lies on one side of it in every column: the band from one edge to the far row of the other, then that shade back over the part past the other edge; returns true when it did.
local function coverStrip(band, first, last)
    local tops, bottoms = band.tops, band.bottoms
    local count = last - first + 1
    local minTop, maxBottom = tops[first], bottoms[first]
    for i = first + 1, last do
        if tops[i] < minTop then
            minTop = tops[i]
        end
        if bottoms[i] > maxBottom then
            maxBottom = bottoms[i]
        end
    end
    local depth = band.depth / band.n
    local below = keyBelow(band, first, last, maxBottom)
    if below and Slopes.find("below", tops, first, count) and Slopes.find("below", bottoms, first, count) then
        addStraight(band, "below", tops, first, last, maxBottom, band.shade, depth)
        addStraight(band, "below", bottoms, first, last, maxBottom, PAINT_SHADE[below], depth)
        return true
    end
    local above = keyAbove(band, first, last, minTop)
    if above and Slopes.find("above", tops, first, count) and Slopes.find("above", bottoms, first, count) then
        addStraight(band, "above", bottoms, first, last, minTop, band.shade, depth)
        addStraight(band, "above", tops, first, last, minTop, PAINT_SHADE[above], depth)
        return true
    end
    return false
end

--- Covers a run with the slope masters, chunk by chunk, each chunk as long as its columns share a row: a rectangle over the rows they share, and the staircases above and below it; a band too thin to share rows over a few columns is painted by overdraw where it can be.
local function coverRunSlopes(run)
    local tops, bottoms = run.tops, run.bottoms
    local cw = W.columnWidth
    local depth = run.depth / run.n
    local first = 1
    while first <= run.n do
        local top, bottom = tops[first], bottoms[first]
        local last = first
        while last < run.n do
            local nextTop = tops[last + 1] > top and tops[last + 1] or top
            local nextBottom = bottoms[last + 1] < bottom and bottoms[last + 1] or bottom
            if nextTop >= nextBottom then
                break
            end
            top, bottom = nextTop, nextBottom
            last = last + 1
        end
        local strip = false
        if last - first + 1 < STRIP_COLUMNS and run.belowKeys then
            local stretch = straightStretch(run, first)
            local tries = 0
            while not strip and stretch - first + 1 >= STRIP_COLUMNS and tries < STRAIGHT_TRIES do
                strip = coverStrip(run, first, stretch)
                if strip then
                    first = stretch + 1
                end
                stretch = stretch - 1
                tries = tries + 1
            end
        end
        if not strip then
            addRect((run.first + first - 1) * cw, top, (last - first + 1) * cw, bottom - top, run.shade, depth)
            coverSide(run, "below", tops, first, last, top, run.shade, depth)
            coverSide(run, "above", bottoms, first, last, bottom, run.shade, depth)
            first = last + 1
        end
    end
end

--- Returns true when every column of a run is one row high.
local function isLine(run)
    local tops, bottoms = run.tops, run.bottoms
    for i = 1, run.n do
        if bottoms[i] - tops[i] ~= 1 then
            return false
        end
    end
    return true
end

--- Covers a run one row high with the line masters, chunk by chunk.
local function coverLine(run)
    local chunk = Slopes.chunk()
    local first = 1
    while first <= run.n do
        local last = first + chunk - 1
        if last > run.n then
            last = run.n
        end
        coverSide(run, "line", run.tops, first, last, 0, run.shade, run.depth / run.n)
        first = last + 1
    end
end

--- Covers the columns of a run with the slope masters when the frame draws at full detail, a run one row high with the line masters, with rectangles otherwise.
local function coverRun(run)
    if W.slopes then
        if isLine(run) then
            coverLine(run)
        else
            coverRunSlopes(run)
        end
    else
        coverRange(run, 1, run.n)
    end
end

--- Turns the open run of a masked middle texture into rectangles, a run of at most MASK.barColumns columns into one rectangle over all its rows, then closes it.
local function flushRun(run)
    if not run.open then
        return
    end
    run.open = false
    if run.n > MASK.barColumns then
        coverRun(run)
        return
    end
    local top, bottom = run.tops[1], run.bottoms[1]
    for i = 2, run.n do
        if run.tops[i] < top then
            top = run.tops[i]
        end
        if run.bottoms[i] > bottom then
            bottom = run.bottoms[i]
        end
    end
    local cw = W.columnWidth
    addRect(run.first * cw, top, run.n * cw, bottom - top, run.shade, run.depth / run.n)
end

--- Returns the run of a band of the masked middle textures by its number, made the first time.
local function maskRunAt(index)
    local run = W.maskRuns[index]
    if not run then
        run = { tops = {}, bottoms = {}, open = false }
        W.maskRuns[index] = run
    end
    return run
end

--- Turns every open run of the masked middle textures into rectangles, then closes them.
local function flushMaskRuns()
    for i = 1, #W.maskRuns do
        flushRun(W.maskRuns[i])
    end
end

--- Adds one column of a band of a masked middle texture to the run of the band, from its top row to its bottom row excluded, joining the previous column when it follows it.
local function addMaskedSpan(run, column, top, bottom, z)
    if run.open and run.first + run.n ~= column then
        flushRun(run)
    end
    if not run.open then
        run.open = true
        run.first = column
        run.n = 0
        run.shade = LIGHT.maskedShade
        run.depth = 0
    end
    run.n = run.n + 1
    run.tops[run.n] = top
    run.bottoms[run.n] = bottom
    run.depth = run.depth + z
end

--- Adds a piece to the column image of the view: the rows of a column from top to bottom excluded in a shade key, a shade of the console or the key of the sky.
local function addPiece(c, top, bottom, key)
    if bottom <= top then
        return
    end
    local n = W.pieceN[c] + 1
    W.pieceN[c] = n
    W.pieceTop[c][n], W.pieceBottom[c][n], W.pieceKey[c][n] = top, bottom, key
end

--- Appends rows to the intervals of a column of the view image, joining the last interval when it goes on in the same key.
local function appendInterval(c, top, bottom, key)
    local n = W.ivN[c]
    local keys, bottoms = W.ivKey[c], W.ivBottom[c]
    if n > 0 and keys[n] == key and bottoms[n] == top then
        bottoms[n] = bottom
        return
    end
    n = n + 1
    W.ivN[c] = n
    W.ivTop[c][n], bottoms[n], keys[n] = top, bottom, key
end

--- Appends rows no piece covers to a column of the view image in a shade of the background, from top to bottom excluded, cut at a row: the given key above it, the next one from it.
local function appendSplit(c, top, bottom, row, above, below)
    if top < row then
        appendInterval(c, top, bottom < row and bottom or row, above)
    end
    if bottom > row then
        appendInterval(c, top > row and top or row, bottom, below)
    end
end

--- Appends rows no piece covers to a column of the view image: the sky over the rows of the band the sky reaches in some column, elsewhere the ceiling shade above the horizon and the floor shade below it.
local function appendGap(c, top, bottom)
    local horizon = VIEW.centreY
    local skyTop, skyBottom = W.skyTop, W.skyBottom
    if skyBottom <= skyTop or bottom <= skyTop or top >= skyBottom then
        appendSplit(c, top, bottom, horizon, LIGHT.ceilingShade, LIGHT.floorShade)
        return
    end
    if top < skyTop then
        appendSplit(c, top, skyTop, horizon, LIGHT.ceilingShade, LIGHT.floorShade)
        top = skyTop
    end
    local skyEnd = bottom < skyBottom and bottom or skyBottom
    appendInterval(c, top, skyEnd, KEY_SKY)
    if bottom > skyBottom then
        appendSplit(c, skyBottom, bottom, horizon, LIGHT.ceilingShade, LIGHT.floorShade)
    end
end

--- Returns the key of the first interval of a column from k on, going the given step, that is not an edge row, or nil past the end of the column.
local function keyAcross(keys, n, k, step)
    while k >= 1 and k <= n do
        local key = keys[k]
        if key ~= KEY_EDGE_TOP and key ~= KEY_EDGE_BOTTOM and key ~= KEY_EDGE_LIP then
            return key
        end
        k = k + step
    end
    return nil
end

--- Settles the edge rows of a column: an edge row takes the edge shade where the surface across it has the shade of its own wall, and the shade of its wall where the two already differ, a lip row the edge shade always; then joins the intervals left in the same key and counts the area of each key.
local function resolveEdges(c)
    local n = W.ivN[c]
    local tops, bottoms, keys = W.ivTop[c], W.ivBottom[c], W.ivKey[c]
    local settled = W.settled
    for k = 1, n do
        local key = keys[k]
        if key == KEY_EDGE_LIP then
            settled[k] = EDGE.shade
        elseif key == KEY_EDGE_TOP or key == KEY_EDGE_BOTTOM then
            local step = key == KEY_EDGE_TOP and -1 or 1
            local wall = keyAcross(keys, n, k - step, -step)
            local across = keyAcross(keys, n, k + step, step)
            if wall ~= nil and (across == nil or PAINT_SHADE[across] ~= PAINT_SHADE[wall]) then
                settled[k] = wall
            else
                settled[k] = EDGE.shade
            end
        else
            settled[k] = key
        end
    end
    local area = W.keyArea
    local m = 0
    for k = 1, n do
        local key = settled[k]
        if m > 0 and keys[m] == key then
            bottoms[m] = bottoms[k]
        else
            m = m + 1
            tops[m], bottoms[m], keys[m] = tops[k], bottoms[k], key
        end
        area[key] = area[key] + bottoms[k] - tops[k]
    end
    W.ivN[c] = m
end

--- Turns the pieces of a column into its intervals of the view image, top to bottom, a piece starting over the one above it keeping only its rows below, the rows no piece covers in the shade of the background, and settles its edge rows.
local function buildColumn(c)
    local n = W.pieceN[c]
    local tops, bottoms, keys = W.pieceTop[c], W.pieceBottom[c], W.pieceKey[c]
    for i = 2, n do
        local t, b, k = tops[i], bottoms[i], keys[i]
        local j = i - 1
        while j >= 1 and tops[j] > t do
            tops[j + 1], bottoms[j + 1], keys[j + 1] = tops[j], bottoms[j], keys[j]
            j = j - 1
        end
        tops[j + 1], bottoms[j + 1], keys[j + 1] = t, b, k
    end
    W.ivN[c] = 0
    local row = 0
    for i = 1, n do
        local top = tops[i]
        if top > row then
            appendGap(c, row, top)
        else
            top = row
        end
        if bottoms[i] > top then
            appendInterval(c, top, bottoms[i], keys[i])
            row = bottoms[i]
        end
    end
    if row < VIEW.height then
        appendGap(c, row, VIEW.height)
    end
    resolveEdges(c)
end

--- Moves the top rows of a band up within the rows it may cover, to one row over every stretch of at least FLAT_MIN columns where one row fits them all.
local function straightenTops(band)
    local tops, lows, n = band.tops, band.lows, band.n
    local i = 1
    while i <= n do
        local low, high = lows[i], tops[i]
        local j = i
        while j < n do
            local nextLow = lows[j + 1] > low and lows[j + 1] or low
            local nextHigh = tops[j + 1] < high and tops[j + 1] or high
            if nextLow > nextHigh then
                break
            end
            low, high = nextLow, nextHigh
            j = j + 1
        end
        if j - i + 1 >= FLAT_MIN then
            for k = i, j do
                tops[k] = high
            end
        end
        i = j + 1
    end
end

--- Moves the bottom rows of a band down within the rows it may cover, to one row over every stretch of at least FLAT_MIN columns where one row fits them all.
local function straightenBottoms(band)
    local bottoms, highs, n = band.bottoms, band.highs, band.n
    local i = 1
    while i <= n do
        local low, high = bottoms[i], highs[i]
        local j = i
        while j < n do
            local nextLow = bottoms[j + 1] > low and bottoms[j + 1] or low
            local nextHigh = highs[j + 1] < high and highs[j + 1] or high
            if nextLow > nextHigh then
                break
            end
            low, high = nextLow, nextHigh
            j = j + 1
        end
        if j - i + 1 >= FLAT_MIN then
            for k = i, j do
                bottoms[k] = low
            end
        end
        i = j + 1
    end
end

--- Opens a band of a layer at a column: a run of the layer shade whose columns follow one another.
local function openBand(c, shade, rank)
    W.bandCount = W.bandCount + 1
    local band = itemAt(W.bands, W.bandCount)
    band.first, band.n, band.shade, band.depth, band.rank = c, 0, shade, 0, rank
    band.tops = band.tops or {}
    band.bottoms = band.bottoms or {}
    band.lows = band.lows or {}
    band.highs = band.highs or {}
    band.aboveKeys = band.aboveKeys or {}
    band.aboveStarts = band.aboveStarts or {}
    band.belowKeys = band.belowKeys or {}
    band.belowEnds = band.belowEnds or {}
    return band
end

--- Paints one layer of the view image: every interval of its key, in bands of neighbouring columns, each column of a band free to reach over the rows the later layers paint again, the bands then straightened and covered.
local function paintLayer(rank)
    local key = W.layers[rank]
    local layerRank = W.layerRank
    local shade = PAINT_SHADE[key]
    W.bandCount = 0
    local previous, current = W.openBands, W.nextBands
    local previousCount = 0
    for c = 0, W.columns - 1 do
        local n = W.ivN[c]
        local ivTop, ivBottom, ivKey = W.ivTop[c], W.ivBottom[c], W.ivKey[c]
        local currentCount = 0
        local p = 1
        local blockTop = 0
        for k = 1, n do
            if layerRank[ivKey[k]] < rank then
                blockTop = ivBottom[k]
            elseif ivKey[k] == key then
                local blockEnd = k
                while blockEnd < n and layerRank[ivKey[blockEnd + 1]] >= rank do
                    blockEnd = blockEnd + 1
                end
                local needTop, needBottom = ivTop[k], ivBottom[k]
                local band = nil
                while p <= previousCount do
                    local open = previous[p]
                    local last = open.n
                    if open.highs[last] <= needTop then
                        p = p + 1
                    else
                        if open.lows[last] < needBottom then
                            band = open
                            p = p + 1
                        end
                        break
                    end
                end
                if not band then
                    band = openBand(c, shade, rank)
                end
                local m = band.n + 1
                band.n = m
                band.tops[m], band.bottoms[m], band.lows[m], band.highs[m] = needTop, needBottom, blockTop, ivBottom[blockEnd]
                band.aboveKeys[m], band.aboveStarts[m] = ivKey[k - 1], ivTop[k - 1]
                band.belowKeys[m], band.belowEnds[m] = ivKey[k + 1], ivBottom[k + 1]
                currentCount = currentCount + 1
                current[currentCount] = band
            end
        end
        previous, current = current, previous
        previousCount = currentCount
    end
    W.openBands, W.nextBands = previous, current
    for b = 1, W.bandCount do
        local band = W.bands[b]
        straightenTops(band)
        straightenBottoms(band)
        coverRun(band)
    end
end

--- Returns true when a layer key goes before another: the sky first whenever it shows, then the larger area.
local function layerBefore(key, other)
    local area = W.keyArea
    if area[KEY_SKY] > 0 then
        if key == KEY_SKY then
            return true
        elseif other == KEY_SKY then
            return false
        end
    end
    return area[other] < area[key]
end

--- Orders the layers of the view image by the area of their key, largest first, keys of equal area in the order of KEYS, the sky first whenever it shows since its picture lies under every other layer; the first layer is the background rectangle.
local function orderLayers()
    local layers = W.layers
    for i = 1, #KEYS do
        local key = KEYS[i]
        local j = i - 1
        while j >= 1 and layerBefore(key, layers[j]) do
            layers[j + 1] = layers[j]
            j = j - 1
        end
        layers[j + 1] = key
    end
    for rank = 1, #KEYS do
        W.layerRank[layers[rank]] = rank
    end
end

--- Returns the order of two corner edges, left to right, then top to bottom.
local function cornerBefore(a, b)
    if a.x ~= b.x then
        return a.x < b.x
    end
    return a.y < b.y
end

--- Returns the order of two corner edges by their rows, top first, then shorter first, then left to right.
local function cornerRowsBefore(a, b)
    if a.y ~= b.y then
        return a.y < b.y
    end
    if a.h ~= b.h then
        return a.h < b.h
    end
    return a.x < b.x
end

--- Joins the corner edges of the walk that lie in the same pixel column and touch or overlap one another into one edge each, then the edges over the same rows that stand side by side into one rectangle each.
local function mergeCorners()
    local list = W.cornerList
    local count = W.edgeCount
    for i = 1, count do
        list[i] = W.edges[i]
    end
    for i = count + 1, #list do
        list[i] = nil
    end
    Sort.sort(list, cornerBefore)
    local edges = W.edges
    local kept, absorbed = 0, count
    for i = 1, count do
        local edge = list[i]
        local last = edges[kept]
        if kept > 0 and last.x == edge.x and edge.y <= last.y + last.h then
            local bottom = edge.y + edge.h
            if bottom > last.y + last.h then
                last.h = bottom - last.y
            end
            edges[absorbed] = edge
            absorbed = absorbed - 1
        else
            kept = kept + 1
            edges[kept] = edge
        end
    end
    for i = 1, kept do
        list[i] = edges[i]
    end
    for i = kept + 1, count do
        list[i] = nil
    end
    Sort.sort(list, cornerRowsBefore)
    local joined = 0
    absorbed = kept
    for i = 1, kept do
        local edge = list[i]
        local last = edges[joined]
        if joined > 0 and last.y == edge.y and last.h == edge.h and last.x + last.w == edge.x then
            last.w = last.w + edge.w
            edges[absorbed] = edge
            absorbed = absorbed - 1
        else
            joined = joined + 1
            edges[joined] = edge
        end
    end
    W.edgeCount = joined
end

--- Paints the view image layer by layer over the background rectangle, each layer allowed to spill over the rows of the layers painted after it.
local function paintView()
    for i = 1, #KEYS do
        W.keyArea[KEYS[i]] = 0
    end
    for c = 0, W.columns - 1 do
        buildColumn(c)
    end
    orderLayers()
    for rank = 2, #KEYS do
        paintLayer(rank)
    end
end

--- Returns the name of the frame an animated wall texture or flat shows at this time of the level, as P_UpdateSpecials cycles them every 8 tics; any other name as it is.
local function animatedName(name, isFlat)
    if name == nil or name == "-" then
        return name
    end
    local digit = tonumber(string.sub(name, -1))
    if not digit then
        return name
    end
    local prefix = string.sub(name, 1, -2)
    local frames = ANIMATIONS[prefix]
    if not frames then
        return name
    end
    local step = floor(W.level.leveltime / ANIMATION_TICS) + digit - 1
    step = step - floor(step / frames) * frames + 1
    local shown = prefix .. step
    if isFlat then
        if Textures.flatShade(shown) then
            return shown
        end
    elseif Textures.get(shown) then
        return shown
    end
    return name
end

--- Returns a wall texture of the content, or nil for no texture; a name the content lacks is an error.
local function wallTexture(name)
    if name == nil or name == "-" then
        return nil
    end
    local texture = Textures.get(name)
    if not texture then
        error("SpiffBoyDoom: the content has no wall texture " .. name)
    end
    return texture
end

--- Returns the shade of the column of a texture at the texture coordinate u, 0 for an empty column.
local function textureShade(texture, u)
    local column = floor(u)
    column = column - floor(column / texture.width) * texture.width
    return texture.shades[column] or 0
end

--- Returns the shade of a column of a wall piece the player acts on, the same in every light so it reads at once: a door light with dark sides and a dark seam in its middle, a lift in light and dark bands, a switch as a light panel in the middle of a dark plate.
local function roleShade(role, texture, u)
    local width = texture.width
    local x = u - floor(u / width) * width
    if role == "door" then
        local middle = width / 2
        if x < ROLE.seam or x >= width - ROLE.seam or (x >= middle - ROLE.seam and x < middle + ROLE.seam) then
            return 1
        end
        return 4
    elseif role == "lift" then
        local band = floor(u / ROLE.liftBand)
        if band - floor(band / 2) * 2 == 0 then
            return 4
        end
        return 2
    end
    local f = x / width
    if f >= ROLE.panelFrom and f < ROLE.panelTo then
        return 4
    end
    return 1
end

--- Adds one column of a wall piece at depth z to the view image in the shade of the walls, in the fog shade beyond the fog distance, a shade darker where its texture has a clearly darker column, or in the shades of its role when the player acts on it, nothing for no texture; its top and bottom edges take one row marked as an edge wherever they are real edges of a piece at least four rows high, a thinner piece reading as a line itself, the top edge of a step (lip) and the foot of a wall on its floor (base) always drawn as a line.
local function addWallPiece(column, top, bottom, texture, u, topEdge, bottomEdge, role, z, lip, base)
    if not texture then
        return
    end
    local shade = LIGHT.wallShade
    if role then
        shade = roleShade(role, texture, u)
    elseif z > LIGHT.fogDistance then
        shade = LIGHT.fogShade
    elseif W.stripes then
        local texel = textureShade(texture, u)
        if texel > 0 and texel < texture.base then
            shade = LIGHT.stripeShade
        end
    end
    if W.drawEdges and bottom - top >= EDGE.minHeight then
        if topEdge then
            addPiece(column, top, top + 1, lip and KEY_EDGE_LIP or KEY_EDGE_TOP)
            top = top + 1
        end
        if bottomEdge then
            addPiece(column, bottom - 1, bottom, base and KEY_EDGE_LIP or KEY_EDGE_BOTTOM)
            bottom = bottom - 1
        end
    end
    addPiece(column, top, bottom, shade)
end

--- Marks a column as fully covered by a wall at the given depth and records it in the history of the column.
local function closeColumn(c, z)
    if not W.solid[c] then
        W.solid[c] = true
        W.solidDepth[c] = z
        W.solidCount = W.solidCount + 1
        local n = W.histCount[c] + 1
        W.histCount[c] = n
        W.histZ[c][n], W.histTop[c][n], W.histBottom[c][n] = z, 0, 0
    end
end

--- Records in the history of a column the opening a seg at the given depth leaves.
local function narrowColumn(c, z, top, bottom)
    local n = W.histCount[c] + 1
    W.histCount[c] = n
    W.histZ[c][n], W.histTop[c][n], W.histBottom[c][n] = z, top, bottom
end

--- Returns the shade of the ceiling and of the floor of a sector as the view shows them, the same in every light: the ceiling shade, true when the ceiling is open sky, and the floor shade, the floors that hurt the player standing out in the lightest shade.
local function sectorFlatShades(sector)
    local floorShade = LIGHT.floorShade
    if HAZARDS[sector.special] then
        floorShade = LIGHT.hazardShade
    end
    return LIGHT.ceilingShade, sector.ceilingpic == VIEW.skyFlat, floorShade
end

--- Opens a masked middle texture of a two sided seg as an item drawn among the sprites.
local function openMasked(depth)
    W.maskedCount = W.maskedCount + 1
    local item = itemAt(W.masked, W.maskedCount)
    item.kind = KIND_MASKED
    item.depth = depth
    item.rects = item.rects or {}
    item.rectCount = 0
    return item
end

--- Returns how many texels of a seg one column of the view spans at the given column, from the texture coordinate of its neighbour column.
local function texelStep(c, wx, wy, ex, ey, s, segLength)
    local other = c + 1
    if other > W.columns - 1 then
        other = c - 1
    end
    if other < 0 then
        return 0
    end
    local dx, dy = W.colDx[other], W.colDy[other]
    local denom = dx * ey - dy * ex
    if denom == 0 then
        return 0
    end
    local t = (wx * dy - wy * dx) / denom
    if t < 0 then
        t = 0
    elseif t > 1 then
        t = 1
    end
    return math.abs(t - s) * segLength
end

--- Returns true when a column of a band of a masked middle texture is drawn: always for a rail, and for a bar only one bar out of the smallest power of two that leaves MASK.barGap columns between the bars kept, so a far fence keeps a few bars instead of a column of them all.
local function keepsBar(band, width, tile, texel, step)
    if band.rail then
        return true
    end
    local spacing = width / band.runs
    local every = 1
    while spacing * every < MASK.barGap * step do
        every = every * 2
    end
    if every == 1 then
        return true
    end
    local index = tile * band.runs + band.run[texel] - 1
    return index - floor(index / every) * every == 0
end

--- Draws the visible columns of a seg, as R_StoreWallRange does, into the pieces of the view image, with a vertical edge at each corner of the walls it ends on and a top edge on its pieces when it spans at least EDGE.minColumns columns, the bottom of a piece standing on the floor having no edge since the floor already differs from it, a masked middle texture in runs of its own, and updates the clipping and the history of each column.
local function storeColumns(seg, first, last, leftX, rightX)
    local level = W.level
    local a = vertexOf(seg.v1)
    local b = vertexOf(seg.v2)
    local line, lineIndex = lineOf(seg.linedef)
    Render.seenLines[lineIndex] = true
    local ex, ey = b.x - a.x, b.y - a.y
    local segLength = math.sqrt(ex * ex + ey * ey)
    local sideIndex = seg.sidedef
    local side = W.map.sides[sideIndex]
    local textureBase = seg.offset + side.textureoffset
    local front = level.sectors[seg.frontsector]
    local back = nil
    if seg.backsector then
        back = level.sectors[seg.backsector]
    end
    local topTexture = wallTexture(animatedName(level.sideTop[sideIndex], false))
    local midTexture = wallTexture(animatedName(level.sideMid[sideIndex], false))
    local bottomTexture = wallTexture(animatedName(level.sideBottom[sideIndex], false))
    local frontCeiling, frontFloor = front.ceilingheight, front.floorheight
    local backCeiling, backFloor
    local bothSky = false
    if back then
        backCeiling, backFloor = back.ceilingheight, back.floorheight
        bothSky = front.ceilingpic == VIEW.skyFlat and back.ceilingpic == VIEW.skyFlat
        if bothSky then
            frontCeiling = backCeiling
        end
    end
    local ceilingShade, ceilingSky, floorShade = sectorFlatShades(front)
    local drawCeiling = front.ceilingheight > W.vz
    local drawFloor = front.floorheight < W.vz
    local masked = nil
    local maskTop = 0
    if back and midTexture then
        local unpegBottom = hasBit(line.flags, P.ML_DONTPEGBOTTOM)
        if unpegBottom then
            maskTop = (frontFloor > backFloor and frontFloor or backFloor) + midTexture.height
        else
            maskTop = frontCeiling < backCeiling and frontCeiling or backCeiling
        end
        maskTop = maskTop + side.rowoffset
    end
    local vx, vy, vz = W.vx, W.vy, W.vz
    local colDx, colDy = W.colDx, W.colDy
    local wx, wy = a.x - vx, a.y - vy
    local centreY, yProjection = VIEW.centreY, VIEW.yProjection
    local edged = last - first + 1 >= EDGE.minColumns
    local rowStep = W.rowStep
    local solid, ceilClip, floorClip = W.solid, W.ceilClip, W.floorClip
    local nearZ = VIEW.nearZ
    for c = first, last do
        if solid[c] then
            W.maskTarget = masked
            flushMaskRuns()
            W.maskTarget = nil
        else
            local dx = colDx[c]
            local dy = colDy[c]
            local denom = dx * ey - dy * ex
            if denom ~= 0 then
                local z = (wx * ey - wy * ex) / denom
                local s = (wx * dy - wy * dx) / denom
                if z < nearZ then
                    z = nearZ
                end
                if s < 0 then
                    s = 0
                elseif s > 1 then
                    s = 1
                end
                local u = textureBase + s * segLength
                local yScale = yProjection / z
                local yCeiling = floor((centreY - (frontCeiling - vz) * yScale) / rowStep + 0.5) * rowStep
                local yFloor = floor((centreY - (frontFloor - vz) * yScale) / rowStep + 0.5) * rowStep
                local top = ceilClip[c]
                local bottom = floorClip[c]
                local ceilingBottom = yCeiling < bottom and yCeiling or bottom
                local floorTop = yFloor > top and yFloor or top
                local ceilingEnd, floorStart = ceilingBottom, floorTop
                local cornerX = nil
                if c == first then
                    cornerX = leftX
                elseif c == last then
                    cornerX = rightX
                end
                if not back then
                    local pieceTop = yCeiling > top and yCeiling or top
                    local pieceBottom = yFloor < bottom and yFloor or bottom
                    addWallPiece(c, pieceTop, pieceBottom, midTexture, u, edged and yCeiling >= top, edged and yFloor <= bottom, seg.roleMid, z, false, true)
                    addCorner(cornerX, pieceTop, pieceBottom, z)
                    closeColumn(c, z)
                else
                    local newTop = yCeiling > top and yCeiling or top
                    if backCeiling < frontCeiling and not bothSky then
                        local yBackCeiling = floor((centreY - (backCeiling - vz) * yScale) / rowStep + 0.5) * rowStep
                        local pieceTop = yCeiling > top and yCeiling or top
                        local pieceBottom = yBackCeiling < bottom and yBackCeiling or bottom
                        addWallPiece(c, pieceTop, pieceBottom, topTexture, u, edged and yCeiling >= top, edged and yBackCeiling <= bottom, seg.roleUpper, z)
                        addCorner(cornerX, pieceTop, pieceBottom, z)
                        if topTexture and pieceBottom > floorStart then
                            floorStart = pieceBottom
                        end
                        if yBackCeiling > newTop then
                            newTop = yBackCeiling
                        end
                    end
                    local newBottom = yFloor < bottom and yFloor or bottom
                    if W.drawEdges and edged and frontFloor - backFloor >= EDGE.minDrop and yFloor > top and yFloor < bottom then
                        addPiece(c, yFloor - 1, yFloor, KEY_EDGE_LIP)
                    end
                    if backFloor > frontFloor then
                        local yBackFloor = floor((centreY - (backFloor - vz) * yScale) / rowStep + 0.5) * rowStep
                        local pieceTop = yBackFloor > top and yBackFloor or top
                        local pieceBottom = yFloor < bottom and yFloor or bottom
                        addWallPiece(c, pieceTop, pieceBottom, bottomTexture, u, edged and yBackFloor >= top, edged and yFloor <= bottom, seg.roleLower, z, backFloor - frontFloor >= EDGE.minDrop, true)
                        addCorner(cornerX, pieceTop, pieceBottom, z)
                        if bottomTexture and pieceTop < ceilingEnd then
                            ceilingEnd = pieceTop
                        end
                        if yBackFloor < newBottom then
                            newBottom = yBackFloor
                        end
                    end
                    if midTexture then
                        local width = midTexture.width
                        local tile = floor(floor(u) / width)
                        local texel = floor(u) - tile * width
                        local step = texelStep(c, wx, wy, ex, ey, s, segLength)
                        local bands = midTexture.bands
                        for b = 1, #bands do
                            local band = bands[b]
                            local run = maskRunAt(b)
                            local spanTop = floor((centreY - (maskTop - band.top - vz) * yScale) / rowStep + 0.5) * rowStep
                            local spanBottom = floor((centreY - (maskTop - band.bottom - vz) * yScale) / rowStep + 0.5) * rowStep
                            if spanTop < newTop then
                                spanTop = newTop
                            end
                            if spanBottom > newBottom then
                                spanBottom = newBottom
                            end
                            if band.opaque[texel] and spanBottom > spanTop and keepsBar(band, width, tile, texel, step) then
                                if not masked then
                                    masked = openMasked(z)
                                end
                                W.maskTarget = masked
                                addMaskedSpan(run, c, spanTop, spanBottom, z)
                            else
                                W.maskTarget = masked
                                flushRun(run)
                            end
                            W.maskTarget = nil
                        end
                    end
                    if newTop ~= top or newBottom ~= bottom then
                        ceilClip[c] = newTop
                        floorClip[c] = newBottom
                        narrowColumn(c, z, newTop, newBottom)
                    end
                    if backCeiling <= backFloor or newTop >= newBottom then
                        closeColumn(c, z)
                    end
                end
                if drawCeiling and not ceilingSky then
                    addPiece(c, top, ceilingEnd, ceilingShade)
                elseif ceilingSky and ceilingBottom > top then
                    addPiece(c, top, ceilingEnd, KEY_SKY)
                    if top < W.skyTop then
                        W.skyTop = top
                    end
                    if ceilingBottom > W.skyBottom then
                        W.skyBottom = ceilingBottom
                    end
                end
                if drawFloor then
                    addPiece(c, floorStart, bottom, floorShade)
                end
            end
        end
    end
    W.maskTarget = masked
    flushMaskRuns()
    W.maskTarget = nil
end

--- Clips a seg to the view and draws its visible columns, as R_AddLine does.
local function addLine(seg)
    local a = vertexOf(seg.v1)
    local b = vertexOf(seg.v2)
    local sx1, sx2, cutLeft, cutRight = clipSpan(a.x, a.y, b.x, b.y)
    if not sx1 then
        return
    end
    local leftX, rightX = nil, nil
    if seg.cornerLeft and not cutLeft then
        leftX = floor(sx1)
    end
    if seg.cornerRight and not cutRight then
        rightX = floor(sx2) - 1
    end
    local first, last = columnRange(sx1, sx2)
    if not first then
        return
    end
    if seg.backsector then
        local level = W.level
        local front = level.sectors[seg.frontsector]
        local back = level.sectors[seg.backsector]
        if back.ceilingheight == front.ceilingheight and back.floorheight == front.floorheight
            and back.ceilingpic == front.ceilingpic and back.floorpic == front.floorpic
            and back.lightlevel == front.lightlevel and level.sideMid[seg.sidedef] == "-" then
            return
        end
    end
    storeColumns(seg, first, last, leftX, rightX)
end

--- Draws the segs of a subsector and marks its sector as visited, as R_Subsector does.
local function renderSubsector(index)
    local subsector = W.map.subsectors[index]
    W.visited[subsector.sector] = true
    local segs = W.map.segs
    local firstSeg = subsector.firstline
    for i = firstSeg, firstSeg + subsector.numlines - 1 do
        addLine(segs[i])
    end
end

--- Returns the side of a node the view point is on, as R_PointOnSide returns it: 0 front, 1 back.
local function pointOnSide(node)
    local dx = W.vx - node.x
    local dy = W.vy - node.y
    if dy * node.dx < node.dy * dx then
        return 0
    end
    return 1
end

--- Walks the BSP tree front to back from the given child number, as R_RenderBSPNode does.
local function renderNode(number)
    if W.solidCount >= W.columns then
        return
    end
    if number >= 32768 then
        renderSubsector(number - 32768 + 1)
        return
    end
    local node = W.map.nodes[number + 1]
    local side = pointOnSide(node)
    renderNode(node.children[side + 1])
    if checkBBox(node.bbox[2 - side]) then
        renderNode(node.children[2 - side])
    end
end

--- Returns the sector index of the subsector a mobj stands in.
local function sectorOf(mo)
    return W.map.subsectors[mo.subsector].sector
end

--- Returns the picture of a sprite frame seen from the given rotation, 1 to 8, as the sprite frames of R_InitSprites list them.
local function spritePicture(sprite, frameIndex, rotation)
    local key = Info.sprnames[sprite] .. string.char(65 + frameIndex)
    local rotations = W.rotations[key]
    if not rotations then
        local text = Content.rotations[key]
        if not text then
            error("SpiffBoyDoom: the content has no sprite frame " .. key)
        end
        rotations = {}
        for name in string.gmatch(text, "%S+") do
            rotations[#rotations + 1] = name
        end
        W.rotations[key] = rotations
    end
    if #rotations == 1 then
        return rotations[1]
    end
    return rotations[rotation]
end

--- Returns the visible rows of a column for something at the given depth: the opening the walls nearer than it leave.
local function openingAt(c, depth)
    local top, bottom = 0, VIEW.height
    local zs, tops, bottoms = W.histZ[c], W.histTop[c], W.histBottom[c]
    for k = 1, W.histCount[c] do
        if zs[k] < depth then
            if tops[k] > top then
                top = tops[k]
            end
            if bottoms[k] < bottom then
                bottom = bottoms[k]
            end
        end
    end
    return top, bottom
end

--- Projects a mobj into the sprite list when it is in front of the view and in a visited sector, a sprite larger than its largest picture centred across where its true size would be, standing on the row of its true bottom or on the bottom of the view, or hanging from the row of its true top or from the top of the view for a thing of the ceiling, with the parts of the screen the walls nearer than it leave open, as R_ProjectSprite and R_DrawSprite do; neighbouring columns whose openings differ by at most two rows share one part, cut to the rows open in all of them.
local function projectSprite(mo)
    if hasBit(mo.flags, P.MF_NOSECTOR) then
        return
    end
    local sector = sectorOf(mo)
    if not W.visited[sector] then
        return
    end
    local trx, try = mo.x - W.vx, mo.y - W.vy
    local tz = trx * W.cosA + try * W.sinA
    if tz < VIEW.minZ then
        return
    end
    local right = trx * W.sinA - try * W.cosA
    local xScale = VIEW.projection / tz
    local yScale = VIEW.yProjection / tz
    local frameIndex = mo.frame - floor(mo.frame / FF_FULLBRIGHT) * FF_FULLBRIGHT
    local viewAngle = P.R_PointToAngle2(W.vx, W.vy, mo.x, mo.y)
    local rotation = floor(P.angWrap(viewAngle - mo.angle + P.ANG45 / 2 * 9) / 536870912) + 1
    local name = spritePicture(mo.sprite, frameIndex, rotation)
    local index = Pictures.scaleIndex(xScale)
    local variant = Pictures.get(name)[index]
    local originX = VIEW.centreX + right * xScale
    local originY = VIEW.centreY - (mo.z - W.vz) * yScale
    local x, y
    if variant.scale < Content.scales[index] or xScale > Content.scales[1] then
        local ratio = xScale / variant.scale
        x = floor(originX + (variant.w / 2 - variant.ox) * ratio - variant.w / 2 + 0.5)
        if hasBit(mo.flags, P.MF_SPAWNCEILING) then
            local top = originY - variant.oy * ratio
            y = floor((top > 0 and top or 0) + 0.5)
        else
            local bottom = originY + (variant.h - variant.oy) * ratio
            y = floor((bottom < VIEW.height and bottom or VIEW.height) - variant.h + 0.5)
        end
    else
        x = floor(originX + 0.5) - variant.ox
        y = floor(originY + 0.5) - variant.oy
    end
    if x >= VIEW.width or x + variant.w <= 0 or y >= VIEW.height or y + variant.h <= 0 then
        return
    end
    local cw = W.columnWidth
    local first = floor(x / cw)
    local last = floor((x + variant.w - 1) / cw)
    if first < 0 then
        first = 0
    end
    if last > W.columns - 1 then
        last = W.columns - 1
    end
    local shift = 0
    if hasBit(mo.flags, P.MF_SHADOW) then
        shift = SHADOW_SHIFT
    end
    W.spriteCount = W.spriteCount + 1
    local item = itemAt(W.sprites, W.spriteCount)
    item.kind, item.depth, item.variant, item.x, item.y, item.shift = KIND_SPRITE, tz, variant, x, y, shift
    item.parts = item.parts or {}
    local parts = item.parts
    local partCount = 0
    local cost = 0
    local spriteTop, spriteBottom = y, y + variant.h
    local c = first
    while c <= last do
        local top, bottom = openingAt(c, tz)
        top = top > spriteTop and top or spriteTop
        bottom = bottom < spriteBottom and bottom or spriteBottom
        local lowTop, highBottom = top, bottom
        local d = c
        while d < last do
            local nextTop, nextBottom = openingAt(d + 1, tz)
            nextTop = nextTop > spriteTop and nextTop or spriteTop
            nextBottom = nextBottom < spriteBottom and nextBottom or spriteBottom
            local joinTop = nextTop > top and nextTop or top
            local joinLow = nextTop < lowTop and nextTop or lowTop
            local joinBottom = nextBottom < bottom and nextBottom or bottom
            local joinHigh = nextBottom > highBottom and nextBottom or highBottom
            if joinTop - joinLow > SPRITE_SLACK or joinHigh - joinBottom > SPRITE_SLACK then
                break
            end
            top, bottom, lowTop, highBottom = joinTop, joinBottom, joinLow, joinHigh
            d = d + 1
        end
        if bottom > top then
            local left = c * cw
            local rightEdge = (d + 1) * cw
            local calls = Pictures.partCost(variant, x, y, left, top, rightEdge, bottom)
            if calls > 0 then
                partCount = partCount + 1
                local part = itemAt(parts, partCount)
                part.left, part.top, part.right, part.bottom = left, top, rightEdge, bottom
                cost = cost + calls
            end
        end
        c = d + 1
    end
    item.partCount = partCount
    item.cost = cost
    if partCount == 0 then
        W.spriteCount = W.spriteCount - 1
    end
end

--- Adds the weapon and its flash to the given list, as R_DrawPSprite places them; returns the new count and the calls they cost.
local function addPsprites(list, count, player)
    local calls = 0
    for i = 1, 2 do
        local psp = player.psprites[i]
        if psp and on(psp.state) then
            local state = psp.state
            local frameValue = Info.stateFrame[state]
            local frameIndex = frameValue - floor(frameValue / FF_FULLBRIGHT) * FF_FULLBRIGHT
            local name = spritePicture(Info.stateSprite[state], frameIndex, 1)
            local variant = Pictures.single(name)
            local x = floor(VIEW.centreX + (psp.sx - 160) * VIEW.pspriteScaleX + 0.5) - variant.ox
            local y = floor(VIEW.centreY - (VIEW.baseYCentre - psp.sy) * VIEW.pspriteScaleY + 0.5) - variant.oy
            local cost = Pictures.partCost(variant, x, y, 0, 0, VIEW.width, VIEW.height)
            if cost > 0 then
                count = count + 1
                local item = itemAt(list, count)
                item.kind, item.depth, item.variant, item.x, item.y = KIND_SPRITE, -1, variant, x, y
                item.shift = 0
                item.parts = item.parts or {}
                local part = itemAt(item.parts, 1)
                part.left, part.top, part.right, part.bottom = 0, 0, VIEW.width, VIEW.height
                item.partCount = 1
                item.cost = cost
                calls = calls + cost
            end
        end
    end
    return count, calls
end

--- Runs the BSP walk with columns of the given width and leaves the rectangles of the walls and the flats, the edges, the masked textures and the history of each column.
local function buildWalls(level)
    local columnWidth = level.width
    W.slopes = level.width == Slopes.COLUMN and level.rows == 1
    W.rowStep = level.rows
    W.stripes = level.stripes
    W.drawEdges = level.edges
    W.drawCorners = level.corners
    local columns = VIEW.width / columnWidth
    W.columns = columns
    W.columnWidth = columnWidth
    W.rectCount = 0
    W.edgeCount = 0
    W.maskedCount = 0
    W.solidCount = 0
    W.skyTop = VIEW.height
    W.skyBottom = 0
    W.maskTarget = nil
    local cosA, sinA = W.cosA, W.sinA
    for c = 0, columns - 1 do
        local k = ((c + 0.5) * columnWidth - VIEW.centreX) / VIEW.projection
        W.colDx[c] = cosA + k * sinA
        W.colDy[c] = sinA - k * cosA
        W.ceilClip[c] = 0
        W.floorClip[c] = VIEW.height
        W.solid[c] = false
        W.histCount[c] = 0
        W.pieceN[c] = 0
        W.pieceTop[c] = W.pieceTop[c] or {}
        W.pieceBottom[c] = W.pieceBottom[c] or {}
        W.pieceKey[c] = W.pieceKey[c] or {}
        W.ivTop[c] = W.ivTop[c] or {}
        W.ivBottom[c] = W.ivBottom[c] or {}
        W.ivKey[c] = W.ivKey[c] or {}
        W.histZ[c] = W.histZ[c] or {}
        W.histTop[c] = W.histTop[c] or {}
        W.histBottom[c] = W.histBottom[c] or {}
    end
    for i = 1, #W.maskRuns do
        W.maskRuns[i].open = false
    end
    for key in pairs(W.visited) do
        W.visited[key] = nil
    end
    local nodes = W.map.nodes
    if #nodes == 0 then
        renderSubsector(1)
    else
        renderNode(#nodes - 1)
    end
    paintView()
    mergeCorners()
end

--- Returns the calls the layers of the view, the corners and the masked middle textures of the last walk cost.
local function wallCost()
    local count = W.rectCount + W.edgeCount
    for i = 1, W.maskedCount do
        count = count + W.masked[i].rectCount
    end
    return count
end

--- Projects every mobj but the player into the sprite list.
local function projectSprites(level, player)
    W.spriteCount = 0
    local mobjs = level.mobjs
    for i = 1, #mobjs do
        local thing = mobjs[i]
        if thing ~= player then
            projectSprite(thing)
        end
    end
end

--- Returns the order of two items painted far to near.
local function fartherFirst(a, b)
    return a.depth > b.depth
end

--- Returns the order of two items, nearest first.
local function nearerFirst(a, b)
    return a.depth < b.depth
end

--- Returns the draw calls an item of the world costs.
local function itemCost(item)
    if item.kind == KIND_SPRITE then
        return item.cost
    elseif item.kind == KIND_MASKED then
        return item.rectCount
    end
    return 1
end

--- Returns the calls a sprite costs drawn with at most the given number of masks in each of its parts.
local function spriteCost(item, limit)
    local calls = 0
    local parts = item.parts
    for i = 1, item.partCount do
        local part = parts[i]
        calls = calls + Pictures.partCost(item.variant, item.x, item.y, part.left, part.top, part.right, part.bottom, limit)
    end
    return calls
end

--- Appends an item to the frame.
local function pushItem(item)
    frame.count = frame.count + 1
    frame.items[frame.count] = item
end

--- Places the sky picture of the episode for the view angle, sliding sideways as the view turns, a view width for a quarter turn, its row 100 of 128 on the horizon, as the sky of DOOM does; the picture holds the sky twice side by side so one placing always covers the view; returns the calls it costs.
local function placeSky(doom)
    local item = frame.sky
    local variant = Pictures.single("SKY" .. doom.gameepisode)
    local period = variant.w / 2
    item.variant = variant
    item.y = floor(VIEW.centreY - SKY_HORIZON_ROW * variant.h / SKY_TEXTURE_ROWS + 0.5)
    item.x = floor(W.va * SKY_PIXELS_PER_RADIAN) % period - period
    return Pictures.partCost(variant, item.x, item.y, 0, 0, VIEW.width, VIEW.height)
end

--- Builds the items of the 3D view and the weapon for the current gametic within the given budget of calls: the sky, the walls and the masked middle textures at the finest level of detail they fit, then the sprites.
local function buildView(doom, budget)
    local level = doom.level
    local player = doom.player
    local mo = player.mo
    W.level = level
    W.map = SpiffBoyDoom.Doom.Maps.get(level.mapName)
    W.vx, W.vy, W.vz = mo.x, mo.y, player.viewz
    W.va = mo.angle / P.TWO32 * TWO_PI
    W.cosA, W.sinA = math.cos(W.va), math.sin(W.va)
    W.extralight = player.extralight
    frame.count = 0
    frame.background = frame.background or { kind = KIND_RECT, x = 0, y = 0, w = VIEW.width, h = VIEW.height }
    pushItem(frame.background)
    local pspriteItems = frame.psprites or {}
    frame.psprites = pspriteItems
    local pspriteCount, pspriteCalls = addPsprites(pspriteItems, 0, player)
    local available = budget - 1 - pspriteCalls
    local widths = VIEW.levels
    local walls = 0
    local sky = 0
    local index = doom.viewLevel or 1
    local hold = doom.viewHold or 0
    while true do
        buildWalls(widths[index])
        projectSprites(level, mo)
        walls = wallCost()
        local reserve = 0
        for s = 1, W.spriteCount do
            reserve = reserve + spriteCost(W.sprites[s], VIEW.reserveMasks)
        end
        if Render.breakdown and index == 1 then
            local parts = { layerRect = 0, layerSlope = 0, corners = W.edgeCount, masked = 0, sprites = 0 }
            for i = 1, W.rectCount do
                local key = W.rects[i].kind == KIND_SLOPE and "layerSlope" or "layerRect"
                parts[key] = parts[key] + 1
            end
            for i = 1, W.maskedCount do
                parts.masked = parts.masked + W.masked[i].rectCount
            end
            for s = 1, W.spriteCount do
                parts.sprites = parts.sprites + W.sprites[s].cost
            end
            Render.breakdown = parts
        end
        Render.viewStats.reserve = reserve
        Render.viewStats.available = available
        Render.viewStats.startLevel = doom.viewLevel or 1
        sky = 0
        if W.keyArea[KEY_SKY] > 0 then
            sky = placeSky(doom)
        end
        walls = walls + sky
        if walls + reserve <= available or index == #widths then
            local start = doom.viewLevel or 1
            local fails = doom.viewFails or 0
            if doom.viewTried then
                if index > start then
                    fails = fails < VIEW.maxBackoff and fails + 1 or fails
                elseif fails > 0 then
                    fails = fails - 1
                end
            end
            local nextIndex = index
            local tried = false
            hold = hold - 1
            if index ~= start then
                hold = VIEW.widthHoldFrames * 2 ^ fails
            end
            if index > 1 and hold <= 0 and walls + reserve <= available * VIEW.finerShare then
                nextIndex = index - 1
                tried = true
                hold = VIEW.widthHoldFrames * 2 ^ fails
            end
            local choice = Render.viewChoice
            choice.level, choice.hold, choice.fails, choice.tried, choice.gametic, choice.map = nextIndex, hold, fails, tried, doom.gametic, doom.level
            break
        end
        index = index + 1
    end
    frame.background.shade = PAINT_SHADE[W.layers[1]]
    local spent = 0
    local cut = 0
    if sky > 0 then
        pushItem(frame.sky)
        spent = sky
    end
    for i = 1, W.rectCount do
        if spent < available then
            pushItem(W.rects[i])
            spent = spent + 1
        else
            cut = cut + 1
        end
    end
    for i = 1, W.edgeCount do
        if spent < available then
            pushItem(W.edges[i])
            spent = spent + 1
        else
            cut = cut + 1
        end
    end
    local world = {}
    for i = 1, W.spriteCount do
        world[#world + 1] = W.sprites[i]
    end
    for i = 1, W.maskedCount do
        if W.masked[i].rectCount > 0 then
            world[#world + 1] = W.masked[i]
        end
    end
    Sort.sort(world, nearerFirst)
    local kept = {}
    for i = 1, #world do
        local item = world[i]
        if item.kind == KIND_MASKED then
            local cost = itemCost(item)
            if spent + cost <= available then
                spent = spent + cost
                kept[#kept + 1] = item
            else
                cut = cut + cost
            end
        end
    end
    local sprites = {}
    for i = 1, #world do
        if world[i].kind == KIND_SPRITE then
            sprites[#sprites + 1] = world[i]
        end
    end
    local later = 0
    for i = 1, #sprites do
        later = later + sprites[i].partCount
    end
    for i = 1, #sprites do
        local item = sprites[i]
        item.maskLimit = nil
        local cost = itemCost(item)
        later = later - item.partCount
        local limit = SPRITE_MASKS
        while spent + cost + later > available and limit >= 1 do
            item.maskLimit = limit
            cost = spriteCost(item, limit)
            limit = limit - 1
        end
        if spent + cost <= available then
            spent = spent + cost
            kept[#kept + 1] = item
        end
    end
    Sort.sort(kept, fartherFirst)
    for i = 1, #kept do
        pushItem(kept[i])
    end
    for i = 1, pspriteCount do
        pushItem(pspriteItems[i])
    end
    local stats = Render.viewStats
    stats.level = index
    stats.walls = walls
    stats.cut = cut
    stats.edges = W.edgeCount
    stats.layerItems = W.rectCount
    stats.sprites = #world
    stats.spritesKept = #kept
end

--- Draws a rectangle or a cut of the slope masters in its shade.
local function drawShape(screen, item)
    if item.kind == KIND_RECT then
        local shade = SHADES[item.shade]
        screen:rect(item.x, item.y, item.w, item.h, shade.r, shade.g, shade.b)
    else
        screen:sheet(Slopes.texture(), item.sx, item.sy, item.w, item.h, item.x, item.y, 1, item.shade)
    end
end

--- Draws the sky picture of a sky item across the view; returns the calls spent.
local function drawSky(screen, item)
    return Pictures.drawPart(screen, item.variant, item.x, item.y, 0, 0, 0, VIEW.width, VIEW.height)
end

--- Draws one item of the frame; returns the calls spent.
local function drawItem(screen, item)
    if item.kind == KIND_RECT or item.kind == KIND_SLOPE then
        drawShape(screen, item)
        return 1
    elseif item.kind == KIND_SKY then
        return drawSky(screen, item)
    elseif item.kind == KIND_MASKED then
        local parts = item.rects
        for i = 1, item.rectCount do
            drawShape(screen, parts[i])
        end
        return item.rectCount
    end
    local calls = 0
    local parts = item.parts
    for i = 1, item.partCount do
        local part = parts[i]
        calls = calls + Pictures.drawPart(screen, item.variant, item.x, item.y, item.shift, part.left, part.top, part.right, part.bottom, item.maskLimit)
    end
    return calls
end

--- Draws the items of the cached frame; returns the calls spent.
local function replayView(screen)
    local calls = 0
    local items = frame.items
    for i = 1, frame.count do
        calls = calls + drawItem(screen, items[i])
    end
    return calls
end

--- Rebuilds the cached frame when a new gametic ran, the level changed or the automap was switched.
local function refreshFrame(screen, doom)
    local automap = doom.automapactive and true or false
    if frame.gametic == doom.gametic and frame.level == doom.level and frame.automap == automap then
        return
    end
    if seenLevel ~= doom.level then
        seenLevel = doom.level
        Render.seenLines = {}
    end
    frame.gametic = doom.gametic
    frame.level = doom.level
    frame.automap = automap
    StatusBar.beginOps()
    frame.barOps = StatusBar.build(doom)
    frame.hudOps = Hud.build(screen, doom)
    local overlay = StatusBar.cost(frame.barOps) + StatusBar.cost(frame.hudOps)
    frame.viewBudget = VIEW.frameBudget - overlay
    if automap then
        frame.count = 0
    else
        buildView(doom, frame.viewBudget)
    end
end

--- Draws the level for the player: the 3D view or the automap, the weapon, the status bar and the message line.
function Render.drawLevel(screen, doom)
    refreshFrame(screen, doom)
    if frame.automap then
        Automap.draw(screen, doom, frame.viewBudget)
    else
        replayView(screen)
    end
    StatusBar.drawOps(screen, frame.barOps)
    StatusBar.drawOps(screen, frame.hudOps)
end

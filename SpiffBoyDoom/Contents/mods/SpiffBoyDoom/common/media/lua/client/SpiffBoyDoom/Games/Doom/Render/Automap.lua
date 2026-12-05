-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Sort"

local Sort = SpiffBoyDoom.Sort
local Render = SpiffBoyDoom.Doom.Render
local P = SpiffBoyDoom.Doom.P
local SHADES = SpiffBoyDoomGame.SHADES
local floor = math.floor
local abs = math.abs

local Automap = {}
Render.Automap = Automap

Render.seenLines = Render.seenLines or {}

local VIEW_WIDTH = 180
local VIEW_HEIGHT = 105
local CENTRE_X = 90
local CENTRE_Y = 52
local UNITS_PER_PIXEL = 6
local ML_SECRET = 32
local ML_DONTDRAW = 128
local PW_ALLMAP = 5
local SHADE_WALL = 1
local SHADE_STEP = 2
local SHADE_UNSEEN = 3
local SHADE_BACKGROUND = 4
local ARROW_LENGTH = 6
local ARROW_HEAD = 3

local candidates = {}
local order = {}

--- Returns true when a C style flag or count is set: neither nil, false nor zero.
local function on(value)
    return value ~= nil and value ~= false and value ~= 0
end

--- Returns true when the given bit of a flag word is set.
local function hasBit(flags, bit)
    return floor(flags / bit) - floor(flags / (bit * 2)) * 2 == 1
end

--- Returns the vertex a line or seg names, by table or by index.
local function vertexOf(map, v)
    if type(v) == "table" then
        return v
    end
    return map.vertexes[v]
end

--- Clips a segment between two screen points to the map window as Liang and Barsky do; returns the clipped ends, or nil when nothing of it lies inside.
local function clipToWindow(x1, y1, x2, y2)
    local t0, t1 = 0, 1
    local dx, dy = x2 - x1, y2 - y1
    local edges = { { -dx, x1 }, { dx, VIEW_WIDTH - 1 - x1 }, { -dy, y1 }, { dy, VIEW_HEIGHT - 1 - y1 } }
    for i = 1, 4 do
        local p, q = edges[i][1], edges[i][2]
        if p == 0 then
            if q < 0 then
                return nil
            end
        else
            local r = q / p
            if p < 0 then
                if r > t1 then
                    return nil
                elseif r > t0 then
                    t0 = r
                end
            else
                if r < t0 then
                    return nil
                elseif r < t1 then
                    t1 = r
                end
            end
        end
    end
    return x1 + t0 * dx, y1 + t0 * dy, x1 + t1 * dx, y1 + t1 * dy
end

--- Returns the whole pixel ends of a segment between two screen points.
local function pixelEnds(x1, y1, x2, y2)
    return floor(x1 + 0.5), floor(y1 + 0.5), floor(x2 + 0.5), floor(y2 + 0.5)
end

--- Returns the draw calls a segment between two whole pixel points costs: one rectangle per row of a flat segment, one per column of a steep one.
local function lineCost(x1, y1, x2, y2)
    local dx, dy = abs(x2 - x1), abs(y2 - y1)
    if dx < dy then
        return dx + 1
    end
    return dy + 1
end

--- Draws a segment between two whole pixel points as runs of pixels on the screen grid, a flat segment as one row run per row and a steep one as one column run per column; returns the calls spent.
local function drawLine(screen, x1, y1, x2, y2, shadeIndex)
    local shade = SHADES[shadeIndex]
    local dx, dy = x2 - x1, y2 - y1
    if abs(dx) >= abs(dy) then
        if x2 < x1 then
            x1, y1, x2, y2 = x2, y2, x1, y1
            dx, dy = -dx, -dy
        end
        local calls = 0
        local start = x1
        local current = y1
        for x = x1 + 1, x2 + 1 do
            local y = nil
            if x <= x2 then
                y = dx == 0 and y1 or floor(y1 + (x - x1) * dy / dx + 0.5)
            end
            if y ~= current then
                screen:rect(start, current, x - start, 1, shade.r, shade.g, shade.b)
                calls = calls + 1
                start = x
                current = y
            end
        end
        return calls
    end
    if y2 < y1 then
        x1, y1, x2, y2 = x2, y2, x1, y1
        dx, dy = -dx, -dy
    end
    local calls = 0
    local start = y1
    local current = x1
    for y = y1 + 1, y2 + 1 do
        local x = nil
        if y <= y2 then
            x = floor(x1 + (y - y1) * dx / dy + 0.5)
        end
        if x ~= current then
            screen:rect(current, start, 1, y - start, shade.r, shade.g, shade.b)
            calls = calls + 1
            start = y
            current = x
        end
    end
    return calls
end

--- Returns true when a segment between two screen points can touch the map window.
local function inWindow(x1, y1, x2, y2)
    if x1 < 0 and x2 < 0 then
        return false
    end
    if x1 >= VIEW_WIDTH and x2 >= VIEW_WIDTH then
        return false
    end
    if y1 < 0 and y2 < 0 then
        return false
    end
    if y1 >= VIEW_HEIGHT and y2 >= VIEW_HEIGHT then
        return false
    end
    return true
end

--- Returns the shade of a line on the map as AM_drawWalls chooses its colour, or nil when the line is not drawn.
local function lineShade(level, line, index, allmap)
    local seen = Render.seenLines[index] or (level.lineMapped and level.lineMapped[index])
    if hasBit(line.flags, ML_DONTDRAW) then
        return nil
    end
    if not seen then
        if allmap then
            return SHADE_UNSEEN
        end
        return nil
    end
    if not line.backsector or hasBit(line.flags, ML_SECRET) then
        return SHADE_WALL
    end
    local front = level.sectors[line.frontsector]
    local back = level.sectors[line.backsector]
    if front.floorheight ~= back.floorheight or front.ceilingheight ~= back.ceilingheight then
        return SHADE_STEP
    end
    return nil
end

--- Draws the automap of the level in the view window, centred on the player, north up, the nearest lines first while the budget lasts; returns the calls spent.
function Automap.draw(screen, doom, budget)
    local level = doom.level
    local player = doom.player
    local map = SpiffBoyDoom.Doom.Maps.get(level.mapName)
    local mo = player.mo
    local shade = SHADES[SHADE_BACKGROUND]
    screen:rect(0, 0, VIEW_WIDTH, VIEW_HEIGHT, shade.r, shade.g, shade.b)
    local calls = 1
    local allmap = on(player.powers[PW_ALLMAP])
    local count = 0
    for i = 1, #map.lines do
        local line = map.lines[i]
        local lineShadeValue = lineShade(level, line, i, allmap)
        if lineShadeValue then
            local a = vertexOf(map, line.v1)
            local b = vertexOf(map, line.v2)
            local x1 = CENTRE_X + (a.x - mo.x) / UNITS_PER_PIXEL
            local y1 = CENTRE_Y - (a.y - mo.y) / UNITS_PER_PIXEL
            local x2 = CENTRE_X + (b.x - mo.x) / UNITS_PER_PIXEL
            local y2 = CENTRE_Y - (b.y - mo.y) / UNITS_PER_PIXEL
            if inWindow(x1, y1, x2, y2) then
                local cx1, cy1, cx2, cy2 = clipToWindow(x1, y1, x2, y2)
                if cx1 then
                    count = count + 1
                    local entry = candidates[count]
                    if not entry then
                        entry = {}
                        candidates[count] = entry
                    end
                    local mx, my = (cx1 + cx2) / 2 - CENTRE_X, (cy1 + cy2) / 2 - CENTRE_Y
                    entry.x1, entry.y1, entry.x2, entry.y2 = pixelEnds(cx1, cy1, cx2, cy2)
                    entry.shade = lineShadeValue
                    entry.distance = mx * mx + my * my
                    order[count] = entry
                end
            end
        end
    end
    for i = count + 1, #order do
        order[i] = nil
    end
    Sort.sort(order, function(p, q) return p.distance < q.distance end)
    local angle = mo.angle / P.TWO32 * 2 * math.pi
    local fx, fy = math.cos(angle), -math.sin(angle)
    local sx, sy = -fy, fx
    local tipX, tipY = CENTRE_X + fx * ARROW_LENGTH / 2, CENTRE_Y + fy * ARROW_LENGTH / 2
    local tailX, tailY = CENTRE_X - fx * ARROW_LENGTH / 2, CENTRE_Y - fy * ARROW_LENGTH / 2
    local arrow = {
        { tailX, tailY, tipX, tipY },
        { tipX, tipY, tipX - fx * ARROW_HEAD + sx * ARROW_HEAD / 2, tipY - fy * ARROW_HEAD + sy * ARROW_HEAD / 2 },
        { tipX, tipY, tipX - fx * ARROW_HEAD - sx * ARROW_HEAD / 2, tipY - fy * ARROW_HEAD - sy * ARROW_HEAD / 2 },
    }
    local arrowCost = 0
    for i = 1, #arrow do
        local a = arrow[i]
        arrow[i] = { pixelEnds(a[1], a[2], a[3], a[4]) }
        arrowCost = arrowCost + lineCost(arrow[i][1], arrow[i][2], arrow[i][3], arrow[i][4])
    end
    local limit = budget - arrowCost
    for i = 1, count do
        local entry = order[i]
        local cost = lineCost(entry.x1, entry.y1, entry.x2, entry.y2)
        if calls + cost <= limit then
            calls = calls + drawLine(screen, entry.x1, entry.y1, entry.x2, entry.y2, entry.shade)
        end
    end
    for i = 1, #arrow do
        local a = arrow[i]
        calls = calls + drawLine(screen, a[1], a[2], a[3], a[4], SHADE_WALL)
    end
    return calls
end

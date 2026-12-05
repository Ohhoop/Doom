-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Data/Content/Content"
require "SpiffBoyDoom/Games/Doom/Data/Content/Slopes"

local Content = SpiffBoyDoom.Doom.Content
local floor = math.floor

local Slopes = {}
SpiffBoyDoom.Doom.Render.Slopes = Slopes

Slopes.COLUMN = 2
Slopes.MIN_LENGTH = 4

local texture = nil
local patterns = {}
local found = { entry = nil, start = 0 }
local known = {}
local knownCount = 0
local KNOWN_LIMIT = 4096
local HASH_BASE = 131
local HASH_MODULO = 2147483629

--- Loads the atlas page of the slope masters through the art function of the console, once.
function Slopes.setArt(art)
    if texture then
        return
    end
    texture = art("slopes")
end

--- Returns the longest run the slope masters cover in one cut.
function Slopes.chunk()
    return Content.slopeChunk
end

--- Returns the rows of the edge in each column of the master of a slope of k / phases rows per column, cached.
local function patternOf(k, sign, phases, chunk)
    local key = k * sign * 100 + phases
    local rows = patterns[key]
    if rows then
        return rows
    end
    rows = {}
    for j = 0, phases + chunk - 1 do
        rows[j] = floor(sign * k * j / phases + 0.5)
    end
    patterns[key] = rows
    return rows
end

--- Returns the start column of a master pattern whose edge follows the given rows exactly, or nil: a start whose rise over the run differs is skipped before the rows are compared one by one.
local function startOf(pattern, phases, rows, first, last, rise)
    for start = 0, phases - 1 do
        local base = pattern[start]
        if pattern[start + last] - base == rise then
            local offset = base - rows[first]
            local same = true
            for i = 1, last - 1 do
                if pattern[start + i] - rows[first + i] ~= offset then
                    same = false
                    break
                end
            end
            if same then
                return start
            end
        end
    end
    return nil
end

--- Searches the master of the given kind whose edge makes exactly the staircase of count rows from first in the list, trying the slopes nearest the rise of the rows first; returns it and its start column, or nil when no master does.
local function search(kind, rows, first, count, last, rise)
    local sign = 1
    if rise < 0 then
        sign = -1
    end
    local size = rise * sign
    local families = Content.slopeFamilies
    for f = 1, #families do
        local family = families[f]
        if count <= family.chunk then
            local phases = family.phases
            local estimate = floor(size / last * phases + 0.5)
            local reach = floor(phases / last) + 1
            for step = 0, 2 * reach do
                local k = estimate + floor((step + 1) / 2)
                if step - floor(step / 2) * 2 == 1 then
                    k = estimate - floor((step + 1) / 2)
                end
                if k >= family.first and k <= family.last then
                    local pattern = patternOf(k, sign, phases, family.chunk)
                    local start = startOf(pattern, phases, rows, first, last, rise)
                    if start then
                        return Content.slopes[kind .. sign .. "_" .. phases .. "_" .. k], start, pattern
                    end
                end
            end
        end
    end
    return nil
end

--- Returns true when a remembered staircase has the steps of the rows from first.
local function sameSteps(entry, rows, first, count)
    if entry.count ~= count then
        return false
    end
    local steps = entry.steps
    local base = rows[first]
    for i = 1, count - 1 do
        if rows[first + i] - base ~= steps[i] then
            return false
        end
    end
    return true
end

--- Finds the master of the given kind whose edge makes exactly the staircase of count rows from first in the list; returns it and its start column, or nil when no master does. Staircases already searched are remembered by their steps, a bounded number of them.
function Slopes.find(kind, rows, first, count)
    if count < Slopes.MIN_LENGTH then
        return nil
    end
    local last = count - 1
    local base = rows[first]
    local rise = rows[first + last] - base
    if rise == 0 then
        return nil
    end
    local hash = count
    for i = 1, last do
        hash = (hash * HASH_BASE + rows[first + i] - base + 512) % HASH_MODULO
    end
    local bucket = known[kind]
    if not bucket then
        bucket = {}
        known[kind] = bucket
    end
    local entry = bucket[hash]
    if not entry or not sameSteps(entry, rows, first, count) then
        if knownCount >= KNOWN_LIMIT then
            known = { [kind] = {} }
            bucket = known[kind]
            knownCount = 0
        end
        local master, start, pattern = search(kind, rows, first, count, last, rise)
        local steps = {}
        for i = 1, last do
            steps[i] = rows[first + i] - base
        end
        entry = { count = count, steps = steps, matched = start ~= nil, master = master, start = start, pattern = pattern }
        bucket[hash] = entry
        knownCount = knownCount + 1
    end
    if not entry.matched then
        return nil
    end
    found.entry = entry.master
    found.start = entry.start
    found.pattern = entry.pattern
    return found
end

--- Returns the cut of the master a find returned: the atlas region whose rows from top to bottom excluded on the screen sit under the columns from first, the screen row of the first column being given.
function Slopes.cut(match, firstRow, top, bottom, count)
    local entry = match.entry
    local rowInMaster = top - firstRow + match.pattern[match.start] + entry.offset
    return entry.sx + match.start * Slopes.COLUMN, entry.sy + rowInMaster, count * Slopes.COLUMN, bottom - top
end

--- Returns the atlas page of the masters.
function Slopes.texture()
    return texture
end

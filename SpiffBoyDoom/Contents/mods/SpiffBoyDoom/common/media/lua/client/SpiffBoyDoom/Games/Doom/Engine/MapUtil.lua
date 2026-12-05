-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"

local P = SpiffBoyDoom.Doom.P
local floor = math.floor

P.BOXTOP = 1
P.BOXBOTTOM = 2
P.BOXLEFT = 3
P.BOXRIGHT = 4
P.ST_HORIZONTAL = 0
P.ST_VERTICAL = 1
P.ST_POSITIVE = 2
P.ST_NEGATIVE = 3
P.ML_BLOCKING = 1
P.ML_BLOCKMONSTERS = 2
P.ML_TWOSIDED = 4
P.ML_DONTPEGTOP = 8
P.ML_DONTPEGBOTTOM = 16
P.ML_SECRET = 32
P.ML_SOUNDBLOCK = 64
P.ML_DONTDRAW = 128
P.ML_MAPPED = 256
P.NF_SUBSECTOR = 32768
P.PT_ADDLINES = 1
P.PT_ADDTHINGS = 2
P.PT_EARLYOUT = 4
P.SKYFLATNAME = "F_SKY1"

P.opentop = 0
P.openbottom = 0
P.openrange = 0
P.lowfloor = 0
P.trace = { x = 0, y = 0, dx = 0, dy = 0 }

local lineValid = {}
local lineValidMap = nil
local blockLinks = {}
local sectorLinks = {}
local linkedLevel = nil
local intercepts = {}
local interceptCount = 0
local earlyout = false
local iteratorPool = {}
local iteratorDepth = 0

--- Returns true when the given power of two bit is set in a non negative whole number.
function P.flagOn(value, bit)
    return (floor(value / bit) % 2 == 1)
end

--- Returns the whole number with the given power of two bit set.
function P.flagSet(value, bit)
    if (floor(value / bit) % 2 == 1) then
        return value
    end
    return value + bit
end

--- Returns the whole number with the given power of two bit cleared.
function P.flagClear(value, bit)
    if (floor(value / bit) % 2 == 1) then
        return value - bit
    end
    return value
end

--- Returns the bitwise and of two non negative whole numbers.
function P.band(a, b)
    local result, bit = 0, 1
    while a > 0 and b > 0 do
        if a % 2 == 1 and b % 2 == 1 then
            result = result + bit
        end
        a = floor(a / 2)
        b = floor(b / 2)
        bit = bit * 2
    end
    return result
end

--- Returns the dynamic sector a mobj stands in.
function P.mobjSector(mo)
    return P.level.sectors[P.map.subsectors[mo.subsector].sector]
end

--- Returns the dynamic front sector of a static line.
function P.lineFront(line)
    return P.level.sectors[line.frontsector]
end

--- Returns the dynamic back sector of a static line, or nil for a one sided line.
function P.lineBack(line)
    if line.backsector == nil then
        return nil
    end
    return P.level.sectors[line.backsector]
end

--- Returns true when the static line was already met in the current validcount pass, and marks it.
function P.lineSeen(line)
    if lineValidMap ~= P.map then
        lineValid = {}
        lineValidMap = P.map
    end
    local count = P.level.validcount
    if lineValid[line.index] == count then
        return true
    end
    lineValid[line.index] = count
    return false
end

--- Returns the side (0 front, 1 back) of a point relative to a static line.
function P.P_PointOnLineSide(x, y, line)
    local v1 = line.v1
    if line.dx == 0 then
        if x <= v1.x then
            if line.dy > 0 then return 1 end
            return 0
        end
        if line.dy < 0 then return 1 end
        return 0
    end
    if line.dy == 0 then
        if y <= v1.y then
            if line.dx < 0 then return 1 end
            return 0
        end
        if line.dx > 0 then return 1 end
        return 0
    end
    local left = line.dy * (x - v1.x)
    local right = (y - v1.y) * line.dx
    if right < left then
        return 0
    end
    return 1
end

--- Returns the side of a box (indexes P.BOXTOP..P.BOXRIGHT) relative to a line: 0, 1, or -1 when it crosses.
function P.P_BoxOnLineSide(box, ld)
    local p1, p2
    local slope = ld.slopetype
    if slope == P.ST_HORIZONTAL then
        p1 = (box[P.BOXTOP] > ld.v1.y) and 1 or 0
        p2 = (box[P.BOXBOTTOM] > ld.v1.y) and 1 or 0
        if ld.dx < 0 then
            p1 = 1 - p1
            p2 = 1 - p2
        end
    elseif slope == P.ST_VERTICAL then
        p1 = (box[P.BOXRIGHT] < ld.v1.x) and 1 or 0
        p2 = (box[P.BOXLEFT] < ld.v1.x) and 1 or 0
        if ld.dy < 0 then
            p1 = 1 - p1
            p2 = 1 - p2
        end
    elseif slope == P.ST_POSITIVE then
        p1 = P.P_PointOnLineSide(box[P.BOXLEFT], box[P.BOXTOP], ld)
        p2 = P.P_PointOnLineSide(box[P.BOXRIGHT], box[P.BOXBOTTOM], ld)
    else
        p1 = P.P_PointOnLineSide(box[P.BOXRIGHT], box[P.BOXTOP], ld)
        p2 = P.P_PointOnLineSide(box[P.BOXLEFT], box[P.BOXBOTTOM], ld)
    end
    if p1 == p2 then
        return p1
    end
    return -1
end

--- Returns the side (0 front, 1 back) of a point relative to a divline {x, y, dx, dy}.
function P.P_PointOnDivlineSide(x, y, line)
    if line.dx == 0 then
        if x <= line.x then
            if line.dy > 0 then return 1 end
            return 0
        end
        if line.dy < 0 then return 1 end
        return 0
    end
    if line.dy == 0 then
        if y <= line.y then
            if line.dx < 0 then return 1 end
            return 0
        end
        if line.dx > 0 then return 1 end
        return 0
    end
    local left = line.dy * (x - line.x)
    local right = (y - line.y) * line.dx
    if right < left then
        return 0
    end
    return 1
end

--- Fills a divline from a static line.
function P.P_MakeDivline(li, dl)
    dl.x = li.v1.x
    dl.y = li.v1.y
    dl.dx = li.dx
    dl.dy = li.dy
end

--- Returns the fractional distance along v2 at which v1 crosses it, 0 when parallel.
function P.P_InterceptVector(v2, v1)
    local den = v1.dy * v2.dx - v1.dx * v2.dy
    if den == 0 then
        return 0
    end
    local num = (v1.x - v2.x) * v1.dy + (v2.y - v1.y) * v1.dx
    return num / den
end

--- Sets P.opentop, P.openbottom, P.openrange and P.lowfloor for the opening of a static line.
function P.P_LineOpening(linedef)
    if linedef.sidenum[2] == -1 then
        P.openrange = 0
        return
    end
    local sectors = P.level.sectors
    local front = sectors[linedef.frontsector]
    local back = sectors[linedef.backsector]
    if front.ceilingheight < back.ceilingheight then
        P.opentop = front.ceilingheight
    else
        P.opentop = back.ceilingheight
    end
    if front.floorheight > back.floorheight then
        P.openbottom = front.floorheight
        P.lowfloor = back.floorheight
    else
        P.openbottom = back.floorheight
        P.lowfloor = front.floorheight
    end
    P.openrange = P.opentop - P.openbottom
end

--- Returns the 0-based block index of a map position, or nil outside the blockmap.
local function blockOf(x, y)
    local bm = P.map.blockmap
    local bx = floor((x - bm.orgx) / 128)
    local by = floor((y - bm.orgy) / 128)
    if bx >= 0 and bx < bm.width and by >= 0 and by < bm.height then
        return by * bm.width + bx
    end
    return nil
end

--- Inserts a mobj in a link list, keeping the list ordered by mobj id.
local function insertById(list, thing)
    local i = #list
    local id = thing.id
    while i > 0 and list[i].id > id do
        list[i + 1] = list[i]
        i = i - 1
    end
    list[i + 1] = thing
end

--- Adds a mobj to the block and sector link lists, ordered by mobj id, without touching its subsector.
local function link(thing)
    local subsector = P.map.subsectors[thing.subsector]
    if not (floor(thing.flags / P.MF_NOSECTOR) % 2 == 1) then
        local list = sectorLinks[subsector.sector]
        if not list then
            list = {}
            sectorLinks[subsector.sector] = list
        end
        insertById(list, thing)
    end
    if not (floor(thing.flags / P.MF_NOBLOCKMAP) % 2 == 1) then
        local block = blockOf(thing.x, thing.y)
        if block then
            local list = blockLinks[block]
            if not list then
                list = {}
                blockLinks[block] = list
            end
            insertById(list, thing)
        end
    end
end

--- Removes a value from a list, keeping the order of the others.
local function removeFrom(list, value)
    if not list then
        return
    end
    for i = #list, 1, -1 do
        if list[i] == value then
            table.remove(list, i)
            return
        end
    end
end

--- Rebuilds the block and sector link lists of the current level from its mobjs, in list order.
function P.P_RebuildLinks()
    blockLinks = {}
    sectorLinks = {}
    linkedLevel = P.level
    local mobjs = P.level.mobjs
    for i = 1, #mobjs do
        local mo = mobjs[i]
        if not mo.removed and mo.subsector then
            link(mo)
        end
    end
end

--- Rebuilds the links when they belong to another level.
function P.P_EnsureLinks()
    if linkedLevel ~= P.level then
        P.P_RebuildLinks()
    end
end

local ensureLinks = P.P_EnsureLinks

--- Returns the list of mobjs linked in a sector, by sector index; the list must not be changed.
function P.P_SectorThings(sectorIndex)
    ensureLinks()
    return sectorLinks[sectorIndex] or {}
end

--- Takes a mobj out of the block and sector links before it moves.
function P.P_UnsetThingPosition(thing)
    ensureLinks()
    if not (floor(thing.flags / P.MF_NOSECTOR) % 2 == 1) and thing.subsector then
        removeFrom(sectorLinks[P.map.subsectors[thing.subsector].sector], thing)
    end
    if not (floor(thing.flags / P.MF_NOBLOCKMAP) % 2 == 1) then
        local block = blockOf(thing.x, thing.y)
        if block then
            removeFrom(blockLinks[block], thing)
        end
    end
end

--- Sets the subsector of a mobj from its position and links it in its sector and block.
function P.P_SetThingPosition(thing)
    ensureLinks()
    thing.subsector = P.R_PointInSubsector(thing.x, thing.y).index
    link(thing)
end

--- Calls func(line) for every static line of a block not yet met in this validcount pass; false when func stops.
function P.P_BlockLinesIterator(x, y, func)
    local bm = P.map.blockmap
    if x < 0 or y < 0 or x >= bm.width or y >= bm.height then
        return true
    end
    local list = bm.lines[y * bm.width + x]
    local lines = P.map.lines
    for i = 1, #list do
        local ld = lines[list[i]]
        if not P.lineSeen(ld) then
            if not func(ld) then
                return false
            end
        end
    end
    return true
end

--- Calls func(mobj) for every mobj linked in a block, newest first; false when func stops.
function P.P_BlockThingsIterator(x, y, func)
    local bm = P.map.blockmap
    if x < 0 or y < 0 or x >= bm.width or y >= bm.height then
        return true
    end
    ensureLinks()
    local list = blockLinks[y * bm.width + x]
    if not list or #list == 0 then
        return true
    end
    iteratorDepth = iteratorDepth + 1
    local copy = iteratorPool[iteratorDepth]
    if not copy then
        copy = {}
        iteratorPool[iteratorDepth] = copy
    end
    local count = #list
    for i = 1, count do
        copy[i] = list[count + 1 - i]
    end
    for i = count + 1, #copy do
        copy[i] = nil
    end
    local result = true
    for i = 1, count do
        local mo = copy[i]
        if not mo.removed then
            if not func(mo) then
                result = false
                break
            end
        end
    end
    for i = 1, count do
        copy[i] = nil
    end
    iteratorDepth = iteratorDepth - 1
    return result
end

--- Adds an intercept to the list of the current traversal.
local function addIntercept(frac, line, thing)
    interceptCount = interceptCount + 1
    local entry = intercepts[interceptCount]
    if not entry then
        entry = {}
        intercepts[interceptCount] = entry
    end
    entry.frac = frac
    entry.isaline = line ~= nil
    entry.line = line
    entry.thing = thing
end

local dlScratch = { x = 0, y = 0, dx = 0, dy = 0 }

--- Adds the intercept of a static line crossed by the trace; false stops the traversal when early out applies.
function P.PIT_AddLineIntercepts(ld)
    local trace = P.trace
    local s1, s2
    if trace.dx > 16 or trace.dy > 16 or trace.dx < -16 or trace.dy < -16 then
        s1 = P.P_PointOnDivlineSide(ld.v1.x, ld.v1.y, trace)
        s2 = P.P_PointOnDivlineSide(ld.v2.x, ld.v2.y, trace)
    else
        s1 = P.P_PointOnLineSide(trace.x, trace.y, ld)
        s2 = P.P_PointOnLineSide(trace.x + trace.dx, trace.y + trace.dy, ld)
    end
    if s1 == s2 then
        return true
    end
    P.P_MakeDivline(ld, dlScratch)
    local frac = P.P_InterceptVector(trace, dlScratch)
    if frac < 0 then
        return true
    end
    if earlyout and frac < 1 and ld.backsector == nil then
        return false
    end
    addIntercept(frac, ld, nil)
    return true
end

--- Adds the intercept of a mobj crossed by the trace, along its cross section diagonal.
function P.PIT_AddThingIntercepts(thing)
    local trace = P.trace
    local tracepositive = ((trace.dx < 0) == (trace.dy < 0)) and trace.dx ~= trace.dy
    local x1, y1, x2, y2
    if tracepositive then
        x1 = thing.x - thing.radius
        y1 = thing.y + thing.radius
        x2 = thing.x + thing.radius
        y2 = thing.y - thing.radius
    else
        x1 = thing.x - thing.radius
        y1 = thing.y - thing.radius
        x2 = thing.x + thing.radius
        y2 = thing.y + thing.radius
    end
    local s1 = P.P_PointOnDivlineSide(x1, y1, trace)
    local s2 = P.P_PointOnDivlineSide(x2, y2, trace)
    if s1 == s2 then
        return true
    end
    dlScratch.x = x1
    dlScratch.y = y1
    dlScratch.dx = x2 - x1
    dlScratch.dy = y2 - y1
    local frac = P.P_InterceptVector(trace, dlScratch)
    if frac < 0 then
        return true
    end
    addIntercept(frac, nil, thing)
    return true
end

--- Calls func(intercept) for the intercepts in order of distance up to maxfrac; false when func stops.
function P.P_TraverseIntercepts(func, maxfrac)
    local count = interceptCount
    local list = {}
    for i = 1, count do
        local entry = intercepts[i]
        list[i] = { frac = entry.frac, isaline = entry.isaline, line = entry.line, thing = entry.thing }
    end
    for _ = 1, count do
        local dist = math.huge
        local chosen = nil
        for i = 1, count do
            if list[i].frac < dist then
                dist = list[i].frac
                chosen = list[i]
            end
        end
        if dist > maxfrac then
            return true
        end
        if not func(chosen) then
            return false
        end
        chosen.frac = math.huge
    end
    return true
end

--- Returns the position of a value inside its 128 unit block, from 0 to 1.
local function blockFraction(value)
    local blocks = value / 128
    return blocks - floor(blocks)
end

--- Traces a line from (x1, y1) to (x2, y2) through the blockmap, collecting lines and things by flags, then calls trav on each intercept in order; false when stopped early.
function P.P_PathTraverse(x1, y1, x2, y2, flags, trav)
    local bm = P.map.blockmap
    earlyout = (floor(flags / P.PT_EARLYOUT) % 2 == 1)
    P.level.validcount = P.level.validcount + 1
    interceptCount = 0
    local rx = (x1 - bm.orgx) - floor((x1 - bm.orgx) / 128) * 128
    if rx == 0 then
        x1 = x1 + 1
    end
    local ry = (y1 - bm.orgy) - floor((y1 - bm.orgy) / 128) * 128
    if ry == 0 then
        y1 = y1 + 1
    end
    local trace = P.trace
    trace.x = x1
    trace.y = y1
    trace.dx = x2 - x1
    trace.dy = y2 - y1
    x1 = x1 - bm.orgx
    y1 = y1 - bm.orgy
    local xt1 = floor(x1 / 128)
    local yt1 = floor(y1 / 128)
    x2 = x2 - bm.orgx
    y2 = y2 - bm.orgy
    local xt2 = floor(x2 / 128)
    local yt2 = floor(y2 / 128)
    local mapxstep, mapystep, partial, xstep, ystep
    if xt2 > xt1 then
        mapxstep = 1
        partial = 1 - blockFraction(x1)
        ystep = (y2 - y1) / math.abs(x2 - x1)
    elseif xt2 < xt1 then
        mapxstep = -1
        partial = blockFraction(x1)
        ystep = (y2 - y1) / math.abs(x2 - x1)
    else
        mapxstep = 0
        partial = 1
        ystep = 256
    end
    local yintercept = y1 / 128 + partial * ystep
    if yt2 > yt1 then
        mapystep = 1
        partial = 1 - blockFraction(y1)
        xstep = (x2 - x1) / math.abs(y2 - y1)
    elseif yt2 < yt1 then
        mapystep = -1
        partial = blockFraction(y1)
        xstep = (x2 - x1) / math.abs(y2 - y1)
    else
        mapystep = 0
        partial = 1
        xstep = 256
    end
    local xintercept = x1 / 128 + partial * xstep
    local mapx, mapy = xt1, yt1
    local addLines = (floor(flags / P.PT_ADDLINES) % 2 == 1)
    local addThings = (floor(flags / P.PT_ADDTHINGS) % 2 == 1)
    for _ = 1, 64 do
        if addLines then
            if not P.P_BlockLinesIterator(mapx, mapy, P.PIT_AddLineIntercepts) then
                return false
            end
        end
        if addThings then
            if not P.P_BlockThingsIterator(mapx, mapy, P.PIT_AddThingIntercepts) then
                return false
            end
        end
        if mapx == xt2 and mapy == yt2 then
            break
        end
        if floor(yintercept) == mapy then
            yintercept = yintercept + ystep
            mapx = mapx + mapxstep
        elseif floor(xintercept) == mapx then
            xintercept = xintercept + xstep
            mapy = mapy + mapystep
        end
    end
    return P.P_TraverseIntercepts(trav, 1)
end

--- Returns the side (0 front, 1 back) of a point relative to a static BSP node.
function P.R_PointOnSide(x, y, node)
    if node.dx == 0 then
        if x <= node.x then
            if node.dy > 0 then return 1 end
            return 0
        end
        if node.dy < 0 then return 1 end
        return 0
    end
    if node.dy == 0 then
        if y <= node.y then
            if node.dx < 0 then return 1 end
            return 0
        end
        if node.dx > 0 then return 1 end
        return 0
    end
    local left = node.dy * (x - node.x)
    local right = (y - node.y) * node.dx
    if right < left then
        return 0
    end
    return 1
end

--- Returns the static subsector table that holds a map position.
function P.R_PointInSubsector(x, y)
    local map = P.map
    local nodes = map.nodes
    if #nodes == 0 then
        return map.subsectors[1]
    end
    local nodenum = #nodes - 1
    while nodenum < 32768 do
        local node = nodes[nodenum + 1]
        local side = P.R_PointOnSide(x, y, node)
        nodenum = node.children[side + 1]
    end
    return map.subsectors[nodenum - 32768 + 1]
end

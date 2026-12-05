-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"
require "SpiffBoyDoom/Games/Doom/Data/Content/Content"
require "SpiffBoyDoom/Games/Doom/Data/Pack"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M1"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M2"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M3"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M4"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M5"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M6"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M7"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M8"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE1M9"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M1"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M2"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M3"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M4"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M5"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M6"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M7"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M8"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE2M9"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M1"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M2"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M3"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M4"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M5"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M6"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M7"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M8"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE3M9"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M1"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M2"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M3"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M4"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M5"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M6"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M7"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M8"
require "SpiffBoyDoom/Games/Doom/Data/Content/MapE4M9"

local Content = SpiffBoyDoom.Doom.Content
local Pack = SpiffBoyDoom.Doom.Pack
local P = SpiffBoyDoom.Doom.P
local floor = math.floor
local CORNER_SINE = math.sin(math.rad(25))

local Maps = {}
SpiffBoyDoom.Doom.Maps = Maps

local cache = {}

local RECORD_WIDTH = { THINGS = 5, LINEDEFS = 7, SIDEDEFS = 6, VERTEXES = 2, SEGS = 6, SSECTORS = 2, NODES = 14, SECTORS = 7, BLOCKMAP = 1 }

--- Returns the fields of a lump of a map of the content, record after record.
local function fields(lumps, kind)
    return Pack.records(lumps[kind], RECORD_WIDTH[kind])
end

--- Returns the vertexes of a VERTEXES lump.
local function loadVertexes(w)
    local list = {}
    for i = 1, floor(#w / 2) do
        local at = (i - 1) * 2
        list[i] = { index = i, x = w[at + 1], y = w[at + 2] }
    end
    return list
end

--- Returns the static sectors of a SECTORS lump, their flats named by their places from zero in the given list of names.
local function loadSectors(w, names)
    local list = {}
    for i = 1, floor(#w / 7) do
        local at = (i - 1) * 7
        list[i] = {
            index = i,
            floorheight = w[at + 1],
            ceilingheight = w[at + 2],
            floorpic = tostring(names[w[at + 3] + 1]),
            ceilingpic = tostring(names[w[at + 4] + 1]),
            lightlevel = w[at + 5],
            special = w[at + 6],
            tag = w[at + 7],
            lines = {},
        }
    end
    return list
end

--- Returns the sides of a SIDEDEFS lump, their textures named by their places from zero in the given list of names, their sector as a 1-based index.
local function loadSides(w, names)
    local list = {}
    for i = 1, floor(#w / 6) do
        local at = (i - 1) * 6
        list[i] = {
            index = i,
            textureoffset = w[at + 1],
            rowoffset = w[at + 2],
            toptexture = tostring(names[w[at + 3] + 1]),
            bottomtexture = tostring(names[w[at + 4] + 1]),
            midtexture = tostring(names[w[at + 5] + 1]),
            sector = w[at + 6] + 1,
        }
    end
    return list
end

--- Returns the lines of a LINEDEFS lump with their slope type, bounding box and sectors.
local function loadLines(w, vertexes, sides)
    local list = {}
    for i = 1, floor(#w / 7) do
        local at = (i - 1) * 7
        local v1 = vertexes[w[at + 1] + 1]
        local v2 = vertexes[w[at + 2] + 1]
        local front = w[at + 6]
        local back = w[at + 7]
        local line = {
            index = i,
            v1 = v1,
            v2 = v2,
            dx = v2.x - v1.x,
            dy = v2.y - v1.y,
            flags = w[at + 3],
            special = w[at + 4],
            tag = w[at + 5],
            sidenum = { front == -1 and -1 or front + 1, back == -1 and -1 or back + 1 },
            bbox = {},
        }
        if line.dx == 0 then
            line.slopetype = P.ST_VERTICAL
        elseif line.dy == 0 then
            line.slopetype = P.ST_HORIZONTAL
        elseif line.dy / line.dx > 0 then
            line.slopetype = P.ST_POSITIVE
        else
            line.slopetype = P.ST_NEGATIVE
        end
        line.bbox[P.BOXLEFT] = math.min(v1.x, v2.x)
        line.bbox[P.BOXRIGHT] = math.max(v1.x, v2.x)
        line.bbox[P.BOXBOTTOM] = math.min(v1.y, v2.y)
        line.bbox[P.BOXTOP] = math.max(v1.y, v2.y)
        if line.sidenum[1] ~= -1 then
            line.frontsector = sides[line.sidenum[1]].sector
        end
        if line.sidenum[2] ~= -1 then
            line.backsector = sides[line.sidenum[2]].sector
        end
        list[i] = line
    end
    return list
end

--- Returns the subsectors of a SSECTORS lump, their first seg as a 1-based index.
local function loadSubsectors(w)
    local list = {}
    for i = 1, floor(#w / 2) do
        local at = (i - 1) * 2
        list[i] = { index = i, numlines = w[at + 1], firstline = w[at + 2] + 1 }
    end
    return list
end

--- Returns the BSP nodes of a NODES lump, their children kept raw as in the WAD.
local function loadNodes(w)
    local list = {}
    for i = 1, floor(#w / 14) do
        local at = (i - 1) * 14
        local bbox = {}
        for j = 1, 2 do
            local box = {}
            for k = 1, 4 do
                box[k] = w[at + 4 + (j - 1) * 4 + k]
            end
            bbox[j] = box
        end
        list[i] = {
            index = i,
            x = w[at + 1],
            y = w[at + 2],
            dx = w[at + 3],
            dy = w[at + 4],
            bbox = bbox,
            children = { w[at + 13], w[at + 14] },
        }
    end
    return list
end

--- Returns the segs of a SEGS lump with their line, side and sectors.
local function loadSegs(w, vertexes, lines, sides)
    local list = {}
    for i = 1, floor(#w / 6) do
        local at = (i - 1) * 6
        local line = lines[w[at + 4] + 1]
        local side = w[at + 5]
        local sidedef = line.sidenum[side + 1]
        local seg = {
            index = i,
            v1 = vertexes[w[at + 1] + 1],
            v2 = vertexes[w[at + 2] + 1],
            angle = P.angWrap(w[at + 3] * 65536),
            linedef = line,
            side = side,
            offset = w[at + 6],
            sidedef = sidedef,
            frontsector = sides[sidedef].sector,
        }
        if P.flagOn(line.flags, P.ML_TWOSIDED) then
            seg.backsector = sides[line.sidenum[2 - side]].sector
        end
        list[i] = seg
    end
    return list
end

--- Returns the things of a THINGS lump.
local function loadThings(w)
    local list = {}
    for i = 1, floor(#w / 5) do
        local at = (i - 1) * 5
        list[i] = {
            x = w[at + 1],
            y = w[at + 2],
            angle = w[at + 3],
            type = w[at + 4],
            options = w[at + 5],
        }
    end
    return list
end

--- Returns the blockmap of a BLOCKMAP lump: origin, size and the 1-based line indexes of each 0-based block.
local function loadBlockmap(w)
    local count = #w
    local shorts = {}
    for i = 0, count - 1 do
        shorts[i] = w[i + 1]
    end
    local blockmap = { orgx = shorts[0], orgy = shorts[1], width = shorts[2], height = shorts[3], lines = {} }
    for block = 0, blockmap.width * blockmap.height - 1 do
        local offset = shorts[4 + block]
        if offset < 0 then
            offset = offset + 65536
        end
        local list = {}
        local at = offset
        while at < count and shorts[at] ~= -1 do
            local value = shorts[at]
            if value < 0 then
                value = value + 65536
            end
            list[#list + 1] = value + 1
            at = at + 1
        end
        blockmap.lines[block] = list
    end
    return blockmap
end

--- Returns true when a line meets no other line going on nearly straight at the given end, within 25 degrees, so the end is a real corner of the walls.
local function isCorner(line, vertex, linesAt)
    local others = linesAt[vertex]
    for i = 1, #others do
        local other = others[i]
        if other ~= line then
            local cross = line.dx * other.dy - line.dy * other.dx
            local lengths = math.sqrt((line.dx * line.dx + line.dy * line.dy) * (other.dx * other.dx + other.dy * other.dy))
            if math.abs(cross) <= lengths * CORNER_SINE then
                return false
            end
        end
    end
    return true
end

--- Marks on each seg whether its left and right ends are corners of the walls: an end of its line that no other line continues straight.
local function markCorners(map)
    local linesAt = {}
    for i = 1, #map.lines do
        local line = map.lines[i]
        linesAt[line.v1] = linesAt[line.v1] or {}
        linesAt[line.v2] = linesAt[line.v2] or {}
        table.insert(linesAt[line.v1], line)
        table.insert(linesAt[line.v2], line)
    end
    for i = 1, #map.segs do
        local seg = map.segs[i]
        local line = seg.linedef
        seg.cornerLeft = (seg.v1 == line.v1 or seg.v1 == line.v2) and isCorner(line, seg.v1, linesAt)
        seg.cornerRight = (seg.v2 == line.v1 or seg.v2 == line.v2) and isCorner(line, seg.v2, linesAt)
    end
end

local DOOR_MANUAL = { [1] = true, [26] = true, [27] = true, [28] = true, [31] = true, [32] = true, [33] = true, [34] = true, [117] = true, [118] = true }
local DOOR_REMOTE = {
    [2] = true, [3] = true, [4] = true, [16] = true, [29] = true, [42] = true, [46] = true, [50] = true, [61] = true, [63] = true,
    [75] = true, [76] = true, [86] = true, [90] = true, [99] = true, [103] = true, [105] = true, [106] = true, [107] = true, [108] = true,
    [109] = true, [110] = true, [111] = true, [112] = true, [113] = true, [114] = true, [115] = true, [116] = true,
    [133] = true, [134] = true, [135] = true, [136] = true, [137] = true,
}
local LIFT = { [10] = true, [21] = true, [62] = true, [88] = true, [120] = true, [121] = true, [122] = true, [123] = true }

--- Returns true when a texture name is one of the switch textures, on or off.
local function isSwitch(name)
    local prefix = string.sub(name, 1, 3)
    return prefix == "SW1" or prefix == "SW2"
end

--- Marks on each seg what its upper, middle and lower pieces show to the player: "door" for the face of a door sector, "lift" for the side of a lift sector, "switch" for a switch of a line with a special, nil for a plain wall.
local function markRoles(map)
    local doors, lifts = {}, {}
    local byTag = {}
    for i = 1, #map.sectors do
        local tag = map.sectors[i].tag
        if tag ~= 0 then
            byTag[tag] = byTag[tag] or {}
            table.insert(byTag[tag], i)
        end
    end
    for i = 1, #map.lines do
        local line = map.lines[i]
        local special = line.special
        if DOOR_MANUAL[special] and line.backsector then
            doors[line.backsector] = true
        end
        local tagged = byTag[line.tag]
        if tagged and (DOOR_REMOTE[special] or LIFT[special]) then
            for k = 1, #tagged do
                if LIFT[special] then
                    lifts[tagged[k]] = true
                else
                    doors[tagged[k]] = true
                end
            end
        end
    end
    for i = 1, #map.segs do
        local seg = map.segs[i]
        local side = map.sides[seg.sidedef]
        local hasSpecial = seg.linedef.special ~= 0
        seg.roleUpper = nil
        seg.roleMid = nil
        seg.roleLower = nil
        if seg.backsector and doors[seg.backsector] then
            seg.roleUpper = "door"
        end
        if seg.backsector and lifts[seg.backsector] then
            seg.roleLower = "lift"
        end
        if hasSpecial then
            if isSwitch(side.toptexture) then
                seg.roleUpper = "switch"
            end
            if isSwitch(side.midtexture) then
                seg.roleMid = "switch"
            end
            if isSwitch(side.bottomtexture) then
                seg.roleLower = "switch"
            end
        end
    end
end

--- Links subsectors and sectors to their lines and computes the bounding blocks and sound origins of the sectors.
local function groupLines(map)
    for i = 1, #map.subsectors do
        local ss = map.subsectors[i]
        local seg = map.segs[ss.firstline]
        ss.sector = map.sides[seg.sidedef].sector
    end
    local bm = map.blockmap
    for i = 1, #map.sectors do
        local sector = map.sectors[i]
        local top, bottom, left, right = -math.huge, math.huge, math.huge, -math.huge
        for j = 1, #map.lines do
            local li = map.lines[j]
            if li.frontsector == i or li.backsector == i then
                sector.lines[#sector.lines + 1] = li
                local v1, v2 = li.v1, li.v2
                top = math.max(top, v1.y, v2.y)
                bottom = math.min(bottom, v1.y, v2.y)
                left = math.min(left, v1.x, v2.x)
                right = math.max(right, v1.x, v2.x)
            end
        end
        sector.soundorg = { x = (right + left) / 2, y = (top + bottom) / 2 }
        local box = {}
        local block = floor((top - bm.orgy + P.MAXRADIUS) / 128)
        box[P.BOXTOP] = block >= bm.height and bm.height - 1 or block
        block = floor((bottom - bm.orgy - P.MAXRADIUS) / 128)
        box[P.BOXBOTTOM] = block < 0 and 0 or block
        block = floor((right - bm.orgx + P.MAXRADIUS) / 128)
        box[P.BOXRIGHT] = block >= bm.width and bm.width - 1 or block
        block = floor((left - bm.orgx - P.MAXRADIUS) / 128)
        box[P.BOXLEFT] = block < 0 and 0 or block
        sector.blockbox = box
    end
end

--- Builds the static map of the given name from the content.
local function build(name)
    local lumps = Content.maps[name]
    if not lumps then
        error("SpiffBoyDoom: the content has no map " .. name)
    end
    local map = { name = name }
    map.vertexes = loadVertexes(fields(lumps, "VERTEXES"))
    map.sectors = loadSectors(fields(lumps, "SECTORS"), Pack.words(lumps.SECTOR_NAMES))
    map.sides = loadSides(fields(lumps, "SIDEDEFS"), Pack.words(lumps.SIDE_NAMES))
    map.lines = loadLines(fields(lumps, "LINEDEFS"), map.vertexes, map.sides)
    map.subsectors = loadSubsectors(fields(lumps, "SSECTORS"))
    map.nodes = loadNodes(fields(lumps, "NODES"))
    map.segs = loadSegs(fields(lumps, "SEGS"), map.vertexes, map.lines, map.sides)
    map.blockmap = loadBlockmap(fields(lumps, "BLOCKMAP"))
    map.reject = Pack.expand(lumps.REJECT)
    map.things = loadThings(fields(lumps, "THINGS"))
    map.numsectors = #map.sectors
    groupLines(map)
    markCorners(map)
    markRoles(map)
    return map
end

--- Returns the static map of the given lump name, such as "E1M1", built from the content the first time; building another map lets go of the one kept before, so only the map being played stays in memory.
function Maps.get(name)
    local map = cache[name]
    if not map then
        map = build(name)
        cache = { [name] = map }
    end
    return map
end

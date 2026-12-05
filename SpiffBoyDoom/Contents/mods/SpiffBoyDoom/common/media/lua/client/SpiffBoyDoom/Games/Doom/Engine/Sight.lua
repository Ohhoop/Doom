-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"

local P = SpiffBoyDoom.Doom.P
local floor = math.floor

local sightzstart = 0
local topslope = 0
local bottomslope = 0
local strace = { x = 0, y = 0, dx = 0, dy = 0 }
local divl = { x = 0, y = 0, dx = 0, dy = 0 }
local t2x = 0
local t2y = 0

--- Returns the side of a point relative to a divline: 0 front, 1 back, 2 on the line, with the integer parts C compares.
function P.P_DivlineSide(x, y, node)
    if node.dx == 0 then
        if x == node.x then
            return 2
        end
        if x <= node.x then
            if node.dy > 0 then return 1 end
            return 0
        end
        if node.dy < 0 then return 1 end
        return 0
    end
    if node.dy == 0 then
        if x == node.y then
            return 2
        end
        if y <= node.y then
            if node.dx < 0 then return 1 end
            return 0
        end
        if node.dx > 0 then return 1 end
        return 0
    end
    local left = floor(node.dy) * floor(x - node.x)
    local right = floor(y - node.y) * floor(node.dx)
    if right < left then
        return 0
    end
    if left == right then
        return 2
    end
    return 1
end

--- Returns the fractional distance along v2 at which v1 crosses it, 0 when parallel.
function P.P_InterceptVector2(v2, v1)
    local den = v1.dy * v2.dx - v1.dx * v2.dy
    if den == 0 then
        return 0
    end
    local num = (v1.x - v2.x) * v1.dy + (v2.y - v1.y) * v1.dx
    return num / den
end

--- Returns false when a line of the subsector (0-based number) blocks the sight line, narrowing the slopes through openings.
function P.P_CrossSubsector(num)
    local map = P.map
    local sectors = P.level.sectors
    local sub = map.subsectors[num + 1]
    local segs = map.segs
    for s = sub.firstline, sub.firstline + sub.numlines - 1 do
        local seg = segs[s]
        local line = seg.linedef
        if not P.lineSeen(line) then
            local v1 = line.v1
            local v2 = line.v2
            local s1 = P.P_DivlineSide(v1.x, v1.y, strace)
            local s2 = P.P_DivlineSide(v2.x, v2.y, strace)
            if s1 ~= s2 then
                divl.x = v1.x
                divl.y = v1.y
                divl.dx = v2.x - v1.x
                divl.dy = v2.y - v1.y
                s1 = P.P_DivlineSide(strace.x, strace.y, divl)
                s2 = P.P_DivlineSide(t2x, t2y, divl)
                if s1 ~= s2 then
                    if not (floor(line.flags / P.ML_TWOSIDED) % 2 == 1) then
                        return false
                    end
                    local front = sectors[seg.frontsector]
                    local back = sectors[seg.backsector]
                    if not (front.floorheight == back.floorheight and front.ceilingheight == back.ceilingheight) then
                        local opentop, openbottom
                        if front.ceilingheight < back.ceilingheight then
                            opentop = front.ceilingheight
                        else
                            opentop = back.ceilingheight
                        end
                        if front.floorheight > back.floorheight then
                            openbottom = front.floorheight
                        else
                            openbottom = back.floorheight
                        end
                        if openbottom >= opentop then
                            return false
                        end
                        local frac = P.P_InterceptVector2(strace, divl)
                        if front.floorheight ~= back.floorheight then
                            local slope = (openbottom - sightzstart) / frac
                            if slope > bottomslope then
                                bottomslope = slope
                            end
                        end
                        if front.ceilingheight ~= back.ceilingheight then
                            local slope = (opentop - sightzstart) / frac
                            if slope < topslope then
                                topslope = slope
                            end
                        end
                        if topslope <= bottomslope then
                            return false
                        end
                    end
                end
            end
        end
    end
    return true
end

--- Returns false when the sight line is blocked inside the BSP subtree of the given raw node number.
function P.P_CrossBSPNode(bspnum)
    if bspnum >= 32768 then
        return P.P_CrossSubsector(bspnum - 32768)
    end
    local bsp = P.map.nodes[bspnum + 1]
    local side = P.P_DivlineSide(strace.x, strace.y, bsp)
    if side == 2 then
        side = 0
    end
    if not P.P_CrossBSPNode(bsp.children[side + 1]) then
        return false
    end
    if side == P.P_DivlineSide(t2x, t2y, bsp) then
        return true
    end
    return P.P_CrossBSPNode(bsp.children[2 - side])
end

--- Returns true when t1 can see t2, using the reject table then a BSP sight trace.
function P.P_CheckSight(t1, t2)
    local map = P.map
    local subsectors = map.subsectors
    local s1 = subsectors[t1.subsector].sector - 1
    local s2 = subsectors[t2.subsector].sector - 1
    local pnum = s1 * map.numsectors + s2
    local bytenum = floor(pnum / 8)
    local bitnum = pnum - bytenum * 8
    local byte = map.reject[bytenum + 1]
    if byte and floor(byte / (2 ^ bitnum)) % 2 == 1 then
        return false
    end
    P.level.validcount = P.level.validcount + 1
    sightzstart = t1.z + t1.height - t1.height / 4
    topslope = (t2.z + t2.height) - sightzstart
    bottomslope = t2.z - sightzstart
    strace.x = t1.x
    strace.y = t1.y
    t2x = t2.x
    t2y = t2.y
    strace.dx = t2.x - t1.x
    strace.dy = t2.y - t1.y
    if #map.nodes == 0 then
        return P.P_CrossSubsector(0)
    end
    return P.P_CrossBSPNode(#map.nodes - 1)
end

-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"

local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local floor = math.floor
local abs = math.abs

local tmbbox = { 0, 0, 0, 0 }
local tmthing = nil
local tmflags = 0
local tmx = 0
local tmy = 0
local spechit = {}
P.numspechit = 0
P.spechit = spechit
local bestslidefrac = 0
local secondslidefrac = 0
local bestslideline = nil
local secondslideline = nil
local slidemo = nil
local tmxmove = 0
local tmymove = 0
local shootthing = nil
local shootz = 0
local la_damage = 0
local aimslope = 0
local topslope = 0
local bottomslope = 0
local usething = nil
local bombsource = nil
local bombspot = nil
local bombdamage = 0
local crushchange = false
local nofit = false

P.floatok = false
P.tmfloorz = 0
P.tmceilingz = 0
P.tmdropoffz = 0
P.ceilingline = nil
P.linetarget = nil
P.attackrange = 0

--- Returns the 0-based block coordinate of a map coordinate along an axis with the given origin.
local function blockCoord(value, origin)
    return floor((value - origin) / 128)
end

--- Sets the move box, the target spot and the floor and ceiling of the subsector at (x, y) for a check of thing.
local function startCheck(thing, x, y)
    tmthing = thing
    tmflags = thing.flags
    tmx = x
    tmy = y
    tmbbox[P.BOXTOP] = y + thing.radius
    tmbbox[P.BOXBOTTOM] = y - thing.radius
    tmbbox[P.BOXRIGHT] = x + thing.radius
    tmbbox[P.BOXLEFT] = x - thing.radius
    local newsubsec = P.R_PointInSubsector(x, y)
    local sector = P.level.sectors[newsubsec.sector]
    P.ceilingline = nil
    P.tmfloorz = sector.floorheight
    P.tmdropoffz = sector.floorheight
    P.tmceilingz = sector.ceilingheight
    P.level.validcount = P.level.validcount + 1
    P.numspechit = 0
end

--- Kills every shootable thing in the way of a teleporting player; false stops a monster.
function P.PIT_StompThing(thing)
    if not (floor(thing.flags / P.MF_SHOOTABLE) % 2 == 1) then
        return true
    end
    local blockdist = thing.radius + tmthing.radius
    if abs(thing.x - tmx) >= blockdist or abs(thing.y - tmy) >= blockdist then
        return true
    end
    if thing == tmthing then
        return true
    end
    if not tmthing.player and P.game.gamemap ~= 30 then
        return false
    end
    P.P_DamageMobj(thing, tmthing, tmthing, 10000)
    return true
end

--- Moves a thing to (x, y) at once, stomping what stands there; false when blocked.
function P.P_TeleportMove(thing, x, y)
    startCheck(thing, x, y)
    local bm = P.map.blockmap
    local xl = blockCoord(tmbbox[P.BOXLEFT] - P.MAXRADIUS, bm.orgx)
    local xh = blockCoord(tmbbox[P.BOXRIGHT] + P.MAXRADIUS, bm.orgx)
    local yl = blockCoord(tmbbox[P.BOXBOTTOM] - P.MAXRADIUS, bm.orgy)
    local yh = blockCoord(tmbbox[P.BOXTOP] + P.MAXRADIUS, bm.orgy)
    for bx = xl, xh do
        for by = yl, yh do
            if not P.P_BlockThingsIterator(bx, by, P.PIT_StompThing) then
                return false
            end
        end
    end
    P.P_UnsetThingPosition(thing)
    thing.floorz = P.tmfloorz
    thing.ceilingz = P.tmceilingz
    thing.x = x
    thing.y = y
    P.P_SetThingPosition(thing)
    return true
end

--- Narrows the opening of the move by a line touched by the move box; false when the line blocks.
function P.PIT_CheckLine(ld)
    local bbox = ld.bbox
    if tmbbox[P.BOXRIGHT] <= bbox[P.BOXLEFT] or tmbbox[P.BOXLEFT] >= bbox[P.BOXRIGHT]
        or tmbbox[P.BOXTOP] <= bbox[P.BOXBOTTOM] or tmbbox[P.BOXBOTTOM] >= bbox[P.BOXTOP] then
        return true
    end
    if P.P_BoxOnLineSide(tmbbox, ld) ~= -1 then
        return true
    end
    if ld.backsector == nil then
        return false
    end
    if not (floor(tmthing.flags / P.MF_MISSILE) % 2 == 1) then
        if (floor(ld.flags / P.ML_BLOCKING) % 2 == 1) then
            return false
        end
        if not tmthing.player and (floor(ld.flags / P.ML_BLOCKMONSTERS) % 2 == 1) then
            return false
        end
    end
    P.P_LineOpening(ld)
    if P.opentop < P.tmceilingz then
        P.tmceilingz = P.opentop
        P.ceilingline = ld
    end
    if P.openbottom > P.tmfloorz then
        P.tmfloorz = P.openbottom
    end
    if P.lowfloor < P.tmdropoffz then
        P.tmdropoffz = P.lowfloor
    end
    if P.level.lineSpecial[ld.index] ~= 0 then
        P.numspechit = P.numspechit + 1
        spechit[P.numspechit] = ld
    end
    return true
end

--- Handles a thing met by the move: skull hits, missile hits, pickups and solid blocking; false when it blocks.
function P.PIT_CheckThing(thing)
    if not (floor(thing.flags / P.MF_SOLID) % 2 == 1 or (floor(thing.flags / P.MF_SPECIAL) % 2 == 1) or (floor(thing.flags / P.MF_SHOOTABLE) % 2 == 1)) then
        return true
    end
    local blockdist = thing.radius + tmthing.radius
    if abs(thing.x - tmx) >= blockdist or abs(thing.y - tmy) >= blockdist then
        return true
    end
    if thing == tmthing then
        return true
    end
    if (floor(tmthing.flags / P.MF_SKULLFLY) % 2 == 1) then
        local damage = ((P.P_Random() % 8) + 1) * Info.mobjinfo[tmthing.type].damage
        P.P_DamageMobj(thing, tmthing, tmthing, damage)
        tmthing.flags = P.flagClear(tmthing.flags, P.MF_SKULLFLY)
        tmthing.momx = 0
        tmthing.momy = 0
        tmthing.momz = 0
        P.P_SetMobjState(tmthing, Info.mobjinfo[tmthing.type].spawnstate)
        return false
    end
    if (floor(tmthing.flags / P.MF_MISSILE) % 2 == 1) then
        if tmthing.z > thing.z + thing.height then
            return true
        end
        if tmthing.z + tmthing.height < thing.z then
            return true
        end
        local source = tmthing.target
        if source and (source.type == thing.type
            or (source.type == Info.MT_KNIGHT and thing.type == Info.MT_BRUISER)
            or (source.type == Info.MT_BRUISER and thing.type == Info.MT_KNIGHT)) then
            if thing == source then
                return true
            end
            if thing.type ~= Info.MT_PLAYER then
                return false
            end
        end
        if not (floor(thing.flags / P.MF_SHOOTABLE) % 2 == 1) then
            return not (floor(thing.flags / P.MF_SOLID) % 2 == 1)
        end
        local damage = ((P.P_Random() % 8) + 1) * Info.mobjinfo[tmthing.type].damage
        P.P_DamageMobj(thing, tmthing, tmthing.target, damage)
        return false
    end
    if (floor(thing.flags / P.MF_SPECIAL) % 2 == 1) then
        local solid = (floor(thing.flags / P.MF_SOLID) % 2 == 1)
        if (floor(tmflags / P.MF_PICKUP) % 2 == 1) then
            P.P_TouchSpecialThing(thing, tmthing)
        end
        return not solid
    end
    return not (floor(thing.flags / P.MF_SOLID) % 2 == 1)
end

--- Checks whether thing could stand at (x, y), setting P.tmfloorz, P.tmceilingz, P.tmdropoffz and P.ceilingline; false when blocked.
function P.P_CheckPosition(thing, x, y)
    startCheck(thing, x, y)
    if (floor(tmflags / P.MF_NOCLIP) % 2 == 1) then
        return true
    end
    local bm = P.map.blockmap
    local xl = blockCoord(tmbbox[P.BOXLEFT] - P.MAXRADIUS, bm.orgx)
    local xh = blockCoord(tmbbox[P.BOXRIGHT] + P.MAXRADIUS, bm.orgx)
    local yl = blockCoord(tmbbox[P.BOXBOTTOM] - P.MAXRADIUS, bm.orgy)
    local yh = blockCoord(tmbbox[P.BOXTOP] + P.MAXRADIUS, bm.orgy)
    for bx = xl, xh do
        for by = yl, yh do
            if not P.P_BlockThingsIterator(bx, by, P.PIT_CheckThing) then
                return false
            end
        end
    end
    xl = blockCoord(tmbbox[P.BOXLEFT], bm.orgx)
    xh = blockCoord(tmbbox[P.BOXRIGHT], bm.orgx)
    yl = blockCoord(tmbbox[P.BOXBOTTOM], bm.orgy)
    yh = blockCoord(tmbbox[P.BOXTOP], bm.orgy)
    for bx = xl, xh do
        for by = yl, yh do
            if not P.P_BlockLinesIterator(bx, by, P.PIT_CheckLine) then
                return false
            end
        end
    end
    return true
end

--- Moves thing to (x, y) when it fits, then triggers the special lines it crossed; false when the move is refused.
function P.P_TryMove(thing, x, y)
    P.floatok = false
    if not P.P_CheckPosition(thing, x, y) then
        return false
    end
    if not (floor(thing.flags / P.MF_NOCLIP) % 2 == 1) then
        if P.tmceilingz - P.tmfloorz < thing.height then
            return false
        end
        P.floatok = true
        if not (floor(thing.flags / P.MF_TELEPORT) % 2 == 1) and P.tmceilingz - thing.z < thing.height then
            return false
        end
        if not (floor(thing.flags / P.MF_TELEPORT) % 2 == 1) and P.tmfloorz - thing.z > 24 then
            return false
        end
        if not (floor(thing.flags / P.MF_DROPOFF) % 2 == 1 or (floor(thing.flags / P.MF_FLOAT) % 2 == 1)) and P.tmfloorz - P.tmdropoffz > 24 then
            return false
        end
    end
    P.P_UnsetThingPosition(thing)
    local oldx = thing.x
    local oldy = thing.y
    thing.floorz = P.tmfloorz
    thing.ceilingz = P.tmceilingz
    thing.x = x
    thing.y = y
    P.P_SetThingPosition(thing)
    if not (floor(thing.flags / P.MF_TELEPORT) % 2 == 1 or (floor(thing.flags / P.MF_NOCLIP) % 2 == 1)) then
        local count = P.numspechit
        local crossed = {}
        for i = 1, count do
            crossed[i] = spechit[i]
        end
        for i = count, 1, -1 do
            local ld = crossed[i]
            local side = P.P_PointOnLineSide(thing.x, thing.y, ld)
            local oldside = P.P_PointOnLineSide(oldx, oldy, ld)
            if side ~= oldside then
                if P.level.lineSpecial[ld.index] ~= 0 then
                    P.P_CrossSpecialLine(ld.index, oldside, thing)
                end
            end
        end
    end
    return true
end

--- Fits a thing to the floor and ceiling at its position after a sector moved; false when it no longer fits.
function P.P_ThingHeightClip(thing)
    local onfloor = thing.z == thing.floorz
    P.P_CheckPosition(thing, thing.x, thing.y)
    thing.floorz = P.tmfloorz
    thing.ceilingz = P.tmceilingz
    if onfloor then
        thing.z = thing.floorz
    elseif thing.z + thing.height > thing.ceilingz then
        thing.z = thing.ceilingz - thing.height
    end
    if thing.ceilingz - thing.floorz < thing.height then
        return false
    end
    return true
end

--- Turns the current slide move along the given line.
function P.P_HitSlideLine(ld)
    if ld.slopetype == P.ST_HORIZONTAL then
        tmymove = 0
        return
    end
    if ld.slopetype == P.ST_VERTICAL then
        tmxmove = 0
        return
    end
    local side = P.P_PointOnLineSide(slidemo.x, slidemo.y, ld)
    local lineangle = P.R_PointToAngle2(0, 0, ld.dx, ld.dy)
    if side == 1 then
        lineangle = P.angWrap(lineangle + P.ANG180)
    end
    local moveangle = P.R_PointToAngle2(0, 0, tmxmove, tmymove)
    local deltaangle = P.angWrap(moveangle - lineangle)
    if deltaangle > P.ANG180 then
        deltaangle = P.angWrap(deltaangle + P.ANG180)
    end
    local movelen = P.P_AproxDistance(tmxmove, tmymove)
    local newlen = movelen * P.cosine(deltaangle)
    tmxmove = newlen * P.cosine(lineangle)
    tmymove = newlen * P.sine(lineangle)
end

--- Keeps the nearest line that blocks the slide; false stops the traversal.
function P.PTR_SlideTraverse(intercept)
    local li = intercept.line
    local blocking = false
    if not (floor(li.flags / P.ML_TWOSIDED) % 2 == 1) then
        if P.P_PointOnLineSide(slidemo.x, slidemo.y, li) ~= 0 then
            return true
        end
        blocking = true
    else
        P.P_LineOpening(li)
        if P.openrange < slidemo.height then
            blocking = true
        elseif P.opentop - slidemo.z < slidemo.height then
            blocking = true
        elseif P.openbottom - slidemo.z > 24 then
            blocking = true
        end
    end
    if not blocking then
        return true
    end
    if intercept.frac < bestslidefrac then
        secondslidefrac = bestslidefrac
        secondslideline = bestslideline
        bestslidefrac = intercept.frac
        bestslideline = li
    end
    return false
end

--- Tries the two axis moves of a mobj, as the stair step fallback of a slide.
local function stairstep(mo)
    if not P.P_TryMove(mo, mo.x, mo.y + mo.momy) then
        P.P_TryMove(mo, mo.x + mo.momx, mo.y)
    end
end

--- Slides a player blocked by a wall along that wall.
function P.P_SlideMove(mo)
    slidemo = mo
    local hitcount = 0
    while true do
        hitcount = hitcount + 1
        if hitcount == 3 then
            stairstep(mo)
            return
        end
        local leadx, leady, trailx, traily
        if mo.momx > 0 then
            leadx = mo.x + mo.radius
            trailx = mo.x - mo.radius
        else
            leadx = mo.x - mo.radius
            trailx = mo.x + mo.radius
        end
        if mo.momy > 0 then
            leady = mo.y + mo.radius
            traily = mo.y - mo.radius
        else
            leady = mo.y - mo.radius
            traily = mo.y + mo.radius
        end
        bestslidefrac = 1 + 1 / 65536
        P.P_PathTraverse(leadx, leady, leadx + mo.momx, leady + mo.momy, P.PT_ADDLINES, P.PTR_SlideTraverse)
        P.P_PathTraverse(trailx, leady, trailx + mo.momx, leady + mo.momy, P.PT_ADDLINES, P.PTR_SlideTraverse)
        P.P_PathTraverse(leadx, traily, leadx + mo.momx, traily + mo.momy, P.PT_ADDLINES, P.PTR_SlideTraverse)
        if bestslidefrac == 1 + 1 / 65536 then
            stairstep(mo)
            return
        end
        bestslidefrac = bestslidefrac - 0x800 / 65536
        if bestslidefrac > 0 then
            local newx = mo.momx * bestslidefrac
            local newy = mo.momy * bestslidefrac
            if not P.P_TryMove(mo, mo.x + newx, mo.y + newy) then
                stairstep(mo)
                return
            end
        end
        bestslidefrac = 1 - (bestslidefrac + 0x800 / 65536)
        if bestslidefrac > 1 then
            bestslidefrac = 1
        end
        if bestslidefrac <= 0 then
            return
        end
        tmxmove = mo.momx * bestslidefrac
        tmymove = mo.momy * bestslidefrac
        P.P_HitSlideLine(bestslideline)
        mo.momx = tmxmove
        mo.momy = tmymove
        if P.P_TryMove(mo, mo.x + tmxmove, mo.y + tmymove) then
            return
        end
    end
end

--- Narrows the aim slopes through openings and keeps the first shootable thing in them; false stops the aim.
function P.PTR_AimTraverse(intercept)
    if intercept.isaline then
        local li = intercept.line
        if not (floor(li.flags / P.ML_TWOSIDED) % 2 == 1) then
            return false
        end
        P.P_LineOpening(li)
        if P.openbottom >= P.opentop then
            return false
        end
        local dist = P.attackrange * intercept.frac
        local front = P.level.sectors[li.frontsector]
        local back = P.level.sectors[li.backsector]
        if front.floorheight ~= back.floorheight then
            local slope = (P.openbottom - shootz) / dist
            if slope > bottomslope then
                bottomslope = slope
            end
        end
        if front.ceilingheight ~= back.ceilingheight then
            local slope = (P.opentop - shootz) / dist
            if slope < topslope then
                topslope = slope
            end
        end
        if topslope <= bottomslope then
            return false
        end
        return true
    end
    local th = intercept.thing
    if th == shootthing then
        return true
    end
    if not (floor(th.flags / P.MF_SHOOTABLE) % 2 == 1) then
        return true
    end
    local dist = P.attackrange * intercept.frac
    local thingtopslope = (th.z + th.height - shootz) / dist
    if thingtopslope < bottomslope then
        return true
    end
    local thingbottomslope = (th.z - shootz) / dist
    if thingbottomslope > topslope then
        return true
    end
    if thingtopslope > topslope then
        thingtopslope = topslope
    end
    if thingbottomslope < bottomslope then
        thingbottomslope = bottomslope
    end
    aimslope = (thingtopslope + thingbottomslope) / 2
    P.linetarget = th
    return false
end

--- Puts a puff where a shot hits a wall, unless it flies into the sky; false stops the shot.
local function hitLine(intercept, li)
    local trace = P.trace
    local frac = intercept.frac - 4 / P.attackrange
    local x = trace.x + trace.dx * frac
    local y = trace.y + trace.dy * frac
    local z = shootz + aimslope * (frac * P.attackrange)
    local front = P.level.sectors[li.frontsector]
    if front.ceilingpic == P.SKYFLATNAME then
        if z > front.ceilingheight then
            return false
        end
        if li.backsector ~= nil and P.level.sectors[li.backsector].ceilingpic == P.SKYFLATNAME then
            return false
        end
    end
    P.P_SpawnPuff(x, y, z)
    return false
end

--- Follows a hitscan shot: triggers shot lines, stops at walls with a puff, hurts the first thing in its slope.
function P.PTR_ShootTraverse(intercept)
    if intercept.isaline then
        local li = intercept.line
        if P.level.lineSpecial[li.index] ~= 0 then
            P.P_ShootSpecialLine(shootthing, li)
        end
        if not (floor(li.flags / P.ML_TWOSIDED) % 2 == 1) then
            return hitLine(intercept, li)
        end
        P.P_LineOpening(li)
        local dist = P.attackrange * intercept.frac
        local front = P.level.sectors[li.frontsector]
        local back = P.level.sectors[li.backsector]
        if front.floorheight ~= back.floorheight then
            local slope = (P.openbottom - shootz) / dist
            if slope > aimslope then
                return hitLine(intercept, li)
            end
        end
        if front.ceilingheight ~= back.ceilingheight then
            local slope = (P.opentop - shootz) / dist
            if slope < aimslope then
                return hitLine(intercept, li)
            end
        end
        return true
    end
    local th = intercept.thing
    if th == shootthing then
        return true
    end
    if not (floor(th.flags / P.MF_SHOOTABLE) % 2 == 1) then
        return true
    end
    local dist = P.attackrange * intercept.frac
    local thingtopslope = (th.z + th.height - shootz) / dist
    if thingtopslope < aimslope then
        return true
    end
    local thingbottomslope = (th.z - shootz) / dist
    if thingbottomslope > aimslope then
        return true
    end
    local trace = P.trace
    local frac = intercept.frac - 10 / P.attackrange
    local x = trace.x + trace.dx * frac
    local y = trace.y + trace.dy * frac
    local z = shootz + aimslope * (frac * P.attackrange)
    if (floor(th.flags / P.MF_NOBLOOD) % 2 == 1) then
        P.P_SpawnPuff(x, y, z)
    else
        P.P_SpawnBlood(x, y, z, la_damage)
    end
    if la_damage ~= 0 then
        P.P_DamageMobj(th, shootthing, shootthing, la_damage)
    end
    return false
end

--- Returns the vertical slope to the first shootable thing along an angle within a distance, setting P.linetarget; 0 when none.
function P.P_AimLineAttack(t1, angle, distance)
    shootthing = t1
    local x2 = t1.x + distance * P.cosine(angle)
    local y2 = t1.y + distance * P.sine(angle)
    shootz = t1.z + t1.height / 2 + 8
    topslope = 100 / 160
    bottomslope = -100 / 160
    P.attackrange = distance
    P.linetarget = nil
    P.P_PathTraverse(t1.x, t1.y, x2, y2, P.PT_ADDLINES + P.PT_ADDTHINGS, P.PTR_AimTraverse)
    if P.linetarget then
        return aimslope
    end
    return 0
end

--- Fires a hitscan shot along an angle and slope within a distance, dealing the given damage.
function P.P_LineAttack(t1, angle, distance, slope, damage)
    shootthing = t1
    la_damage = damage
    local x2 = t1.x + distance * P.cosine(angle)
    local y2 = t1.y + distance * P.sine(angle)
    shootz = t1.z + t1.height / 2 + 8
    P.attackrange = distance
    aimslope = slope
    P.P_PathTraverse(t1.x, t1.y, x2, y2, P.PT_ADDLINES + P.PT_ADDTHINGS, P.PTR_ShootTraverse)
end

--- Uses the first special line in front of the player, or plays the no way sound at a closed wall; false stops.
function P.PTR_UseTraverse(intercept)
    local line = intercept.line
    if P.level.lineSpecial[line.index] == 0 then
        P.P_LineOpening(line)
        if P.openrange <= 0 then
            P.S_StartSound(usething, "sfx_noway")
            return false
        end
        return true
    end
    local side = 0
    if P.P_PointOnLineSide(usething.x, usething.y, line) == 1 then
        side = 1
    end
    P.P_UseSpecialLine(usething, line, side)
    return false
end

--- Looks for a usable line in front of the player and uses it.
function P.P_UseLines(player)
    usething = player.mo
    local angle = player.mo.angle
    local x1 = player.mo.x
    local y1 = player.mo.y
    local x2 = x1 + P.USERANGE * P.cosine(angle)
    local y2 = y1 + P.USERANGE * P.sine(angle)
    P.P_PathTraverse(x1, y1, x2, y2, P.PT_ADDLINES, P.PTR_UseTraverse)
end

--- Damages a thing in range of the current explosion when the blast can see it.
function P.PIT_RadiusAttack(thing)
    if not (floor(thing.flags / P.MF_SHOOTABLE) % 2 == 1) then
        return true
    end
    if thing.type == Info.MT_CYBORG or thing.type == Info.MT_SPIDER then
        return true
    end
    local dx = abs(thing.x - bombspot.x)
    local dy = abs(thing.y - bombspot.y)
    local dist = dx > dy and dx or dy
    dist = floor(dist - thing.radius)
    if dist < 0 then
        dist = 0
    end
    if dist >= bombdamage then
        return true
    end
    if P.P_CheckSight(thing, bombspot) then
        P.P_DamageMobj(thing, bombspot, bombsource, bombdamage - dist)
    end
    return true
end

--- Deals explosion damage around spot, credited to source.
function P.P_RadiusAttack(spot, source, damage)
    local bm = P.map.blockmap
    local dist = damage + P.MAXRADIUS
    local yh = blockCoord(spot.y + dist, bm.orgy)
    local yl = blockCoord(spot.y - dist, bm.orgy)
    local xh = blockCoord(spot.x + dist, bm.orgx)
    local xl = blockCoord(spot.x - dist, bm.orgx)
    bombspot = spot
    bombsource = source
    bombdamage = damage
    for y = yl, yh do
        for x = xl, xh do
            P.P_BlockThingsIterator(x, y, P.PIT_RadiusAttack)
        end
    end
end

--- Fits a thing to a moved sector: crushes corpses to gibs, removes dropped items, hurts what is crushed.
function P.PIT_ChangeSector(thing)
    if P.P_ThingHeightClip(thing) then
        return true
    end
    if thing.health <= 0 then
        P.P_SetMobjState(thing, Info.S_GIBS)
        thing.flags = P.flagClear(thing.flags, P.MF_SOLID)
        thing.height = 0
        thing.radius = 0
        return true
    end
    if (floor(thing.flags / P.MF_DROPPED) % 2 == 1) then
        P.P_RemoveMobj(thing)
        return true
    end
    if not (floor(thing.flags / P.MF_SHOOTABLE) % 2 == 1) then
        return true
    end
    nofit = true
    if crushchange and P.level.leveltime % 4 == 0 then
        P.P_DamageMobj(thing, nil, nil, 10)
        local mo = P.P_SpawnMobj(thing.x, thing.y, thing.z + thing.height / 2, Info.MT_BLOOD)
        mo.momx = P.P_RandomDiff() / 16
        mo.momy = P.P_RandomDiff() / 16
    end
    return true
end

--- Refits every thing around a sector whose floor or ceiling moved; returns true when something no longer fits.
function P.P_ChangeSector(sector, crunch)
    nofit = false
    crushchange = crunch
    local box = P.map.sectors[sector.index].blockbox
    for x = box[P.BOXLEFT], box[P.BOXRIGHT] do
        for y = box[P.BOXBOTTOM], box[P.BOXTOP] do
            P.P_BlockThingsIterator(x, y, P.PIT_ChangeSector)
        end
    end
    return nofit
end

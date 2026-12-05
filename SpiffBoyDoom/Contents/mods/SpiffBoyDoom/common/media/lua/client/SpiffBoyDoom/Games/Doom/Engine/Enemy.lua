-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"

local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local floor = math.floor
local abs = math.abs

P.DI_EAST = 0
P.DI_NORTHEAST = 1
P.DI_NORTH = 2
P.DI_NORTHWEST = 3
P.DI_WEST = 4
P.DI_SOUTHWEST = 5
P.DI_SOUTH = 6
P.DI_SOUTHEAST = 7
P.DI_NODIR = 8

P.ML_TWOSIDED = 4
P.ML_SOUNDBLOCK = 64

local DI_NODIR = 8
local OPPOSITE = { [0] = 4, 5, 6, 7, 0, 1, 2, 3, 8 }
local DIAGS = { [0] = 3, 1, 5, 7 }
local SPEED_DIAG = 47000 / 65536
local XSPEED = { [0] = 1, SPEED_DIAG, 0, -SPEED_DIAG, -1, -SPEED_DIAG, 0, SPEED_DIAG }
local YSPEED = { [0] = 0, SPEED_DIAG, 1, SPEED_DIAG, 0, -SPEED_DIAG, -1, -SPEED_DIAG }
local SKULLSPEED = 20
local FATSPREAD = 134217728
local TRACEANGLE = 201326592
local MAXPLAYERS = 4

P.xspeed = XSPEED
P.yspeed = YSPEED

--- Returns true when the flags hold the given bit.
local function has(flags, bit)
    return floor(flags / bit) % 2 == 1
end

--- Returns the flags with the given bit set.
local function with(flags, bit)
    if has(flags, bit) then
        return flags
    end
    return flags + bit
end

--- Returns the flags with the given bit cleared.
local function without(flags, bit)
    if has(flags, bit) then
        return flags - bit
    end
    return flags
end

--- Returns the mobjinfo entry of a mobj.
local function infoOf(mo)
    return Info.mobjinfo[mo.type]
end

--- Returns the index of the sector a mobj stands in.
local function sectorIndexOf(mo)
    return P.map.subsectors[mo.subsector].sector
end

--- Returns the mobjs of the level that are alive in the thinker list, in order.
local function liveMobjs()
    return P.level.mobjs
end

--- Floods a sound from a sector through open two sided lines, marking the sectors with the sound target.
function P.P_RecursiveSound(secIndex, soundblocks)
    local level = P.level
    local sec = level.sectors[secIndex]
    if sec.validcount == level.validcount and sec.soundtraversed <= soundblocks + 1 then
        return
    end
    sec.validcount = level.validcount
    sec.soundtraversed = soundblocks + 1
    sec.soundtarget = P.soundtarget
    local lines = P.map.sectors[secIndex].lines
    for i = 1, #lines do
        local check = lines[i]
        if has(check.flags, P.ML_TWOSIDED) then
            P.P_LineOpening(check)
            if P.openrange > 0 then
                local other
                if check.frontsector == secIndex then
                    other = check.backsector
                else
                    other = check.frontsector
                end
                if has(check.flags, P.ML_SOUNDBLOCK) then
                    if soundblocks == 0 then
                        P.P_RecursiveSound(other, 1)
                    end
                else
                    P.P_RecursiveSound(other, soundblocks)
                end
            end
        end
    end
end

--- Wakes the monsters that can hear the emitter, with the target as the source of the noise.
function P.P_NoiseAlert(target, emitter)
    P.soundtarget = target
    P.level.validcount = P.level.validcount + 1
    P.P_RecursiveSound(sectorIndexOf(emitter), 0)
end

--- Returns true when the target of the actor is within melee range and in sight.
function P.P_CheckMeleeRange(actor)
    local pl = actor.target
    if not pl then
        return false
    end
    local dist = P.P_AproxDistance(pl.x - actor.x, pl.y - actor.y)
    if dist >= P.MELEERANGE - 20 + infoOf(pl).radius then
        return false
    end
    if not P.P_CheckSight(actor, actor.target) then
        return false
    end
    return true
end

--- Returns true when the actor decides to fire a missile at its target this tic.
function P.P_CheckMissileRange(actor)
    if not P.P_CheckSight(actor, actor.target) then
        return false
    end
    if has(actor.flags, P.MF_JUSTHIT) then
        actor.flags = without(actor.flags, P.MF_JUSTHIT)
        return true
    end
    if actor.reactiontime ~= 0 then
        return false
    end
    local dist = P.P_AproxDistance(actor.x - actor.target.x, actor.y - actor.target.y) - 64
    if infoOf(actor).meleestate == 0 then
        dist = dist - 128
    end
    dist = floor(dist)
    if actor.type == Info.MT_VILE then
        if dist > 14 * 64 then
            return false
        end
    end
    if actor.type == Info.MT_UNDEAD then
        if dist < 196 then
            return false
        end
        dist = floor(dist / 2)
    end
    if actor.type == Info.MT_CYBORG or actor.type == Info.MT_SPIDER or actor.type == Info.MT_SKULL then
        dist = floor(dist / 2)
    end
    if dist > 200 then
        dist = 200
    end
    if actor.type == Info.MT_CYBORG and dist > 160 then
        dist = 160
    end
    if P.P_Random() < dist then
        return false
    end
    return true
end

--- Moves the actor one step in its move direction, opening doors on the way; returns true when it moved.
function P.P_Move(actor)
    if actor.movedir == DI_NODIR then
        return false
    end
    if actor.movedir < 0 or actor.movedir >= 8 then
        error("SpiffBoyDoom: weird actor movedir " .. tostring(actor.movedir))
    end
    local speed = infoOf(actor).speed
    local tryx = actor.x + speed * XSPEED[actor.movedir]
    local tryy = actor.y + speed * YSPEED[actor.movedir]
    if not P.P_TryMove(actor, tryx, tryy) then
        if has(actor.flags, P.MF_FLOAT) and P.floatok then
            if actor.z < P.tmfloorz then
                actor.z = actor.z + P.FLOATSPEED
            else
                actor.z = actor.z - P.FLOATSPEED
            end
            actor.flags = with(actor.flags, P.MF_INFLOAT)
            return true
        end
        if P.numspechit == 0 then
            return false
        end
        actor.movedir = DI_NODIR
        local good = false
        local count = P.numspechit
        local hits = P.spechit
        for i = count, 1, -1 do
            if P.P_UseSpecialLine(actor, hits[i], 0) then
                good = true
            end
        end
        P.numspechit = 0
        return good
    end
    actor.flags = without(actor.flags, P.MF_INFLOAT)
    if not has(actor.flags, P.MF_FLOAT) then
        actor.z = actor.floorz
    end
    return true
end

--- Tries a step in the move direction and draws a new move count when it succeeds.
function P.P_TryWalk(actor)
    if not P.P_Move(actor) then
        return false
    end
    actor.movecount = P.P_Random() % 16
    return true
end

--- Picks a new move direction toward the target of the actor.
function P.P_NewChaseDir(actor)
    if not actor.target then
        error("SpiffBoyDoom: P_NewChaseDir called with no target")
    end
    local olddir = actor.movedir
    local turnaround = OPPOSITE[olddir]
    local deltax = actor.target.x - actor.x
    local deltay = actor.target.y - actor.y
    local d1, d2
    if deltax > 10 then
        d1 = P.DI_EAST
    elseif deltax < -10 then
        d1 = P.DI_WEST
    else
        d1 = DI_NODIR
    end
    if deltay < -10 then
        d2 = P.DI_SOUTH
    elseif deltay > 10 then
        d2 = P.DI_NORTH
    else
        d2 = DI_NODIR
    end
    if d1 ~= DI_NODIR and d2 ~= DI_NODIR then
        local index = 0
        if deltay < 0 then
            index = 2
        end
        if deltax > 0 then
            index = index + 1
        end
        actor.movedir = DIAGS[index]
        if actor.movedir ~= turnaround and P.P_TryWalk(actor) then
            return
        end
    end
    if P.P_Random() > 200 or abs(deltay) > abs(deltax) then
        d1, d2 = d2, d1
    end
    if d1 == turnaround then
        d1 = DI_NODIR
    end
    if d2 == turnaround then
        d2 = DI_NODIR
    end
    if d1 ~= DI_NODIR then
        actor.movedir = d1
        if P.P_TryWalk(actor) then
            return
        end
    end
    if d2 ~= DI_NODIR then
        actor.movedir = d2
        if P.P_TryWalk(actor) then
            return
        end
    end
    if olddir ~= DI_NODIR then
        actor.movedir = olddir
        if P.P_TryWalk(actor) then
            return
        end
    end
    if P.P_Random() % 2 == 1 then
        for tdir = P.DI_EAST, P.DI_SOUTHEAST do
            if tdir ~= turnaround then
                actor.movedir = tdir
                if P.P_TryWalk(actor) then
                    return
                end
            end
        end
    else
        for tdir = P.DI_SOUTHEAST, P.DI_EAST, -1 do
            if tdir ~= turnaround then
                actor.movedir = tdir
                if P.P_TryWalk(actor) then
                    return
                end
            end
        end
    end
    if turnaround ~= DI_NODIR then
        actor.movedir = turnaround
        if P.P_TryWalk(actor) then
            return
        end
    end
    actor.movedir = DI_NODIR
end

--- Looks for a living player in sight of the actor, in front of it unless allaround; sets its target and returns true when found.
function P.P_LookForPlayers(actor, allaround)
    local c = 0
    local stop = (actor.lastlook + 3) % 4
    while true do
        if actor.lastlook == 0 then
            local done = false
            if c == 2 or actor.lastlook == stop then
                done = true
            end
            c = c + 1
            if done then
                return false
            end
            local player = P.level.player
            if player.health > 0 and P.P_CheckSight(actor, player.mo) then
                local seen = true
                if not allaround then
                    local an = P.angWrap(P.R_PointToAngle2(actor.x, actor.y, player.mo.x, player.mo.y) - actor.angle)
                    if an > P.ANG90 and an < P.ANG270 then
                        local dist = P.P_AproxDistance(player.mo.x - actor.x, player.mo.y - actor.y)
                        if dist > P.MELEERANGE then
                            seen = false
                        end
                    end
                end
                if seen then
                    actor.target = player.mo
                    return true
                end
            end
        end
        actor.lastlook = (actor.lastlook + 1) % MAXPLAYERS
    end
end

--- Plays a sound that varies among numbered variants, as DOOM does for sight and death sounds.
local function variantSound(sound)
    if sound == "sfx_posit1" or sound == "sfx_posit2" or sound == "sfx_posit3" then
        return "sfx_posit" .. tostring(1 + P.P_Random() % 3)
    end
    if sound == "sfx_bgsit1" or sound == "sfx_bgsit2" then
        return "sfx_bgsit" .. tostring(1 + P.P_Random() % 2)
    end
    return sound
end

--- Opens the doors tagged 666 when the last Commander Keen dies.
function P.A_KeenDie(mo)
    P.A_Fall(mo)
    local mobjs = liveMobjs()
    for i = 1, #mobjs do
        local mo2 = mobjs[i]
        if mo2 ~= mo and not mo2.removed and mo2.type == mo.type and mo2.health > 0 then
            return
        end
    end
    P.EV_DoDoor({ tag = 666 }, "open")
end

--- Plays the sight sound of the actor and sends it chasing.
local function seeYou(actor)
    local info = infoOf(actor)
    if info.seesound then
        local sound = variantSound(info.seesound)
        if actor.type == Info.MT_SPIDER or actor.type == Info.MT_CYBORG then
            P.S_StartSound(nil, sound)
        else
            P.S_StartSound(actor, sound)
        end
    end
    P.P_SetMobjState(actor, info.seestate)
end

--- Stays in the spawn state until a sound or the sight of a player wakes the actor.
function P.A_Look(actor)
    actor.threshold = 0
    local targ = P.level.sectors[sectorIndexOf(actor)].soundtarget
    if targ and has(targ.flags, P.MF_SHOOTABLE) then
        actor.target = targ
        if has(actor.flags, P.MF_AMBUSH) then
            if P.P_CheckSight(actor, actor.target) then
                seeYou(actor)
                return
            end
        else
            seeYou(actor)
            return
        end
    end
    if not P.P_LookForPlayers(actor, false) then
        return
    end
    seeYou(actor)
end

--- Chases the target: turns toward the move direction, attacks when it can, otherwise walks.
function P.A_Chase(actor)
    local info = infoOf(actor)
    if actor.reactiontime ~= 0 then
        actor.reactiontime = actor.reactiontime - 1
    end
    if actor.threshold ~= 0 then
        if not actor.target or actor.target.health <= 0 then
            actor.threshold = 0
        else
            actor.threshold = actor.threshold - 1
        end
    end
    if actor.movedir < 8 then
        actor.angle = floor(P.angWrap(actor.angle) / 536870912) * 536870912
        local delta = P.angSigned(actor.angle - actor.movedir * 536870912)
        if delta > 0 then
            actor.angle = P.angWrap(actor.angle - P.ANG45)
        elseif delta < 0 then
            actor.angle = P.angWrap(actor.angle + P.ANG45)
        end
    end
    if not actor.target or not has(actor.target.flags, P.MF_SHOOTABLE) then
        if P.P_LookForPlayers(actor, true) then
            return
        end
        P.P_SetMobjState(actor, info.spawnstate)
        return
    end
    if has(actor.flags, P.MF_JUSTATTACKED) then
        actor.flags = without(actor.flags, P.MF_JUSTATTACKED)
        if P.game.gameskill ~= P.sk_nightmare then
            P.P_NewChaseDir(actor)
        end
        return
    end
    if info.meleestate ~= 0 and P.P_CheckMeleeRange(actor) then
        if info.attacksound then
            P.S_StartSound(actor, info.attacksound)
        end
        P.P_SetMobjState(actor, info.meleestate)
        return
    end
    if info.missilestate ~= 0 then
        local skip = P.game.gameskill < P.sk_nightmare and actor.movecount ~= 0
        if not skip and P.P_CheckMissileRange(actor) then
            P.P_SetMobjState(actor, info.missilestate)
            actor.flags = with(actor.flags, P.MF_JUSTATTACKED)
            return
        end
    end
    actor.movecount = actor.movecount - 1
    if actor.movecount < 0 or not P.P_Move(actor) then
        P.P_NewChaseDir(actor)
    end
    if info.activesound and P.P_Random() < 3 then
        P.S_StartSound(actor, info.activesound)
    end
end

--- Turns the actor toward its target, with a random error against a shadowed target.
function P.A_FaceTarget(actor)
    if not actor.target then
        return
    end
    actor.flags = without(actor.flags, P.MF_AMBUSH)
    actor.angle = P.R_PointToAngle2(actor.x, actor.y, actor.target.x, actor.target.y)
    if has(actor.target.flags, P.MF_SHADOW) then
        actor.angle = P.angWrap(actor.angle + P.P_RandomDiff() * 2097152)
    end
end

--- Fires one pistol bullet at the target of a zombieman.
function P.A_PosAttack(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    local angle = actor.angle
    local slope = P.P_AimLineAttack(actor, angle, P.MISSILERANGE)
    P.S_StartSound(actor, "sfx_pistol")
    angle = P.angWrap(angle + P.P_RandomDiff() * 1048576)
    local damage = (P.P_Random() % 5 + 1) * 3
    P.P_LineAttack(actor, angle, P.MISSILERANGE, slope, damage)
end

--- Fires three shotgun pellets at the target of a shotgun guy.
function P.A_SPosAttack(actor)
    if not actor.target then
        return
    end
    P.S_StartSound(actor, "sfx_shotgn")
    P.A_FaceTarget(actor)
    local bangle = actor.angle
    local slope = P.P_AimLineAttack(actor, bangle, P.MISSILERANGE)
    for _ = 1, 3 do
        local angle = P.angWrap(bangle + P.P_RandomDiff() * 1048576)
        local damage = (P.P_Random() % 5 + 1) * 3
        P.P_LineAttack(actor, angle, P.MISSILERANGE, slope, damage)
    end
end

--- Fires one chaingun bullet at the target of a chaingunner.
function P.A_CPosAttack(actor)
    if not actor.target then
        return
    end
    P.S_StartSound(actor, "sfx_shotgn")
    P.A_FaceTarget(actor)
    local bangle = actor.angle
    local slope = P.P_AimLineAttack(actor, bangle, P.MISSILERANGE)
    local angle = P.angWrap(bangle + P.P_RandomDiff() * 1048576)
    local damage = (P.P_Random() % 5 + 1) * 3
    P.P_LineAttack(actor, angle, P.MISSILERANGE, slope, damage)
end

--- Keeps a chaingunner firing while its target stays alive and in sight.
function P.A_CPosRefire(actor)
    P.A_FaceTarget(actor)
    if P.P_Random() < 40 then
        return
    end
    if not actor.target or actor.target.health <= 0 or not P.P_CheckSight(actor, actor.target) then
        P.P_SetMobjState(actor, infoOf(actor).seestate)
    end
end

--- Keeps a spider firing while its target stays alive and in sight.
function P.A_SpidRefire(actor)
    P.A_FaceTarget(actor)
    if P.P_Random() < 10 then
        return
    end
    if not actor.target or actor.target.health <= 0 or not P.P_CheckSight(actor, actor.target) then
        P.P_SetMobjState(actor, infoOf(actor).seestate)
    end
end

--- Fires a plasma ball of the arachnotron.
function P.A_BspiAttack(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    P.P_SpawnMissile(actor, actor.target, Info.MT_ARACHPLAZ)
end

--- Claws the target of an imp at melee range, otherwise throws a fireball.
function P.A_TroopAttack(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    if P.P_CheckMeleeRange(actor) then
        P.S_StartSound(actor, "sfx_claw")
        local damage = (P.P_Random() % 8 + 1) * 3
        P.P_DamageMobj(actor.target, actor, actor, damage)
        return
    end
    P.P_SpawnMissile(actor, actor.target, Info.MT_TROOPSHOT)
end

--- Bites the target of a demon at melee range.
function P.A_SargAttack(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    if P.P_CheckMeleeRange(actor) then
        local damage = (P.P_Random() % 10 + 1) * 4
        P.P_DamageMobj(actor.target, actor, actor, damage)
    end
end

--- Bites the target of a cacodemon at melee range, otherwise spits a ball.
function P.A_HeadAttack(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    if P.P_CheckMeleeRange(actor) then
        local damage = (P.P_Random() % 6 + 1) * 10
        P.P_DamageMobj(actor.target, actor, actor, damage)
        return
    end
    P.P_SpawnMissile(actor, actor.target, Info.MT_HEADSHOT)
end

--- Fires a rocket of the cyberdemon.
function P.A_CyberAttack(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    P.P_SpawnMissile(actor, actor.target, Info.MT_ROCKET)
end

--- Claws the target of a baron at melee range, otherwise throws a green ball.
function P.A_BruisAttack(actor)
    if not actor.target then
        return
    end
    if P.P_CheckMeleeRange(actor) then
        P.S_StartSound(actor, "sfx_claw")
        local damage = (P.P_Random() % 8 + 1) * 10
        P.P_DamageMobj(actor.target, actor, actor, damage)
        return
    end
    P.P_SpawnMissile(actor, actor.target, Info.MT_BRUISERSHOT)
end

--- Fires a homing rocket of the revenant.
function P.A_SkelMissile(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    actor.z = actor.z + 16
    local mo = P.P_SpawnMissile(actor, actor.target, Info.MT_TRACER)
    actor.z = actor.z - 16
    mo.x = mo.x + mo.momx
    mo.y = mo.y + mo.momy
    mo.tracer = actor.target
end

--- Steers a homing rocket toward its tracer and leaves smoke behind.
function P.A_Tracer(actor)
    if P.game.gametic % 4 ~= 0 then
        return
    end
    P.P_SpawnPuff(actor.x, actor.y, actor.z)
    local th = P.P_SpawnMobj(actor.x - actor.momx, actor.y - actor.momy, actor.z, Info.MT_SMOKE)
    th.momz = 1
    th.tics = th.tics - P.P_Random() % 4
    if th.tics < 1 then
        th.tics = 1
    end
    local dest = actor.tracer
    if not dest or dest.health <= 0 then
        return
    end
    local exact = P.R_PointToAngle2(actor.x, actor.y, dest.x, dest.y)
    if exact ~= actor.angle then
        if P.angWrap(exact - actor.angle) > 2147483648 then
            actor.angle = P.angWrap(actor.angle - TRACEANGLE)
            if P.angWrap(exact - actor.angle) < 2147483648 then
                actor.angle = exact
            end
        else
            actor.angle = P.angWrap(actor.angle + TRACEANGLE)
            if P.angWrap(exact - actor.angle) > 2147483648 then
                actor.angle = exact
            end
        end
    end
    local speed = infoOf(actor).speed
    actor.momx = speed * P.cosine(actor.angle)
    actor.momy = speed * P.sine(actor.angle)
    local dist = P.trunc(P.P_AproxDistance(dest.x - actor.x, dest.y - actor.y) / speed)
    if dist < 1 then
        dist = 1
    end
    local slope = (dest.z + 40 - actor.z) / dist
    if slope < actor.momz then
        actor.momz = actor.momz - 1 / 8
    else
        actor.momz = actor.momz + 1 / 8
    end
end

--- Plays the swing of the revenant fist.
function P.A_SkelWhoosh(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    P.S_StartSound(actor, "sfx_skeswg")
end

--- Punches the target of the revenant at melee range.
function P.A_SkelFist(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    if P.P_CheckMeleeRange(actor) then
        local damage = (P.P_Random() % 10 + 1) * 6
        P.S_StartSound(actor, "sfx_skepch")
        P.P_DamageMobj(actor.target, actor, actor, damage)
    end
end

local vile = { corpsehit = nil, tryx = 0, tryy = 0 }

--- Checks whether a thing is a corpse the arch-vile can raise at its next step; returns false to stop on one.
local function PIT_VileCheck(thing)
    if not has(thing.flags, P.MF_CORPSE) then
        return true
    end
    if thing.tics ~= -1 then
        return true
    end
    local info = infoOf(thing)
    if info.raisestate == Info.S_NULL then
        return true
    end
    local maxdist = info.radius + Info.mobjinfo[Info.MT_VILE].radius
    if abs(thing.x - vile.tryx) > maxdist or abs(thing.y - vile.tryy) > maxdist then
        return true
    end
    vile.corpsehit = thing
    thing.momx = 0
    thing.momy = 0
    thing.height = thing.height * 4
    local check = P.P_CheckPosition(thing, thing.x, thing.y)
    thing.height = thing.height / 4
    if not check then
        return true
    end
    return false
end
P.PIT_VileCheck = PIT_VileCheck

--- Raises a corpse in the way of the arch-vile, otherwise chases.
function P.A_VileChase(actor)
    if actor.movedir ~= DI_NODIR then
        local speed = infoOf(actor).speed
        vile.tryx = actor.x + speed * XSPEED[actor.movedir]
        vile.tryy = actor.y + speed * YSPEED[actor.movedir]
        local blockmap = P.map.blockmap
        local xl = floor((vile.tryx - blockmap.orgx - P.MAXRADIUS * 2) / P.MAPBLOCKSIZE)
        local xh = floor((vile.tryx - blockmap.orgx + P.MAXRADIUS * 2) / P.MAPBLOCKSIZE)
        local yl = floor((vile.tryy - blockmap.orgy - P.MAXRADIUS * 2) / P.MAPBLOCKSIZE)
        local yh = floor((vile.tryy - blockmap.orgy + P.MAXRADIUS * 2) / P.MAPBLOCKSIZE)
        for bx = xl, xh do
            for by = yl, yh do
                if not P.P_BlockThingsIterator(bx, by, PIT_VileCheck) then
                    local corpsehit = vile.corpsehit
                    local temp = actor.target
                    actor.target = corpsehit
                    P.A_FaceTarget(actor)
                    actor.target = temp
                    P.P_SetMobjState(actor, Info.S_VILE_HEAL1)
                    P.S_StartSound(corpsehit, "sfx_slop")
                    local info = infoOf(corpsehit)
                    P.P_SetMobjState(corpsehit, info.raisestate)
                    corpsehit.height = corpsehit.height * 4
                    corpsehit.flags = info.flags
                    corpsehit.health = info.spawnhealth
                    corpsehit.target = nil
                    vile.corpsehit = nil
                    return
                end
            end
        end
    end
    vile.corpsehit = nil
    P.A_Chase(actor)
end

--- Plays the start of the arch-vile attack.
function P.A_VileStart(actor)
    P.S_StartSound(actor, "sfx_vilatk")
end

--- Keeps the arch-vile fire in front of its victim.
function P.A_Fire(actor)
    local dest = actor.tracer
    if not dest then
        return
    end
    if not P.P_CheckSight(actor.target, dest) then
        return
    end
    P.P_UnsetThingPosition(actor)
    actor.x = dest.x + 24 * P.cosine(dest.angle)
    actor.y = dest.y + 24 * P.sine(dest.angle)
    actor.z = dest.z
    P.P_SetThingPosition(actor)
end

--- Starts the arch-vile fire with its sound.
function P.A_StartFire(actor)
    P.S_StartSound(actor, "sfx_flamst")
    P.A_Fire(actor)
end

--- Crackles the arch-vile fire.
function P.A_FireCrackle(actor)
    P.S_StartSound(actor, "sfx_flame")
    P.A_Fire(actor)
end

--- Spawns the fire of the arch-vile on its target.
function P.A_VileTarget(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    local fog = P.P_SpawnMobj(actor.target.x, actor.target.x, actor.target.z, Info.MT_FIRE)
    actor.tracer = fog
    fog.target = actor
    fog.tracer = actor.target
    P.A_Fire(fog)
end

--- Blasts the target of the arch-vile into the air and explodes its fire.
function P.A_VileAttack(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    if not P.P_CheckSight(actor, actor.target) then
        return
    end
    P.S_StartSound(actor, "sfx_barexp")
    P.P_DamageMobj(actor.target, actor, actor, 20)
    actor.target.momz = 1000 / infoOf(actor.target).mass
    local fire = actor.tracer
    if not fire then
        return
    end
    fire.x = actor.target.x - 24 * P.cosine(actor.angle)
    fire.y = actor.target.y - 24 * P.sine(actor.angle)
    P.P_RadiusAttack(fire, actor, 70)
end

--- Plays the raise of the mancubus arms.
function P.A_FatRaise(actor)
    P.A_FaceTarget(actor)
    P.S_StartSound(actor, "sfx_manatk")
end

--- Sets the momentum of a missile from its angle and speed.
local function aimMissile(mo)
    local speed = infoOf(mo).speed
    mo.momx = speed * P.cosine(mo.angle)
    mo.momy = speed * P.sine(mo.angle)
end

--- Fires the first mancubus volley.
function P.A_FatAttack1(actor)
    P.A_FaceTarget(actor)
    actor.angle = P.angWrap(actor.angle + FATSPREAD)
    P.P_SpawnMissile(actor, actor.target, Info.MT_FATSHOT)
    local mo = P.P_SpawnMissile(actor, actor.target, Info.MT_FATSHOT)
    mo.angle = P.angWrap(mo.angle + FATSPREAD)
    aimMissile(mo)
end

--- Fires the second mancubus volley.
function P.A_FatAttack2(actor)
    P.A_FaceTarget(actor)
    actor.angle = P.angWrap(actor.angle - FATSPREAD)
    P.P_SpawnMissile(actor, actor.target, Info.MT_FATSHOT)
    local mo = P.P_SpawnMissile(actor, actor.target, Info.MT_FATSHOT)
    mo.angle = P.angWrap(mo.angle - FATSPREAD * 2)
    aimMissile(mo)
end

--- Fires the third mancubus volley.
function P.A_FatAttack3(actor)
    P.A_FaceTarget(actor)
    local mo = P.P_SpawnMissile(actor, actor.target, Info.MT_FATSHOT)
    mo.angle = P.angWrap(mo.angle - FATSPREAD / 2)
    aimMissile(mo)
    mo = P.P_SpawnMissile(actor, actor.target, Info.MT_FATSHOT)
    mo.angle = P.angWrap(mo.angle + FATSPREAD / 2)
    aimMissile(mo)
end

--- Launches a lost soul at its target.
function P.A_SkullAttack(actor)
    if not actor.target then
        return
    end
    local dest = actor.target
    actor.flags = with(actor.flags, P.MF_SKULLFLY)
    P.S_StartSound(actor, infoOf(actor).attacksound)
    P.A_FaceTarget(actor)
    actor.momx = SKULLSPEED * P.cosine(actor.angle)
    actor.momy = SKULLSPEED * P.sine(actor.angle)
    local dist = P.trunc(P.P_AproxDistance(dest.x - actor.x, dest.y - actor.y) / SKULLSPEED)
    if dist < 1 then
        dist = 1
    end
    actor.momz = (dest.z + dest.height / 2 - actor.z) / dist
end

--- Spawns a lost soul from a pain elemental at the given angle, unless too many already fly.
function P.A_PainShootSkull(actor, angle)
    local count = 0
    local mobjs = liveMobjs()
    for i = 1, #mobjs do
        local mo = mobjs[i]
        if not mo.removed and mo.type == Info.MT_SKULL then
            count = count + 1
        end
    end
    if count > 20 then
        return
    end
    local prestep = 4 + 3 * (infoOf(actor).radius + Info.mobjinfo[Info.MT_SKULL].radius) / 2
    local x = actor.x + prestep * P.cosine(angle)
    local y = actor.y + prestep * P.sine(angle)
    local z = actor.z + 8
    local newmobj = P.P_SpawnMobj(x, y, z, Info.MT_SKULL)
    if not P.P_TryMove(newmobj, newmobj.x, newmobj.y) then
        P.P_DamageMobj(newmobj, actor, actor, 10000)
        return
    end
    newmobj.target = actor.target
    P.A_SkullAttack(newmobj)
end

--- Spits a lost soul at the target of a pain elemental.
function P.A_PainAttack(actor)
    if not actor.target then
        return
    end
    P.A_FaceTarget(actor)
    P.A_PainShootSkull(actor, actor.angle)
end

--- Releases three lost souls when a pain elemental dies.
function P.A_PainDie(actor)
    P.A_Fall(actor)
    P.A_PainShootSkull(actor, P.angWrap(actor.angle + P.ANG90))
    P.A_PainShootSkull(actor, P.angWrap(actor.angle + P.ANG180))
    P.A_PainShootSkull(actor, P.angWrap(actor.angle + P.ANG270))
end

--- Plays the death sound of the actor.
function P.A_Scream(actor)
    local sound = infoOf(actor).deathsound
    if not sound then
        return
    end
    if sound == "sfx_podth1" or sound == "sfx_podth2" or sound == "sfx_podth3" then
        sound = "sfx_podth" .. tostring(1 + P.P_Random() % 3)
    elseif sound == "sfx_bgdth1" or sound == "sfx_bgdth2" then
        sound = "sfx_bgdth" .. tostring(1 + P.P_Random() % 2)
    end
    if actor.type == Info.MT_SPIDER or actor.type == Info.MT_CYBORG then
        P.S_StartSound(nil, sound)
    else
        P.S_StartSound(actor, sound)
    end
end

--- Plays the gib sound.
function P.A_XScream(actor)
    P.S_StartSound(actor, "sfx_slop")
end

--- Plays the pain sound of the actor.
function P.A_Pain(actor)
    local sound = infoOf(actor).painsound
    if sound then
        P.S_StartSound(actor, sound)
    end
end

--- Lets the corpse be walked over.
function P.A_Fall(actor)
    actor.flags = without(actor.flags, P.MF_SOLID)
end

--- Deals the blast damage of an exploding thing.
function P.A_Explode(thingy)
    P.P_RadiusAttack(thingy, thingy.target, 128)
end

--- Triggers the end of a boss level once its last boss of the type is dead.
function P.A_BossDeath(mo)
    local game = P.game
    local episode = game.gameepisode
    local map = game.gamemap
    if episode == 1 then
        if map ~= 8 or mo.type ~= Info.MT_BRUISER then
            return
        end
    elseif episode == 2 then
        if map ~= 8 or mo.type ~= Info.MT_CYBORG then
            return
        end
    elseif episode == 3 then
        if map ~= 8 or mo.type ~= Info.MT_SPIDER then
            return
        end
    elseif episode == 4 then
        if map == 6 then
            if mo.type ~= Info.MT_CYBORG then
                return
            end
        elseif map == 8 then
            if mo.type ~= Info.MT_SPIDER then
                return
            end
        else
            return
        end
    else
        if map ~= 8 then
            return
        end
    end
    if P.level.player.health <= 0 then
        return
    end
    local mobjs = liveMobjs()
    for i = 1, #mobjs do
        local mo2 = mobjs[i]
        if mo2 ~= mo and not mo2.removed and mo2.type == mo.type and mo2.health > 0 then
            return
        end
    end
    if episode == 1 then
        P.EV_DoFloor({ tag = 666 }, "lowerFloorToLowest")
        return
    end
    if episode == 4 then
        if map == 6 then
            P.EV_DoDoor({ tag = 666 }, "blazeOpen")
            return
        end
        if map == 8 then
            P.EV_DoFloor({ tag = 666 }, "lowerFloorToLowest")
            return
        end
    end
    P.G_ExitLevel()
end

--- Plays the hoof step of the cyberdemon and chases.
function P.A_Hoof(mo)
    P.S_StartSound(mo, "sfx_hoof")
    P.A_Chase(mo)
end

--- Plays the metal step and chases.
function P.A_Metal(mo)
    P.S_StartSound(mo, "sfx_metal")
    P.A_Chase(mo)
end

--- Plays the step of the arachnotron and chases.
function P.A_BabyMetal(mo)
    P.S_StartSound(mo, "sfx_bspwlk")
    P.A_Chase(mo)
end

--- Collects the spawn targets of the boss brain and plays its wake sound.
function P.A_BrainAwake(mo)
    local level = P.level
    level.braintargets = {}
    level.braintargeton = 0
    local mobjs = liveMobjs()
    for i = 1, #mobjs do
        local m = mobjs[i]
        if not m.removed and m.type == Info.MT_BOSSTARGET then
            level.braintargets[#level.braintargets + 1] = m
        end
    end
    P.S_StartSound(nil, "sfx_bossit")
end

--- Plays the pain of the boss brain.
function P.A_BrainPain(mo)
    P.S_StartSound(nil, "sfx_bospn")
end

--- Spawns an exploding rocket of the boss brain death.
local function brainRocket(x, y)
    local z = 128 / 65536 + P.P_Random() * 2
    local th = P.P_SpawnMobj(x, y, z, Info.MT_ROCKET)
    th.momz = P.P_Random() / 128
    P.P_SetMobjState(th, Info.S_BRAINEXPLODE1)
    th.tics = th.tics - P.P_Random() % 8
    if th.tics < 1 then
        th.tics = 1
    end
end

--- Fills the wall of the boss brain with explosions.
function P.A_BrainScream(mo)
    local x = mo.x - 196
    while x < mo.x + 320 do
        brainRocket(x, mo.y - 320)
        x = x + 8
    end
    P.S_StartSound(nil, "sfx_bosdth")
end

--- Adds one explosion to the dying boss brain.
function P.A_BrainExplode(mo)
    local x = mo.x + P.P_RandomDiff() / 32
    brainRocket(x, mo.y)
end

--- Ends the level when the boss brain dies.
function P.A_BrainDie(mo)
    P.G_ExitLevel()
end

--- Spits a cube of the boss brain toward the next spawn target.
function P.A_BrainSpit(mo)
    local level = P.level
    if level.brainEasy == 1 then
        level.brainEasy = 0
    else
        level.brainEasy = 1
    end
    if P.game.gameskill <= P.sk_easy and level.brainEasy == 0 then
        return
    end
    local targets = level.braintargets
    local targ = targets[level.braintargeton + 1]
    level.braintargeton = (level.braintargeton + 1) % #targets
    local newmobj = P.P_SpawnMissile(mo, targ, Info.MT_SPAWNSHOT)
    newmobj.target = targ
    newmobj.reactiontime = P.trunc(P.trunc((targ.y - mo.y) / newmobj.momy) / Info.stateTics[newmobj.state])
    P.S_StartSound(nil, "sfx_bospit")
end

--- Plays the flight of a spawn cube and keeps it flying.
function P.A_SpawnSound(mo)
    P.S_StartSound(mo, "sfx_boscub")
    P.A_SpawnFly(mo)
end

--- Lands a spawn cube on its target and spawns a monster there.
function P.A_SpawnFly(mo)
    mo.reactiontime = mo.reactiontime - 1
    if mo.reactiontime ~= 0 then
        return
    end
    local targ = mo.target
    local fog = P.P_SpawnMobj(targ.x, targ.y, targ.z, Info.MT_SPAWNFIRE)
    P.S_StartSound(fog, "sfx_telept")
    local r = P.P_Random()
    local kind
    if r < 50 then
        kind = Info.MT_TROOP
    elseif r < 90 then
        kind = Info.MT_SERGEANT
    elseif r < 120 then
        kind = Info.MT_SHADOWS
    elseif r < 130 then
        kind = Info.MT_PAIN
    elseif r < 160 then
        kind = Info.MT_HEAD
    elseif r < 162 then
        kind = Info.MT_VILE
    elseif r < 172 then
        kind = Info.MT_UNDEAD
    elseif r < 192 then
        kind = Info.MT_BABY
    elseif r < 222 then
        kind = Info.MT_FATSO
    elseif r < 246 then
        kind = Info.MT_KNIGHT
    else
        kind = Info.MT_BRUISER
    end
    local newmobj = P.P_SpawnMobj(targ.x, targ.y, targ.z, kind)
    if P.P_LookForPlayers(newmobj, true) then
        P.P_SetMobjState(newmobj, infoOf(newmobj).seestate)
    end
    P.P_TeleportMove(newmobj, newmobj.x, newmobj.y)
    P.P_RemoveMobj(mo)
end

--- Plays the death scream of the player.
function P.A_PlayerScream(mo)
    P.S_StartSound(mo, "sfx_pldeth")
end

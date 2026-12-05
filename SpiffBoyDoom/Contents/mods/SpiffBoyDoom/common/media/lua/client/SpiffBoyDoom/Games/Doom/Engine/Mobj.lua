-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"

local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local floor = math.floor

P.MTF_EASY = 1
P.MTF_NORMAL = 2
P.MTF_HARD = 4
P.MTF_AMBUSH = 8
P.CF_NOCLIP = 1
P.CF_GODMODE = 2
P.CF_NOMOMENTUM = 4
P.sk_baby = 0
P.sk_easy = 1
P.sk_medium = 2
P.sk_hard = 3
P.sk_nightmare = 4

local MAXMOVE = 30
local STOPSPEED = 4096 / 65536
local FRICTION = 59392 / 65536
local NOT_IN_SHAREWARE = { [68] = true, [64] = true, [88] = true, [89] = true, [69] = true, [67] = true, [71] = true, [65] = true, [66] = true, [84] = true }

local typeByDoomednum = nil

--- Returns the mobj type number whose map thing number is the given one, or nil.
local function typeOfDoomednum(doomednum)
    if not typeByDoomednum then
        typeByDoomednum = {}
        for t = 0, Info.NUMMOBJTYPES - 1 do
            local number = Info.mobjinfo[t].doomednum
            if number ~= -1 and typeByDoomednum[number] == nil then
                typeByDoomednum[number] = t
            end
        end
    end
    return typeByDoomednum[doomednum]
end

--- Returns the C bitwise and of a play random value with 3.
local function random3()
    return P.P_Random() % 4
end

--- Sets the state of a mobj, running the actions of zero tic states in a row; false when the mobj was removed.
function P.P_SetMobjState(mobj, state)
    repeat
        if state == Info.S_NULL then
            mobj.state = Info.S_NULL
            P.P_RemoveMobj(mobj)
            return false
        end
        mobj.state = state
        mobj.tics = Info.stateTics[state]
        mobj.sprite = Info.stateSprite[state]
        mobj.frame = Info.stateFrame[state]
        local action = Info.stateAction[state]
        if action then
            P[action](mobj)
            if mobj.removed then
                return false
            end
        end
        state = Info.stateNext[state]
    until mobj.tics ~= 0
    return true
end

--- Stops a missile and sets it to its death state with its death sound.
function P.P_ExplodeMissile(mo)
    mo.momx = 0
    mo.momy = 0
    mo.momz = 0
    local info = Info.mobjinfo[mo.type]
    P.P_SetMobjState(mo, info.deathstate)
    mo.tics = mo.tics - random3()
    if mo.tics < 1 then
        mo.tics = 1
    end
    mo.flags = P.flagClear(mo.flags, P.MF_MISSILE)
    if info.deathsound then
        P.S_StartSound(mo, info.deathsound)
    end
end

--- Moves a mobj horizontally by its momentum with collision, sliding, missile explosions and friction.
function P.P_XYMovement(mo)
    local info = Info.mobjinfo[mo.type]
    if mo.momx == 0 and mo.momy == 0 then
        if (floor(mo.flags / P.MF_SKULLFLY) % 2 == 1) then
            mo.flags = P.flagClear(mo.flags, P.MF_SKULLFLY)
            mo.momx = 0
            mo.momy = 0
            mo.momz = 0
            P.P_SetMobjState(mo, info.spawnstate)
        end
        return
    end
    local player = mo.player
    if mo.momx > MAXMOVE then
        mo.momx = MAXMOVE
    elseif mo.momx < -MAXMOVE then
        mo.momx = -MAXMOVE
    end
    if mo.momy > MAXMOVE then
        mo.momy = MAXMOVE
    elseif mo.momy < -MAXMOVE then
        mo.momy = -MAXMOVE
    end
    local xmove = mo.momx
    local ymove = mo.momy
    repeat
        local ptryx, ptryy
        if xmove > MAXMOVE / 2 or ymove > MAXMOVE / 2 then
            ptryx = mo.x + xmove / 2
            ptryy = mo.y + ymove / 2
            xmove = xmove / 2
            ymove = ymove / 2
        else
            ptryx = mo.x + xmove
            ptryy = mo.y + ymove
            xmove = 0
            ymove = 0
        end
        if not P.P_TryMove(mo, ptryx, ptryy) then
            if mo.player then
                P.P_SlideMove(mo)
            elseif (floor(mo.flags / P.MF_MISSILE) % 2 == 1) then
                local ceilingline = P.ceilingline
                if ceilingline and ceilingline.backsector ~= nil and P.level.sectors[ceilingline.backsector].ceilingpic == P.SKYFLATNAME then
                    P.P_RemoveMobj(mo)
                    return
                end
                P.P_ExplodeMissile(mo)
            else
                mo.momx = 0
                mo.momy = 0
            end
        end
        if mo.removed then
            return
        end
    until xmove == 0 and ymove == 0
    if player and (floor(player.cheats / P.CF_NOMOMENTUM) % 2 == 1) then
        mo.momx = 0
        mo.momy = 0
        return
    end
    if (floor(mo.flags / P.MF_MISSILE) % 2 == 1) or (floor(mo.flags / P.MF_SKULLFLY) % 2 == 1) then
        return
    end
    if mo.z > mo.floorz then
        return
    end
    if (floor(mo.flags / P.MF_CORPSE) % 2 == 1) then
        if mo.momx > 0.25 or mo.momx < -0.25 or mo.momy > 0.25 or mo.momy < -0.25 then
            if mo.floorz ~= P.mobjSector(mo).floorheight then
                return
            end
        end
    end
    if mo.momx > -STOPSPEED and mo.momx < STOPSPEED and mo.momy > -STOPSPEED and mo.momy < STOPSPEED
        and (not player or (player.cmd.forwardmove == 0 and player.cmd.sidemove == 0)) then
        if player and player.mo.state >= Info.S_PLAY_RUN1 and player.mo.state < Info.S_PLAY_RUN1 + 4 then
            P.P_SetMobjState(player.mo, Info.S_PLAY)
        end
        mo.momx = 0
        mo.momy = 0
    else
        mo.momx = mo.momx * FRICTION
        mo.momy = mo.momy * FRICTION
    end
end

--- Moves a mobj vertically by its momentum with gravity, floating toward its target and floor and ceiling hits.
function P.P_ZMovement(mo)
    if mo.player and mo.z < mo.floorz then
        mo.player.viewheight = mo.player.viewheight - (mo.floorz - mo.z)
        mo.player.deltaviewheight = (P.VIEWHEIGHT - mo.player.viewheight) / 8
    end
    mo.z = mo.z + mo.momz
    if (floor(mo.flags / P.MF_FLOAT) % 2 == 1) and mo.target then
        if not (floor(mo.flags / P.MF_SKULLFLY) % 2 == 1) and not (floor(mo.flags / P.MF_INFLOAT) % 2 == 1) then
            local dist = P.P_AproxDistance(mo.x - mo.target.x, mo.y - mo.target.y)
            local delta = (mo.target.z + mo.height / 2) - mo.z
            if delta < 0 and dist < -(delta * 3) then
                mo.z = mo.z - P.FLOATSPEED
            elseif delta > 0 and dist < delta * 3 then
                mo.z = mo.z + P.FLOATSPEED
            end
        end
    end
    if mo.z <= mo.floorz then
        if (floor(mo.flags / P.MF_SKULLFLY) % 2 == 1) then
            mo.momz = -mo.momz
        end
        if mo.momz < 0 then
            if mo.player and mo.momz < -P.GRAVITY * 8 then
                mo.player.deltaviewheight = mo.momz / 8
                P.S_StartSound(mo, "sfx_oof")
            end
            mo.momz = 0
        end
        mo.z = mo.floorz
        if (floor(mo.flags / P.MF_MISSILE) % 2 == 1) and not (floor(mo.flags / P.MF_NOCLIP) % 2 == 1) then
            P.P_ExplodeMissile(mo)
            return
        end
    elseif not (floor(mo.flags / P.MF_NOGRAVITY) % 2 == 1) then
        if mo.momz == 0 then
            mo.momz = -P.GRAVITY * 2
        else
            mo.momz = mo.momz - P.GRAVITY
        end
    end
    if mo.z + mo.height > mo.ceilingz then
        if mo.momz > 0 then
            mo.momz = 0
        end
        mo.z = mo.ceilingz - mo.height
        if (floor(mo.flags / P.MF_SKULLFLY) % 2 == 1) then
            mo.momz = -mo.momz
        end
        if (floor(mo.flags / P.MF_MISSILE) % 2 == 1) and not (floor(mo.flags / P.MF_NOCLIP) % 2 == 1) then
            P.P_ExplodeMissile(mo)
            return
        end
    end
end

--- Respawns a dead monster at its spawn point in nightmare skill, with teleport fogs.
function P.P_NightmareRespawn(mobj)
    local mthing = mobj.spawnpoint
    local x = mthing.x
    local y = mthing.y
    if not P.P_CheckPosition(mobj, x, y) then
        return
    end
    local mo = P.P_SpawnMobj(mobj.x, mobj.y, P.mobjSector(mobj).floorheight, Info.MT_TFOG)
    P.S_StartSound(mo, "sfx_telept")
    local ss = P.R_PointInSubsector(x, y)
    mo = P.P_SpawnMobj(x, y, P.level.sectors[ss.sector].floorheight, Info.MT_TFOG)
    P.S_StartSound(mo, "sfx_telept")
    local z = P.ONFLOORZ
    if (floor(Info.mobjinfo[mobj.type].flags / P.MF_SPAWNCEILING) % 2 == 1) then
        z = P.ONCEILINGZ
    end
    mo = P.P_SpawnMobj(x, y, z, mobj.type)
    mo.spawnpoint = mobj.spawnpoint
    mo.angle = P.angWrap(P.ANG45 * P.trunc(mthing.angle / 45))
    if (floor(mthing.options / P.MTF_AMBUSH) % 2 == 1) then
        mo.flags = P.flagSet(mo.flags, P.MF_AMBUSH)
    end
    mo.reactiontime = 18
    P.P_RemoveMobj(mobj)
end

--- Runs one tic of a mobj: movement, state countdown and nightmare respawn.
function P.P_MobjThinker(mobj)
    if mobj.momx ~= 0 or mobj.momy ~= 0 or (floor(mobj.flags / P.MF_SKULLFLY) % 2 == 1) then
        P.P_XYMovement(mobj)
        if mobj.removed then
            return
        end
    end
    if mobj.z ~= mobj.floorz or mobj.momz ~= 0 then
        P.P_ZMovement(mobj)
        if mobj.removed then
            return
        end
    end
    if mobj.tics ~= -1 then
        mobj.tics = mobj.tics - 1
        if mobj.tics == 0 then
            P.P_SetMobjState(mobj, Info.stateNext[mobj.state])
        end
    else
        if not (floor(mobj.flags / P.MF_COUNTKILL) % 2 == 1) then
            return
        end
        if not P.game.respawnmonsters then
            return
        end
        mobj.movecount = mobj.movecount + 1
        if mobj.movecount < 12 * 35 then
            return
        end
        if P.level.leveltime % 32 ~= 0 then
            return
        end
        if P.P_Random() > 4 then
            return
        end
        P.P_NightmareRespawn(mobj)
    end
end

--- Creates a mobj of the given type at the given position (z may be P.ONFLOORZ or P.ONCEILINGZ) and adds it to the level.
function P.P_SpawnMobj(x, y, z, type)
    local level = P.level
    local info = Info.mobjinfo[type]
    local id = level.nextMobjId
    level.nextMobjId = id + 1
    local mobj = {
        id = id,
        type = type,
        x = x,
        y = y,
        z = 0,
        angle = 0,
        radius = info.radius,
        height = info.height,
        flags = info.flags,
        health = info.spawnhealth,
        momx = 0,
        momy = 0,
        momz = 0,
        floorz = 0,
        ceilingz = 0,
        movedir = 0,
        movecount = 0,
        reactiontime = 0,
        threshold = 0,
        validcount = 0,
        removed = false,
    }
    if P.game.gameskill ~= P.sk_nightmare then
        mobj.reactiontime = info.reactiontime
    end
    mobj.lastlook = P.P_Random() % 4
    local st = info.spawnstate
    mobj.state = st
    mobj.tics = Info.stateTics[st]
    mobj.sprite = Info.stateSprite[st]
    mobj.frame = Info.stateFrame[st]
    level.mobjs[#level.mobjs + 1] = mobj
    P.P_SetThingPosition(mobj)
    local sector = P.mobjSector(mobj)
    mobj.floorz = sector.floorheight
    mobj.ceilingz = sector.ceilingheight
    if z == P.ONFLOORZ then
        mobj.z = mobj.floorz
    elseif z == P.ONCEILINGZ then
        mobj.z = mobj.ceilingz - info.height
    else
        mobj.z = z
    end
    return mobj
end

--- Removes a mobj from the level: unlinks it, marks it removed and takes it out of the mobj list.
function P.P_RemoveMobj(mobj)
    if mobj.removed then
        return
    end
    P.P_UnsetThingPosition(mobj)
    mobj.removed = true
    local mobjs = P.level.mobjs
    for i = #mobjs, 1, -1 do
        if mobjs[i] == mobj then
            table.remove(mobjs, i)
            break
        end
    end
end

--- Spawns the player body at a player start and readies the player for play.
function P.P_SpawnPlayer(mthing)
    local p = P.game.player
    if p.playerstate == P.PST_REBORN then
        P.G_PlayerReborn(p)
    end
    local mobj = P.P_SpawnMobj(mthing.x, mthing.y, P.ONFLOORZ, Info.MT_PLAYER)
    mobj.angle = P.angWrap(P.ANG45 * P.trunc(mthing.angle / 45))
    mobj.player = p
    mobj.health = p.health
    p.mo = mobj
    p.playerstate = P.PST_LIVE
    p.refire = 0
    p.message = nil
    p.damagecount = 0
    p.bonuscount = 0
    p.extralight = 0
    p.fixedcolormap = 0
    p.viewheight = P.VIEWHEIGHT
    P.P_SetupPsprites(p)
end

--- Spawns the mobj of a map thing when the skill and play mode want it; player 1 start spawns the player.
function P.P_SpawnMapThing(mthing)
    if mthing.type == 11 then
        return
    end
    if mthing.type <= 4 then
        if mthing.type == 1 then
            P.P_SpawnPlayer(mthing)
        end
        return
    end
    if P.flagOn(mthing.options, 16) then
        return
    end
    local skill = P.game.gameskill
    local bit
    if skill == P.sk_baby then
        bit = 1
    elseif skill == P.sk_nightmare then
        bit = 4
    else
        bit = 2 ^ (skill - 1)
    end
    if not (floor(mthing.options / bit) % 2 == 1) then
        return
    end
    local t = typeOfDoomednum(mthing.type)
    if t == nil then
        error("SpiffBoyDoom: P_SpawnMapThing unknown type " .. tostring(mthing.type) .. " at (" .. tostring(mthing.x) .. ", " .. tostring(mthing.y) .. ")")
    end
    local z = P.ONFLOORZ
    if (floor(Info.mobjinfo[t].flags / P.MF_SPAWNCEILING) % 2 == 1) then
        z = P.ONCEILINGZ
    end
    local mobj = P.P_SpawnMobj(mthing.x, mthing.y, z, t)
    mobj.spawnpoint = { x = mthing.x, y = mthing.y, angle = mthing.angle, type = mthing.type, options = mthing.options }
    if mobj.tics > 0 then
        mobj.tics = 1 + (P.P_Random() % mobj.tics)
    end
    if (floor(mobj.flags / P.MF_COUNTKILL) % 2 == 1) then
        P.level.totalkills = P.level.totalkills + 1
    end
    if (floor(mobj.flags / P.MF_COUNTITEM) % 2 == 1) then
        P.level.totalitems = P.level.totalitems + 1
    end
    mobj.angle = P.angWrap(P.ANG45 * P.trunc(mthing.angle / 45))
    if (floor(mthing.options / P.MTF_AMBUSH) % 2 == 1) then
        mobj.flags = P.flagSet(mobj.flags, P.MF_AMBUSH)
    end
end

--- Returns true when the map thing number belongs to a monster the shareware game never spawns.
function P.P_IsRegisteredOnlyThing(doomednum)
    return NOT_IN_SHAREWARE[doomednum] == true
end

--- Spawns a bullet puff at a point, smaller for melee attacks.
function P.P_SpawnPuff(x, y, z)
    z = z + P.P_RandomDiff() / 64
    local th = P.P_SpawnMobj(x, y, z, Info.MT_PUFF)
    th.momz = 1
    th.tics = th.tics - random3()
    if th.tics < 1 then
        th.tics = 1
    end
    if P.attackrange == P.MELEERANGE then
        P.P_SetMobjState(th, Info.S_PUFF3)
    end
end

--- Spawns blood at a point, smaller for smaller damage.
function P.P_SpawnBlood(x, y, z, damage)
    z = z + P.P_RandomDiff() / 64
    local th = P.P_SpawnMobj(x, y, z, Info.MT_BLOOD)
    th.momz = 2
    th.tics = th.tics - random3()
    if th.tics < 1 then
        th.tics = 1
    end
    if damage <= 12 and damage >= 9 then
        P.P_SetMobjState(th, Info.S_BLOOD2)
    elseif damage < 9 then
        P.P_SetMobjState(th, Info.S_BLOOD3)
    end
end

--- Moves a new missile half a step forward and explodes it at once when that spot is blocked.
function P.P_CheckMissileSpawn(th)
    th.tics = th.tics - random3()
    if th.tics < 1 then
        th.tics = 1
    end
    th.x = th.x + th.momx / 2
    th.y = th.y + th.momy / 2
    th.z = th.z + th.momz / 2
    if not P.P_TryMove(th, th.x, th.y) then
        P.P_ExplodeMissile(th)
    end
end

--- Fires a missile of the given type from source toward dest and returns it.
function P.P_SpawnMissile(source, dest, type)
    local th = P.P_SpawnMobj(source.x, source.y, source.z + 32, type)
    local info = Info.mobjinfo[type]
    if info.seesound then
        P.S_StartSound(th, info.seesound)
    end
    th.target = source
    local an = P.R_PointToAngle2(source.x, source.y, dest.x, dest.y)
    if (floor(dest.flags / P.MF_SHADOW) % 2 == 1) then
        an = P.angWrap(an + P.P_RandomDiff() * 1048576)
    end
    th.angle = an
    th.momx = info.speed * P.cosine(an)
    th.momy = info.speed * P.sine(an)
    local dist = P.P_AproxDistance(dest.x - source.x, dest.y - source.y)
    dist = P.trunc(dist / info.speed)
    if dist < 1 then
        dist = 1
    end
    th.momz = (dest.z - source.z) / dist
    P.P_CheckMissileSpawn(th)
    return th
end

--- Fires a missile of the given type from the player, aimed with autoaim at the nearest target in line.
function P.P_SpawnPlayerMissile(source, type)
    local an = source.angle
    local slope = P.P_AimLineAttack(source, an, 1024)
    if not P.linetarget then
        an = P.angWrap(an + 67108864)
        slope = P.P_AimLineAttack(source, an, 1024)
        if not P.linetarget then
            an = P.angWrap(an - 134217728)
            slope = P.P_AimLineAttack(source, an, 1024)
        end
        if not P.linetarget then
            an = source.angle
            slope = 0
        end
    end
    local th = P.P_SpawnMobj(source.x, source.y, source.z + 32, type)
    local info = Info.mobjinfo[type]
    if info.seesound then
        P.S_StartSound(th, info.seesound)
    end
    th.target = source
    th.angle = an
    th.momx = info.speed * P.cosine(an)
    th.momy = info.speed * P.sine(an)
    th.momz = info.speed * slope
    P.P_CheckMissileSpawn(th)
end

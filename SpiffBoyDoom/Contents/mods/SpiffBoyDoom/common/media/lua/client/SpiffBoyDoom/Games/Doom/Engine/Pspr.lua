-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"

local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local floor = math.floor

P.wp_fist = 0
P.wp_pistol = 1
P.wp_shotgun = 2
P.wp_chaingun = 3
P.wp_missile = 4
P.wp_plasma = 5
P.wp_bfg = 6
P.wp_chainsaw = 7
P.wp_supershotgun = 8
P.NUMWEAPONS = 9
P.wp_nochange = 10

P.am_clip = 0
P.am_shell = 1
P.am_cell = 2
P.am_misl = 3
P.NUMAMMO = 4
P.am_noammo = 5

P.ps_weapon = 1
P.ps_flash = 2
P.NUMPSPRITES = 2

P.PST_LIVE = 0
P.PST_DEAD = 1
P.PST_REBORN = 2

P.BT_ATTACK = 1
P.BT_USE = 2

P.LOWERSPEED = 6
P.RAISESPEED = 6
P.WEAPONBOTTOM = 128
P.WEAPONTOP = 32
P.BFGCELLS = 40

P.weaponinfo = {
    [0] = { ammo = P.am_noammo, upstate = Info.S_PUNCHUP, downstate = Info.S_PUNCHDOWN, readystate = Info.S_PUNCH, atkstate = Info.S_PUNCH1, flashstate = Info.S_NULL },
    { ammo = P.am_clip, upstate = Info.S_PISTOLUP, downstate = Info.S_PISTOLDOWN, readystate = Info.S_PISTOL, atkstate = Info.S_PISTOL1, flashstate = Info.S_PISTOLFLASH },
    { ammo = P.am_shell, upstate = Info.S_SGUNUP, downstate = Info.S_SGUNDOWN, readystate = Info.S_SGUN, atkstate = Info.S_SGUN1, flashstate = Info.S_SGUNFLASH1 },
    { ammo = P.am_clip, upstate = Info.S_CHAINUP, downstate = Info.S_CHAINDOWN, readystate = Info.S_CHAIN, atkstate = Info.S_CHAIN1, flashstate = Info.S_CHAINFLASH1 },
    { ammo = P.am_misl, upstate = Info.S_MISSILEUP, downstate = Info.S_MISSILEDOWN, readystate = Info.S_MISSILE, atkstate = Info.S_MISSILE1, flashstate = Info.S_MISSILEFLASH1 },
    { ammo = P.am_cell, upstate = Info.S_PLASMAUP, downstate = Info.S_PLASMADOWN, readystate = Info.S_PLASMA, atkstate = Info.S_PLASMA1, flashstate = Info.S_PLASMAFLASH1 },
    { ammo = P.am_cell, upstate = Info.S_BFGUP, downstate = Info.S_BFGDOWN, readystate = Info.S_BFG, atkstate = Info.S_BFG1, flashstate = Info.S_BFGFLASH1 },
    { ammo = P.am_noammo, upstate = Info.S_SAWUP, downstate = Info.S_SAWDOWN, readystate = Info.S_SAW, atkstate = Info.S_SAW1, flashstate = Info.S_NULL },
    { ammo = P.am_shell, upstate = Info.S_DSGUNUP, downstate = Info.S_DSGUNDOWN, readystate = Info.S_DSGUN, atkstate = Info.S_DSGUN1, flashstate = Info.S_DSGUNFLASH1 },
}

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

--- Sets a player sprite to a state and runs the states of zero tics that follow, calling their weapon actions.
function P.P_SetPsprite(player, position, stnum)
    local psp = player.psprites[position]
    repeat
        if stnum == 0 or stnum == false then
            psp.state = false
            break
        end
        psp.state = stnum
        psp.tics = Info.stateTics[stnum]
        if Info.stateMisc1[stnum] ~= 0 then
            psp.sx = Info.stateMisc1[stnum]
            psp.sy = Info.stateMisc2[stnum]
        end
        local action = Info.stateAction[stnum]
        if action then
            P[action](player, psp)
            if not psp.state then
                break
            end
        end
        stnum = Info.stateNext[psp.state]
    until psp.tics ~= 0
end

--- Computes the sideways swing of the weapon from the bob of the player.
function P.P_CalcSwing(player)
    local swing = player.bob
    local leveltime = P.level.leveltime
    local angle = (117 * leveltime) % 8192
    P.swingx = swing * P.finesine[angle]
    angle = (117 * leveltime + 4096) % 8192
    P.swingy = -(P.swingx * P.finesine[angle])
end

--- Starts raising the pending weapon from the bottom of the screen.
function P.P_BringUpWeapon(player)
    if player.pendingweapon == P.wp_nochange then
        player.pendingweapon = player.readyweapon
    end
    if player.pendingweapon == P.wp_chainsaw then
        P.S_StartSound(player.mo, "sfx_sawup")
    end
    local newstate = P.weaponinfo[player.pendingweapon].upstate
    player.pendingweapon = P.wp_nochange
    player.psprites[P.ps_weapon].sy = P.WEAPONBOTTOM
    P.P_SetPsprite(player, P.ps_weapon, newstate)
end

--- Returns true when the ready weapon has the ammo to fire; otherwise picks another weapon and lowers this one.
function P.P_CheckAmmo(player)
    local ammo = P.weaponinfo[player.readyweapon].ammo
    local count = 1
    if player.readyweapon == P.wp_bfg then
        count = P.BFGCELLS
    elseif player.readyweapon == P.wp_supershotgun then
        count = 2
    end
    if ammo == P.am_noammo or player.ammo[ammo] >= count then
        return true
    end
    if player.weaponowned[P.wp_chaingun] and player.ammo[P.am_clip] > 0 then
        player.pendingweapon = P.wp_chaingun
    elseif player.weaponowned[P.wp_shotgun] and player.ammo[P.am_shell] > 0 then
        player.pendingweapon = P.wp_shotgun
    elseif player.ammo[P.am_clip] > 0 then
        player.pendingweapon = P.wp_pistol
    elseif player.weaponowned[P.wp_chainsaw] then
        player.pendingweapon = P.wp_chainsaw
    elseif player.weaponowned[P.wp_missile] and player.ammo[P.am_misl] > 0 then
        player.pendingweapon = P.wp_missile
    else
        player.pendingweapon = P.wp_fist
    end
    P.P_SetPsprite(player, P.ps_weapon, P.weaponinfo[player.readyweapon].downstate)
    return false
end

--- Fires the ready weapon when it has ammo, and alerts the monsters that hear it.
function P.P_FireWeapon(player)
    if not P.P_CheckAmmo(player) then
        return
    end
    P.P_SetMobjState(player.mo, Info.S_PLAY_ATK1)
    local newstate = P.weaponinfo[player.readyweapon].atkstate
    P.P_SetPsprite(player, P.ps_weapon, newstate)
    P.P_NoiseAlert(player.mo, player.mo)
end

--- Lowers the ready weapon, as when the player dies.
function P.P_DropWeapon(player)
    P.P_SetPsprite(player, P.ps_weapon, P.weaponinfo[player.readyweapon].downstate)
end

--- Holds the weapon ready: switches weapon when asked, fires on attack, bobs otherwise.
function P.A_WeaponReady(player, psp)
    if player.mo.state == Info.S_PLAY_ATK1 or player.mo.state == Info.S_PLAY_ATK2 then
        P.P_SetMobjState(player.mo, Info.S_PLAY)
    end
    if player.readyweapon == P.wp_chainsaw and psp.state == Info.S_SAW then
        P.S_StartSound(player.mo, "sfx_sawidl")
    end
    if player.pendingweapon ~= P.wp_nochange or player.health == 0 then
        P.P_SetPsprite(player, P.ps_weapon, P.weaponinfo[player.readyweapon].downstate)
        return
    end
    if has(player.cmd.buttons, P.BT_ATTACK) then
        if not player.attackdown or (player.readyweapon ~= P.wp_missile and player.readyweapon ~= P.wp_bfg) then
            player.attackdown = true
            P.P_FireWeapon(player)
            return
        end
    else
        player.attackdown = false
    end
    local angle = (128 * P.level.leveltime) % 8192
    psp.sx = 1 + player.bob * P.finecosine[angle]
    angle = angle % 4096
    psp.sy = P.WEAPONTOP + player.bob * P.finesine[angle]
end

--- Fires again while the attack button stays down, otherwise checks the ammo.
function P.A_ReFire(player, psp)
    if has(player.cmd.buttons, P.BT_ATTACK) and player.pendingweapon == P.wp_nochange and player.health ~= 0 then
        player.refire = player.refire + 1
        P.P_FireWeapon(player)
    else
        player.refire = 0
        P.P_CheckAmmo(player)
    end
end

--- Checks the ammo after a shot.
function P.A_CheckReload(player, psp)
    P.P_CheckAmmo(player)
end

--- Lowers the weapon, then brings up the pending one.
function P.A_Lower(player, psp)
    psp.sy = psp.sy + P.LOWERSPEED
    if psp.sy < P.WEAPONBOTTOM then
        return
    end
    if player.playerstate == P.PST_DEAD then
        psp.sy = P.WEAPONBOTTOM
        return
    end
    if player.health == 0 then
        P.P_SetPsprite(player, P.ps_weapon, Info.S_NULL)
        return
    end
    player.readyweapon = player.pendingweapon
    P.P_BringUpWeapon(player)
end

--- Raises the weapon until it is ready.
function P.A_Raise(player, psp)
    psp.sy = psp.sy - P.RAISESPEED
    if psp.sy > P.WEAPONTOP then
        return
    end
    psp.sy = P.WEAPONTOP
    P.P_SetPsprite(player, P.ps_weapon, P.weaponinfo[player.readyweapon].readystate)
end

--- Shows the muzzle flash of the ready weapon.
function P.A_GunFlash(player, psp)
    P.P_SetMobjState(player.mo, Info.S_PLAY_ATK2)
    P.P_SetPsprite(player, P.ps_flash, P.weaponinfo[player.readyweapon].flashstate)
end

--- Punches in front of the player.
function P.A_Punch(player, psp)
    local damage = (P.P_Random() % 10 + 1) * 2
    if player.powers[P.pw_strength] ~= 0 then
        damage = damage * 10
    end
    local mo = player.mo
    local angle = P.angWrap(mo.angle + P.P_RandomDiff() * 262144)
    local slope = P.P_AimLineAttack(mo, angle, P.MELEERANGE)
    P.P_LineAttack(mo, angle, P.MELEERANGE, slope, damage)
    local target = P.linetarget
    if target then
        P.S_StartSound(mo, "sfx_punch")
        mo.angle = P.R_PointToAngle2(mo.x, mo.y, target.x, target.y)
    end
end

--- Saws in front of the player and pulls the player toward the victim.
function P.A_Saw(player, psp)
    local damage = 2 * (P.P_Random() % 10 + 1)
    local mo = player.mo
    local angle = P.angWrap(mo.angle + P.P_RandomDiff() * 262144)
    local slope = P.P_AimLineAttack(mo, angle, P.MELEERANGE + 1)
    P.P_LineAttack(mo, angle, P.MELEERANGE + 1, slope, damage)
    local target = P.linetarget
    if not target then
        P.S_StartSound(mo, "sfx_sawful")
        return
    end
    P.S_StartSound(mo, "sfx_sawhit")
    angle = P.R_PointToAngle2(mo.x, mo.y, target.x, target.y)
    local step20 = floor(P.ANG90 / 20)
    local step21 = floor(P.ANG90 / 21)
    local diff = P.angWrap(angle - mo.angle)
    if diff > P.ANG180 then
        if diff < P.TWO32 - step20 then
            mo.angle = P.angWrap(angle + step21)
        else
            mo.angle = P.angWrap(mo.angle - step20)
        end
    else
        if diff > step20 then
            mo.angle = P.angWrap(angle - step21)
        else
            mo.angle = P.angWrap(mo.angle + step20)
        end
    end
    mo.flags = with(mo.flags, P.MF_JUSTATTACKED)
end

--- Fires a rocket.
function P.A_FireMissile(player, psp)
    local ammo = P.weaponinfo[player.readyweapon].ammo
    player.ammo[ammo] = player.ammo[ammo] - 1
    P.P_SpawnPlayerMissile(player.mo, Info.MT_ROCKET)
end

--- Fires a BFG ball.
function P.A_FireBFG(player, psp)
    local ammo = P.weaponinfo[player.readyweapon].ammo
    player.ammo[ammo] = player.ammo[ammo] - P.BFGCELLS
    P.P_SpawnPlayerMissile(player.mo, Info.MT_BFG)
end

--- Fires a plasma ball with one of the two flashes.
function P.A_FirePlasma(player, psp)
    local ammo = P.weaponinfo[player.readyweapon].ammo
    player.ammo[ammo] = player.ammo[ammo] - 1
    P.P_SetPsprite(player, P.ps_flash, P.weaponinfo[player.readyweapon].flashstate + P.P_Random() % 2)
    P.P_SpawnPlayerMissile(player.mo, Info.MT_PLASMA)
end

--- Aims the bullets of the mobj: straight ahead, then a little to each side when nothing is in line.
function P.P_BulletSlope(mo)
    local an = mo.angle
    P.bulletslope = P.P_AimLineAttack(mo, an, 16 * 64)
    if not P.linetarget then
        an = P.angWrap(an + 67108864)
        P.bulletslope = P.P_AimLineAttack(mo, an, 16 * 64)
        if not P.linetarget then
            an = P.angWrap(an - 134217728)
            P.bulletslope = P.P_AimLineAttack(mo, an, 16 * 64)
        end
    end
end

--- Fires one bullet along the bullet slope, spread unless accurate.
function P.P_GunShot(mo, accurate)
    local damage = 5 * (P.P_Random() % 3 + 1)
    local angle = mo.angle
    if not accurate then
        angle = P.angWrap(angle + P.P_RandomDiff() * 262144)
    end
    P.P_LineAttack(mo, angle, P.MISSILERANGE, P.bulletslope, damage)
end

--- Fires the pistol.
function P.A_FirePistol(player, psp)
    P.S_StartSound(player.mo, "sfx_pistol")
    P.P_SetMobjState(player.mo, Info.S_PLAY_ATK2)
    local ammo = P.weaponinfo[player.readyweapon].ammo
    player.ammo[ammo] = player.ammo[ammo] - 1
    P.P_SetPsprite(player, P.ps_flash, P.weaponinfo[player.readyweapon].flashstate)
    P.P_BulletSlope(player.mo)
    P.P_GunShot(player.mo, player.refire == 0)
end

--- Fires the shotgun: seven pellets.
function P.A_FireShotgun(player, psp)
    P.S_StartSound(player.mo, "sfx_shotgn")
    P.P_SetMobjState(player.mo, Info.S_PLAY_ATK2)
    local ammo = P.weaponinfo[player.readyweapon].ammo
    player.ammo[ammo] = player.ammo[ammo] - 1
    P.P_SetPsprite(player, P.ps_flash, P.weaponinfo[player.readyweapon].flashstate)
    P.P_BulletSlope(player.mo)
    for _ = 1, 7 do
        P.P_GunShot(player.mo, false)
    end
end

--- Fires the super shotgun: twenty pellets.
function P.A_FireShotgun2(player, psp)
    P.S_StartSound(player.mo, "sfx_dshtgn")
    P.P_SetMobjState(player.mo, Info.S_PLAY_ATK2)
    local ammo = P.weaponinfo[player.readyweapon].ammo
    player.ammo[ammo] = player.ammo[ammo] - 2
    P.P_SetPsprite(player, P.ps_flash, P.weaponinfo[player.readyweapon].flashstate)
    P.P_BulletSlope(player.mo)
    for _ = 1, 20 do
        local damage = 5 * (P.P_Random() % 3 + 1)
        local angle = P.angWrap(player.mo.angle + P.P_RandomDiff() * 524288)
        local slope = P.bulletslope + P.P_RandomDiff() * 32 / 65536
        P.P_LineAttack(player.mo, angle, P.MISSILERANGE, slope, damage)
    end
end

--- Fires one chaingun bullet with the flash of the current barrel.
function P.A_FireCGun(player, psp)
    P.S_StartSound(player.mo, "sfx_pistol")
    local ammo = P.weaponinfo[player.readyweapon].ammo
    if player.ammo[ammo] == 0 then
        return
    end
    P.P_SetMobjState(player.mo, Info.S_PLAY_ATK2)
    player.ammo[ammo] = player.ammo[ammo] - 1
    P.P_SetPsprite(player, P.ps_flash, P.weaponinfo[player.readyweapon].flashstate + psp.state - Info.S_CHAIN1)
    P.P_BulletSlope(player.mo)
    P.P_GunShot(player.mo, player.refire == 0)
end

--- Turns off the extra light of a muzzle flash.
function P.A_Light0(player, psp)
    player.extralight = 0
end

--- Lights the view a little for a muzzle flash.
function P.A_Light1(player, psp)
    player.extralight = 1
end

--- Lights the view more for a muzzle flash.
function P.A_Light2(player, psp)
    player.extralight = 2
end

--- Sprays the BFG tracers from the shooter through the explosion and damages what they hit.
function P.A_BFGSpray(mo)
    for i = 0, 39 do
        local an = P.angWrap(mo.angle - P.ANG45 + floor(P.ANG90 / 40) * i)
        P.P_AimLineAttack(mo.target, an, 16 * 64)
        local target = P.linetarget
        if target then
            P.P_SpawnMobj(target.x, target.y, target.z + target.height / 4, Info.MT_EXTRABFG)
            local damage = 0
            for _ = 1, 15 do
                damage = damage + P.P_Random() % 8 + 1
            end
            P.P_DamageMobj(target, mo.target, mo.target, damage)
        end
    end
end

--- Plays the charge of the BFG.
function P.A_BFGsound(player, psp)
    P.S_StartSound(player.mo, "sfx_bfg")
end

--- Plays the opening of the super shotgun.
function P.A_OpenShotgun2(player, psp)
    P.S_StartSound(player.mo, "sfx_dbopn")
end

--- Plays the loading of the super shotgun.
function P.A_LoadShotgun2(player, psp)
    P.S_StartSound(player.mo, "sfx_dbload")
end

--- Closes the super shotgun and fires again when the button is held.
function P.A_CloseShotgun2(player, psp)
    P.S_StartSound(player.mo, "sfx_dbcls")
    P.A_ReFire(player, psp)
end

--- Clears the player sprites and raises the ready weapon, at the start of a level.
function P.P_SetupPsprites(player)
    for i = 1, P.NUMPSPRITES do
        player.psprites[i].state = false
    end
    player.pendingweapon = player.readyweapon
    P.P_BringUpWeapon(player)
end

--- Advances the player sprites one tic and keeps the flash on the weapon.
function P.P_MovePsprites(player)
    for i = 1, P.NUMPSPRITES do
        local psp = player.psprites[i]
        if psp.state then
            if psp.tics ~= -1 then
                psp.tics = psp.tics - 1
                if psp.tics == 0 then
                    P.P_SetPsprite(player, i, Info.stateNext[psp.state])
                end
            end
        end
    end
    local weapon = player.psprites[P.ps_weapon]
    local flash = player.psprites[P.ps_flash]
    flash.sx = weapon.sx
    flash.sy = weapon.sy
end

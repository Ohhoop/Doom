-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"

local P = SpiffBoyDoom.Doom.P
local floor = math.floor
local Info = SpiffBoyDoom.Doom.Info

P.PST_LIVE = 0
P.PST_DEAD = 1
P.PST_REBORN = 2
P.BT_ATTACK = 1
P.BT_USE = 2
P.BT_CHANGE = 4
P.BT_WEAPONMASK = 56
P.BT_WEAPONSHIFT = 3
P.BT_SPECIAL = 128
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
P.pw_invulnerability = 0
P.pw_strength = 1
P.pw_invisibility = 2
P.pw_ironfeet = 3
P.pw_allmap = 4
P.pw_infrared = 5
P.NUMPOWERS = 6
P.INVERSECOLORMAP = 32

local MAXBOB = 16
local ANG5 = math.floor(P.ANG90 / 18)
local onground = false

--- Pushes the player body along an angle by the given amount of momentum.
function P.P_Thrust(player, angle, move)
    player.mo.momx = player.mo.momx + move * P.cosine(angle)
    player.mo.momy = player.mo.momy + move * P.sine(angle)
end

--- Computes the view height of the player with the walking bob and the smooth step up.
function P.P_CalcHeight(player)
    local mo = player.mo
    player.bob = (mo.momx * mo.momx + mo.momy * mo.momy) / 4
    if player.bob > MAXBOB then
        player.bob = MAXBOB
    end
    if (floor(player.cheats / P.CF_NOMOMENTUM) % 2 == 1) or not onground then
        player.viewz = mo.z + P.VIEWHEIGHT
        if player.viewz > mo.ceilingz - 4 then
            player.viewz = mo.ceilingz - 4
        end
        player.viewz = mo.z + player.viewheight
        return
    end
    local angle = (409 * P.level.leveltime) % 8192
    local bob = player.bob / 2 * P.finesine[angle]
    if player.playerstate == P.PST_LIVE then
        player.viewheight = player.viewheight + player.deltaviewheight
        if player.viewheight > P.VIEWHEIGHT then
            player.viewheight = P.VIEWHEIGHT
            player.deltaviewheight = 0
        end
        if player.viewheight < P.VIEWHEIGHT / 2 then
            player.viewheight = P.VIEWHEIGHT / 2
            if player.deltaviewheight <= 0 then
                player.deltaviewheight = 1
            end
        end
        if player.deltaviewheight ~= 0 then
            player.deltaviewheight = player.deltaviewheight + 0.25
            if player.deltaviewheight == 0 then
                player.deltaviewheight = 1
            end
        end
    end
    player.viewz = mo.z + player.viewheight + bob
    if player.viewz > mo.ceilingz - 4 then
        player.viewz = mo.ceilingz - 4
    end
end

--- Turns and thrusts the player body from its ticcmd.
function P.P_MovePlayer(player)
    local cmd = player.cmd
    local mo = player.mo
    mo.angle = P.angWrap(mo.angle + cmd.angleturn * 65536)
    onground = mo.z <= mo.floorz
    if cmd.forwardmove ~= 0 and onground then
        P.P_Thrust(player, mo.angle, cmd.forwardmove * 2048 / 65536)
    end
    if cmd.sidemove ~= 0 and onground then
        P.P_Thrust(player, P.angWrap(mo.angle - P.ANG90), cmd.sidemove * 2048 / 65536)
    end
    if (cmd.forwardmove ~= 0 or cmd.sidemove ~= 0) and mo.state == Info.S_PLAY then
        P.P_SetMobjState(mo, Info.S_PLAY_RUN1)
    end
end

--- Runs a tic of a dead player: lowers the view, turns toward the killer, waits for use to be reborn.
function P.P_DeathThink(player)
    P.P_MovePsprites(player)
    if player.viewheight > 6 then
        player.viewheight = player.viewheight - 1
    end
    if player.viewheight < 6 then
        player.viewheight = 6
    end
    player.deltaviewheight = 0
    onground = player.mo.z <= player.mo.floorz
    P.P_CalcHeight(player)
    local mo = player.mo
    if player.attacker and player.attacker ~= mo then
        local angle = P.R_PointToAngle2(mo.x, mo.y, player.attacker.x, player.attacker.y)
        local delta = P.angWrap(angle - mo.angle)
        if delta < ANG5 or delta > P.TWO32 - ANG5 then
            mo.angle = angle
            if player.damagecount > 0 then
                player.damagecount = player.damagecount - 1
            end
        elseif delta < P.ANG180 then
            mo.angle = P.angWrap(mo.angle + ANG5)
        else
            mo.angle = P.angWrap(mo.angle - ANG5)
        end
    elseif player.damagecount > 0 then
        player.damagecount = player.damagecount - 1
    end
    if (floor(player.cmd.buttons / P.BT_USE) % 2 == 1) then
        player.playerstate = P.PST_REBORN
    end
end

--- Counts down a power of the player and returns its new value.
local function countDown(player, power)
    local value = player.powers[power]
    if value > 0 then
        value = value - 1
        player.powers[power] = value
    end
    return value
end

--- Returns true when a power counter keeps its colormap: more than 4 seconds left or blinking on.
local function powerShows(value)
    return value > 4 * 32 or P.flagOn(value, 8)
end

--- Runs a tic of the player: movement, view, sector effects, weapon change, use, weapons and powers.
function P.P_PlayerThink(player)
    local mo = player.mo
    if (floor(player.cheats / P.CF_NOCLIP) % 2 == 1) then
        mo.flags = P.flagSet(mo.flags, P.MF_NOCLIP)
    else
        mo.flags = P.flagClear(mo.flags, P.MF_NOCLIP)
    end
    local cmd = player.cmd
    if (floor(mo.flags / P.MF_JUSTATTACKED) % 2 == 1) then
        cmd.angleturn = 0
        cmd.forwardmove = 100
        cmd.sidemove = 0
        mo.flags = P.flagClear(mo.flags, P.MF_JUSTATTACKED)
    end
    if player.playerstate == P.PST_DEAD then
        P.P_DeathThink(player)
        return
    end
    if mo.reactiontime > 0 then
        mo.reactiontime = mo.reactiontime - 1
    else
        P.P_MovePlayer(player)
    end
    P.P_CalcHeight(player)
    if P.mobjSector(mo).special ~= 0 then
        P.P_PlayerInSpecialSector(player)
    end
    if (floor(cmd.buttons / P.BT_SPECIAL) % 2 == 1) then
        cmd.buttons = 0
    end
    if (floor(cmd.buttons / P.BT_CHANGE) % 2 == 1) then
        local newweapon = math.floor(P.band(cmd.buttons, P.BT_WEAPONMASK) / 8)
        if newweapon == P.wp_fist and player.weaponowned[P.wp_chainsaw]
            and not (player.readyweapon == P.wp_chainsaw and player.powers[P.pw_strength] ~= 0) then
            newweapon = P.wp_chainsaw
        end
        if player.weaponowned[newweapon] and newweapon ~= player.readyweapon then
            if newweapon ~= P.wp_plasma and newweapon ~= P.wp_bfg then
                player.pendingweapon = newweapon
            end
        end
    end
    if (floor(cmd.buttons / P.BT_USE) % 2 == 1) then
        if not player.usedown then
            P.P_UseLines(player)
            player.usedown = true
        end
    else
        player.usedown = false
    end
    P.P_MovePsprites(player)
    if player.powers[P.pw_strength] ~= 0 then
        player.powers[P.pw_strength] = player.powers[P.pw_strength] + 1
    end
    local invulnerability = countDown(player, P.pw_invulnerability)
    if player.powers[P.pw_invisibility] > 0 then
        if countDown(player, P.pw_invisibility) == 0 then
            mo.flags = P.flagClear(mo.flags, P.MF_SHADOW)
        end
    end
    local infrared = countDown(player, P.pw_infrared)
    countDown(player, P.pw_ironfeet)
    if player.damagecount > 0 then
        player.damagecount = player.damagecount - 1
    end
    if player.bonuscount > 0 then
        player.bonuscount = player.bonuscount - 1
    end
    if invulnerability > 0 then
        if powerShows(invulnerability) then
            player.fixedcolormap = P.INVERSECOLORMAP
        else
            player.fixedcolormap = 0
        end
    elseif infrared > 0 then
        if powerShows(infrared) then
            player.fixedcolormap = 1
        else
            player.fixedcolormap = 0
        end
    else
        player.fixedcolormap = 0
    end
end

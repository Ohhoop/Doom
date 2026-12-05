-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/Pspr"
require "SpiffBoyDoom/Games/Doom/Data/Strings"

local P = SpiffBoyDoom.Doom.P
local Info = SpiffBoyDoom.Doom.Info
local Strings = SpiffBoyDoom.Doom.Strings
local floor = math.floor

P.sk_baby = 0
P.sk_easy = 1
P.sk_medium = 2
P.sk_hard = 3
P.sk_nightmare = 4

P.pw_invulnerability = 0
P.pw_strength = 1
P.pw_invisibility = 2
P.pw_ironfeet = 3
P.pw_allmap = 4
P.pw_infrared = 5
P.NUMPOWERS = 6

P.it_bluecard = 0
P.it_yellowcard = 1
P.it_redcard = 2
P.it_blueskull = 3
P.it_yellowskull = 4
P.it_redskull = 5
P.NUMCARDS = 6

P.INVULNTICS = 30 * 35
P.INVISTICS = 60 * 35
P.INFRATICS = 120 * 35
P.IRONTICS = 60 * 35

P.BONUSADD = 6
P.CF_GODMODE = 2
P.maxammo = { [0] = 200, 50, 300, 50 }
P.clipammo = { [0] = 10, 4, 20, 1 }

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

--- Gives the player clips of an ammo type (half a clip for 0) and switches to a better weapon when the ammo was empty; returns true when taken.
function P.P_GiveAmmo(player, ammo, num)
    if ammo == P.am_noammo then
        return false
    end
    if ammo < 0 or ammo > P.NUMAMMO then
        error("SpiffBoyDoom: P_GiveAmmo got the bad ammo type " .. tostring(ammo))
    end
    if player.ammo[ammo] == player.maxammo[ammo] then
        return false
    end
    if num ~= 0 then
        num = num * P.clipammo[ammo]
    else
        num = floor(P.clipammo[ammo] / 2)
    end
    local skill = P.game.gameskill
    if skill == P.sk_baby or skill == P.sk_nightmare then
        num = num * 2
    end
    local oldammo = player.ammo[ammo]
    player.ammo[ammo] = player.ammo[ammo] + num
    if player.ammo[ammo] > player.maxammo[ammo] then
        player.ammo[ammo] = player.maxammo[ammo]
    end
    if oldammo ~= 0 then
        return true
    end
    if ammo == P.am_clip then
        if player.readyweapon == P.wp_fist then
            if player.weaponowned[P.wp_chaingun] then
                player.pendingweapon = P.wp_chaingun
            else
                player.pendingweapon = P.wp_pistol
            end
        end
    elseif ammo == P.am_shell then
        if player.readyweapon == P.wp_fist or player.readyweapon == P.wp_pistol then
            if player.weaponowned[P.wp_shotgun] then
                player.pendingweapon = P.wp_shotgun
            end
        end
    elseif ammo == P.am_cell then
        if player.readyweapon == P.wp_fist or player.readyweapon == P.wp_pistol then
            if player.weaponowned[P.wp_plasma] then
                player.pendingweapon = P.wp_plasma
            end
        end
    elseif ammo == P.am_misl then
        if player.readyweapon == P.wp_fist then
            if player.weaponowned[P.wp_missile] then
                player.pendingweapon = P.wp_missile
            end
        end
    end
    return true
end

--- Gives the player a weapon with its ammo, one clip when dropped and two when found; returns true when anything was taken.
function P.P_GiveWeapon(player, weapon, dropped)
    local gaveammo = false
    local ammo = P.weaponinfo[weapon].ammo
    if ammo ~= P.am_noammo then
        if dropped then
            gaveammo = P.P_GiveAmmo(player, ammo, 1)
        else
            gaveammo = P.P_GiveAmmo(player, ammo, 2)
        end
    end
    local gaveweapon = false
    if not player.weaponowned[weapon] then
        gaveweapon = true
        player.weaponowned[weapon] = true
        player.pendingweapon = weapon
    end
    return gaveweapon or gaveammo
end

--- Heals the player up to 100; returns true when healed.
function P.P_GiveBody(player, num)
    if player.health >= P.MAXHEALTH then
        return false
    end
    player.health = player.health + num
    if player.health > P.MAXHEALTH then
        player.health = P.MAXHEALTH
    end
    player.mo.health = player.health
    return true
end

--- Gives the player green (1) or blue (2) armor; returns true when it is better than the worn one.
function P.P_GiveArmor(player, armortype)
    local hits = armortype * 100
    if player.armorpoints >= hits then
        return false
    end
    player.armortype = armortype
    player.armorpoints = hits
    return true
end

--- Gives the player a key card or skull key.
function P.P_GiveCard(player, card)
    if player.cards[card] then
        return
    end
    player.bonuscount = P.BONUSADD
    player.cards[card] = true
end

--- Gives the player a power up; returns true when taken.
function P.P_GivePower(player, power)
    if power == P.pw_invulnerability then
        player.powers[power] = P.INVULNTICS
        return true
    end
    if power == P.pw_invisibility then
        player.powers[power] = P.INVISTICS
        player.mo.flags = with(player.mo.flags, P.MF_SHADOW)
        return true
    end
    if power == P.pw_infrared then
        player.powers[power] = P.INFRATICS
        return true
    end
    if power == P.pw_ironfeet then
        player.powers[power] = P.IRONTICS
        return true
    end
    if power == P.pw_strength then
        P.P_GiveBody(player, 100)
        player.powers[power] = 1
        return true
    end
    if player.powers[power] ~= 0 then
        return false
    end
    player.powers[power] = 1
    return true
end

--- Gives a key card or skull key, with its message the first time, and returns true.
local function touchCard(player, card, message)
    if not player.cards[card] then
        player.message = message
    end
    P.P_GiveCard(player, card)
    return true
end

local touchers = {}

touchers[Info.SPR_ARM1] = function(player)
    if not P.P_GiveArmor(player, 1) then
        return false
    end
    player.message = Strings.GOTARMOR
    return true
end
touchers[Info.SPR_ARM2] = function(player)
    if not P.P_GiveArmor(player, 2) then
        return false
    end
    player.message = Strings.GOTMEGA
    return true
end
touchers[Info.SPR_BON1] = function(player)
    player.health = player.health + 1
    if player.health > 200 then
        player.health = 200
    end
    player.mo.health = player.health
    player.message = Strings.GOTHTHBONUS
    return true
end
touchers[Info.SPR_BON2] = function(player)
    player.armorpoints = player.armorpoints + 1
    if player.armorpoints > 200 then
        player.armorpoints = 200
    end
    if player.armortype == 0 then
        player.armortype = 1
    end
    player.message = Strings.GOTARMBONUS
    return true
end
touchers[Info.SPR_SOUL] = function(player)
    player.health = player.health + 100
    if player.health > 200 then
        player.health = 200
    end
    player.mo.health = player.health
    player.message = Strings.GOTSUPER
    return true, "sfx_getpow"
end
touchers[Info.SPR_MEGA] = function(player)
    return false
end
touchers[Info.SPR_BKEY] = function(player)
    return touchCard(player, P.it_bluecard, Strings.GOTBLUECARD)
end
touchers[Info.SPR_YKEY] = function(player)
    return touchCard(player, P.it_yellowcard, Strings.GOTYELWCARD)
end
touchers[Info.SPR_RKEY] = function(player)
    return touchCard(player, P.it_redcard, Strings.GOTREDCARD)
end
touchers[Info.SPR_BSKU] = function(player)
    return touchCard(player, P.it_blueskull, Strings.GOTBLUESKUL)
end
touchers[Info.SPR_YSKU] = function(player)
    return touchCard(player, P.it_yellowskull, Strings.GOTYELWSKUL)
end
touchers[Info.SPR_RSKU] = function(player)
    return touchCard(player, P.it_redskull, Strings.GOTREDSKULL)
end
touchers[Info.SPR_STIM] = function(player)
    if not P.P_GiveBody(player, 10) then
        return false
    end
    player.message = Strings.GOTSTIM
    return true
end
touchers[Info.SPR_MEDI] = function(player)
    if not P.P_GiveBody(player, 25) then
        return false
    end
    if player.health < 25 then
        player.message = Strings.GOTMEDINEED
    else
        player.message = Strings.GOTMEDIKIT
    end
    return true
end
touchers[Info.SPR_PINV] = function(player)
    if not P.P_GivePower(player, P.pw_invulnerability) then
        return false
    end
    player.message = Strings.GOTINVUL
    return true, "sfx_getpow"
end
touchers[Info.SPR_PSTR] = function(player)
    if not P.P_GivePower(player, P.pw_strength) then
        return false
    end
    player.message = Strings.GOTBERSERK
    if player.readyweapon ~= P.wp_fist then
        player.pendingweapon = P.wp_fist
    end
    return true, "sfx_getpow"
end
touchers[Info.SPR_PINS] = function(player)
    if not P.P_GivePower(player, P.pw_invisibility) then
        return false
    end
    player.message = Strings.GOTINVIS
    return true, "sfx_getpow"
end
touchers[Info.SPR_SUIT] = function(player)
    if not P.P_GivePower(player, P.pw_ironfeet) then
        return false
    end
    player.message = Strings.GOTSUIT
    return true, "sfx_getpow"
end
touchers[Info.SPR_PMAP] = function(player)
    if not P.P_GivePower(player, P.pw_allmap) then
        return false
    end
    player.message = Strings.GOTMAP
    return true, "sfx_getpow"
end
touchers[Info.SPR_PVIS] = function(player)
    if not P.P_GivePower(player, P.pw_infrared) then
        return false
    end
    player.message = Strings.GOTVISOR
    return true, "sfx_getpow"
end
touchers[Info.SPR_CLIP] = function(player, special)
    local clips = 1
    if has(special.flags, P.MF_DROPPED) then
        clips = 0
    end
    if not P.P_GiveAmmo(player, P.am_clip, clips) then
        return false
    end
    player.message = Strings.GOTCLIP
    return true
end

--- Returns a toucher that gives clips of an ammo type with a message.
local function ammoToucher(ammo, clips, message)
    return function(player)
        if not P.P_GiveAmmo(player, ammo, clips) then
            return false
        end
        player.message = message
        return true
    end
end

touchers[Info.SPR_AMMO] = ammoToucher(P.am_clip, 5, Strings.GOTCLIPBOX)
touchers[Info.SPR_ROCK] = ammoToucher(P.am_misl, 1, Strings.GOTROCKET)
touchers[Info.SPR_BROK] = ammoToucher(P.am_misl, 5, Strings.GOTROCKBOX)
touchers[Info.SPR_CELL] = ammoToucher(P.am_cell, 1, Strings.GOTCELL)
touchers[Info.SPR_CELP] = ammoToucher(P.am_cell, 5, Strings.GOTCELLBOX)
touchers[Info.SPR_SHEL] = ammoToucher(P.am_shell, 1, Strings.GOTSHELLS)
touchers[Info.SPR_SBOX] = ammoToucher(P.am_shell, 5, Strings.GOTSHELLBOX)
touchers[Info.SPR_BPAK] = function(player)
    if not player.backpack then
        for i = 0, P.NUMAMMO - 1 do
            player.maxammo[i] = player.maxammo[i] * 2
        end
        player.backpack = true
    end
    for i = 0, P.NUMAMMO - 1 do
        P.P_GiveAmmo(player, i, 1)
    end
    player.message = Strings.GOTBACKPACK
    return true
end

--- Returns a toucher that gives a weapon with a message, dropped when the thing was dropped and the weapon allows it.
local function weaponToucher(weapon, message, honoursDropped)
    return function(player, special)
        local dropped = honoursDropped and has(special.flags, P.MF_DROPPED)
        if not P.P_GiveWeapon(player, weapon, dropped) then
            return false
        end
        player.message = message
        return true, "sfx_wpnup"
    end
end

touchers[Info.SPR_BFUG] = weaponToucher(P.wp_bfg, Strings.GOTBFG9000, false)
touchers[Info.SPR_MGUN] = weaponToucher(P.wp_chaingun, Strings.GOTCHAINGUN, true)
touchers[Info.SPR_CSAW] = weaponToucher(P.wp_chainsaw, Strings.GOTCHAINSAW, false)
touchers[Info.SPR_LAUN] = weaponToucher(P.wp_missile, Strings.GOTLAUNCHER, false)
touchers[Info.SPR_PLAS] = weaponToucher(P.wp_plasma, Strings.GOTPLASMA, false)
touchers[Info.SPR_SHOT] = weaponToucher(P.wp_shotgun, Strings.GOTSHOTGUN, true)
touchers[Info.SPR_SGN2] = weaponToucher(P.wp_supershotgun, Strings.GOTSHOTGUN2, true)

--- Picks up a special thing the toucher walked into, when in reach and wanted.
function P.P_TouchSpecialThing(special, toucher)
    local delta = special.z - toucher.z
    if delta > toucher.height or delta < -8 then
        return
    end
    local player = toucher.player
    if toucher.health <= 0 then
        return
    end
    local give = touchers[special.sprite]
    if not give then
        error("SpiffBoyDoom: P_TouchSpecialThing got an unknown gettable thing, sprite " .. tostring(special.sprite))
    end
    local sound = "sfx_itemup"
    local taken, pickupSound = give(player, special)
    if not taken then
        return
    end
    if pickupSound then
        sound = pickupSound
    end
    if has(special.flags, P.MF_COUNTITEM) then
        player.itemcount = player.itemcount + 1
    end
    P.P_RemoveMobj(special)
    player.bonuscount = player.bonuscount + P.BONUSADD
    P.S_StartSound(nil, sound)
end

--- Turns a mobj into a corpse: counts the kill, plays the death state and drops the item of its kind.
function P.P_KillMobj(source, target)
    target.flags = without(target.flags, P.MF_SHOOTABLE)
    target.flags = without(target.flags, P.MF_FLOAT)
    target.flags = without(target.flags, P.MF_SKULLFLY)
    if target.type ~= Info.MT_SKULL then
        target.flags = without(target.flags, P.MF_NOGRAVITY)
    end
    target.flags = with(target.flags, P.MF_CORPSE)
    target.flags = with(target.flags, P.MF_DROPOFF)
    target.height = target.height / 4
    if source and source.player then
        if has(target.flags, P.MF_COUNTKILL) then
            source.player.killcount = source.player.killcount + 1
        end
        if target.player then
            source.player.frags[0] = source.player.frags[0] + 1
        end
    elseif has(target.flags, P.MF_COUNTKILL) then
        P.level.player.killcount = P.level.player.killcount + 1
    end
    if target.player then
        if not source then
            target.player.frags[0] = target.player.frags[0] + 1
        end
        target.flags = without(target.flags, P.MF_SOLID)
        target.player.playerstate = P.PST_DEAD
        P.P_DropWeapon(target.player)
        if P.game.automapactive then
            P.game.automapactive = false
        end
    end
    local info = Info.mobjinfo[target.type]
    if target.health < -info.spawnhealth and info.xdeathstate ~= 0 then
        P.P_SetMobjState(target, info.xdeathstate)
    else
        P.P_SetMobjState(target, info.deathstate)
    end
    target.tics = target.tics - P.P_Random() % 4
    if target.tics < 1 then
        target.tics = 1
    end
    local item
    if target.type == Info.MT_WOLFSS or target.type == Info.MT_POSSESSED then
        item = Info.MT_CLIP
    elseif target.type == Info.MT_SHOTGUY then
        item = Info.MT_SHOTGUN
    elseif target.type == Info.MT_CHAINGUY then
        item = Info.MT_CHAINGUN
    else
        return
    end
    local mo = P.P_SpawnMobj(target.x, target.y, P.ONFLOORZ, item)
    mo.flags = with(mo.flags, P.MF_DROPPED)
end

--- Damages a mobj: thrust, armor, player counters, death, pain and retaliation.
function P.P_DamageMobj(target, inflictor, source, damage)
    if not has(target.flags, P.MF_SHOOTABLE) then
        return
    end
    if target.health <= 0 then
        return
    end
    if has(target.flags, P.MF_SKULLFLY) then
        target.momx = 0
        target.momy = 0
        target.momz = 0
    end
    local info = Info.mobjinfo[target.type]
    local player = target.player
    if player and P.game.gameskill == P.sk_baby then
        damage = floor(damage / 2)
    end
    if inflictor and not has(target.flags, P.MF_NOCLIP) and (not source or not source.player or source.player.readyweapon ~= P.wp_chainsaw) then
        local ang = P.R_PointToAngle2(inflictor.x, inflictor.y, target.x, target.y)
        local thrust = damage * 12.5 / info.mass
        if damage < 40 and damage > target.health and target.z - inflictor.z > 64 and P.P_Random() % 2 == 1 then
            ang = P.angWrap(ang + P.ANG180)
            thrust = thrust * 4
        end
        target.momx = target.momx + thrust * P.cosine(ang)
        target.momy = target.momy + thrust * P.sine(ang)
    end
    if player then
        local sectorIndex = P.map.subsectors[target.subsector].sector
        if P.level.sectors[sectorIndex].special == 11 and damage >= target.health then
            damage = target.health - 1
        end
        if damage < 1000 and (has(player.cheats, P.CF_GODMODE) or player.powers[P.pw_invulnerability] ~= 0) then
            return
        end
        if player.armortype ~= 0 then
            local saved
            if player.armortype == 1 then
                saved = floor(damage / 3)
            else
                saved = floor(damage / 2)
            end
            if player.armorpoints <= saved then
                saved = player.armorpoints
                player.armortype = 0
            end
            player.armorpoints = player.armorpoints - saved
            damage = damage - saved
        end
        player.health = player.health - damage
        if player.health < 0 then
            player.health = 0
        end
        player.attacker = source
        player.damagecount = player.damagecount + damage
        if player.damagecount > 100 then
            player.damagecount = 100
        end
    end
    target.health = target.health - damage
    if target.health <= 0 then
        P.P_KillMobj(source, target)
        return
    end
    if P.P_Random() < info.painchance and not has(target.flags, P.MF_SKULLFLY) then
        target.flags = with(target.flags, P.MF_JUSTHIT)
        P.P_SetMobjState(target, info.painstate)
    end
    target.reactiontime = 0
    if (target.threshold == 0 or target.type == Info.MT_VILE) and source and source ~= target and source.type ~= Info.MT_VILE then
        target.target = source
        target.threshold = P.BASETHRESHOLD
        if target.state == info.spawnstate and info.seestate ~= Info.S_NULL then
            P.P_SetMobjState(target, info.seestate)
        end
    end
end

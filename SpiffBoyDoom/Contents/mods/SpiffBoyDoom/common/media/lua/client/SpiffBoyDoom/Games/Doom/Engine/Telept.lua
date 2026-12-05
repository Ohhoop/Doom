-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Engine/MapUtil"

local P = SpiffBoyDoom.Doom.P
local floor = math.floor
local Info = SpiffBoyDoom.Doom.Info

--- Teleports thing to the teleport destination in the sector tagged by the static line, with fogs; true when it teleported.
function P.EV_Teleport(line, side, thing)
    if (floor(thing.flags / P.MF_MISSILE) % 2 == 1) then
        return false
    end
    if side == 1 then
        return false
    end
    local tag = line.tag
    local sectors = P.level.sectors
    local subsectors = P.map.subsectors
    for i = 1, #sectors do
        if sectors[i].tag == tag then
            local mobjs = P.level.mobjs
            for j = 1, #mobjs do
                local m = mobjs[j]
                if m.type == Info.MT_TELEPORTMAN and subsectors[m.subsector].sector == i then
                    local oldx = thing.x
                    local oldy = thing.y
                    local oldz = thing.z
                    if not P.P_TeleportMove(thing, m.x, m.y) then
                        return false
                    end
                    thing.z = thing.floorz
                    if thing.player then
                        thing.player.viewz = thing.z + thing.player.viewheight
                    end
                    local fog = P.P_SpawnMobj(oldx, oldy, oldz, Info.MT_TFOG)
                    P.S_StartSound(fog, "sfx_telept")
                    fog = P.P_SpawnMobj(m.x + 20 * P.cosine(m.angle), m.y + 20 * P.sine(m.angle), thing.z, Info.MT_TFOG)
                    P.S_StartSound(fog, "sfx_telept")
                    if thing.player then
                        thing.reactiontime = 18
                    end
                    thing.angle = m.angle
                    thing.momx = 0
                    thing.momy = 0
                    thing.momz = 0
                    return true
                end
            end
        end
    end
    return false
end

-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"

local Effects = {}
SpiffBoyDoom.Doom.Effects = Effects

Effects.FLIGHTS = {
    { name = "rocket", launch = "sfx_rlaunc", loud = 8, quiet = 2, prefix = "sfx_rfly", noise = 112, family = "weapons" },
    { name = "fireball", launch = "sfx_firsht", loud = 3, quiet = 1, prefix = "sfx_ffly", noise = 113, family = "monsters" },
}

--- The effects of each family of sounds, each family set by the volume option of the same name.
Effects.FAMILIES = {
    weapons = { "pistol", "shotgn", "sgcock", "sawup", "sawidl", "sawful", "sawhit", "rlaunc", "rxplod", "plasma", "bfg", "punch", "barexp" },
    monsters = { "posit1", "posit2", "posit3", "bgsit1", "bgsit2", "sgtsit", "brssit", "cacsit", "cybsit", "spisit", "posact", "bgact", "dmact",
                 "sgtatk", "claw", "sklatk", "dmpain", "popain", "podth1", "podth2", "podth3", "bgdth1", "bgdth2", "sgtdth", "brsdth", "cacdth",
                 "cybdth", "spidth", "skldth", "hoof", "metal", "firsht", "firxpl" },
    player = { "plpain", "pldeth", "pdiehi", "oof", "noway", "itemup", "wpnup", "getpow", "slop" },
    world = { "doropn", "dorcls", "bdopn", "bdcls", "pstart", "pstop", "stnmov", "swtchn", "swtchx", "telept", "itmbk", "tink" },
}

Effects.STEP_PREFIX = "step"
local STEP_NOTES = { "f+", "g+", "a", "b", ">c+", ">d", ">e", ">f+", ">g+", ">a", ">b" }

local LOUDEST = { pulse1 = 15, pulse2 = 15, noise = 15, wave = 3 }

local familyOf = {}
local flights = {}
for family, names in pairs(Effects.FAMILIES) do
    for i = 1, #names do
        familyOf["sfx_" .. names[i]] = family
    end
end

--- The effects written for the chip in place of the PC speaker sounds of the same name: firearms as bursts of the noise voice falling from a crack to a low rumble, the shotgun with the two clacks of its pump, the rocket launch, its explosion and the barrel blast as bursts of low noise, the imp fireball launch and blast, the sliding doors as a rush of air rising and falling, the closing ones ending on a thud, the lifts, the moving floors, the switches, the teleporter, the fist, the chainsaw, the plasma gun, the BFG and the shotgun cocking as their Freedoom recordings translated frame by frame into levels and noise settings, the grunt of the hurt player as a vowel of the gritty wave table falling in pitch after a throat attack of buzzing noise, the other cries of the player the same way, the pickups as short rising notes, the crushed body as a fall of dark noise, the cries of the monsters as voices of the wave voice or growls of the first pulse voice, one timbre per monster, over a throat of noise, the steps of the cyberdemon and the mastermind as dark blows, and the roar of each kind of flying missile of FLIGHTS at each of its levels.
Effects.list = {
    sfx_pistol = { noise = "t225 v14 y1 l4 n{48 64 80 96 113}" },
    sfx_shotgn = { noise = "t138 v15 y3 l4 n{48 64 80 96 112 114 115 116 117} t225 v9 y1 l32 n{64 96} r8 r16 r64 v10 y1 n{64 96}" },
    sfx_plpain = { wave = "t225 @29 p4 l16 v3 o2 a f v2 e v1 d", noise = "t225 v8 y1 l32 n{121 122}" },
    sfx_rlaunc = { noise = "t225 v15 y2 l4 n{114 113 112 96 80}" },
    sfx_firsht = { noise = "t225 v1 u1 l8 n{114 113 112 104 96} v9 y2 l8 n{96 104 112 113 114}" },
    sfx_firxpl = { noise = "t225 v9 y3 l8 n{96 112 114 115}" },
    sfx_rxplod = { noise = "t225 v15 y4 l2 n{48 64 80 96 112 113 114 115 116}" },
    sfx_barexp = { noise = "t225 v15 y4 l2 n{48 64 80 96 112 113 114 115 116}" },
    sfx_doropn = { noise = "t225 v3 u1 l4 n{119 119 118 118 117 117 116 116 103 103 115 115 101 101 114 114} v13 y3 l4. n{114 114 114 101 101 101 115 115 115 103 103 103 116 116 116 117 117 117 118 118 118 119 119 119}" },
    sfx_dorcls = { noise = "t225 v3 u1 l4 n{119 119 118 118 117 117 116 116 103 103 115 115 101 101 114 114} v12 y2 l8 n{114 114 101 101 115 115 103 103 116 116 117 117 118 118 119 119} v14 y3 l8 n{115 117 118 119}" },
    sfx_bdopn = { noise = "t225 v5 u1 l8 n{116 103 115 101 114 99 113} v12 y2 l8 n{113 113 99 99 114 114 101 101 115 115 103 103 116 116}" },
    sfx_bdcls = { noise = "t225 v5 u1 l8 n{118 117 116 103 115 101 114} v12 y1 l16 n{114 101 115 103 116 117 118} v14 y3 l8 n{115 117 118 119}" },
    sfx_pstart = { noise = "t225 v2 y0 l64 n{129} v6 y0 l32 n{115 115} v10 y0 l64 n{177} v11 y0 l64 n{177} v7 y0 l64 n{177} v12 y0 l64 n{101} v10 y0 l64 n{134} v13 y0 l64 n{101} v10 y0 l64 n{177} v14 y0 l64 n{177} v11 y0 l64 n{177} v12 y0 l64 n{177} v9 y0 l64 n{177} v10 y0 l32. n{101 101 115} v7 y0 l64 n{129} v5 y0 l64 n{129} v8 y0 l64 n{115} v13 y0 l64 n{115} v11 y0 l64 n{115} v8 y0 l64 n{115} v7 y0 l64 n{115} v10 y0 l64 n{101} v11 y0 l64 n{101} v7 y0 l64 n{115} v9 y0 l64 n{129} v6 y0 l64 n{129} v5 y0 l64 n{129} v7 y0 l64 n{129} v8 y0 l64 n{115} v6 y0 l64 n{115} v5 y0 l64 n{115} v10 y0 l64 n{115} v9 y0 l64 n{115} v6 y0 l16 n{129 129 129 129} v5 y0 l64 n{129} v4 y0 l64 n{85} v5 y0 l64 n{85} v7 y0 l32 n{129 129} v5 y0 l32 n{129 85} v4 y0 l64 n{85} v5 y0 l64 n{129} v6 y0 l64 n{129} v7 y0 l64 n{129} v5 y0 l64 n{129} v9 y0 l64 n{101} v7 y0 l64 n{101} v6 y0 l64 n{129} v5 y0 l32 n{129 129} v3 y0 l64 n{115} v2 y0 l64 n{134} v3 y0 l32 n{133 133} v2 y0 l16 n{133 133 161 161} l64 n{161} v1 y0 l32 n{161 129} r16" },
    sfx_pstop = { noise = "t225 v14 y0 l64 n{85} v12 y0 l64 n{85} v14 y0 l64 n{115} v9 y0 l64 n{115} v7 y0 l64 n{115} v9 y0 l32 n{134 134} v5 y0 l64 n{129} v4 y0 l64 n{129} v5 y0 l32 n{115 115} v3 y0 l32 n{129 129} v4 y0 l32 n{129 85} v2 y0 l32 n{85 85} v4 y0 l64 n{115} v3 y0 l64 n{115} v1 y0 l64 n{129} v2 y0 l64 n{129} v3 y0 l64 n{115} v2 y0 l16 n{115 129 129 129} v1 y0 l64 n{85} v2 y0 l16. n{85 115 115 115 177 177} l64 n{177} v1 y0 l4 n{177 177 177 177 177 134 133 161 161 161 161 133 161 161 161 161} l16 n{161 133 161 161} l64 n{161} r8 r32." },
    sfx_stnmov = { noise = "t225 v5 y0 l64 n{101} v8 y0 l64 n{101} v9 y0 l64 n{134} v12 y0 l64 n{133} v9 y0 l64 n{133} v8 y0 l32 n{133 133} v7 y0 l64 n{134} v14 y0 l64 n{134} v11 y0 l32 n{177 177} v12 y0 l64 n{177} v8 y0 l64 n{134} v10 y0 l64 n{177} v6 y0 l64 n{134} v7 y0 l64 n{115}" },
    sfx_swtchn = { noise = "t225 v7 y0 l64 n{129} v9 y0 l64 n{129} v8 y0 l32 n{129 85} v9 y0 l64 n{115} v14 y0 l64 n{115} v9 y0 l32 n{115 129} v11 y0 l64 n{129} v13 y0 l64 n{129} v8 y0 l64 n{129} v5 y0 l64 n{129} v8 y0 l32 n{134 161} v10 y0 l64 n{161} v11 y0 l64 n{161} v10 y0 l64 n{161} v11 y0 l64 n{161} v10 y0 l64 n{161} v8 y0 l64 n{161} v4 y0 l64 n{161} v7 y0 l64 n{161} v9 y0 l64 n{161} v6 y0 l32 n{161 161} v5 y0 l32. n{161 161 161} v3 y0 l32 n{161 161} v2 y0 l64 n{161} v3 y0 l32 n{161 161} v2 y0 l16 n{161 161 161 161} v1 y0 l64 n{161} v2 y0 l64 n{133} v1 y0 l16 n{133 133 161 161} r16 r64" },
    sfx_swtchx = { noise = "t225 v2 y0 l64 n{113} v4 y0 l64 n{129} v6 y0 l16 n{115 129 129 85} v8 y0 l64 n{113} v13 y0 l64 n{71} v14 y0 l64 n{71} v10 y0 l64 n{71} v8 y0 l64 n{71} v6 y0 l64 n{69} v10 y0 l64 n{69} v11 y0 l64 n{69} v6 y0 l64 n{69} v11 y0 l32 n{69 69} v5 y0 l64 n{69} v3 y0 l32 n{69 69} v2 y0 l64 n{69} v1 y0 l32 n{69 69}" },
    sfx_telept = { noise = "t225 v1 y0 l64 n{113} v2 y0 l64 n{129} v3 y0 l32. n{129 115 115} v2 y0 l64 n{129} v4 y0 l64 n{113} v3 y0 l32 n{129 71} v4 y0 l64 n{129} v7 y0 l64 n{113} v6 y0 l64 n{129} v7 y0 l64 n{85} v6 y0 l64 n{85} v7 y0 l64 n{85} v11 y0 l64 n{85} v7 y0 l32. n{113 113 85} v8 y0 l64 n{85} v10 y0 l64 n{85} v9 y0 l64 n{85} v8 y0 l64 n{85} v12 y0 l64 n{113} v9 y0 l64 n{85} v11 y0 l64 n{85} v8 y0 l64 n{85} v10 y0 l64 n{85} v11 y0 l64 n{85} v10 y0 l64 n{85} v14 y0 l64 n{85} v8 y0 l32. n{113 113 113} v6 y0 l32 n{113 113} v7 y0 l64 n{113} v6 y0 l32 n{113 113} v10 y0 l64 n{85} v7 y0 l32 n{85 85} v6 y0 l64 n{85} v5 y0 l64 n{85} v6 y0 l64 n{85} v4 y0 l64 n{85} v5 y0 l64 n{113} v3 y0 l32. n{85 85 85} v2 y0 l32. n{85 113 71} v1 y0 l8 n{71 71 71 71 69 85 161 161} l32. n{161 161 161}" },
    sfx_punch = { noise = "t225 v7 y0 l64 n{97} v10 y0 l64 n{115} v13 y0 l32 n{101 133} v14 y0 l64 n{101} v9 y0 l64 n{113} v6 y0 l32 n{113 113} v2 y0 l32 n{71 55} v1 y0 l64 n{69} r32." },
    sfx_sawup = { noise = "t225 v2 y0 l32 n{115 115} v3 y0 l64 n{177} v4 y0 l64 n{134} v3 y0 l64 n{177} v4 y0 l64 n{133} v5 y0 l32 n{177 134} v6 y0 l32 n{101 85} v7 y0 l64 n{85} v5 y0 l64 n{129} v6 y0 l64 n{129} v7 y0 l32 n{129 113} v9 y0 l64 n{129} v8 y0 l64 n{129} v11 y0 l32 n{115 115} v13 y0 l64 n{115} v14 y0 l32. n{115 115 115} v13 y0 l64 n{115} v10 y0 l64 n{129} v6 y0 l64 n{55} v5 y0 l8 n{55 97 97 97 97 97 97 69} l32 n{69 69} v4 y0 l32 n{69 69} v5 y0 l64 n{69} v4 y0 l8 n{69 69 71 97 97 97 97 97}" },
    sfx_sawidl = { noise = "t225 v6 y0 l64 n{54} v10 y0 l64 n{134} v14 y0 l64 n{134} v10 y0 l64 n{177} v8 y0 l64 n{177} v14 y0 l32 n{134 134} v8 y0 l64 n{134} v12 y0 l64 n{101} v14 y0 l64 n{177} v13 y0 l32 n{101 85} v6 y0 l64 n{85} v13 y0 l64 n{177} v14 y0 l64 n{177} v11 y0 l64 n{177} v9 y0 l64 n{134} v14 y0 l64 n{134} v12 y0 l64 n{134} v11 y0 l64 n{101} v7 y0 l64 n{101} v11 y0 l64 n{177} v13 y0 l64 n{177} v6 y0 l64 n{177} v11 y0 l32 n{177 177} v8 y0 l64 n{177} v10 y0 l32 n{134 134} v11 y0 l64 n{177} v8 y0 l64 n{177} v11 y0 l64 n{177} v8 y0 l64 n{177} v9 y0 l32 n{177 177} v8 y0 l64 n{177} v6 y0 l64 n{177} v8 y0 l64 n{101} v5 y0 l64 n{177} v10 y0 l64 n{177} v8 y0 l64 n{177} v6 y0 l32 n{177 177} v7 y0 l64 n{177} v4 y0 l64 n{177} v6 y0 l64 n{177} v4 y0 l64 n{177} v5 y0 l32 n{101 101} v4 y0 l32 n{101 177} v5 y0 l64 n{177} v3 y0 l64 n{177} v4 y0 l64 n{177} v3 y0 l64 n{129}" },
    sfx_sawful = { noise = "t225 v12 y0 l64 n{97} v10 y0 l64 n{97} v11 y0 l32. n{97 97 97} v13 y0 l64 n{97} v11 y0 l64 n{97} v13 y0 l64 n{97} v12 y0 l64 n{97} v13 y0 l32. n{97 97 97} v12 y0 l64 n{97} v13 y0 l64 n{97} v12 y0 l64 n{97} v14 y0 l64 n{97} v12 y0 l64 n{97} v14 y0 l64 n{97} v12 y0 l64 n{97} v13 y0 l32. n{97 97 97} v12 y0 l64 n{97} v13 y0 l32 n{97 97} v12 y0 l64 n{55} v14 y0 l64 n{55}" },
    sfx_sawhit = { noise = "t225 v11 y0 l32 n{55 97} v13 y0 l32 n{97 69} v14 y0 l64 n{97} v12 y0 l64 n{97} v13 y0 l64 n{97} v14 y0 l64 n{97} v13 y0 l64 n{97} v12 y0 l32. n{55 55 54} v10 y0 l64 n{39}" },
    sfx_plasma = { noise = "t225 v11 y0 l64 n{85} v14 y0 l64 n{85} v12 y0 l64 n{85} v13 y0 l64 n{85} v14 y0 l64 n{129} v12 y0 l64 n{115} v10 y0 l64 n{115} v8 y0 l64 n{115} v9 y0 l8 n{177 177 134 115 134 133 133 161} l32. n{161 161 161} v10 y0 l64 n{161} v9 y0 l64 n{161} v10 y0 l64 n{161} v8 y0 l64 n{161} v9 y0 l64 n{161} v10 y0 l64 n{161} v9 y0 l64 n{161} v11 y0 l64 n{161} v8 y0 l64 n{161} v11 y0 l64 n{161} v9 y0 l64 n{161} v10 y0 l32 n{161 161} v9 y0 l64 n{161} v11 y0 l64 n{161} v9 y0 l64 n{161} v10 y0 l64 n{161} v5 y0 l64 n{161} v3 y0 l64 n{161} v2 y0 l64 n{133} v1 y0 l64 n{115} r64 l32. n{39 161 129} r64 l64 n{177} r64 l16. n{134 134 134 161 161 134} r64 l32. n{129 161 115} r64 l64 n{133} r64 l32 n{161 161} r64 l32. n{161 161 161} r64 l64 n{161} r64 l64 n{161} r32 l64 n{161} r16" },
    sfx_bfg = { noise = "t225 r64 v1 y0 l64 n{97} v8 y0 l64 n{97} v9 y0 l64 n{97} v7 y0 l32 n{97 55} v8 y0 l64 n{55} v10 y0 l64 n{55} v9 y0 l64 n{54} v13 y0 l64 n{54} v10 y0 l64 n{55} v11 y0 l64 n{55} v9 y0 l64 n{55} v10 y0 l64 n{54} v9 y0 l64 n{54} v11 y0 l64 n{55} v9 y0 l64 n{97} v10 y0 l64 n{97} v7 y0 l64 n{97} v10 y0 l64 n{66} v8 y0 l64 n{66} v9 y0 l64 n{54} v11 y0 l32 n{55 55} v10 y0 l64 n{97} v11 y0 l32. n{55 55 66} v10 y0 l64 n{66} v13 y0 l64 n{66} v10 y0 l64 n{66} v13 y0 l32 n{39 39} v14 y0 l64 n{39} v13 y0 l64 n{39} v11 y0 l64 n{55} v12 y0 l32 n{55 66} v11 y0 l64 n{66} v12 y0 l32. n{54 54 97} v11 y0 l32 n{97 97} v12 y0 l64 n{55} v10 y0 l16 n{55 55 97 69} v12 y0 l64 n{69} v11 y0 l64 n{69} v8 y0 l64 n{69} v11 y0 l64 n{71} v13 y0 l64 n{85} v11 y0 l64 n{85} v9 y0 l64 n{69} v10 y0 l64 n{69} v12 y0 l32 n{71 113} v10 y0 l64 n{71} v7 y0 l64 n{71} v9 y0 l32 n{71 71} v10 y0 l64 n{69} v8 y0 l64 n{69} v10 y0 l64 n{113} v9 y0 l64 n{113} v10 y0 l64 n{113} v12 y0 l64 n{113} v13 y0 l64 n{113} v11 y0 l64 n{71} v8 y0 l64 n{71} v12 y0 l32. n{71 85 71} v8 y0 l64 n{85} v10 y0 l64 n{85} v11 y0 l32 n{129 129} v8 y0 l64 n{129} v14 y0 l64 n{113} v10 y0 l32 n{113 113} v9 y0 l32 n{113 129} v13 y0 l64 n{71} v9 y0 l64 n{85} v10 y0 l64 n{85} v13 y0 l64 n{85} v10 y0 l64 n{129} v11 y0 l64 n{129} v12 y0 l32 n{129 129} v10 y0 l64 n{129} v12 y0 l64 n{129} v9 y0 l64 n{129} v8 y0 l64 n{129} v12 y0 l32 n{113 85} v11 y0 l64 n{85} v10 y0 l64 n{85} v9 y0 l64 n{129} v10 y0 l64 n{129} v7 y0 l64 n{85} v10 y0 l64 n{85} v13 y0 l32 n{129 129} v9 y0 l64 n{113} v11 y0 l64 n{113} v10 y0 l32 n{113 129} v14 y0 l64 n{115} v12 y0 l64 n{115} v10 y0 l64 n{115} v12 y0 l64 n{129} v11 y0 l64 n{129} v13 y0 l32 n{129 129} v12 y0 l64 n{129} v9 y0 l32. n{115 113 129} v13 y0 l64 n{85} v11 y0 l32 n{85 71} v10 y0 l64 n{97} v8 y0 l64 n{97} v11 y0 l64 n{71} v10 y0 l64 n{71} v8 y0 l64 n{71} v11 y0 l64 n{97} v7 y0 l64 n{71} v9 y0 l64 n{71} v8 y0 l64 n{71} v10 y0 l64 n{113} v12 y0 l64 n{113} v9 y0 l64 n{129} v10 y0 l64 n{113} v8 y0 l64 n{113} v10 y0 l16 n{69 69 69 69} l64 n{69} v9 y0 l64 n{69} v8 y0 l64 n{69} v12 y0 l64 n{97} v10 y0 l32 n{55 55} v9 y0 l64 n{97} v8 y0 l64 n{97} v9 y0 l64 n{55} v10 y0 l32 n{54 66} v9 y0 l32 n{54 97} v10 y0 l64 n{97} v9 y0 l32. n{55 54 66} v10 y0 l64 n{54} v8 y0 l64 n{54} v10 y0 l64 n{97} v8 y0 l16 n{54 54 66 54} v7 y0 l64 n{97} v8 y0 l64 n{97} v7 y0 l32. n{97 54 54} v6 y0 l16 n{55 55 97 55} v7 y0 l64 n{66} v5 y0 l32 n{66 54} v4 y0 l64 n{97} v5 y0 l32. n{69 97 54} v4 y0 l64 n{54} v5 y0 l64 n{55} v4 y0 l64 n{97} v5 y0 l64 n{69} v4 y0 l32. n{97 66 66} v3 y0 l32 n{97 69} v2 y0 l16 n{69 69 97 97} l64 n{97} v1 y0 l16. n{69 69 69 113 69 113} l64 n{69} r16 r64" },
    sfx_sgcock = { noise = "t225 v1 y0 l64 n{37} v9 y0 l64 n{37} v7 y0 l32 n{37 37} v14 y0 l64 n{37} v4 y0 l64 n{37} v2 y0 l64 n{37} v1 y0 l32 n{37 37} r64 v2 y0 l64 n{37} v4 y0 l64 n{37} v7 y0 l64 n{37} v9 y0 l64 n{35} v13 y0 l64 n{35} v14 y0 l64 n{35} v4 y0 l64 n{35} v2 y0 l64 n{37} v1 y0 l32 n{37 37} r16 l32. n{85 129 129}" },
    sfx_pldeth = { wave = "t225 @29 ~3,5,8 p12 l8 v3 o3 g l8 f d+ v2 l16 d c v1 <a+ g", noise = "t225 v10 y1 l32 n{121 122} v3 y4 l4 n115" },
    sfx_pdiehi = { wave = "t225 @29 ~5,3 p6 l16 v3 o3 a+ >c <a+ g+ g v2 f d+ v1 d c", noise = "t225 v8 y0 l32 n{121 122} n{122 121} v13 y3 l8 n{113 114 115 116 117}" },
    sfx_oof = { wave = "t225 @17 p3 l32 v3 o3 c <a v2 g v1 f", noise = "t225 v7 y1 l32 n{121 122}" },
    sfx_noway = { wave = "t225 @17 p3 l32 v3 o3 d <b v2 a v1 g", noise = "t225 v6 y1 l32 n{121 122}" },
    sfx_itemup = { pulse2 = "t225 @1 v10 y2 l32 o5 e >c" },
    sfx_wpnup = { pulse2 = "t225 @2 v10 y2 l32 o4 g >c e g", noise = "t225 v10 y1 l32 n{99 114}" },
    sfx_getpow = { pulse2 = "t225 @1 v10 y1 l32 o4 c e g >c e g >c", pulse1 = "t225 @2 v6 y3 l4 o3 c" },
    sfx_slop = { noise = "t225 v14 y3 l8 n{114 115 116 117} v7 y0 l32 n{121 122} v6 y3 l8 n{118 119}" },
    sfx_posit1 = { wave = "t225 @29 ~2,4 p4 l16 v3 o3 c <a v2 g v1 e", noise = "t225 v7 y1 l32 n{121 122}" },
    sfx_posit2 = { wave = "t225 @29 ~2,4 p4 l16 v3 o3 e c v2 <a v1 g", noise = "t225 v7 y1 l32 n{121 122}" },
    sfx_posit3 = { wave = "t225 @29 ~3,4 p6 l16 v3 o2 a+ >c <a v2 f v1 d", noise = "t225 v7 y1 l32 n{121 122}" },
    sfx_posact = { wave = "t225 @29 ~3,6 p8 l8 v2 o2 g l16 f+ g v1 e d", noise = "t225 v3 y4 l4 n116" },
    sfx_popain = { wave = "t225 @29 p3 l32 v3 o3 e c v2 <a v1 f", noise = "t225 v8 y1 l32 n{121 122}" },
    sfx_podth1 = { wave = "t225 @29 ~3,5,6 p8 l8 v3 o3 d l16 c <a+ v2 a g v1 f d", noise = "t225 v8 y1 l32 n{121 122} v3 y4 l4 n115" },
    sfx_podth2 = { wave = "t225 @29 ~3,5,6 p8 l8 v3 o3 f l16 d+ c v2 <a+ g v1 f d+", noise = "t225 v8 y1 l32 n{121 122} v3 y4 l4 n115" },
    sfx_podth3 = { wave = "t225 @29 ~4,4 p6 l16 v3 o3 g a+ g v2 e c v1 <a f", noise = "t225 v9 y1 l32 n{121 122} v4 y3 l4 n114" },
    sfx_sklatk = { wave = "t225 @29 ~3,3 p10 l16 v1 o3 c v2 e v3 g >c", noise = "t225 v3 u1 l8 n{116 115 114 113}" },
    sfx_cybsit = { wave = "t225 @29 ~6,3,6 p12 l4 v3 o2 c l8 <a+ >c v2 <g v1 l16 f d+", noise = "t225 v8 y0 l32 n{121 122} n{122 121} v7 y5 l4 n118" },
    sfx_cybdth = { wave = "t225 @29 ~6,3,6 p14 l4 v3 o2 d l8 c <a+ v2 l8 g f v1 d c", noise = "t225 v9 y0 l32 n{121 122} n{122 121} v8 y6 l2 n118" },
    sfx_hoof = { noise = "t225 v14 y2 l8 n{114 116 117 118 119}" },
    sfx_metal = { noise = "t225 v12 y2 l16 n{101 114 116 118}" },
    sfx_spisit = { wave = "t225 @29 ~4,3,4 p10 l8 v3 o2 e l8 d+ e v2 l16 c <a v1 f+ d+", noise = "t225 v8 y0 l32 n{121 122} n{122 121} v6 y5 l4 n117" },
    sfx_spidth = { wave = "t225 @29 ~4,3,4 p12 l4 v3 o2 f l8 e d v2 c <a v1 l16 f d", noise = "t225 v9 y0 l32 n{121 122} n{122 121} v7 y6 l2 n117" },
    sfx_bgsit1 = { wave = "t225 @17 ~5,2 p4 l16 v3 o4 c d c v2 <a+ v1 g", noise = "t225 v9 y3 l8 n{99 113 114}" },
    sfx_bgsit2 = { wave = "t225 @17 ~5,2 p4 l16 v3 o4 d+ f d+ v2 c v1 <a", noise = "t225 v9 y3 l8 n{99 113 114}" },
    sfx_bgact = { wave = "t225 @17 ~6,2 p6 l8 v2 o2 a l16 g+ a v1 f", noise = "t225 v4 y0 l32 n{121 122} v3 y3 l8 n115" },
    sfx_bgdth1 = { wave = "t225 @17 ~5,2 p6 l16 v3 o4 e d c <b v2 a g v1 e d", noise = "t225 v10 y3 l8 n{99 113 114 115}" },
    sfx_bgdth2 = { wave = "t225 @17 ~5,2 p6 l16 v3 o4 g f d+ d v2 c <a+ v1 g f", noise = "t225 v10 y3 l8 n{99 113 114 115}" },
    sfx_claw = { wave = "t225 @17 p2 l32 v2 o3 c <g v1 e", noise = "t225 v12 y2 l16 n{115 113 99 113 115}" },
    sfx_sgtsit = { pulse1 = "t225 @0213 y0 ~6,3 p8 l8 v12 o3 d l16 e d v8 c <a v4 g", noise = "t225 v6 y0 l32 n{121 122} n{122 121} v5 y3 l8 n116" },
    sfx_sgtatk = { pulse1 = "t225 @0213 y0 p2 l32 v12 o3 f d r32 v12 f d v4 <a", noise = "t225 v13 y1 l32 n{99 114} r16 v13 y1 l32 n{99 114}" },
    sfx_dmact = { pulse1 = "t225 @0213 y0 ~6,3 p6 l16 v8 o3 c d c v4 <a+", noise = "t225 v5 y0 l32 n{121 122} v3 y3 l8 n116" },
    sfx_dmpain = { pulse1 = "t225 @0213 y0 ~5,3 p3 l32 v12 o3 e c v8 <a v4 g", noise = "t225 v9 y1 l32 n{121 122}" },
    sfx_sgtdth = { pulse1 = "t225 @0213 y0 ~6,3 p8 l8 v12 o3 f l16 e d v8 c <a+ v4 g f", noise = "t225 v7 y0 l32 n{121 122} n{122 121} v5 y4 l4 n116" },
    sfx_brssit = { pulse1 = "t225 @0213 y0 ~6,3,4 p10 l8 v12 o3 c l8 d c l16 v8 <a+ g v4 f d+", noise = "t225 v7 y0 l32 n{121 122} n{122 121} v6 y4 l4 n117" },
    sfx_brsdth = { pulse1 = "t225 @0213 y0 ~6,3,4 p10 l8 v12 o3 d l8 c <a+ v8 l16 a g v4 f d c", noise = "t225 v8 y0 l32 n{121 122} n{122 121} v6 y5 l4 n117" },
    sfx_cacsit = { pulse1 = "t225 @0213 y0 ~4,5 p8 l8 v12 o4 c l16 d+ d v8 c <a+ v4 g", noise = "t225 v6 y0 l32 n{121 122} v4 y3 l8 n115" },
    sfx_cacdth = { pulse1 = "t225 @0213 y0 ~6,3 p8 l8 v12 o4 d l16 c <a+ v8 g f v4 d c", noise = "t225 v6 y0 l32 n{121 122} n{122 121} n{121 122} v5 y4 l4 n116" },
}

for f = 1, #Effects.FLIGHTS do
    local flight = Effects.FLIGHTS[f]
    for level = flight.quiet, flight.loud do
        Effects.list[flight.prefix .. level] = { noise = "t225 v" .. level .. " y0 l8 n" .. flight.noise }
        familyOf[flight.prefix .. level] = flight.family
        flights[flight.prefix .. level] = true
    end
end

--- The notes played when a volume option moves, one per step from 0 to the last, rising with the step.
Effects.steps = {}
for step = 0, #STEP_NOTES - 1 do
    Effects.steps[Effects.STEP_PREFIX .. step] = { pulse2 = "t240 @1 v10 y1 l16 o4 " .. STEP_NOTES[step + 1] }
end

--- Returns the family of an effect, or nil when it belongs to none.
function Effects.familyOf(name)
    return familyOf[name]
end

--- Returns the name of an effect at a step of its volume out of steps: the effect itself at the last step, a copy of it otherwise.
function Effects.stepName(name, step, steps)
    if step == steps then
        return name
    end
    return name .. "_" .. step
end

--- Returns true when an effect is one level of the roar of a flying missile, whose level follows the distance.
function Effects.isFlight(name)
    return flights[name] == true
end

--- Returns the highest level written in the pulse and noise voices of a tune.
function Effects.loudest(tune)
    local highest = 0
    for key, value in pairs(tune) do
        if type(value) == "string" and key ~= "wave" then
            for level in string.gmatch(value, "v(%d+)") do
                highest = math.max(highest, tonumber(level))
            end
        end
    end
    return highest
end

--- Returns a copy of an effect brought up so its loudest pulse or noise level is the loudest level of the chip, its shape kept; an effect sung by the wave voice, whose noise only colours the voice, is returned as written.
function Effects.raised(tune)
    if tune.wave then
        return tune
    end
    return Effects.scaled(tune, LOUDEST.noise / Effects.loudest(tune))
end

--- Returns a copy of a tune with every level of its voices multiplied by a factor, in whole levels, up to the loudest level of each voice.
function Effects.scaled(tune, factor)
    local copy = {}
    for key, value in pairs(tune) do
        if type(value) == "string" then
            copy[key] = string.gsub(value, "v(%d+)", function(level)
                return "v" .. math.min(math.floor(tonumber(level) * factor + 0.5), LOUDEST[key])
            end)
        else
            copy[key] = value
        end
    end
    return copy
end

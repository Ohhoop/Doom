-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.

require "SpiffBoyDoom/Games/Doom/Class"

local Info = {}
SpiffBoyDoom.Doom.Info = Info

Info.sprnames = {
    [0] = "TROO",
    "SHTG", "PUNG", "PISG", "PISF", "SHTF", "SHT2", "CHGG", "CHGF", "MISG", "MISF", "SAWG", "PLSG", "PLSF", "BFGG", "BFGF", "BLUD",
    "PUFF", "BAL1", "BAL2", "PLSS", "PLSE", "MISL", "BFS1", "BFE1", "BFE2", "TFOG", "IFOG", "PLAY", "POSS", "SPOS", "VILE", "FIRE",
    "FATB", "FBXP", "SKEL", "MANF", "FATT", "CPOS", "SARG", "HEAD", "BAL7", "BOSS", "BOS2", "SKUL", "SPID", "BSPI", "APLS", "APBX",
    "CYBR", "PAIN", "SSWV", "KEEN", "BBRN", "BOSF", "ARM1", "ARM2", "BAR1", "BEXP", "FCAN", "BON1", "BON2", "BKEY", "RKEY", "YKEY",
    "BSKU", "RSKU", "YSKU", "STIM", "MEDI", "SOUL", "PINV", "PSTR", "PINS", "MEGA", "SUIT", "PMAP", "PVIS", "CLIP", "AMMO", "ROCK",
    "BROK", "CELL", "CELP", "SHEL", "SBOX", "BPAK", "BFUG", "MGUN", "CSAW", "LAUN", "PLAS", "SHOT", "SGN2", "COLU", "SMT2", "GOR1",
    "POL2", "POL5", "POL4", "POL3", "POL1", "POL6", "GOR2", "GOR3", "GOR4", "GOR5", "SMIT", "COL1", "COL2", "COL3", "COL4", "CAND",
    "CBRA", "COL6", "TRE1", "TRE2", "ELEC", "CEYE", "FSKU", "COL5", "TBLU", "TGRN", "TRED", "SMBT", "SMGT", "SMRT", "HDB1", "HDB2",
    "HDB3", "HDB4", "HDB5", "HDB6", "POB1", "POB2", "BRS1", "TLMP", "TLP2",
}
Info.NUMSPRITES = 138
Info.SPR_TROO = 0
Info.SPR_SHTG = 1
Info.SPR_PUNG = 2
Info.SPR_PISG = 3
Info.SPR_PISF = 4
Info.SPR_SHTF = 5
Info.SPR_SHT2 = 6
Info.SPR_CHGG = 7
Info.SPR_CHGF = 8
Info.SPR_MISG = 9
Info.SPR_MISF = 10
Info.SPR_SAWG = 11
Info.SPR_PLSG = 12
Info.SPR_PLSF = 13
Info.SPR_BFGG = 14
Info.SPR_BFGF = 15
Info.SPR_BLUD = 16
Info.SPR_PUFF = 17
Info.SPR_BAL1 = 18
Info.SPR_BAL2 = 19
Info.SPR_PLSS = 20
Info.SPR_PLSE = 21
Info.SPR_MISL = 22
Info.SPR_BFS1 = 23
Info.SPR_BFE1 = 24
Info.SPR_BFE2 = 25
Info.SPR_TFOG = 26
Info.SPR_IFOG = 27
Info.SPR_PLAY = 28
Info.SPR_POSS = 29
Info.SPR_SPOS = 30
Info.SPR_VILE = 31
Info.SPR_FIRE = 32
Info.SPR_FATB = 33
Info.SPR_FBXP = 34
Info.SPR_SKEL = 35
Info.SPR_MANF = 36
Info.SPR_FATT = 37
Info.SPR_CPOS = 38
Info.SPR_SARG = 39
Info.SPR_HEAD = 40
Info.SPR_BAL7 = 41
Info.SPR_BOSS = 42
Info.SPR_BOS2 = 43
Info.SPR_SKUL = 44
Info.SPR_SPID = 45
Info.SPR_BSPI = 46
Info.SPR_APLS = 47
Info.SPR_APBX = 48
Info.SPR_CYBR = 49
Info.SPR_PAIN = 50
Info.SPR_SSWV = 51
Info.SPR_KEEN = 52
Info.SPR_BBRN = 53
Info.SPR_BOSF = 54
Info.SPR_ARM1 = 55
Info.SPR_ARM2 = 56
Info.SPR_BAR1 = 57
Info.SPR_BEXP = 58
Info.SPR_FCAN = 59
Info.SPR_BON1 = 60
Info.SPR_BON2 = 61
Info.SPR_BKEY = 62
Info.SPR_RKEY = 63
Info.SPR_YKEY = 64
Info.SPR_BSKU = 65
Info.SPR_RSKU = 66
Info.SPR_YSKU = 67
Info.SPR_STIM = 68
Info.SPR_MEDI = 69
Info.SPR_SOUL = 70
Info.SPR_PINV = 71
Info.SPR_PSTR = 72
Info.SPR_PINS = 73
Info.SPR_MEGA = 74
Info.SPR_SUIT = 75
Info.SPR_PMAP = 76
Info.SPR_PVIS = 77
Info.SPR_CLIP = 78
Info.SPR_AMMO = 79
Info.SPR_ROCK = 80
Info.SPR_BROK = 81
Info.SPR_CELL = 82
Info.SPR_CELP = 83
Info.SPR_SHEL = 84
Info.SPR_SBOX = 85
Info.SPR_BPAK = 86
Info.SPR_BFUG = 87
Info.SPR_MGUN = 88
Info.SPR_CSAW = 89
Info.SPR_LAUN = 90
Info.SPR_PLAS = 91
Info.SPR_SHOT = 92
Info.SPR_SGN2 = 93
Info.SPR_COLU = 94
Info.SPR_SMT2 = 95
Info.SPR_GOR1 = 96
Info.SPR_POL2 = 97
Info.SPR_POL5 = 98
Info.SPR_POL4 = 99
Info.SPR_POL3 = 100
Info.SPR_POL1 = 101
Info.SPR_POL6 = 102
Info.SPR_GOR2 = 103
Info.SPR_GOR3 = 104
Info.SPR_GOR4 = 105
Info.SPR_GOR5 = 106
Info.SPR_SMIT = 107
Info.SPR_COL1 = 108
Info.SPR_COL2 = 109
Info.SPR_COL3 = 110
Info.SPR_COL4 = 111
Info.SPR_CAND = 112
Info.SPR_CBRA = 113
Info.SPR_COL6 = 114
Info.SPR_TRE1 = 115
Info.SPR_TRE2 = 116
Info.SPR_ELEC = 117
Info.SPR_CEYE = 118
Info.SPR_FSKU = 119
Info.SPR_COL5 = 120
Info.SPR_TBLU = 121
Info.SPR_TGRN = 122
Info.SPR_TRED = 123
Info.SPR_SMBT = 124
Info.SPR_SMGT = 125
Info.SPR_SMRT = 126
Info.SPR_HDB1 = 127
Info.SPR_HDB2 = 128
Info.SPR_HDB3 = 129
Info.SPR_HDB4 = 130
Info.SPR_HDB5 = 131
Info.SPR_HDB6 = 132
Info.SPR_POB1 = 133
Info.SPR_POB2 = 134
Info.SPR_BRS1 = 135
Info.SPR_TLMP = 136
Info.SPR_TLP2 = 137
Info.MT_PLAYER = 0
Info.MT_POSSESSED = 1
Info.MT_SHOTGUY = 2
Info.MT_VILE = 3
Info.MT_FIRE = 4
Info.MT_UNDEAD = 5
Info.MT_TRACER = 6
Info.MT_SMOKE = 7
Info.MT_FATSO = 8
Info.MT_FATSHOT = 9
Info.MT_CHAINGUY = 10
Info.MT_TROOP = 11
Info.MT_SERGEANT = 12
Info.MT_SHADOWS = 13
Info.MT_HEAD = 14
Info.MT_BRUISER = 15
Info.MT_BRUISERSHOT = 16
Info.MT_KNIGHT = 17
Info.MT_SKULL = 18
Info.MT_SPIDER = 19
Info.MT_BABY = 20
Info.MT_CYBORG = 21
Info.MT_PAIN = 22
Info.MT_WOLFSS = 23
Info.MT_KEEN = 24
Info.MT_BOSSBRAIN = 25
Info.MT_BOSSSPIT = 26
Info.MT_BOSSTARGET = 27
Info.MT_SPAWNSHOT = 28
Info.MT_SPAWNFIRE = 29
Info.MT_BARREL = 30
Info.MT_TROOPSHOT = 31
Info.MT_HEADSHOT = 32
Info.MT_ROCKET = 33
Info.MT_PLASMA = 34
Info.MT_BFG = 35
Info.MT_ARACHPLAZ = 36
Info.MT_PUFF = 37
Info.MT_BLOOD = 38
Info.MT_TFOG = 39
Info.MT_IFOG = 40
Info.MT_TELEPORTMAN = 41
Info.MT_EXTRABFG = 42
Info.MT_MISC0 = 43
Info.MT_MISC1 = 44
Info.MT_MISC2 = 45
Info.MT_MISC3 = 46
Info.MT_MISC4 = 47
Info.MT_MISC5 = 48
Info.MT_MISC6 = 49
Info.MT_MISC7 = 50
Info.MT_MISC8 = 51
Info.MT_MISC9 = 52
Info.MT_MISC10 = 53
Info.MT_MISC11 = 54
Info.MT_MISC12 = 55
Info.MT_INV = 56
Info.MT_MISC13 = 57
Info.MT_INS = 58
Info.MT_MISC14 = 59
Info.MT_MISC15 = 60
Info.MT_MISC16 = 61
Info.MT_MEGA = 62
Info.MT_CLIP = 63
Info.MT_MISC17 = 64
Info.MT_MISC18 = 65
Info.MT_MISC19 = 66
Info.MT_MISC20 = 67
Info.MT_MISC21 = 68
Info.MT_MISC22 = 69
Info.MT_MISC23 = 70
Info.MT_MISC24 = 71
Info.MT_MISC25 = 72
Info.MT_CHAINGUN = 73
Info.MT_MISC26 = 74
Info.MT_MISC27 = 75
Info.MT_MISC28 = 76
Info.MT_SHOTGUN = 77
Info.MT_SUPERSHOTGUN = 78
Info.MT_MISC29 = 79
Info.MT_MISC30 = 80
Info.MT_MISC31 = 81
Info.MT_MISC32 = 82
Info.MT_MISC33 = 83
Info.MT_MISC34 = 84
Info.MT_MISC35 = 85
Info.MT_MISC36 = 86
Info.MT_MISC37 = 87
Info.MT_MISC38 = 88
Info.MT_MISC39 = 89
Info.MT_MISC40 = 90
Info.MT_MISC41 = 91
Info.MT_MISC42 = 92
Info.MT_MISC43 = 93
Info.MT_MISC44 = 94
Info.MT_MISC45 = 95
Info.MT_MISC46 = 96
Info.MT_MISC47 = 97
Info.MT_MISC48 = 98
Info.MT_MISC49 = 99
Info.MT_MISC50 = 100
Info.MT_MISC51 = 101
Info.MT_MISC52 = 102
Info.MT_MISC53 = 103
Info.MT_MISC54 = 104
Info.MT_MISC55 = 105
Info.MT_MISC56 = 106
Info.MT_MISC57 = 107
Info.MT_MISC58 = 108
Info.MT_MISC59 = 109
Info.MT_MISC60 = 110
Info.MT_MISC61 = 111
Info.MT_MISC62 = 112
Info.MT_MISC63 = 113
Info.MT_MISC64 = 114
Info.MT_MISC65 = 115
Info.MT_MISC66 = 116
Info.MT_MISC67 = 117
Info.MT_MISC68 = 118
Info.MT_MISC69 = 119
Info.MT_MISC70 = 120
Info.MT_MISC71 = 121
Info.MT_MISC72 = 122
Info.MT_MISC73 = 123
Info.MT_MISC74 = 124
Info.MT_MISC75 = 125
Info.MT_MISC76 = 126
Info.MT_MISC77 = 127
Info.MT_MISC78 = 128
Info.MT_MISC79 = 129
Info.MT_MISC80 = 130
Info.MT_MISC81 = 131
Info.MT_MISC82 = 132
Info.MT_MISC83 = 133
Info.MT_MISC84 = 134
Info.MT_MISC85 = 135
Info.MT_MISC86 = 136
Info.NUMMOBJTYPES = 137
Info.flags = {
    MF_SPECIAL = 1,
    MF_SOLID = 2,
    MF_SHOOTABLE = 4,
    MF_NOSECTOR = 8,
    MF_NOBLOCKMAP = 16,
    MF_TRANSSHIFT = 26,
    MF_AMBUSH = 32,
    MF_JUSTHIT = 64,
    MF_JUSTATTACKED = 128,
    MF_SPAWNCEILING = 256,
    MF_NOGRAVITY = 512,
    MF_DROPOFF = 1024,
    MF_PICKUP = 2048,
    MF_NOCLIP = 4096,
    MF_SLIDE = 8192,
    MF_FLOAT = 16384,
    MF_TELEPORT = 32768,
    MF_MISSILE = 65536,
    MF_DROPPED = 131072,
    MF_SHADOW = 262144,
    MF_NOBLOOD = 524288,
    MF_CORPSE = 1048576,
    MF_INFLOAT = 2097152,
    MF_COUNTKILL = 4194304,
    MF_COUNTITEM = 8388608,
    MF_SKULLFLY = 16777216,
    MF_NOTDMATCH = 33554432,
    MF_TRANSLATION = 201326592,
}
Info.mobjinfo = {}
Info.mobjinfo[0] = { doomednum = -1, spawnstate = 149, spawnhealth = 100, seestate = 150, seesound = false, reactiontime = 0, attacksound = false, painstate = 156, painchance = 255, painsound = "sfx_plpain", meleestate = 0, missilestate = 154, deathstate = 158, xdeathstate = 165, deathsound = "sfx_pldeth", speed = 0, radius = 16, height = 56, mass = 100, damage = 0, activesound = false, flags = 33557510, raisestate = 0 }
Info.mobjinfo[1] = { doomednum = 3004, spawnstate = 174, spawnhealth = 20, seestate = 176, seesound = "sfx_posit1", reactiontime = 8, attacksound = "sfx_pistol", painstate = 187, painchance = 200, painsound = "sfx_popain", meleestate = 0, missilestate = 184, deathstate = 189, xdeathstate = 194, deathsound = "sfx_podth1", speed = 8, radius = 20, height = 56, mass = 100, damage = 0, activesound = "sfx_posact", flags = 4194310, raisestate = 203 }
Info.mobjinfo[2] = { doomednum = 9, spawnstate = 207, spawnhealth = 30, seestate = 209, seesound = "sfx_posit2", reactiontime = 8, attacksound = 0, painstate = 220, painchance = 170, painsound = "sfx_popain", meleestate = 0, missilestate = 217, deathstate = 222, xdeathstate = 227, deathsound = "sfx_podth2", speed = 8, radius = 20, height = 56, mass = 100, damage = 0, activesound = "sfx_posact", flags = 4194310, raisestate = 236 }
Info.mobjinfo[3] = { doomednum = 64, spawnstate = 241, spawnhealth = 700, seestate = 243, seesound = "sfx_vilsit", reactiontime = 8, attacksound = 0, painstate = 269, painchance = 10, painsound = "sfx_vipain", meleestate = 0, missilestate = 255, deathstate = 271, xdeathstate = 0, deathsound = "sfx_vildth", speed = 15, radius = 20, height = 56, mass = 500, damage = 0, activesound = "sfx_vilact", flags = 4194310, raisestate = 0 }
Info.mobjinfo[4] = { doomednum = -1, spawnstate = 281, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 528, raisestate = 0 }
Info.mobjinfo[5] = { doomednum = 66, spawnstate = 321, spawnhealth = 300, seestate = 323, seesound = "sfx_skesit", reactiontime = 8, attacksound = 0, painstate = 343, painchance = 100, painsound = "sfx_popain", meleestate = 335, missilestate = 339, deathstate = 345, xdeathstate = 0, deathsound = "sfx_skedth", speed = 10, radius = 20, height = 56, mass = 500, damage = 0, activesound = "sfx_skeact", flags = 4194310, raisestate = 351 }
Info.mobjinfo[6] = { doomednum = -1, spawnstate = 316, spawnhealth = 1000, seestate = 0, seesound = "sfx_skeatk", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 318, xdeathstate = 0, deathsound = "sfx_barexp", speed = 10, radius = 11, height = 8, mass = 100, damage = 10, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[7] = { doomednum = -1, spawnstate = 311, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 528, raisestate = 0 }
Info.mobjinfo[8] = { doomednum = 67, spawnstate = 362, spawnhealth = 600, seestate = 364, seesound = "sfx_mansit", reactiontime = 8, attacksound = 0, painstate = 386, painchance = 80, painsound = "sfx_mnpain", meleestate = 0, missilestate = 376, deathstate = 388, xdeathstate = 0, deathsound = "sfx_mandth", speed = 8, radius = 48, height = 64, mass = 1000, damage = 0, activesound = "sfx_posact", flags = 4194310, raisestate = 398 }
Info.mobjinfo[9] = { doomednum = -1, spawnstate = 357, spawnhealth = 1000, seestate = 0, seesound = "sfx_firsht", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 359, xdeathstate = 0, deathsound = "sfx_firxpl", speed = 20, radius = 6, height = 8, mass = 100, damage = 8, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[10] = { doomednum = 65, spawnstate = 406, spawnhealth = 70, seestate = 408, seesound = "sfx_posit2", reactiontime = 8, attacksound = 0, painstate = 420, painchance = 170, painsound = "sfx_popain", meleestate = 0, missilestate = 416, deathstate = 422, xdeathstate = 429, deathsound = "sfx_podth2", speed = 8, radius = 20, height = 56, mass = 100, damage = 0, activesound = "sfx_posact", flags = 4194310, raisestate = 435 }
Info.mobjinfo[11] = { doomednum = 3001, spawnstate = 442, spawnhealth = 60, seestate = 444, seesound = "sfx_bgsit1", reactiontime = 8, attacksound = 0, painstate = 455, painchance = 200, painsound = "sfx_popain", meleestate = 452, missilestate = 452, deathstate = 457, xdeathstate = 462, deathsound = "sfx_bgdth1", speed = 8, radius = 20, height = 56, mass = 100, damage = 0, activesound = "sfx_bgact", flags = 4194310, raisestate = 470 }
Info.mobjinfo[12] = { doomednum = 3002, spawnstate = 475, spawnhealth = 150, seestate = 477, seesound = "sfx_sgtsit", reactiontime = 8, attacksound = "sfx_sgtatk", painstate = 488, painchance = 180, painsound = "sfx_dmpain", meleestate = 485, missilestate = 0, deathstate = 490, xdeathstate = 0, deathsound = "sfx_sgtdth", speed = 10, radius = 30, height = 56, mass = 400, damage = 0, activesound = "sfx_dmact", flags = 4194310, raisestate = 496 }
Info.mobjinfo[13] = { doomednum = 58, spawnstate = 475, spawnhealth = 150, seestate = 477, seesound = "sfx_sgtsit", reactiontime = 8, attacksound = "sfx_sgtatk", painstate = 488, painchance = 180, painsound = "sfx_dmpain", meleestate = 485, missilestate = 0, deathstate = 490, xdeathstate = 0, deathsound = "sfx_sgtdth", speed = 10, radius = 30, height = 56, mass = 400, damage = 0, activesound = "sfx_dmact", flags = 4456454, raisestate = 496 }
Info.mobjinfo[14] = { doomednum = 3005, spawnstate = 502, spawnhealth = 400, seestate = 503, seesound = "sfx_cacsit", reactiontime = 8, attacksound = 0, painstate = 507, painchance = 128, painsound = "sfx_dmpain", meleestate = 0, missilestate = 504, deathstate = 510, xdeathstate = 0, deathsound = "sfx_cacdth", speed = 8, radius = 31, height = 56, mass = 400, damage = 0, activesound = "sfx_dmact", flags = 4211206, raisestate = 516 }
Info.mobjinfo[15] = { doomednum = 3003, spawnstate = 527, spawnhealth = 1000, seestate = 529, seesound = "sfx_brssit", reactiontime = 8, attacksound = 0, painstate = 540, painchance = 50, painsound = "sfx_dmpain", meleestate = 537, missilestate = 537, deathstate = 542, xdeathstate = 0, deathsound = "sfx_brsdth", speed = 8, radius = 24, height = 64, mass = 1000, damage = 0, activesound = "sfx_dmact", flags = 4194310, raisestate = 549 }
Info.mobjinfo[16] = { doomednum = -1, spawnstate = 522, spawnhealth = 1000, seestate = 0, seesound = "sfx_firsht", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 524, xdeathstate = 0, deathsound = "sfx_firxpl", speed = 15, radius = 6, height = 8, mass = 100, damage = 8, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[17] = { doomednum = 69, spawnstate = 556, spawnhealth = 500, seestate = 558, seesound = "sfx_kntsit", reactiontime = 8, attacksound = 0, painstate = 569, painchance = 50, painsound = "sfx_dmpain", meleestate = 566, missilestate = 566, deathstate = 571, xdeathstate = 0, deathsound = "sfx_kntdth", speed = 8, radius = 24, height = 64, mass = 1000, damage = 0, activesound = "sfx_dmact", flags = 4194310, raisestate = 578 }
Info.mobjinfo[18] = { doomednum = 3006, spawnstate = 585, spawnhealth = 100, seestate = 587, seesound = 0, reactiontime = 8, attacksound = "sfx_sklatk", painstate = 593, painchance = 256, painsound = "sfx_dmpain", meleestate = 0, missilestate = 589, deathstate = 595, xdeathstate = 0, deathsound = "sfx_firxpl", speed = 8, radius = 16, height = 56, mass = 50, damage = 3, activesound = "sfx_dmact", flags = 16902, raisestate = 0 }
Info.mobjinfo[19] = { doomednum = 7, spawnstate = 601, spawnhealth = 3000, seestate = 603, seesound = "sfx_spisit", reactiontime = 8, attacksound = "sfx_shotgn", painstate = 619, painchance = 40, painsound = "sfx_dmpain", meleestate = 0, missilestate = 615, deathstate = 621, xdeathstate = 0, deathsound = "sfx_spidth", speed = 12, radius = 128, height = 100, mass = 1000, damage = 0, activesound = "sfx_dmact", flags = 4194310, raisestate = 0 }
Info.mobjinfo[20] = { doomednum = 68, spawnstate = 632, spawnhealth = 500, seestate = 634, seesound = "sfx_bspsit", reactiontime = 8, attacksound = 0, painstate = 651, painchance = 128, painsound = "sfx_dmpain", meleestate = 0, missilestate = 647, deathstate = 653, xdeathstate = 0, deathsound = "sfx_bspdth", speed = 12, radius = 64, height = 64, mass = 600, damage = 0, activesound = "sfx_bspact", flags = 4194310, raisestate = 660 }
Info.mobjinfo[21] = { doomednum = 16, spawnstate = 674, spawnhealth = 4000, seestate = 676, seesound = "sfx_cybsit", reactiontime = 8, attacksound = 0, painstate = 690, painchance = 20, painsound = "sfx_dmpain", meleestate = 0, missilestate = 684, deathstate = 691, xdeathstate = 0, deathsound = "sfx_cybdth", speed = 16, radius = 40, height = 110, mass = 1000, damage = 0, activesound = "sfx_dmact", flags = 4194310, raisestate = 0 }
Info.mobjinfo[22] = { doomednum = 71, spawnstate = 701, spawnhealth = 400, seestate = 702, seesound = "sfx_pesit", reactiontime = 8, attacksound = 0, painstate = 712, painchance = 128, painsound = "sfx_pepain", meleestate = 0, missilestate = 708, deathstate = 714, xdeathstate = 0, deathsound = "sfx_pedth", speed = 8, radius = 31, height = 56, mass = 400, damage = 0, activesound = "sfx_dmact", flags = 4211206, raisestate = 720 }
Info.mobjinfo[23] = { doomednum = 84, spawnstate = 726, spawnhealth = 50, seestate = 728, seesound = "sfx_sssit", reactiontime = 8, attacksound = 0, painstate = 742, painchance = 170, painsound = "sfx_popain", meleestate = 0, missilestate = 736, deathstate = 744, xdeathstate = 749, deathsound = "sfx_ssdth", speed = 8, radius = 20, height = 56, mass = 100, damage = 0, activesound = "sfx_posact", flags = 4194310, raisestate = 758 }
Info.mobjinfo[24] = { doomednum = 72, spawnstate = 763, spawnhealth = 100, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 776, painchance = 256, painsound = "sfx_keenpn", meleestate = 0, missilestate = 0, deathstate = 764, xdeathstate = 0, deathsound = "sfx_keendt", speed = 0, radius = 16, height = 72, mass = 10000000, damage = 0, activesound = false, flags = 4195078, raisestate = 0 }
Info.mobjinfo[25] = { doomednum = 88, spawnstate = 778, spawnhealth = 250, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 779, painchance = 255, painsound = "sfx_bospn", meleestate = 0, missilestate = 0, deathstate = 780, xdeathstate = 0, deathsound = "sfx_bosdth", speed = 0, radius = 16, height = 16, mass = 10000000, damage = 0, activesound = false, flags = 6, raisestate = 0 }
Info.mobjinfo[26] = { doomednum = 89, spawnstate = 784, spawnhealth = 1000, seestate = 785, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 32, mass = 100, damage = 0, activesound = false, flags = 24, raisestate = 0 }
Info.mobjinfo[27] = { doomednum = 87, spawnstate = 0, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 32, mass = 100, damage = 0, activesound = false, flags = 24, raisestate = 0 }
Info.mobjinfo[28] = { doomednum = -1, spawnstate = 787, spawnhealth = 1000, seestate = 0, seesound = "sfx_bospit", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = "sfx_firxpl", speed = 10, radius = 6, height = 32, mass = 100, damage = 3, activesound = false, flags = 71184, raisestate = 0 }
Info.mobjinfo[29] = { doomednum = -1, spawnstate = 791, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 528, raisestate = 0 }
Info.mobjinfo[30] = { doomednum = 2035, spawnstate = 806, spawnhealth = 20, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 808, xdeathstate = 0, deathsound = "sfx_barexp", speed = 0, radius = 10, height = 42, mass = 100, damage = 0, activesound = false, flags = 524294, raisestate = 0 }
Info.mobjinfo[31] = { doomednum = -1, spawnstate = 97, spawnhealth = 1000, seestate = 0, seesound = "sfx_firsht", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 99, xdeathstate = 0, deathsound = "sfx_firxpl", speed = 10, radius = 6, height = 8, mass = 100, damage = 3, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[32] = { doomednum = -1, spawnstate = 102, spawnhealth = 1000, seestate = 0, seesound = "sfx_firsht", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 104, xdeathstate = 0, deathsound = "sfx_firxpl", speed = 10, radius = 6, height = 8, mass = 100, damage = 5, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[33] = { doomednum = -1, spawnstate = 114, spawnhealth = 1000, seestate = 0, seesound = "sfx_rlaunc", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 127, xdeathstate = 0, deathsound = "sfx_barexp", speed = 20, radius = 11, height = 8, mass = 100, damage = 20, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[34] = { doomednum = -1, spawnstate = 107, spawnhealth = 1000, seestate = 0, seesound = "sfx_plasma", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 109, xdeathstate = 0, deathsound = "sfx_firxpl", speed = 25, radius = 13, height = 8, mass = 100, damage = 5, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[35] = { doomednum = -1, spawnstate = 115, spawnhealth = 1000, seestate = 0, seesound = 0, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 117, xdeathstate = 0, deathsound = "sfx_rxplod", speed = 25, radius = 13, height = 8, mass = 100, damage = 100, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[36] = { doomednum = -1, spawnstate = 667, spawnhealth = 1000, seestate = 0, seesound = "sfx_plasma", reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 669, xdeathstate = 0, deathsound = "sfx_firxpl", speed = 25, radius = 13, height = 8, mass = 100, damage = 5, activesound = false, flags = 67088, raisestate = 0 }
Info.mobjinfo[37] = { doomednum = -1, spawnstate = 93, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 528, raisestate = 0 }
Info.mobjinfo[38] = { doomednum = -1, spawnstate = 90, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 16, raisestate = 0 }
Info.mobjinfo[39] = { doomednum = -1, spawnstate = 130, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 528, raisestate = 0 }
Info.mobjinfo[40] = { doomednum = -1, spawnstate = 142, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 528, raisestate = 0 }
Info.mobjinfo[41] = { doomednum = 14, spawnstate = 0, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 24, raisestate = 0 }
Info.mobjinfo[42] = { doomednum = -1, spawnstate = 123, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 528, raisestate = 0 }
Info.mobjinfo[43] = { doomednum = 2018, spawnstate = 802, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[44] = { doomednum = 2019, spawnstate = 804, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[45] = { doomednum = 2014, spawnstate = 816, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[46] = { doomednum = 2015, spawnstate = 822, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[47] = { doomednum = 5, spawnstate = 828, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 33554433, raisestate = 0 }
Info.mobjinfo[48] = { doomednum = 13, spawnstate = 830, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 33554433, raisestate = 0 }
Info.mobjinfo[49] = { doomednum = 6, spawnstate = 832, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 33554433, raisestate = 0 }
Info.mobjinfo[50] = { doomednum = 39, spawnstate = 838, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 33554433, raisestate = 0 }
Info.mobjinfo[51] = { doomednum = 38, spawnstate = 836, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 33554433, raisestate = 0 }
Info.mobjinfo[52] = { doomednum = 40, spawnstate = 834, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 33554433, raisestate = 0 }
Info.mobjinfo[53] = { doomednum = 2011, spawnstate = 840, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[54] = { doomednum = 2012, spawnstate = 841, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[55] = { doomednum = 2013, spawnstate = 842, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[56] = { doomednum = 2022, spawnstate = 848, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[57] = { doomednum = 2023, spawnstate = 852, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[58] = { doomednum = 2024, spawnstate = 853, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[59] = { doomednum = 2025, spawnstate = 861, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[60] = { doomednum = 2026, spawnstate = 862, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[61] = { doomednum = 2045, spawnstate = 868, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[62] = { doomednum = 83, spawnstate = 857, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 8388609, raisestate = 0 }
Info.mobjinfo[63] = { doomednum = 2007, spawnstate = 870, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[64] = { doomednum = 2048, spawnstate = 871, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[65] = { doomednum = 2010, spawnstate = 872, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[66] = { doomednum = 2046, spawnstate = 873, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[67] = { doomednum = 2047, spawnstate = 874, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[68] = { doomednum = 17, spawnstate = 875, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[69] = { doomednum = 2008, spawnstate = 876, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[70] = { doomednum = 2049, spawnstate = 877, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[71] = { doomednum = 8, spawnstate = 878, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[72] = { doomednum = 2006, spawnstate = 879, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[73] = { doomednum = 2002, spawnstate = 880, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[74] = { doomednum = 2005, spawnstate = 881, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[75] = { doomednum = 2003, spawnstate = 882, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[76] = { doomednum = 2004, spawnstate = 883, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[77] = { doomednum = 2001, spawnstate = 884, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[78] = { doomednum = 82, spawnstate = 885, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 1, raisestate = 0 }
Info.mobjinfo[79] = { doomednum = 85, spawnstate = 959, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[80] = { doomednum = 86, spawnstate = 963, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[81] = { doomednum = 2028, spawnstate = 886, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[82] = { doomednum = 30, spawnstate = 907, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[83] = { doomednum = 31, spawnstate = 908, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[84] = { doomednum = 32, spawnstate = 909, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[85] = { doomednum = 33, spawnstate = 910, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[86] = { doomednum = 37, spawnstate = 913, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[87] = { doomednum = 36, spawnstate = 924, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[88] = { doomednum = 41, spawnstate = 917, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[89] = { doomednum = 42, spawnstate = 921, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[90] = { doomednum = 43, spawnstate = 914, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[91] = { doomednum = 44, spawnstate = 926, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[92] = { doomednum = 45, spawnstate = 930, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[93] = { doomednum = 46, spawnstate = 934, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[94] = { doomednum = 55, spawnstate = 938, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[95] = { doomednum = 56, spawnstate = 942, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[96] = { doomednum = 57, spawnstate = 946, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[97] = { doomednum = 47, spawnstate = 906, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[98] = { doomednum = 48, spawnstate = 916, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[99] = { doomednum = 34, spawnstate = 911, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[100] = { doomednum = 35, spawnstate = 912, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[101] = { doomednum = 49, spawnstate = 888, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 68, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[102] = { doomednum = 50, spawnstate = 902, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 84, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[103] = { doomednum = 51, spawnstate = 903, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 84, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[104] = { doomednum = 52, spawnstate = 904, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 68, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[105] = { doomednum = 53, spawnstate = 905, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 52, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[106] = { doomednum = 59, spawnstate = 902, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 84, mass = 100, damage = 0, activesound = false, flags = 768, raisestate = 0 }
Info.mobjinfo[107] = { doomednum = 60, spawnstate = 904, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 68, mass = 100, damage = 0, activesound = false, flags = 768, raisestate = 0 }
Info.mobjinfo[108] = { doomednum = 61, spawnstate = 903, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 52, mass = 100, damage = 0, activesound = false, flags = 768, raisestate = 0 }
Info.mobjinfo[109] = { doomednum = 62, spawnstate = 905, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 52, mass = 100, damage = 0, activesound = false, flags = 768, raisestate = 0 }
Info.mobjinfo[110] = { doomednum = 63, spawnstate = 888, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 68, mass = 100, damage = 0, activesound = false, flags = 768, raisestate = 0 }
Info.mobjinfo[111] = { doomednum = 22, spawnstate = 515, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[112] = { doomednum = 15, spawnstate = 164, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[113] = { doomednum = 18, spawnstate = 193, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[114] = { doomednum = 21, spawnstate = 495, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[115] = { doomednum = 23, spawnstate = 600, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[116] = { doomednum = 20, spawnstate = 461, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[117] = { doomednum = 19, spawnstate = 226, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[118] = { doomednum = 10, spawnstate = 173, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[119] = { doomednum = 12, spawnstate = 173, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[120] = { doomednum = 28, spawnstate = 894, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[121] = { doomednum = 24, spawnstate = 895, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 0, raisestate = 0 }
Info.mobjinfo[122] = { doomednum = 27, spawnstate = 896, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[123] = { doomednum = 29, spawnstate = 897, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[124] = { doomednum = 25, spawnstate = 899, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[125] = { doomednum = 26, spawnstate = 900, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[126] = { doomednum = 54, spawnstate = 915, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 32, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[127] = { doomednum = 70, spawnstate = 813, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 16, mass = 100, damage = 0, activesound = false, flags = 2, raisestate = 0 }
Info.mobjinfo[128] = { doomednum = 73, spawnstate = 950, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 88, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[129] = { doomednum = 74, spawnstate = 951, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 88, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[130] = { doomednum = 75, spawnstate = 952, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 64, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[131] = { doomednum = 76, spawnstate = 953, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 64, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[132] = { doomednum = 77, spawnstate = 954, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 64, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[133] = { doomednum = 78, spawnstate = 955, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 16, height = 64, mass = 100, damage = 0, activesound = false, flags = 770, raisestate = 0 }
Info.mobjinfo[134] = { doomednum = 79, spawnstate = 956, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 16, raisestate = 0 }
Info.mobjinfo[135] = { doomednum = 80, spawnstate = 957, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 16, raisestate = 0 }
Info.mobjinfo[136] = { doomednum = 81, spawnstate = 958, spawnhealth = 1000, seestate = 0, seesound = false, reactiontime = 8, attacksound = false, painstate = 0, painchance = 0, painsound = false, meleestate = 0, missilestate = 0, deathstate = 0, xdeathstate = 0, deathsound = false, speed = 0, radius = 20, height = 16, mass = 100, damage = 0, activesound = false, flags = 16, raisestate = 0 }


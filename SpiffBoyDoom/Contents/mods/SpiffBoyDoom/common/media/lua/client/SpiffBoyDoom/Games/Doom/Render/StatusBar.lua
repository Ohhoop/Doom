-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Render/Pictures"

local Render = SpiffBoyDoom.Doom.Render
local P = SpiffBoyDoom.Doom.P
local floor = math.floor

local StatusBar = {}
Render.StatusBar = StatusBar

local Pictures = Render.Pictures


local NUMPAINFACES = 5
local NUMSTRAIGHTFACES = 3
local FACESTRIDE = 8
local TURNOFFSET = 3
local OUCHOFFSET = 5
local EVILGRINOFFSET = 6
local RAMPAGEOFFSET = 7
local GODFACE = NUMPAINFACES * FACESTRIDE
local DEADFACE = GODFACE + 1
local EVILGRINCOUNT = 2 * 35
local STRAIGHTFACECOUNT = 17
local TURNCOUNT = 35
local RAMPAGEDELAY = 2 * 35
local MUCHPAIN = 20
local NUMWEAPONS = 9
local CF_GODMODE = 2
local PW_INVULNERABILITY = 0
local AM_NOAMMO = 5
local WEAPON_AMMO = { [0] = 5, 0, 1, 0, 3, 2, 2, 5, 1 }
local AMMO_Y = { [0] = 173, 179, 191, 185 }

local FACE_NAMES = {}
for pain = 0, NUMPAINFACES - 1 do
    local base = pain * FACESTRIDE
    for straight = 0, NUMSTRAIGHTFACES - 1 do
        FACE_NAMES[base + straight] = "STFST" .. pain .. straight
    end
    FACE_NAMES[base + TURNOFFSET] = "STFTR" .. pain .. "0"
    FACE_NAMES[base + TURNOFFSET + 1] = "STFTL" .. pain .. "0"
    FACE_NAMES[base + OUCHOFFSET] = "STFOUCH" .. pain
    FACE_NAMES[base + EVILGRINOFFSET] = "STFEVL" .. pain
    FACE_NAMES[base + RAMPAGEOFFSET] = "STFKILL" .. pain
end
FACE_NAMES[GODFACE] = "STFGOD0"
FACE_NAMES[DEADFACE] = "STFDEAD0"

local SHADES = SpiffBoy.Cartridges.SHADES
local BAR = {
    top = 105, height = 15, numberY = 103, textShade = 4, labelShade = 3, lineShade = 2, dimShade = 2,
    healthCentre = 14, armorCentre = 93,
    armsX = { [0] = 31, 36, 41, 46, 51, 56 }, armsY = 107,
    faceX = 64, faceY = 106,
    keysX = 110, keysY = { [0] = 107, 111, 115 },
    tableRight = { [0] = 141, 178, 178, 141 }, tableY = { [0] = 107, 107, 114, 114 }, markerX = { [0] = 118, 155, 155, 118 }, markerW = 2,
    digitPitch = 4, digitW = 3, digitH = 5,
}
local STRIPS = {
    big = { cell = 24, height = 7, perRow = 85, top = 107 },
    small = { cell = 12, height = 5, perRow = 170 },
    arms = { cell = 29, width = 28, perRow = 70, x = 31, y = 107 },
    keys = { cell = 6, width = 5, height = 11, x = 110, y = 107 },
}
local opPool = {}
local opCount = 0
local barOps = {}
local buildCount = 0

--- Returns true when a C style flag or count is set: neither nil, false nor zero.
local function on(value)
    return value ~= nil and value ~= false and value ~= 0
end
StatusBar.on = on

--- Returns the pain offset of the face for the health of the player, kept in the state of the bar as ST_calcPainOffset keeps it.
local function painOffset(st, player)
    local health = player.health
    if health > 100 then
        health = 100
    end
    if health ~= st.oldhealthcalc then
        st.lastcalc = FACESTRIDE * floor(((100 - health) * NUMPAINFACES) / 101)
        st.oldhealthcalc = health
    end
    return st.lastcalc
end

--- Creates the state of the status bar for the current level, as ST_Start does.
local function startBar(doom, player)
    local old = {}
    for i = 0, NUMWEAPONS - 1 do
        old[i] = on(player.weaponowned[i])
    end
    doom.st = {
        level = doom.level,
        faceindex = 0, facecount = 0, priority = 0, lastattackdown = -1,
        oldhealth = -1, oldhealthcalc = -1, lastcalc = 0, randomnumber = 0, clock = 0,
        oldweaponsowned = old,
    }
end

--- Updates the face of the status bar, as ST_updateFaceWidget does.
local function updateFace(st, player)
    if st.priority < 10 and not on(player.health) then
        st.priority = 9
        st.faceindex = DEADFACE
        st.facecount = 1
    end
    if st.priority < 9 and on(player.bonuscount) then
        local evilGrin = false
        for i = 0, NUMWEAPONS - 1 do
            local owned = on(player.weaponowned[i])
            if st.oldweaponsowned[i] ~= owned then
                evilGrin = true
                st.oldweaponsowned[i] = owned
            end
        end
        if evilGrin then
            st.priority = 8
            st.facecount = EVILGRINCOUNT
            st.faceindex = painOffset(st, player) + EVILGRINOFFSET
        end
    end
    if st.priority < 8 and on(player.damagecount) and player.attacker and player.attacker ~= player.mo then
        st.priority = 7
        if player.health - st.oldhealth > MUCHPAIN then
            st.facecount = TURNCOUNT
            st.faceindex = painOffset(st, player) + OUCHOFFSET
        else
            local mo = player.mo
            local badguy = P.R_PointToAngle2(mo.x, mo.y, player.attacker.x, player.attacker.y)
            local diff
            local right
            if badguy > mo.angle then
                diff = badguy - mo.angle
                right = diff > P.ANG180
            else
                diff = mo.angle - badguy
                right = diff <= P.ANG180
            end
            st.facecount = TURNCOUNT
            st.faceindex = painOffset(st, player)
            if diff < P.ANG45 then
                st.faceindex = st.faceindex + RAMPAGEOFFSET
            elseif right then
                st.faceindex = st.faceindex + TURNOFFSET
            else
                st.faceindex = st.faceindex + TURNOFFSET + 1
            end
        end
    end
    if st.priority < 7 and on(player.damagecount) then
        if player.health - st.oldhealth > MUCHPAIN then
            st.priority = 7
            st.facecount = TURNCOUNT
            st.faceindex = painOffset(st, player) + OUCHOFFSET
        else
            st.priority = 6
            st.facecount = TURNCOUNT
            st.faceindex = painOffset(st, player) + RAMPAGEOFFSET
        end
    end
    if st.priority < 6 then
        if on(player.attackdown) then
            if st.lastattackdown == -1 then
                st.lastattackdown = RAMPAGEDELAY
            else
                st.lastattackdown = st.lastattackdown - 1
                if st.lastattackdown == 0 then
                    st.priority = 5
                    st.faceindex = painOffset(st, player) + RAMPAGEOFFSET
                    st.facecount = 1
                    st.lastattackdown = 1
                end
            end
        else
            st.lastattackdown = -1
        end
    end
    if st.priority < 5 then
        local cheats = player.cheats
        local god = floor(cheats / CF_GODMODE) - floor(cheats / (CF_GODMODE * 2)) * 2 == 1
        if god or on(player.powers[PW_INVULNERABILITY]) then
            st.priority = 4
            st.faceindex = GODFACE
            st.facecount = 1
        end
    end
    if st.facecount == 0 then
        st.faceindex = painOffset(st, player) + (st.randomnumber - floor(st.randomnumber / 3) * 3)
        st.facecount = STRAIGHTFACECOUNT
        st.priority = 0
    end
    st.facecount = st.facecount - 1
end

--- Advances the status bar by one gametic, as ST_Ticker does: the clock, the random number and the face, kept in doom.st.
function StatusBar.tick(doom)
    local player = doom.player
    if not player or not doom.level then
        return
    end
    if not doom.st or doom.st.level ~= doom.level then
        startBar(doom, player)
    end
    local st = doom.st
    st.clock = st.clock + 1
    st.randomnumber = P.M_Random()
    updateFace(st, player)
    st.oldhealth = player.health
end

--- Returns the next operation table of the pool, cleared of the fields of its last use.
local function nextOp(kind)
    opCount = opCount + 1
    local op = opPool[opCount]
    if not op then
        op = {}
        opPool[opCount] = op
    end
    op.kind = kind
    op.text = nil
    op.lump = nil
    op.align = nil
    return op
end

--- Adds a filled rectangle in a shade to a list of operations.
local function addRect(ops, x, y, w, h, shade)
    local op = nextOp("rect")
    op.x, op.y, op.w, op.h, op.shade = x, y, w, h, shade
    ops[#ops + 1] = op
end

--- Adds a line of the pixel font to a list of operations, its x the left edge, the right edge or the centre after the align.
local function addText(ops, text, x, y, align, shade)
    local op = nextOp("text")
    op.text, op.x, op.y, op.align, op.shade = text, x, y, align, shade
    ops[#ops + 1] = op
end

--- Adds a mask of the status bar art, drawn at its own size in a shade, to a list of operations.
local function addIcon(ops, name, x, y, shade)
    local op = nextOp("icon")
    op.text, op.x, op.y, op.shade = name, x, y, shade
    ops[#ops + 1] = op
end

--- Adds a digit of the small font of the status bar to a list of operations.
local function addDigit(ops, digit, x, y, shade)
    local op = nextOp("digit")
    op.text, op.x, op.y, op.shade = digit, x, y, shade
    ops[#ops + 1] = op
end

--- Adds a whole number in the small digits of the status bar, its right edge at x.
local function addSmallNumber(ops, value, right, y, shade)
    local number = floor(value)
    if number < 0 then
        number = 0
    end
    local x = right - BAR.digitW
    repeat
        addDigit(ops, number - floor(number / 10) * 10, x, y, shade)
        number = floor(number / 10)
        x = x - BAR.digitPitch
    until number == 0
end

--- Adds a region of a strip of the status bar art, drawn at its own size in a shade, to a list of operations.
local function addSheet(ops, strip, sx, sy, w, h, x, y, shade)
    local op = nextOp("sheet")
    op.text, op.sx, op.sy, op.w, op.h, op.x, op.y, op.shade = strip, sx, sy, w, h, x, y, shade
    ops[#ops + 1] = op
end

--- Adds a value from 0 to 200 and its percent sign in the big digits, centred on x, from the strip of every value.
local function addBigNumber(ops, value, centre, shade)
    local number = floor(value)
    if number < 0 then
        number = 0
    elseif number > 200 then
        number = 200
    end
    local strip = STRIPS.big
    local digits = string.len(tostring(number)) + 1
    local width = digits * 6 - 1
    local sx = (number - floor(number / strip.perRow) * strip.perRow) * strip.cell
    local sy = floor(number / strip.perRow) * strip.height
    addSheet(ops, "big", sx, sy, width, strip.height, centre - floor(width / 2), strip.top, shade)
end

--- Adds an ammo count from 0 to 600 in the small digits, its right edge at x, from the strip of every count.
local function addAmmoNumber(ops, value, right, y, shade)
    local number = floor(value)
    if number < 0 then
        number = 0
    elseif number > 600 then
        number = 600
    end
    local strip = STRIPS.small
    local sx = (number - floor(number / strip.perRow) * strip.perRow) * strip.cell
    local sy = floor(number / strip.perRow) * strip.height
    addSheet(ops, "small", sx, sy, strip.cell, strip.height, right - strip.cell + 1, y, shade)
end

--- Adds a picture of the content, drawn at its own size with its top left corner at x, y, to a list of operations.
local function addPicture(ops, lump, x, y)
    local op = nextOp("picture")
    op.lump, op.x, op.y = lump, x, y
    ops[#ops + 1] = op
end

StatusBar.addRect = addRect
StatusBar.addText = addText

--- Starts a new list of operations from the pool shared by the status bar and the message line, which both last until the next gametic.
function StatusBar.beginOps()
    opCount = 0
end

--- Returns the operations of the status bar for the player, laid out like the status bar of DOOM: health, the owned weapons, the face of the marine, armor, keys and the table of ammo, the ammo of the weapon in hand marked and brighter.
function StatusBar.build(doom)
    local ops = barOps
    for i = #ops, 1, -1 do
        ops[i] = nil
    end
    addRect(ops, 0, BAR.top, 180, BAR.height, 1)
    addIcon(ops, "lines", 0, BAR.top, BAR.lineShade)
    addIcon(ops, "labels", 0, BAR.top, BAR.labelShade)
    local player = doom.player
    if not player then
        return ops
    end
    addBigNumber(ops, player.health, BAR.healthCentre, BAR.textShade)
    local combo = 0
    for i = 0, 5 do
        if on(player.weaponowned[i + 1]) then
            combo = combo + 2 ^ i
        end
    end
    local arms = STRIPS.arms
    if combo < 63 then
        addSheet(ops, "arms", combo * arms.cell, 0, arms.width, BAR.digitH, arms.x, arms.y, BAR.dimShade)
    end
    if combo > 0 then
        addSheet(ops, "arms", combo * arms.cell, BAR.digitH, arms.width, BAR.digitH, arms.x, arms.y, BAR.textShade)
    end
    local st = doom.st
    local faceindex = st and st.level == doom.level and st.faceindex or 0
    addPicture(ops, FACE_NAMES[faceindex], BAR.faceX, BAR.faceY)
    addBigNumber(ops, player.armorpoints, BAR.armorCentre, BAR.textShade)
    local keys = 0
    for i = 0, 2 do
        if on(player.cards[i]) or on(player.cards[i + 3]) then
            keys = keys + 2 ^ i
        end
    end
    if keys > 0 then
        local strip = STRIPS.keys
        addSheet(ops, "keys", keys * strip.cell, 0, strip.width, strip.height, strip.x, strip.y, BAR.textShade)
    end
    local inHand = WEAPON_AMMO[player.readyweapon]
    for i = 0, 3 do
        local y = BAR.tableY[i]
        local shade = BAR.labelShade
        if i == inHand then
            shade = BAR.textShade
            addRect(ops, BAR.markerX[i], y, BAR.markerW, BAR.digitH, BAR.textShade)
        end
        addAmmoNumber(ops, player.ammo[i], BAR.tableRight[i], y, shade)
    end
    return ops
end

--- Returns the draw calls a list of operations costs: one per rectangle, one per visible character of a text, one per shade of a picture.
function StatusBar.cost(ops)
    local count = 0
    for i = 1, #ops do
        local op = ops[i]
        if op.kind == "picture" then
            count = count + Pictures.cost(Pictures.single(op.lump))
        elseif op.kind == "text" and op.align then
            local text = op.text
            for c = 1, string.len(text) do
                local b = string.byte(text, c)
                if b ~= 32 and (b < 128 or b > 191) then
                    count = count + 1
                end
            end
        else
            count = count + 1
        end
    end
    return count
end

--- Draws a list of operations made by build; returns the calls spent.
function StatusBar.drawOps(screen, ops)
    local count = 0
    for i = 1, #ops do
        local op = ops[i]
        if op.kind == "picture" then
            count = count + Pictures.draw(screen, Pictures.single(op.lump), op.x, op.y, 0)
        elseif op.kind == "icon" then
            screen:sprite(Render.icons[op.text], op.x, op.y, nil, nil, 1, op.shade)
        elseif op.kind == "sheet" then
            screen:sheet(Render.icons[op.text], op.sx, op.sy, op.w, op.h, op.x, op.y, 1, op.shade)
        elseif op.kind == "digit" then
            screen:sheet(Render.icons.digits, op.text * BAR.digitPitch, 0, BAR.digitW, BAR.digitH, op.x, op.y, 1, op.shade)
        else
            local shade = SHADES[op.shade]
            if op.kind == "rect" then
                screen:rect(op.x, op.y, op.w, op.h, shade.r, shade.g, shade.b)
            elseif op.align == "right" then
                screen:textRight(op.text, op.x, op.y, shade.r, shade.g, shade.b)
            elseif op.align == "centre" then
                screen:textCentre(op.text, op.x, op.y, shade.r, shade.g, shade.b)
            else
                screen:text(op.text, op.x, op.y, shade.r, shade.g, shade.b)
            end
        end
    end
    return StatusBar.cost(ops)
end

--- Draws the status bar of the player at the bottom of the screen; returns the calls spent.
function StatusBar.draw(screen, doom)
    StatusBar.beginOps()
    return StatusBar.drawOps(screen, StatusBar.build(doom))
end

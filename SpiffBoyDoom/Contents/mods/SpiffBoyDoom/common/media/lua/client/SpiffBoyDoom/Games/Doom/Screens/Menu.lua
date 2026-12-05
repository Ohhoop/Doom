-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"
require "SpiffBoyDoom/Games/Doom/Engine/Base"
require "SpiffBoyDoom/Games/Doom/Data/Strings"
require "SpiffBoyDoom/Games/Doom/Flow"
require "SpiffBoyDoom/Games/Doom/Input"
require "SpiffBoyDoom/Games/Doom/Sound"
require "SpiffBoyDoom/Games/Doom/Screens/Common"

local P = SpiffBoyDoom.Doom.P
local Flow = SpiffBoyDoom.Doom.Flow
local Input = SpiffBoyDoom.Doom.Input
local Sound = SpiffBoyDoom.Doom.Sound
local Common = SpiffBoyDoom.Doom.Screens.Common
local gameText = SpiffBoyDoomGame.gameText

local Menu = {}
SpiffBoyDoom.Doom.Screens.Menu = Menu

local floor = math.floor
local SKULL_TICKS = 14
local SKULLS = { [0] = "M_SKULL1", "M_SKULL2" }
local SLOT_X = 40
local SLOT_Y = 30
local SLOT_W = 120
local SLOT_SKULL_X = 26

local PICTURE_TEXT = {
    M_NGAME = "MenuNewGame", M_OPTION = "MenuOptions", M_LOADG = "MenuLoadGame", M_SAVEG = "MenuSaveGame",
    M_RDTHIS = "MenuReadThis", M_QUITG = "MenuQuitGame", M_EPISOD = "MenuWhichEpisode",
    M_EPI1 = "Episode1", M_EPI2 = "Episode2", M_EPI3 = "Episode3", M_EPI4 = "Episode4", M_NEWG = "MenuNewGame", M_SKILL = "MenuChooseSkill",
    M_JKILL = "Skill1", M_ROUGH = "Skill2", M_HURT = "Skill3", M_ULTRA = "Skill4", M_NMARE = "Skill5",
    M_OPTTTL = "MenuOptions", M_ENDGAM = "MenuEndGame", M_MESSG = "MenuMessages",
}
local SLIDER = { gap = 4, cellW = 3, cellGap = 1, inset = 1, emptyShade = 2 }
local TEXT_MENU = { skullW = 11, skullGap = 4, arrowGap = 3, arrowW = 7, arrowH = 4, visible = 3, bottomGap = 4, bandPad = 1, bandTop = 3, bandBottom = 2, lineGap = 5, headingShade = 3, itemShade = 4, otherShade = 3 }

local MENUS = {
    main = {
        x = 97, y = 64, title = { { "M_DOOM", 94, 2 } },
        items = {
            { picture = "M_NGAME", action = "newgame" },
            { picture = "M_OPTION", action = "options" },
            { picture = "M_LOADG", action = "load" },
            { picture = "M_SAVEG", action = "save" },
            { picture = "M_RDTHIS", action = "readthis" },
            { picture = "M_QUITG", action = "quit" },
        },
    },
    episode = {
        x = 48, y = 63, back = "main", title = { { "M_EPISOD", 54, 38 } },
        items = {
            { picture = "M_EPI1", action = "episode", value = 1 },
            { picture = "M_EPI2", action = "episode", value = 2 },
            { picture = "M_EPI3", action = "episode", value = 3 },
            { picture = "M_EPI4", action = "episode", value = 4 },
        },
    },
    skill = {
        x = 48, y = 63, back = "episode", title = { { "M_NEWG", 96, 14 }, { "M_SKILL", 54, 38 } },
        items = {
            { picture = "M_JKILL", action = "skill", value = 0 },
            { picture = "M_ROUGH", action = "skill", value = 1 },
            { picture = "M_HURT", action = "skill", value = 2 },
            { picture = "M_ULTRA", action = "skill", value = 3 },
            { picture = "M_NMARE", action = "skill", value = 4 },
        },
    },
    options = {
        x = 60, y = 37, back = "main", title = { { "M_OPTTTL", 108, 15 } },
        items = {
            { picture = "M_ENDGAM", action = "endgame" },
            { picture = "M_MESSG", action = "messages" },
            { text = "VolumeMusic", action = "volume", key = "music" },
            { text = "VolumeWeapons", action = "volume", key = "weapons" },
            { text = "VolumeMonsters", action = "volume", key = "monsters" },
            { text = "VolumePlayer", action = "volume", key = "player" },
            { text = "VolumeWorld", action = "volume", key = "world" },
        },
    },
    load = { back = "main", title = "M_LOADG", slots = true, action = "loadslot" },
    save = { back = "main", title = "M_SAVEG", slots = true, action = "saveslot" },
    read1 = { page = "help", nextMenu = "main" },
}

--- Returns the number of entries of a menu: its items, or the slots of a load or save menu.
local function itemCount(menu)
    if menu.slots then
        return Flow.SLOTS
    end
    if menu.items then
        return #menu.items
    end
    return 0
end

--- Returns the fresh menu state kept in the game.
function Menu.newState()
    return { active = false, current = "main", itemOn = 0, lastOn = {}, skullTicks = SKULL_TICKS, whichSkull = 0, message = nil, messageAction = nil, messageNext = nil, episode = 1 }
end

--- Opens a menu at the entry chosen last time in it, as M_SetupNextMenu.
local function setupMenu(state, name)
    state.lastOn[state.current] = state.itemOn
    state.current = name
    local last = state.lastOn[name]
    if type(last) == "number" and last < itemCount(MENUS[name]) then
        state.itemOn = last
    else
        state.itemOn = 0
    end
end

--- Opens the main menu over the game, as M_StartControlPanel.
function Menu.open(doom)
    local state = doom.menu
    state.active = true
    state.current = "main"
    local last = state.lastOn.main
    if type(last) == "number" then
        state.itemOn = last
    else
        state.itemOn = 0
    end
    P.S_StartSound(nil, "sfx_swtchn")
end

--- Shows a message of DOOM over the menu; with an action, it waits for A (yes) or B (no), as M_StartMessage.
local function startMessage(state, text, action, nextMenu)
    state.message = text
    state.messageAction = action
    state.messageNext = nextMenu
end

--- Writes the options into the save once when they differ from the saved ones, on the press that leaves the options.
local function saveOptions(game)
    local doom = game.doom
    doom.optionsChanged = false
    local saved = Flow.readOptions(game.save)
    if not Flow.sameOptions(saved, doom.options) then
        Flow.writeOptions(game.save, doom.options)
        game:persist()
    end
end

--- Closes the menu and gives the game back, saving the options when they changed, as M_ClearMenus.
local function close(game)
    local state = game.doom.menu
    if state.current == "options" then
        saveOptions(game)
    end
    state.lastOn[state.current] = state.itemOn
    state.active = false
    state.message = nil
    Input.clear(game.doom)
end

--- Carries out the answer yes to a message that asked a question.
local function confirm(game, action)
    local doom = game.doom
    if action == "nightmare" then
        close(game)
        P.G_InitNew(Flow.SKILL_NIGHTMARE, doom.menu.episode, 1)
    elseif action == "endgame" then
        close(game)
        Flow.startTitle(doom)
    end
end

--- Switches the messages option and applies it at once.
local function toggleMessages(game)
    local doom = game.doom
    doom.options.messages = not doom.options.messages
    doom.showMessages = doom.options.messages
    local Strings = SpiffBoyDoom.Doom.Strings
    if doom.options.messages then
        doom.player.message = Strings.MSGON
    else
        doom.player.message = Strings.MSGOFF
    end
    doom.optionsChanged = true
end

--- Moves a volume option by one step, applies it at once and plays the note of its new step; nothing happens past either end.
local function moveVolume(game, key, turn)
    local doom = game.doom
    local value = doom.options[key] + turn
    if value < 0 or value > Flow.VOLUME_STEPS then
        return
    end
    doom.options[key] = value
    doom.optionsChanged = true
    if key == "music" then
        game:applyMusicVolume()
    end
    Sound.playStep(value)
end

--- Carries out the entry of a menu chosen with A.
local function choose(game, menu, item)
    local doom = game.doom
    local state = doom.menu
    local Strings = SpiffBoyDoom.Doom.Strings
    local action = item.action
    if action == "newgame" then
        setupMenu(state, "episode")
    elseif action == "options" then
        setupMenu(state, "options")
    elseif action == "load" then
        setupMenu(state, "load")
    elseif action == "save" then
        if not (doom.usergame and doom.gamestate == "level") then
            startMessage(state, Strings.SAVEDEAD, nil, nil)
            return
        end
        setupMenu(state, "save")
    elseif action == "readthis" then
        setupMenu(state, "read1")
    elseif action == "quit" then
        close(game)
        Flow.startTitle(doom)
    elseif action == "episode" then
        state.episode = item.value
        setupMenu(state, "skill")
    elseif action == "skill" then
        if item.value == Flow.SKILL_NIGHTMARE then
            startMessage(state, Strings.NIGHTMARE, "nightmare", nil)
            return
        end
        close(game)
        P.G_InitNew(item.value, state.episode, 1)
    elseif action == "endgame" then
        if not doom.usergame then
            P.S_StartSound(nil, "sfx_oof")
            return
        end
        startMessage(state, Strings.ENDGAME, "endgame", nil)
    elseif action == "messages" then
        toggleMessages(game)
    end
end

--- Carries out the slot of a load or save menu chosen with A.
local function chooseSlot(game, menu, slot)
    local doom = game.doom
    if menu.action == "saveslot" then
        Flow.writeSlot(game.save, slot, doom.levelStart)
        game:persist()
        doom.player.message = SpiffBoyDoom.Doom.Strings.GGSAVED
        close(game)
        return
    end
    local slotData = Flow.readSlot(game.save, slot)
    if not slotData then
        P.S_StartSound(nil, "sfx_oof")
        return
    end
    close(game)
    Flow.loadSlot(doom, slotData)
end

--- Goes back to the menu before, or closes the menu from the main one, saving the options when they are left.
local function back(game, menu)
    local state = game.doom.menu
    if state.current == "options" then
        saveOptions(game)
    end
    if menu.back then
        setupMenu(state, menu.back)
        P.S_StartSound(nil, "sfx_swtchn")
    else
        close(game)
        P.S_StartSound(nil, "sfx_swtchx")
    end
end

--- Answers the buttons while a message is shown: A or B to a question, any button to a plain message.
local function tickMessage(game, pressed)
    local state = game.doom.menu
    if state.messageAction then
        if pressed.a then
            local action = state.messageAction
            state.message = nil
            state.messageAction = nil
            P.S_StartSound(nil, "sfx_swtchx")
            confirm(game, action)
        elseif pressed.b then
            state.message = nil
            state.messageAction = nil
            P.S_StartSound(nil, "sfx_swtchx")
        end
        return
    end
    if pressed.a or pressed.b or pressed.start then
        state.message = nil
        if state.messageNext then
            setupMenu(state, state.messageNext)
            state.messageNext = nil
        end
        P.S_StartSound(nil, "sfx_swtchx")
        if not state.active then
            Input.clear(game.doom)
        end
    end
end

--- Runs the menu for one console tick: the blinking skull, the cursor, the choices and the way back, as M_Ticker and M_Responder.
function Menu.tick(game, input)
    local state = game.doom.menu
    local pressed = input.pressed
    state.skullTicks = state.skullTicks - 1
    if state.skullTicks <= 0 then
        state.whichSkull = 1 - state.whichSkull
        state.skullTicks = SKULL_TICKS
    end
    if state.message then
        tickMessage(game, pressed)
        return
    end
    if not state.active then
        return
    end
    local menu = MENUS[state.current]
    if menu.page then
        if pressed.a then
            setupMenu(state, menu.nextMenu)
            P.S_StartSound(nil, "sfx_pistol")
        elseif pressed.b then
            setupMenu(state, "main")
            P.S_StartSound(nil, "sfx_swtchn")
        elseif pressed.start then
            close(game)
            P.S_StartSound(nil, "sfx_swtchx")
        end
        return
    end
    local count = itemCount(menu)
    if pressed.up then
        state.itemOn = (state.itemOn - 1 + count) - floor((state.itemOn - 1 + count) / count) * count
        P.S_StartSound(nil, "sfx_pstop")
    elseif pressed.down then
        state.itemOn = (state.itemOn + 1) - floor((state.itemOn + 1) / count) * count
        P.S_StartSound(nil, "sfx_pstop")
    elseif (pressed.left or pressed.right) and menu.items then
        local item = menu.items[state.itemOn + 1]
        if item.action == "messages" then
            toggleMessages(game)
            P.S_StartSound(nil, "sfx_stnmov")
        elseif item.action == "volume" then
            moveVolume(game, item.key, pressed.right and 1 or -1)
        end
    elseif pressed.a then
        P.S_StartSound(nil, "sfx_pistol")
        if menu.slots then
            chooseSlot(game, menu, state.itemOn + 1)
        else
            choose(game, menu, menu.items[state.itemOn + 1])
        end
    elseif pressed.b then
        back(game, menu)
    elseif pressed.start then
        close(game)
        P.S_StartSound(nil, "sfx_swtchx")
    end
end

--- Returns true when the menu or one of its messages is on screen.
function Menu.isOpen(doom)
    return doom.menu.active or doom.menu.message ~= nil
end

--- Draws the skull cursor of the menu centred on the line whose top is given.
local function drawSkull(screen, state, x, lineTop, lineHeight)
    local name = SKULLS[state.whichSkull]
    local picture = Common.picture(name)
    Common.patchScreen(screen, name, x, lineTop + floor((lineHeight - picture.h) / 2))
end

--- Draws the six slots of a load or save menu with the map each one holds.
local function drawSlots(screen, game, menu, state)
    screen:textCentre(gameText(PICTURE_TEXT[menu.title]), 90, SLOT_Y - screen:lineHeight() - 2, Common.ink(TEXT_MENU.headingShade))
    local step = screen:lineHeight()
    for slot = 1, Flow.SLOTS do
        local y = SLOT_Y + (slot - 1) * step
        screen:rect(SLOT_X - 2, y, SLOT_W, step - 2, Common.ink(1))
        local slotData = Flow.readSlot(game.save, slot)
        local label
        if slotData then
            label = Flow.slotName(slotData)
        else
            label = gameText("EmptySlot")
        end
        screen:text(label, SLOT_X, y, Common.ink(4))
    end
    drawSkull(screen, state, SLOT_SKULL_X, SLOT_Y + state.itemOn * step, step)
end

--- Returns the text of a menu entry or title: its own text key, or the words of the WAD picture it stands for.
local function labelOf(entry)
    if entry.text then
        return gameText(entry.text)
    end
    return gameText(PICTURE_TEXT[entry.picture])
end

--- Returns the headings of a menu: the words of its title pictures, the DOOM logo of the main menu left out.
local function headingsOf(menu)
    local headings = {}
    for i = 1, #menu.title do
        local name = menu.title[i][1]
        if PICTURE_TEXT[name] then
            headings[#headings + 1] = gameText(PICTURE_TEXT[name])
        end
    end
    return headings
end

--- Draws a line of the pixel font on a dark band as wide as the text, its x the left edge or the centre.
local function bandText(screen, text, x, y, centred, shade, lineHeight)
    local width = screen:textWidth(text)
    local left = x
    if centred then
        left = x - floor(width / 2)
    end
    screen:rect(left - TEXT_MENU.bandPad, y + TEXT_MENU.bandTop, width + 2 * TEXT_MENU.bandPad, lineHeight - TEXT_MENU.bandTop - TEXT_MENU.bandBottom, Common.ink(1))
    screen:text(text, left, y, Common.ink(shade))
end

--- Draws a scroll arrow of the menu on a dark band just right of the given x, centred on the line whose top is given.
local function drawArrow(screen, texture, x, lineTop, lineHeight)
    local y = lineTop + floor((lineHeight - TEXT_MENU.arrowH) / 2)
    screen:rect(x - TEXT_MENU.bandPad, y - TEXT_MENU.bandPad, TEXT_MENU.arrowW + 2 * TEXT_MENU.bandPad, TEXT_MENU.arrowH + 2 * TEXT_MENU.bandPad, Common.ink(1))
    screen:sprite(texture, x, y, nil, nil, 1, TEXT_MENU.headingShade)
end

--- Returns the first entry of the window of entries shown, keeping the chosen entry inside it.
local function windowStart(count, chosen)
    local start = chosen - floor(TEXT_MENU.visible / 2)
    if start > count - TEXT_MENU.visible then
        start = count - TEXT_MENU.visible
    end
    if start < 0 then
        start = 0
    end
    return start
end

--- Returns the text of an entry of a menu as shown: its label, followed by the value of the option it sets.
local function entryText(doom, item)
    local label = labelOf(item)
    if item.action == "messages" then
        return label .. " " .. (doom.options.messages and gameText("On") or gameText("Off"))
    end
    return label
end

--- Returns the width of the slider of a volume option.
local function sliderWidth()
    return Flow.VOLUME_STEPS * SLIDER.cellW + (Flow.VOLUME_STEPS - 1) * SLIDER.cellGap
end

--- Returns the width of an entry of a menu as shown: its text, followed by its slider for a volume option.
local function entryWidth(screen, text, item)
    local width = screen:textWidth(text)
    if item.action == "volume" then
        width = width + SLIDER.gap + sliderWidth()
    end
    return width
end

--- Draws the slider of a volume option inside the band of its line: a row of cells, those up to the value in the shade of the text and the others darker.
local function drawSlider(screen, x, lineTop, lineHeight, value, shade)
    local top = lineTop + TEXT_MENU.bandTop + SLIDER.inset
    local height = lineHeight - TEXT_MENU.bandTop - TEXT_MENU.bandBottom - 2 * SLIDER.inset
    for i = 1, Flow.VOLUME_STEPS do
        local cellShade = SLIDER.emptyShade
        if i <= value then
            cellShade = shade
        end
        screen:rect(x + (i - 1) * (SLIDER.cellW + SLIDER.cellGap), top, SLIDER.cellW, height, Common.ink(cellShade))
    end
end

--- Draws a menu as a short scrolling list in the pixel font of the console, every line centred on a dark band and the bands a few pixels apart: its last heading, a window of entries around the chosen one, the skull just left of the chosen entry and arrows just right of the first and last lines when more entries lie above or below.
local function drawTextMenu(screen, game, menu, state)
    local doom = game.doom
    local lineHeight = screen:lineHeight()
    local step = lineHeight - TEXT_MENU.bandTop - TEXT_MENU.bandBottom + TEXT_MENU.lineGap
    local headings = headingsOf(menu)
    local count = #menu.items
    local shown = count < TEXT_MENU.visible and count or TEXT_MENU.visible
    local lines = shown
    if #headings > 0 then
        lines = lines + 1
    end
    local y = 120 - lines * step - TEXT_MENU.bottomGap
    if #headings > 0 then
        bandText(screen, headings[#headings], 90, y, true, TEXT_MENU.headingShade, lineHeight)
        y = y + step
    end
    local start = windowStart(count, state.itemOn)
    for i = start + 1, start + shown do
        local item = menu.items[i]
        local text = entryText(doom, item)
        local width = entryWidth(screen, text, item)
        local left = 90 - floor(width / 2)
        local shade = TEXT_MENU.otherShade
        if i - 1 == state.itemOn then
            shade = TEXT_MENU.itemShade
            drawSkull(screen, state, left - TEXT_MENU.skullGap - TEXT_MENU.skullW, y, lineHeight)
        end
        if item.action == "volume" then
            screen:rect(left - TEXT_MENU.bandPad, y + TEXT_MENU.bandTop, width + 2 * TEXT_MENU.bandPad, lineHeight - TEXT_MENU.bandTop - TEXT_MENU.bandBottom, Common.ink(1))
            screen:text(text, left, y, Common.ink(shade))
            drawSlider(screen, left + screen:textWidth(text) + SLIDER.gap, y, lineHeight, doom.options[item.key], shade)
        else
            bandText(screen, text, 90, y, true, shade, lineHeight)
        end
        local arrowX = left + width + TEXT_MENU.bandPad + TEXT_MENU.arrowGap
        if i == start + 1 and start > 0 then
            drawArrow(screen, SpiffBoyDoom.Doom.Render.arrows.up, arrowX, y, lineHeight)
        end
        if i == start + shown and start + shown < count then
            drawArrow(screen, SpiffBoyDoom.Doom.Render.arrows.down, arrowX, y, lineHeight)
        end
        y = y + step
    end
end

--- Draws the menu shown, or the message over it, as M_Drawer.
function Menu.draw(screen, game)
    local doom = game.doom
    local state = doom.menu
    if state.message then
        local prompt = gameText("PressKey")
        if state.messageAction then
            prompt = gameText("PressYesNo")
        end
        Common.message(screen, state.message, prompt)
        return
    end
    if not state.active then
        return
    end
    local menu = MENUS[state.current]
    if menu.page then
        Common.page(screen, menu.page)
        return
    end
    if menu.slots then
        drawSlots(screen, game, menu, state)
        return
    end
    drawTextMenu(screen, game, menu, state)
end

-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Games/Doom/Class"

local byte = string.byte
local find = string.find
local sub = string.sub
local gmatch = string.gmatch
local concat = table.concat

local Pack = {}
SpiffBoyDoom.Doom.Pack = Pack

local BASE = 45
local REPEAT_MIN = 3
local NAME_MARK = byte("~")
local MIDDLE = {}
local LAST = {}

--- Gives the symbols of packed text their values: of the printable characters from ! to }, the brackets and the backslash left out, the first 45 are the digits written before the last one and the next 45 the last digit.
local function fillSymbols()
    local count = 0
    for code = 33, 125 do
        if code < 91 or code > 93 then
            if count < BASE then
                MIDDLE[code] = count
            else
                LAST[code] = count - BASE
            end
            count = count + 1
        end
    end
end

fillSymbols()

--- Returns the whole numbers and names of a packed text, in order: each number in base 45 with its last digit from the second set of symbols, 2n for a positive number and -2n - 1 for a negative one, each name between two tildes.
function Pack.words(text)
    local list = {}
    local n = 0
    local value = 0
    local i = 1
    local length = #text
    while i <= length do
        local code = byte(text, i)
        local last = LAST[code]
        if last then
            value = value * BASE + last
            n = n + 1
            if value % 2 == 0 then
                list[n] = value / 2
            else
                list[n] = -(value + 1) / 2
            end
            value = 0
            i = i + 1
        elseif code == NAME_MARK then
            local close = find(text, "~", i + 1, true)
            n = n + 1
            list[n] = sub(text, i + 1, close - 1)
            i = close + 1
        else
            value = value * BASE + MIDDLE[code]
            i = i + 1
        end
    end
    return list
end

--- Returns the whole numbers of a packed text written with repeats: a count of new values followed by those values, then the distance back and the length less REPEAT_MIN of a run of values already given, again and again, ending on a count of new values and those values.
function Pack.expand(text)
    local stream = Pack.words(text)
    local out = {}
    local n = 0
    local i = 1
    local count = #stream
    while i <= count do
        local fresh = stream[i]
        for k = 1, fresh do
            out[n + k] = stream[i + k]
        end
        n = n + fresh
        i = i + 1 + fresh
        if i > count then
            break
        end
        local distance = stream[i]
        for _ = 1, stream[i + 1] + REPEAT_MIN do
            n = n + 1
            out[n] = out[n - distance]
        end
        i = i + 2
    end
    return out
end

--- Returns the fields of packed records of the given width, record after record: the text holds the fields column by column, each value as its difference from the one above it, written with repeats.
function Pack.records(text, width)
    local differences = Pack.expand(text)
    local rows = #differences / width
    local out = {}
    for c = 0, width - 1 do
        local value = 0
        local from = c * rows
        for r = 0, rows - 1 do
            value = value + differences[from + r + 1]
            out[r * width + c + 1] = value
        end
    end
    return out
end

--- Returns a tune of the content with each voice given back as the text of the chip: the words of its word list at the places the packed voice holds, joined by spaces; the other fields of the tune are kept.
function Pack.tune(packed)
    local wordList = {}
    local count = 0
    for word in gmatch(packed.words, "%S+") do
        count = count + 1
        wordList[count] = word
    end
    local tune = {}
    for key, value in pairs(packed) do
        if key ~= "words" then
            if type(value) == "string" then
                local places = Pack.words(value)
                local texts = {}
                for p = 1, #places do
                    texts[p] = wordList[places[p] + 1]
                end
                tune[key] = concat(texts, " ")
            else
                tune[key] = value
            end
        end
    end
    return tune
end

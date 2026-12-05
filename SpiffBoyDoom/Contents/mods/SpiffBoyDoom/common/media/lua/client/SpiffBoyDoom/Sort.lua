-- Doom - SpiffBoy Edition (c) 2026 Ohhoop. GNU GPL v2. Port of the DOOM source code (c) 1993-1996 id Software. See LICENSE.txt.
require "SpiffBoyDoom/Core"

local Sort = {}
SpiffBoyDoom.Sort = Sort

local buffer = {}

--- Returns true when the first value comes before the second in their natural order.
local function natural(a, b)
    return a < b
end

--- Sorts a list in place with the given order, or the natural order of its values, and returns it: a stable merge sort in n log n steps whatever the order of the list, without recursion.
function Sort.sort(list, before)
    local less = before or natural
    local count = #list
    local width = 1
    local source, target = list, buffer
    while width < count do
        local left = 1
        while left <= count do
            local middle = left + width
            local right = left + 2 * width
            if middle > count + 1 then
                middle = count + 1
            end
            if right > count + 1 then
                right = count + 1
            end
            local i, j, k = left, middle, left
            while i < middle and j < right do
                if less(source[j], source[i]) then
                    target[k] = source[j]
                    j = j + 1
                else
                    target[k] = source[i]
                    i = i + 1
                end
                k = k + 1
            end
            while i < middle do
                target[k] = source[i]
                i = i + 1
                k = k + 1
            end
            while j < right do
                target[k] = source[j]
                j = j + 1
                k = k + 1
            end
            left = right
        end
        source, target = target, source
        width = width * 2
    end
    if source ~= list then
        for i = 1, count do
            list[i] = source[i]
        end
    end
    for i = 1, #buffer do
        buffer[i] = nil
    end
    return list
end

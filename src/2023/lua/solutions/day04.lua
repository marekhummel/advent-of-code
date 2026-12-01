local Set = require("pl.Set")
local tablex = require("pl.tablex")
local numbers = require("lib.lua.input").numbers

---@class NumberSet: table<integer, boolean>

---@alias Scratchcard {winning: NumberSet, mine: NumberSet}

---@param input string[]
---@return Scratchcard[]
local function parse(input)
    return tablex.imap(function(line)
        local winning, mine = line:match(":(.-)|(.*)")
        return { winning = Set(numbers(winning)), mine = Set(numbers(mine)) }
    end, input)
end

---@param winning NumberSet
---@param mine NumberSet
---@return integer
local function count_hits(winning, mine)
    return Set.len(winning * mine)
end

---@param winning NumberSet
---@param mine NumberSet
---@return integer
local function compute_value(winning, mine)
    local h = count_hits(winning, mine)
    return h == 0 and 0 or (1 << (h - 1))
end

---@param input string[]
---@return AocResult
local function part1(input)
    local sum = 0
    for _, card in ipairs(parse(input)) do
        sum = sum + compute_value(card.winning, card.mine)
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local copies = tablex.new(#input, 1)
    for i, card in ipairs(parse(input)) do
        local value = count_hits(card.winning, card.mine)
        local current = copies[i]
        for j = i + 1, i + value do
            copies[j] = copies[j] + current
        end
    end

    local total = 0
    for _, count in ipairs(copies) do
        total = total + count
    end
    return total
end

return { part1 = part1, part2 = part2 }

local List = require("pl.List")
local tablex = require("pl.tablex")
local numbers = require("lib.lua.input").numbers

---@param input string[]
---@return integer[][]
local function parse(input)
    return tablex.imap(numbers, input)
end

---@param sequence integer[]
---@return integer[]
local function diff(sequence)
    local differences = {}
    for i = 2, #sequence do
        table.insert(differences, sequence[i] - sequence[i - 1])
    end
    return differences
end

---@param seq integer[]
---@return integer
local function extrapolate(seq)
    local seq_derivs = { tablex.copy(seq) }
    local diffs = seq_derivs[#seq_derivs]
    while tablex.find_if(diffs, function(d)
        return d ~= 0
    end) do
        local next_deriv = diff(diffs)
        table.insert(seq_derivs, next_deriv)
        diffs = seq_derivs[#seq_derivs]
    end
    local sum = 0
    for _, d in ipairs(seq_derivs) do
        sum = sum + assert(d[#d])
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part1(input)
    local sequences = parse(input)
    local sum = 0
    for _, s in ipairs(sequences) do
        sum = sum + extrapolate(s)
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local sequences = parse(input)
    local sum = 0
    for _, s in ipairs(sequences) do
        sum = sum + extrapolate(List(s):clone():reverse())
    end
    return sum
end

return { part1 = part1, part2 = part2 }

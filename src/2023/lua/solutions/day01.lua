local stringx = require("pl.stringx")

local DIGITS =
    stringx.split("zero one two three four five six seven eight nine 0 1 2 3 4 5 6 7 8 9")

---@param s string
---@return integer
local function value01(s)
    local first, last = s:match("%d"), s:reverse():match("%d")
    return assert(math.tointeger(assert(first) .. assert(last)))
end

---@param s string
---@return integer
local function value02(s)
    local first_position, last_position = math.maxinteger, 0
    local first, last

    for i, d in ipairs(DIGITS) do
        local position = s:find(d, 1, true)
        if position and position < first_position then
            first_position, first = position, (i - 1) % 10
        end
    end

    for i, d in ipairs(DIGITS) do
        local position = stringx.rfind(s, d)
        if position and position > last_position then
            last_position, last = position, (i - 1) % 10
        end
    end

    return assert(first, "No digit found") * 10 + assert(last, "No digit found")
end

---@param input string[]
---@return AocResult
local function part1(input)
    local sum = 0
    for _, s in ipairs(input) do
        sum = sum + value01(s)
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local sum = 0
    for _, s in ipairs(input) do
        sum = sum + value02(s)
    end
    return sum
end

return { part1 = part1, part2 = part2 }

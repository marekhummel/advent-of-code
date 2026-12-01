local tablex = require("pl.tablex")
local Grid = require("lib.lua.cartesian").Grid
local sections = require("lib.lua.input").sections

---@alias ReflectionPair {low: integer, high: integer, smudged: boolean}

---@param input string[]
---@return AocGrid[]
local function parse(input)
    return tablex.imap(Grid.new, sections(input))
end

---@param first string[]
---@param second string[]
---@return integer
local function count_diff(first, second)
    local count = 0
    for i, char in ipairs(first) do
        if char ~= second[i] then
            count = count + 1
        end
    end
    return count
end

---@param mirror integer
---@param length integer
---@return integer[]
local function offset_range(mirror, length)
    return tablex.range(0, math.min(mirror - 1, length - mirror - 1))
end

---@param grid AocGrid
---@param total_smudges integer
---@return integer?
local function find_reflection(grid, total_smudges)
    ---@type table<integer, ReflectionPair[]>
    local mirrors = {}
    for i = 1, grid.height do
        for j = i + 1, grid.height do
            if (i + j) % 2 == 1 then
                local difference = count_diff(grid.rows[i], grid.rows[j])
                if difference <= total_smudges then
                    local mirror = (i + j) // 2
                    mirrors[mirror] = mirrors[mirror] or {}
                    table.insert(mirrors[mirror], { low = i, high = j, smudged = difference == 1 })
                end
            end
        end
    end

    for mirror = 1, grid.height - 1 do
        local pairs_at_mirror = mirrors[mirror]
        if pairs_at_mirror then
            local smudges, valid = 0, true
            for _, offset in ipairs(offset_range(mirror, grid.height)) do
                local low, high = mirror - offset, mirror + 1 + offset
                local matching
                for _, pair in ipairs(pairs_at_mirror) do
                    if pair.low == low and pair.high == high then
                        matching = pair
                        break
                    end
                end
                if not matching then
                    valid = false
                    break
                end
                if matching.smudged then
                    smudges = smudges + 1
                end
                if smudges > total_smudges then
                    valid = false
                    break
                end
            end
            if valid and smudges == total_smudges then
                return mirror
            end
        end
    end
end

---@param grid AocGrid
---@param smudges integer
---@return integer
local function compute_reflection_value(grid, smudges)
    local horizontal = find_reflection(grid, smudges)
    if horizontal then
        return 100 * horizontal
    end
    return assert(find_reflection(grid:transpose(), smudges), "No mirror found")
end

---@param input string[]
---@return AocResult
local function part1(input)
    local sum = 0
    for _, grid in ipairs(parse(input)) do
        sum = sum + compute_reflection_value(grid, 0)
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local sum = 0
    for _, grid in ipairs(parse(input)) do
        sum = sum + compute_reflection_value(grid, 1)
    end
    return sum
end

return { part1 = part1, part2 = part2 }

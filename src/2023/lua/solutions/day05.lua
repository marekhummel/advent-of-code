local Input = require("lib.lua.input")

---@class MapEntry
---@field dst integer
---@field src integer
---@field len integer
local MapEntry = {}
MapEntry.__index = MapEntry

---@param value integer
---@return boolean
function MapEntry:in_range(value)
    return value >= self.src and value < self.src + self.len
end

---@param value integer
---@return integer
function MapEntry:map(value)
    return self.dst + value - self.src
end

---@class SeedRange
---@field first integer
---@field len integer
local SeedRange = {}
SeedRange.__index = SeedRange

---@param first integer
---@param len integer
---@return SeedRange
function SeedRange.new(first, len)
    return setmetatable({ first = first, len = len }, SeedRange)
end

---@return integer
function SeedRange:last()
    return self.first + self.len - 1
end

---@param input string[]
---@return integer[], MapEntry[][]
local function parse(input)
    local seeds = Input.numbers(input[1])
    local maps, current_map = {}, {}
    for i = 3, #input do
        local line = input[i]
        if line:match("^%s*$") then
            table.insert(maps, current_map)
            current_map = {}
        elseif not line:match("map:$") then
            local values = Input.numbers(line)
            local d, s, l = values[1], values[2], values[3]
            table.insert(current_map, setmetatable({ dst = d, src = s, len = l }, MapEntry))
        end
    end

    table.insert(maps, current_map)
    return seeds, maps
end

---@param input string[]
---@return SeedRange[], MapEntry[][]
local function parse2(input)
    local seeds, maps = parse(input)
    local seed_ranges = {}
    for i = 1, #seeds, 2 do
        table.insert(seed_ranges, SeedRange.new(seeds[i], seeds[i + 1]))
    end

    return seed_ranges, maps
end

---@param value integer
---@param map MapEntry[]
---@return integer
local function apply_map(value, map)
    for _, entry in ipairs(map) do
        if entry:in_range(value) then
            return entry:map(value)
        end
    end
    return value
end

---@param values SeedRange[]
---@param map MapEntry[]
---@return SeedRange[]
local function apply_map2(values, map)
    local mapped_values, remaining_values = {}, values
    while true do
        local new_values = {}
        for _, value in ipairs(remaining_values) do
            local is_mapped = false
            for _, entry in ipairs(map) do
                local init_fits = entry:in_range(value.first)
                local tail_fits = entry:in_range(value:last())

                if init_fits and tail_fits then
                    table.insert(mapped_values, SeedRange.new(entry:map(value.first), value.len))
                    is_mapped = true
                    break
                elseif init_fits then
                    local mapped_len = entry.src + entry.len - value.first
                    table.insert(mapped_values, SeedRange.new(entry:map(value.first), mapped_len))
                    table.insert(
                        new_values,
                        SeedRange.new(value.first + mapped_len, value.len - mapped_len)
                    )
                    is_mapped = true
                    break
                elseif tail_fits then
                    local mapped_len = value.first + value.len - entry.src
                    table.insert(mapped_values, SeedRange.new(entry.dst, mapped_len))
                    table.insert(new_values, SeedRange.new(value.first, value.len - mapped_len))
                    is_mapped = true
                    break
                end

                -- Rust also leaves the case where only the middle fits unmapped
            end

            if not is_mapped then
                table.insert(mapped_values, value)
            end
        end

        if #new_values == 0 then
            break
        end
        remaining_values = new_values
    end

    return mapped_values
end

---@param input string[]
---@return AocResult
local function part1(input)
    local seeds, maps = parse(input)
    local best = math.maxinteger
    for _, seed in ipairs(seeds) do
        local value = seed
        for _, map in ipairs(maps) do
            value = apply_map(value, map)
        end
        best = math.min(best, value)
    end

    return best
end

---@param input string[]
---@return AocResult
local function part2(input)
    local seeds, maps = parse2(input)
    local best = math.maxinteger
    for _, seed in ipairs(seeds) do
        local values = { seed }
        for _, map in ipairs(maps) do
            values = apply_map2(values, map)
        end
        for _, value in ipairs(values) do
            best = math.min(best, value.first)
        end
    end

    return best
end

return { part1 = part1, part2 = part2 }

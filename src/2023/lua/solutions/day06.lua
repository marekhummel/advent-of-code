local numbers = require("lib.lua.input").numbers

---@alias Race {time: number, record: number}

---@param input string[]
---@return Race[]
local function parse(input)
    local times, distances = numbers(input[1]), numbers(input[2])
    local races = {}
    for i, time in ipairs(times) do
        table.insert(races, { time = time + 0.0, record = distances[i] + 0.0 })
    end
    return races
end

---@param input string[]
---@return Race
local function parse2(input)
    return {
        time = tonumber((input[1]:gsub("%D", ""))) + 0.0,
        record = tonumber((input[2]:gsub("%D", ""))) + 0.0,
    }
end

---@param race Race
---@return integer
local function solve_race(race)
    local sqrt = math.sqrt(race.time * race.time - 4 * race.record)
    local hold_low, hold_high = 0.5 * (race.time - sqrt), 0.5 * (race.time + sqrt)
    -- Equality only ties the record, so exclude both roots
    return math.ceil(hold_high) - math.floor(hold_low) - 1
end

---@param input string[]
---@return AocResult
local function part1(input)
    local product = 1
    for _, race in ipairs(parse(input)) do
        product = product * solve_race(race)
    end
    return product
end

---@param input string[]
---@return AocResult
local function part2(input)
    return solve_race(parse2(input))
end

return { part1 = part1, part2 = part2 }

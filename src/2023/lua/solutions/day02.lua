local tablex = require("pl.tablex")

---@alias Reveal {count: integer, colour: string}
---@alias CubeGame {id: integer, reveals: Reveal[]}

---@param input string[]
---@return CubeGame[]
local function parse(input)
    return tablex.imap(function(line)
        local reveals = {}
        for count, colour in line:gmatch("(%d+) (%a+)") do
            table.insert(reveals, { count = tonumber(count), colour = colour })
        end
        return { id = tonumber(line:match("Game (%d+):")), reveals = reveals }
    end, input)
end

---@param reveals Reveal[]
---@param reds integer
---@param greens integer
---@param blues integer
---@return boolean
local function is_valid(reveals, reds, greens, blues)
    local colours = { red = reds, green = greens, blue = blues }
    for _, reveal in ipairs(reveals) do
        if reveal.count > colours[reveal.colour] then
            return false
        end
    end

    return true
end

---@param reveals Reveal[]
---@return integer
local function power(reveals)
    local sizes = { red = 0, green = 0, blue = 0 }
    for _, reveal in ipairs(reveals) do
        sizes[reveal.colour] = math.max(sizes[reveal.colour], reveal.count)
    end

    return sizes.red * sizes.green * sizes.blue
end

---@param input string[]
---@return AocResult
local function part1(input)
    local sum = 0
    for _, game in ipairs(parse(input)) do
        if is_valid(game.reveals, 12, 13, 14) then
            sum = sum + game.id
        end
    end

    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local sum = 0
    for _, game in ipairs(parse(input)) do
        sum = sum + power(game.reveals)
    end

    return sum
end

return { part1 = part1, part2 = part2 }

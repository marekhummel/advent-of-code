local lcm = require("lib.lua.maths").lcm
local tablex = require("pl.tablex")

---@alias DesertNetwork table<string, table<string, string>>

---@param input string[]
---@return string, DesertNetwork
local function parse(input)
    local network = {}
    for i = 3, #input do
        local name, left, right = input[i]:match("(%w+) = %((%w+), (%w+)%)")
        network[name] = { L = left, R = right }
    end
    return input[1], network
end

---@param input string[]
---@return AocResult
local function part1(input)
    local instruction, network = parse(input)
    local node, steps = "AAA", 0

    while true do
        for inst in instruction:gmatch(".") do
            node = network[node][inst]
            steps = steps + 1
            if node == "ZZZ" then
                return steps
            end
        end
    end
end

---@param input string[]
---@return AocResult
local function part2(input)
    local instruction, network = parse(input)
    local starting_nodes = {}
    local finishes = {}
    for node in pairs(network) do
        if node:sub(-1) == "A" then
            table.insert(starting_nodes, node)
        end
    end

    local nodes = tablex.copy(starting_nodes)
    local steps = 0
    while tablex.size(finishes) < #starting_nodes do
        for inst in instruction:gmatch(".") do
            nodes = tablex.imap(function(node)
                return network[node][inst]
            end, nodes)
            steps = steps + 1
            for i, n in ipairs(nodes) do
                if n:sub(-1) == "Z" then
                    local sn = starting_nodes[i]
                    finishes[sn] = finishes[sn] or {}
                    table.insert(finishes[sn], steps)
                end
            end
        end
    end

    local combinations = { {} }
    for _, values in pairs(finishes) do
        local next_combinations = {}
        for _, fs in ipairs(combinations) do
            for _, value in ipairs(values) do
                local combination = tablex.copy(fs)
                table.insert(combination, value)
                table.insert(next_combinations, combination)
            end
        end
        combinations = next_combinations
    end

    local best = math.maxinteger
    for _, fs in ipairs(combinations) do
        local multiple = 1
        for _, value in ipairs(fs) do
            multiple = lcm(multiple, value)
        end
        best = math.min(best, multiple)
    end
    return best
end

return { part1 = part1, part2 = part2 }

local tablex = require("pl.tablex")
local numbers = require("lib.lua.input").numbers

---@alias SpringRecord {line: string, groups: integer[]}

---@param input string[]
---@return SpringRecord[]
local function parse(input)
    return tablex.imap(function(row)
        local line, groups = row:match("(%S+) (%S+)")
        return { line = line, groups = numbers(groups) }
    end, input)
end

---@param input string[]
---@return SpringRecord[]
local function parse2(input)
    return tablex.imap(function(record)
        local groups = {}
        for _ = 1, 5 do
            for _, size in ipairs(record.groups) do
                table.insert(groups, size)
            end
        end
        return { line = table.concat(tablex.new(5, record.line), "?"), groups = groups }
    end, parse(input))
end

---@param line string
---@param groups integer[]
---@param last_char string?
---@param cache table<string, integer>
---@return integer
local function find_arrangements(line, groups, last_char, cache)
    local key = line .. ":" .. table.concat(groups, ",") .. ":" .. (last_char or "")
    if cache[key] then
        return cache[key]
    end

    if line == "" then
        return (#groups == 0 or (#groups == 1 and groups[1] == 0)) and 1 or 0
    end

    local char, rest = line:sub(1, 1), line:sub(2)
    local arrangements = 0
    if char == "." then
        if last_char ~= "#" then
            arrangements = find_arrangements(rest, groups, ".", cache)
        elseif groups[1] == 0 then
            arrangements = find_arrangements(rest, tablex.sub(groups, 2), ".", cache)
        end
    elseif char == "#" then
        if groups[1] and groups[1] > 0 then
            local remaining = tablex.copy(groups)
            remaining[1] = remaining[1] - 1
            arrangements = find_arrangements(rest, remaining, "#", cache)
        end
    elseif char == "?" then
        arrangements = find_arrangements("." .. rest, groups, last_char, cache)
            + find_arrangements("#" .. rest, groups, last_char, cache)
    else
        error("Unexpected spring character: " .. char)
    end

    cache[key] = arrangements
    return arrangements
end

---@param input string[]
---@return AocResult
local function part1(input)
    local sum, cache = 0, {}
    for _, record in ipairs(parse(input)) do
        sum = sum + find_arrangements(record.line, record.groups, nil, cache)
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local sum, cache = 0, {}
    for _, record in ipairs(parse2(input)) do
        sum = sum + find_arrangements(record.line, record.groups, nil, cache)
    end
    return sum
end

return { part1 = part1, part2 = part2 }

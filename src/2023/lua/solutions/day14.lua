local List = require("pl.List")
local Grid = require("lib.lua.cartesian").Grid
local tablex = require("pl.tablex")

---@param input string[]
---@return AocGrid
local function parse(input)
    return Grid.new(input)
end

---@param grid AocGrid
---@return string
local function dish_key(grid)
    return table.concat(tablex.imap(table.concat, grid.rows), "\n")
end

---@param line string[]
---@return string[]
local function tilt_line_left(line)
    local cube_pos = { 0 }
    for i, c in ipairs(line) do
        if c == "#" then
            table.insert(cube_pos, i)
        end
    end

    table.insert(cube_pos, #line + 1)
    local section_lengths = {}
    for i = 2, #cube_pos do
        local nxt, cur = cube_pos[i], cube_pos[i - 1]
        table.insert(section_lengths, nxt - cur - 1)
    end

    local rounds_per_section = { 0 }
    for _, c in ipairs(line) do
        if c == "#" then
            table.insert(rounds_per_section, 0)
        elseif c == "O" then
            rounds_per_section[#rounds_per_section] = rounds_per_section[#rounds_per_section] + 1
        end
    end

    local tilted = {}
    for i, sec_len in ipairs(section_lengths) do
        local rounds = rounds_per_section[i]
        tablex.insertvalues(tilted, tablex.new(rounds, "O"))
        tablex.insertvalues(tilted, tablex.new(sec_len - rounds, "."))
        if i < #section_lengths then
            table.insert(tilted, "#")
        end
    end
    return tilted
end

---@param line string[]
---@return string[]
local function tilt_line_right(line)
    local rev_col = List(line):clone():reverse()
    local rev_tilt = tilt_line_left(rev_col)
    return List(rev_tilt):reverse()
end

---@param grid AocGrid
---@param transpose boolean
---@param reverse boolean
---@return AocGrid
local function tilt(grid, transpose, reverse)
    local grid_iter = transpose and grid:transpose() or grid
    local mapped_grid = Grid.new(tablex.imap(function(l)
        return table.concat(reverse and tilt_line_right(l) or tilt_line_left(l))
    end, grid_iter.rows))
    return transpose and mapped_grid:transpose() or mapped_grid
end

---@param grid AocGrid
---@return AocGrid
local function cycle(grid)
    local tilted_north = tilt(grid, true, false)
    local tilted_west = tilt(tilted_north, false, false)
    local tilted_south = tilt(tilted_west, true, true)
    return tilt(tilted_south, false, true)
end

---@param grid AocGrid
---@return integer
local function eval_load(grid)
    local sum = 0
    for index, char in grid:cells() do
        if char == "O" then
            sum = sum + grid.height - index.y + 1
        end
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part1(input)
    local grid = parse(input)
    local tilted = tilt(grid, true, false)
    return eval_load(tilted)
end

---@param input string[]
---@return AocResult
local function part2(input)
    local dish = parse(input)
    local iterations = { [dish_key(dish)] = 0 }
    local i = 0
    while true do
        i = i + 1
        dish = cycle(dish)
        local key = dish_key(dish)
        local prev_i = iterations[key]

        if prev_i then
            local modulus = i - prev_i
            local offset = (1000000000 - prev_i) % modulus
            for _ = 1, offset do
                dish = cycle(dish)
            end
            return eval_load(dish)
        end

        iterations[key] = i
    end
end

return { part1 = part1, part2 = part2 }

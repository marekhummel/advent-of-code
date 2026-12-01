local cartesian = require("lib.lua.cartesian")
local Grid, Direction = cartesian.Grid, cartesian.Direction
local N, E, S, W = Direction.north, Direction.east, Direction.south, Direction.west

-- Outgoing direction for each valid incoming north/east/south/west direction
local turns = {
    ["|"] = { [N] = N, [S] = S },
    ["-"] = { [E] = E, [W] = W },
    L = { [W] = N, [S] = E },
    J = { [E] = N, [S] = W },
    ["7"] = { [E] = S, [N] = W },
    F = { [W] = S, [N] = E },
}

---@param input string[]
---@return AocGrid
local function parse(input)
    return Grid.new(input)
end

---@param start AocIndex
---@param grid AocGrid
---@return AocIndex, AocDirection
local function find_path_beginning(start, grid)
    for _, direction in ipairs({ N, S, W, E }) do
        local position = start + direction.offset
        if grid:contains(position) then
            local exits = turns[grid:at(position)]
            if exits and exits[direction] then
                return position, exits[direction]
            end
        end
    end
    error("No pipe connected to start")
end

---@param pos AocIndex
---@param dir AocDirection
---@param grid AocGrid
---@return AocIndex, AocDirection
local function find_next_element(pos, dir, grid)
    local next_pos = pos + dir.offset
    local symbol = grid:at(next_pos)
    if symbol == "S" then
        return next_pos, dir
    end
    local exits = assert(turns[symbol], "Unexpected symbol in path")
    return next_pos, assert(exits[dir], "Disconnected pipe")
end

---@param grid AocGrid
---@return AocIndex[]
local function find_loop(grid)
    local start = grid:find("S")

    local path = { start }
    local curr_pos, curr_off = find_path_beginning(start, grid)
    while grid:at(curr_pos) ~= "S" do
        table.insert(path, curr_pos)
        curr_pos, curr_off = find_next_element(curr_pos, curr_off, grid)
    end

    return path
end

---@param grid AocGrid
---@param loop_path AocIndex[]
---@return integer
local function compute_area(grid, loop_path)
    local vertices = {}
    for _, idx in ipairs(loop_path) do
        if ("SFL7J"):find(grid:at(idx), 1, true) then
            table.insert(vertices, idx)
        end
    end
    table.insert(vertices, vertices[1])
    -- Shoelace formula
    local area_inside = 0
    for i = 1, #vertices - 1 do
        local v, nv = vertices[i], vertices[i + 1]
        area_inside = area_inside + (v.y + nv.y) * (v.x - nv.x)
    end
    area_inside = area_inside // 2
    -- Pick's theorem
    local boundary = #loop_path
    return math.abs(area_inside) - boundary // 2 + 1
end

---@param input string[]
---@return AocResult
local function part1(input)
    return (#find_loop(parse(input)) + 1) // 2
end

---@param input string[]
---@return AocResult
local function part2(input)
    local grid = parse(input)
    local loop_path = find_loop(grid)
    return compute_area(grid, loop_path)
end

return { part1 = part1, part2 = part2 }

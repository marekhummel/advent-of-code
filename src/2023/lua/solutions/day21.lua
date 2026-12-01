local cartesian = require("lib.lua.cartesian")
local tablex = require("pl.tablex")
local Grid, Direction = cartesian.Grid, cartesian.Direction
local Status = require("lib.lua.solution").Status

---@param input string[]
---@return AocGrid, AocIndex
local function parse(input)
    local grid = Grid.new(input)
    return grid, grid:find("S")
end

---@param grid AocGrid
---@param position AocIndex
---@return table<string, AocIndex>
local function get_neighbors(grid, position)
    local neighbours = {}
    for _, direction in ipairs(Direction.compass()) do
        local neighbour = position + direction.offset
        local row = grid.rows[(neighbour.y - 1) % grid.height + 1]
        if row[(neighbour.x - 1) % grid.width + 1] ~= "#" then
            neighbours[neighbour:key()] = neighbour
        end
    end
    return neighbours
end

---@param grid AocGrid
---@param current AocIndex[]
---@param steps integer
---@return AocIndex[]
local function walk(grid, current, steps)
    ---@type table<integer|string, AocIndex>
    local positions = current
    local neighbours = {}
    for _ = 1, steps do
        local next_positions = {}
        for _, position in pairs(positions) do
            -- The same plots recur across steps, so reuse their neighbours and keys
            local key = position:key()
            neighbours[key] = neighbours[key] or get_neighbors(grid, position)
            for neighbour_key, neighbour in pairs(neighbours[key]) do
                next_positions[neighbour_key] = neighbour
            end
        end
        positions = next_positions
    end
    return tablex.values(positions)
end

---@param input string[]
---@param sample boolean
---@return AocResult
local function part1(input, sample)
    local grid, start = parse(input)
    return #walk(grid, { start }, sample and 6 or 64)
end

---@param input string[]
---@param sample boolean
---@return AocResult
local function part2(input, sample)
    if sample then
        return Status.NoSample
    end

    local grid, start = parse(input)
    assert(grid.width == grid.height and grid.width % 2 == 1, "Expected an odd square garden")
    assert(start.x == (grid.width + 1) // 2 and start.y == start.x, "Expected a centred start")

    local steps = 26501365
    local offset = steps % grid.width
    local pos0 = walk(grid, { start }, offset)
    local pos1 = walk(grid, pos0, grid.width)
    local pos2 = walk(grid, pos1, grid.width)
    -- The input's open central axes make successive tiles follow a quadratic
    local y0, y1, y2 = #pos0, #pos1, #pos2
    local n = steps // grid.width
    return y0 * (n - 1) * (n - 2) // 2 - y1 * n * (n - 2) + y2 * n * (n - 1) // 2
end

return { part1 = part1, part2 = part2 }

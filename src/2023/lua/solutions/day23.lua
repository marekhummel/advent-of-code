local tablex = require("pl.tablex")
local cartesian = require("lib.lua.cartesian")
local Grid, Index, Direction = cartesian.Grid, cartesian.Index, cartesian.Direction

---@alias TrailEdge {pos: AocIndex, distance: integer}
---@alias TrailGraph table<string, TrailEdge[]>

---@param input string[]
---@return AocGrid, AocIndex, AocIndex
local function parse(input)
    local grid = Grid.new(input)
    return grid,
        Index.new(assert(input[1]:find(".", 1, true)), 1),
        Index.new(assert(input[#input]:find(".", 1, true)), grid.height)
end

---@param grid AocGrid
---@param index AocIndex
---@param slippery_slopes boolean
---@return AocIndex[]
local function get_neighbors(grid, index, slippery_slopes)
    local tile = grid:at(index)
    local directions = slippery_slopes and tile ~= "." and { Direction.from_string(tile) }
        or Direction.compass()
    local neighbours = {}
    for _, direction in ipairs(directions) do
        local next_index = index + direction.offset
        if grid:contains(next_index) and grid:at(next_index) ~= "#" then
            table.insert(neighbours, next_index)
        end
    end
    return neighbours
end

---@param grid AocGrid
---@param slippery_slopes boolean
---@return TrailGraph
local function create_trail_graph(grid, slippery_slopes)
    local junctions = {}
    for index, char in grid:cells() do
        if char ~= "#" then
            junctions[index:key()] = tablex.imap(function(neighbour)
                return { pos = neighbour, distance = 1 }
            end, get_neighbors(grid, index, slippery_slopes))
        end
    end

    if not slippery_slopes then
        for key, edges in pairs(junctions) do
            if #edges == 2 then
                local left, right = edges[1], edges[2]
                local left_key, right_key = left.pos:key(), right.pos:key()
                junctions[left_key] = tablex.filter(junctions[left_key], function(edge)
                    return edge.pos:key() ~= key
                end)
                table.insert(
                    junctions[left_key],
                    { pos = right.pos, distance = left.distance + right.distance }
                )
                junctions[right_key] = tablex.filter(junctions[right_key], function(edge)
                    return edge.pos:key() ~= key
                end)
                table.insert(
                    junctions[right_key],
                    { pos = left.pos, distance = left.distance + right.distance }
                )
            end
        end
        for key, edges in pairs(junctions) do
            if #edges == 2 then
                junctions[key] = nil
            end
        end
    end

    return junctions
end

---@param junctions TrailGraph
---@param visited table<string, boolean>
---@param pos AocIndex
---@param goal AocIndex
---@return integer?
local function longest_path(junctions, visited, pos, goal)
    if pos.x == goal.x and pos.y == goal.y then
        return 0
    end
    local best
    for _, edge in ipairs(junctions[pos:key()]) do
        local key = edge.pos:key()
        if not visited[key] then
            visited[key] = true
            local tail = longest_path(junctions, visited, edge.pos, goal)
            if tail then
                best = math.max(best or 0, tail + edge.distance)
            end
            visited[key] = nil
        end
    end
    return best
end

---@param input string[]
---@return AocResult
local function part1(input)
    local map, start, goal = parse(input)
    local trail_graph = create_trail_graph(map, true)
    return assert(
        longest_path(trail_graph, { [start:key()] = true }, start, goal),
        "No trail to goal"
    )
end

---@param input string[]
---@return AocResult
local function part2(input)
    local map, start, goal = parse(input)
    local trail_graph = create_trail_graph(map, false)
    return assert(
        longest_path(trail_graph, { [start:key()] = true }, start, goal),
        "No trail to goal"
    )
end

return { part1 = part1, part2 = part2 }

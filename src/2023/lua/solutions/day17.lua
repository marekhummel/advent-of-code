local tablex = require("pl.tablex")
local binaryheap = require("binaryheap")
local cartesian = require("lib.lua.cartesian")
local Grid, Index, Direction = cartesian.Grid, cartesian.Index, cartesian.Direction

---@alias StraightRun {direction: AocDirection, count: integer}
---@alias HeatVertex {pos: AocIndex, straight: StraightRun?}
---@alias QueueElement {heat: integer, vertex: HeatVertex}
---@alias HeatNeighbour {pos: AocIndex, direction: AocDirection, weight: integer}

---@class LatticeGraph
---@field weights integer[][]
---@field size {width: integer, height: integer}
local LatticeGraph = {}
LatticeGraph.__index = LatticeGraph

---@param input string[]
---@return LatticeGraph
local function get_graph(input)
    local grid = Grid.new(input)
    return setmetatable({
        size = { width = grid.width, height = grid.height },
        weights = tablex.imap(function(row)
            return tablex.imap(tonumber, row)
        end, grid.rows),
    }, LatticeGraph)
end

---@param vertex HeatVertex
---@param min_straight integer
---@param max_straight integer
---@return HeatNeighbour[]
function LatticeGraph:get_neighbors(vertex, min_straight, max_straight)
    local directions = {}
    local straight = vertex.straight
    if not straight then
        directions = Direction.compass()
    else
        if straight.count < max_straight - 1 then
            table.insert(directions, straight.direction)
        end
        if min_straight == 0 or straight.count >= min_straight - 1 then
            for _, turn in ipairs(straight.direction:turn()) do
                table.insert(directions, turn)
            end
        end
    end

    local neighbours = {}
    for _, direction in ipairs(directions) do
        local position = vertex.pos + direction.offset
        if
            position.x >= 1
            and position.x <= self.size.width
            and position.y >= 1
            and position.y <= self.size.height
        then
            table.insert(neighbours, {
                pos = position,
                direction = direction,
                weight = self.weights[position.y][position.x],
            })
        end
    end
    return neighbours
end

---@param start AocIndex
---@param goal AocIndex
---@param min_straight integer
---@param max_straight integer
---@return QueueElement?
function LatticeGraph:shortest_path(start, goal, min_straight, max_straight)
    local visited = {}
    local queue = binaryheap.minHeap(function(a, b)
        return a.heat < b.heat
    end)

    queue:insert({ heat = 0, vertex = { pos = start } })
    while true do
        ---@type QueueElement?
        local state = queue:pop()
        if not state then
            return nil
        end
        local vertex = state.vertex
        local position, straight = vertex.pos, vertex.straight
        -- An ultra crucible must finish its minimum straight run before stopping
        if
            position.x == goal.x
            and position.y == goal.y
            and (not straight or straight.count >= min_straight - 1)
        then
            return state
        end
        local direction, count =
            straight and straight.direction or 0, straight and straight.count or 0
        visited[direction] = visited[direction] or {}
        visited[direction][count] = visited[direction][count] or {}
        local history = visited[direction][count]
        local key = position:key()
        if not history[key] then
            history[key] = true
            for _, neighbour in ipairs(self:get_neighbors(vertex, min_straight, max_straight)) do
                local next_count = neighbour.direction == direction and count + 1 or 0
                queue:insert({
                    heat = state.heat + neighbour.weight,
                    vertex = {
                        pos = neighbour.pos,
                        straight = { direction = neighbour.direction, count = next_count },
                    },
                })
            end
        end
    end
end

---@param input string[]
---@return AocResult
local function part1(input)
    local graph = get_graph(input)
    local start, goal = Index.new(1, 1), Index.new(graph.size.width, graph.size.height)
    return assert(graph:shortest_path(start, goal, 0, 3), "No route to goal").heat
end

---@param input string[]
---@return AocResult
local function part2(input)
    local graph = get_graph(input)
    local start, goal = Index.new(1, 1), Index.new(graph.size.width, graph.size.height)
    return assert(graph:shortest_path(start, goal, 4, 10), "No route to goal").heat
end

return { part1 = part1, part2 = part2 }

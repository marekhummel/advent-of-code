local cartesian = require("lib.lua.cartesian")
local Index, Direction = cartesian.Index, cartesian.Direction

---@alias TrenchEdge {direction: AocDirection, length: integer}

local directions = {
    ["0"] = Direction.east,
    ["1"] = Direction.south,
    ["2"] = Direction.west,
    ["3"] = Direction.north,
}

---@param input string[]
---@return TrenchEdge[]
local function parse(input)
    local edges = {}
    for _, line in ipairs(input) do
        local direction, length = line:match("(%a) (%d+)")
        table.insert(
            edges,
            { direction = Direction.from_string(direction), length = tonumber(length) }
        )
    end
    return edges
end

---@param input string[]
---@return TrenchEdge[]
local function parse2(input)
    local edges = {}
    for _, line in ipairs(input) do
        local colour = assert(line:match("%(%#(%x+)%)"))
        table.insert(edges, {
            direction = assert(directions[colour:sub(-1)]),
            length = tonumber(colour:sub(1, -2), 16),
        })
    end

    return edges
end

---@param edges TrenchEdge[]
---@return AocIndex[]
local function find_vertices(edges)
    local vertex = Index.new(0, 0)
    local vertices = { vertex }
    for _, edge in ipairs(edges) do
        local dir, count = edge.direction, edge.length
        vertex = vertex + Index.new(dir.offset.x * count, dir.offset.y * count)
        table.insert(vertices, vertex)
    end

    return vertices
end

---@param vertices AocIndex[]
---@param edges TrenchEdge[]
---@return integer
local function compute_area(vertices, edges)
    local boundary = 0
    for _, edge in ipairs(edges) do
        boundary = boundary + edge.length
    end

    -- Shoelace formula
    local area_inside = 0
    for i = 1, #vertices - 1 do
        local v, nv = vertices[i], vertices[i + 1]
        area_inside = area_inside + (v.y + nv.y) * (v.x - nv.x)
    end
    area_inside = area_inside // 2
    -- Pick's theorem
    local inside = area_inside - boundary // 2 + 1

    return boundary + inside
end

---@param input string[]
---@return AocResult
local function part1(input)
    local edges = parse(input)
    return compute_area(find_vertices(edges), edges)
end

---@param input string[]
---@return AocResult
local function part2(input)
    local edges = parse2(input)
    return compute_area(find_vertices(edges), edges)
end

return { part1 = part1, part2 = part2 }

local tablex = require("pl.tablex")
local stringx = require("pl.stringx")
local Status = require("lib.lua.solution").Status

---@alias ComponentGraph table<string, table<string, boolean>>

---Unit-capacity max flow/min cut for an undirected graph
---Stop at the limit when only smaller cuts are of interest
---@param adjacency ComponentGraph
---@param source string
---@param sink string
---@param limit integer
---@return integer, string[]?
local function minimum_cut(adjacency, source, sink, limit)
    assert(source ~= sink and limit > 0, "Invalid flow endpoints or limit")
    local residual = {}
    for vertex, neighbours in pairs(adjacency) do
        residual[vertex] = {}
        for neighbour in pairs(neighbours) do
            residual[vertex][neighbour] = 1
        end
    end

    local flow = 0
    while flow < limit do
        local queue, previous, head = { source }, { [source] = source }, 1
        while head <= #queue and not previous[sink] do
            local vertex = queue[head]
            head = head + 1
            for neighbour in pairs(adjacency[vertex]) do
                if not previous[neighbour] and residual[vertex][neighbour] > 0 then
                    previous[neighbour] = vertex
                    table.insert(queue, neighbour)
                end
            end
        end
        if not previous[sink] then
            return flow, queue
        end

        local vertex = sink
        while vertex ~= source do
            local parent = previous[vertex]
            residual[parent][vertex] = residual[parent][vertex] - 1
            residual[vertex][parent] = residual[vertex][parent] + 1
            vertex = parent
        end
        flow = flow + 1
    end
    return flow, nil
end

---@param input string[]
---@return ComponentGraph
local function parse(input)
    local connections = {}
    for _, line in ipairs(input) do
        local source, targets = line:match("(%w+): (.*)")
        connections[source] = connections[source] or {}
        for _, target in ipairs(stringx.split(targets)) do
            connections[target] = connections[target] or {}
            connections[target][source] = true
            connections[source][target] = true
        end
    end

    return connections
end

---@param input string[]
---@return AocResult
local function part1(input)
    local graph = parse(input)
    local source = assert(next(graph), "Empty graph")
    local size = tablex.size(graph)
    -- Four augmenting paths rule out a three-edge cut for this pair
    for sink in pairs(graph) do
        if sink ~= source then
            local flow, component = minimum_cut(graph, source, sink, 4)
            assert(flow >= 3, "Expected at least three connections between components")
            if component then
                return #component * (size - #component)
            end
        end
    end
    error("No three-edge cut found")
end

---@return AocResult
local function part2()
    return Status.NoPartTwo
end

return { part1 = part1, part2 = part2 }

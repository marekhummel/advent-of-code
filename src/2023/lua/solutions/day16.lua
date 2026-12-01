local tablex = require("pl.tablex")
local cartesian = require("lib.lua.cartesian")
local Grid, Index, Direction = cartesian.Grid, cartesian.Index, cartesian.Direction
local N, E, S, W = Direction.north, Direction.east, Direction.south, Direction.west

---@alias Beam {pos: AocIndex, dir: AocDirection}

local outgoing = {
    ["."] = { [N] = { N }, [E] = { E }, [S] = { S }, [W] = { W } },
    ["/"] = { [N] = { E }, [E] = { N }, [S] = { W }, [W] = { S } },
    ["\\"] = { [N] = { W }, [E] = { S }, [S] = { E }, [W] = { N } },
    ["|"] = { [N] = { N }, [E] = { N, S }, [S] = { S }, [W] = { N, S } },
    ["-"] = { [N] = { E, W }, [E] = { E }, [S] = { E, W }, [W] = { W } },
}

---@param grid AocGrid
---@param beam_start Beam
---@return integer
local function traverse(grid, beam_start)
    local beams = { beam_start }
    local beam_history = { [N] = {}, [E] = {}, [S] = {}, [W] = {} }
    beam_history[beam_start.dir][beam_start.pos:key()] = true

    local head = 1
    while head <= #beams do
        local b = beams[head]
        head = head + 1
        local new_dirs = outgoing[grid:at(b.pos)][b.dir]
        for _, dir in ipairs(new_dirs) do
            local next_pos = b.pos + dir.offset
            if grid:contains(next_pos) then
                local new_beam = { pos = next_pos, dir = dir }
                local key = next_pos:key()
                local history = beam_history[dir]
                if not history[key] then
                    history[key] = true
                    table.insert(beams, new_beam)
                end
            end
        end
    end

    local energized = {}
    for _, history in pairs(beam_history) do
        for pos in pairs(history) do
            energized[pos] = true
        end
    end
    return tablex.size(energized)
end

---@param input string[]
---@return AocResult
local function part1(input)
    return traverse(Grid.new(input), { pos = Index.new(1, 1), dir = E })
end

---@param input string[]
---@return AocResult
local function part2(input)
    local grid, start_beams = Grid.new(input), {}
    for y = 1, grid.height do
        table.insert(start_beams, { pos = Index.new(1, y), dir = E })
        table.insert(start_beams, { pos = Index.new(grid.width, y), dir = W })
    end
    for x = 1, grid.width do
        table.insert(start_beams, { pos = Index.new(x, 1), dir = S })
        table.insert(start_beams, { pos = Index.new(x, grid.height), dir = N })
    end

    local best = 0
    for _, start in ipairs(start_beams) do
        best = math.max(best, traverse(grid, start))
    end
    return best
end

return { part1 = part1, part2 = part2 }

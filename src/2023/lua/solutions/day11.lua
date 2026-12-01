local cartesian = require("lib.lua.cartesian")
local Grid, Index = cartesian.Grid, cartesian.Index
local Set = require("pl.Set")
local tablex = require("pl.tablex")

---@param input string[]
---@return AocIndex[], {width: integer, height: integer}
local function parse(input)
    local grid = Grid.new(input)
    local galaxies = {}
    for idx, c in grid:cells() do
        if c == "#" then
            table.insert(galaxies, idx)
        end
    end
    return galaxies, { width = grid.width, height = grid.height }
end

---@param size {width: integer, height: integer}
---@param galaxies AocIndex[]
---@param expansion integer
---@return AocIndex[]
local function expand_galaxies(size, galaxies, expansion)
    local galaxy_rows = Set(tablex.imap(function(idx)
        return idx.y
    end, galaxies))
    local galaxy_cols = Set(tablex.imap(function(idx)
        return idx.x
    end, galaxies))
    local rows = Set(tablex.range(1, size.height))
    local cols = Set(tablex.range(1, size.width))

    local exp_rows, exp_cols = Set.values(rows - galaxy_rows), Set.values(cols - galaxy_cols)
    table.sort(exp_rows)
    table.sort(exp_cols)

    return tablex.imap(function(idx)
        local preceding_cols, preceding_rows = 0, 0
        for _, ei in ipairs(exp_cols) do
            if ei >= idx.x then
                break
            end
            preceding_cols = preceding_cols + 1
        end
        for _, ej in ipairs(exp_rows) do
            if ej >= idx.y then
                break
            end
            preceding_rows = preceding_rows + 1
        end
        return Index.new(
            idx.x + preceding_cols * (expansion - 1),
            idx.y + preceding_rows * (expansion - 1)
        )
    end, galaxies)
end

---@param first AocIndex
---@param second AocIndex
---@return integer
local function distance(first, second)
    return math.abs(first.x - second.x) + math.abs(first.y - second.y)
end

---@param exp_galaxies AocIndex[]
---@return integer
local function min_distances(exp_galaxies)
    local sum = 0
    for i, f in ipairs(exp_galaxies) do
        for j = i + 1, #exp_galaxies do
            local s = exp_galaxies[j]
            sum = sum + distance(f, s)
        end
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part1(input)
    local galaxies, size = parse(input)
    local expanded_galaxies = expand_galaxies(size, galaxies, 2)
    return min_distances(expanded_galaxies)
end

---@param input string[]
---@return AocResult
local function part2(input)
    local galaxies, size = parse(input)
    local expanded_galaxies = expand_galaxies(size, galaxies, 1000000)
    return min_distances(expanded_galaxies)
end

return { part1 = part1, part2 = part2 }

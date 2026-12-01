local array2d = require("pl.array2d")
local tablex = require("pl.tablex")

---@class AocIndex
---@field x integer
---@field y integer
---@field private _key string?
---@operator add(AocIndex): AocIndex
local Index = {}
Index.__index = Index

---Create a coordinate with x increasing eastward and y increasing southward
---@param x integer
---@param y integer
---@return AocIndex
function Index.new(x, y)
    return setmetatable({ x = x, y = y }, Index)
end

---Add coordinates componentwise, returning a new index
---@param a AocIndex
---@param b AocIndex
---@return AocIndex
function Index.__add(a, b)
    return Index.new(a.x + b.x, a.y + b.y)
end

---Return a cached binary key for coordinate-based table lookups
---Keep x and y unchanged after the first call so the cached key remains valid
---@return string
function Index:key()
    self._key = self._key or string.pack("jj", self.x, self.y)
    return self._key
end

---@class AocDirection
---@field offset AocIndex
---@field private ordinal integer
local Direction = {}
Direction.__index = Direction

---Create a shared cardinal direction with its offset and clockwise ordinal
---@param x integer
---@param y integer
---@param ordinal integer
---@return AocDirection
local function direction(x, y, ordinal)
    return setmetatable({ offset = Index.new(x, y), ordinal = ordinal }, Direction)
end

Direction.north = direction(0, -1, 1)
Direction.east = direction(1, 0, 2)
Direction.south = direction(0, 1, 3)
Direction.west = direction(-1, 0, 4)
local compass = { Direction.north, Direction.east, Direction.south, Direction.west }

---Return a new list of the shared directions in north, east, south, west order
---@return AocDirection[]
function Direction.compass()
    return { Direction.north, Direction.east, Direction.south, Direction.west }
end

---Return the direction a quarter turn counterclockwise from this one
---@return AocDirection
function Direction:left()
    return compass[(self.ordinal + 2) % 4 + 1]
end

---Return the direction a quarter turn clockwise from this one
---@return AocDirection
function Direction:right()
    return compass[self.ordinal % 4 + 1]
end

---Return the opposite direction
---@return AocDirection
function Direction:inverse()
    return compass[(self.ordinal + 1) % 4 + 1]
end

---Return the left and right directions, in that order
---@return AocDirection[]
function Direction:turn()
    return { self:left(), self:right() }
end

local direction_names = {
    north = Direction.north,
    U = Direction.north,
    N = Direction.north,
    ["^"] = Direction.north,
    east = Direction.east,
    R = Direction.east,
    E = Direction.east,
    [">"] = Direction.east,
    south = Direction.south,
    D = Direction.south,
    S = Direction.south,
    v = Direction.south,
    west = Direction.west,
    L = Direction.west,
    W = Direction.west,
    ["<"] = Direction.west,
}

---Parse a case-sensitive direction name, initial, movement letter or arrow
---Accept north/N/U/^, east/E/R/>, south/S/D/v and west/W/L/<; error otherwise
---@param value string
---@return AocDirection
function Direction.from_string(value)
    local parsed = assert(direction_names[value], "Unknown direction: " .. value)
    return parsed
end

---@class AocGrid
---@field rows string[][]
---@field width integer
---@field height integer
local Grid = {}
Grid.__index = Grid

---Create a grid of single-byte characters with one-based x/y coordinates
---Reject empty grids and rows of unequal length
---@param lines string[]
---@return AocGrid
function Grid.new(lines)
    local rows = tablex.imap(function(line)
        local row = {}
        for char in line:gmatch(".") do
            table.insert(row, char)
        end
        return row
    end, lines)
    assert(#rows > 0 and #rows[1] > 0, "Empty grid")
    for _, row in ipairs(rows) do
        assert(#row == #rows[1], "Non-rectangular grid")
    end
    return setmetatable({ rows = rows, width = #rows[1], height = #rows }, Grid)
end

---Check whether an index lies within the grid bounds
---@param index AocIndex
---@return boolean
function Grid:contains(index)
    return index.x >= 1 and index.x <= self.width and index.y >= 1 and index.y <= self.height
end

---Read the character at an index that is already known to be within the grid
---@param index AocIndex
---@return string
function Grid:at(index)
    return self.rows[index.y][index.x]
end

---Iterate over index/character pairs from left to right, then top to bottom
---@return fun(): AocIndex?, string?
function Grid:cells()
    local x, y = 0, 1
    return function()
        x = x + 1
        if x > self.width then
            x, y = 1, y + 1
        end
        if y <= self.height then
            return Index.new(x, y), self.rows[y][x]
        end
    end
end

---Return the first matching index in row order, or error if the character is absent
---@param char string
---@return AocIndex
function Grid:find(char)
    for index, value in self:cells() do
        if value == char then
            return index
        end
    end
    error("Grid does not contain " .. char)
end

---Return a new grid with rows and columns exchanged
---@return AocGrid
function Grid:transpose()
    return setmetatable({
        rows = array2d.transpose(self.rows),
        width = self.height,
        height = self.width,
    }, Grid)
end

return { Index = Index, Grid = Grid, Direction = Direction }

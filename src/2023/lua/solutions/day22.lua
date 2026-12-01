local binaryheap = require("binaryheap")
local tablex = require("pl.tablex")
local numbers = require("lib.lua.input").numbers

---@alias BrickPosition {x: integer, y: integer, z: integer}
---@class Brick
---@field id integer
---@field from BrickPosition
---@field to BrickPosition
---@field supported_by integer[]
---@field supports integer[]
local Brick = {}
Brick.__index = Brick

function Brick:lower()
    self.from.z, self.to.z = self.from.z - 1, self.to.z - 1
end

---@return boolean
function Brick:on_ground()
    return self.from.z == 1
end

---@param input string[]
---@return Brick[]
local function parse(input)
    local bricks = {}
    for i, line in ipairs(input) do
        local v = numbers(line)
        table.insert(
            bricks,
            setmetatable({
                id = i,
                from = {
                    x = math.min(v[1], v[4]),
                    y = math.min(v[2], v[5]),
                    z = math.min(v[3], v[6]),
                },
                to = {
                    x = math.max(v[1], v[4]),
                    y = math.max(v[2], v[5]),
                    z = math.max(v[3], v[6]),
                },
                supported_by = {},
                supports = {},
            }, Brick)
        )
    end

    table.sort(bricks, function(a, b)
        return a.from.z < b.from.z
    end)
    return bricks
end

---@param bricks Brick[]
local function let_bricks_fall(bricks)
    local landed_bricks, support_lookup = {}, {}
    for _, brick in ipairs(bricks) do
        while not brick:on_ground() do
            for _, below in ipairs(landed_bricks[brick.from.z - 1] or {}) do
                if
                    brick.from.x <= below.to.x
                    and below.from.x <= brick.to.x
                    and brick.from.y <= below.to.y
                    and below.from.y <= brick.to.y
                then
                    table.insert(brick.supported_by, below.id)
                    support_lookup[below.id] = support_lookup[below.id] or {}
                    table.insert(support_lookup[below.id], brick.id)
                end
            end

            if #brick.supported_by > 0 then
                break
            end
            brick:lower()
        end

        landed_bricks[brick.to.z] = landed_bricks[brick.to.z] or {}
        table.insert(landed_bricks[brick.to.z], brick)
    end

    for _, brick in ipairs(bricks) do
        brick.supports = support_lookup[brick.id] or {}
    end
end

---@param bricks Brick[]
---@return table<integer, integer>
local function compute_disintegration_chain(bricks)
    local brick_lookup = {}
    for _, b in ipairs(bricks) do
        brick_lookup[b.id] = b
    end

    local disintegration = {}
    for _, brick in ipairs(bricks) do
        local chain = { [brick.id] = true }
        local to_disintegrate = binaryheap.minHeap(function(a, b)
            return a.height < b.height or (a.height == b.height and a.id > b.id)
        end)
        to_disintegrate:insert({ height = brick.to.z, id = brick.id })

        while true do
            local entry = to_disintegrate:pop()
            if not entry then
                break
            end
            local c = entry.id
            local current_brick = brick_lookup[c]
            for _, ab in ipairs(current_brick.supports) do
                local above_brick = brick_lookup[ab]
                local all_supports_disintegrated = true
                for _, sb in ipairs(above_brick.supported_by) do
                    if not chain[sb] then
                        all_supports_disintegrated = false
                        break
                    end
                end
                if all_supports_disintegrated then
                    chain[above_brick.id] = true
                    to_disintegrate:insert({ height = above_brick.to.z, id = above_brick.id })
                end
            end
        end

        disintegration[brick.id] = chain
    end

    return tablex.map(function(chain)
        return tablex.size(chain) - 1
    end, disintegration)
end

---@param input string[]
---@return AocResult
local function part1(input)
    local bricks = parse(input)
    let_bricks_fall(bricks)

    local safe = 0
    local disintegration = compute_disintegration_chain(bricks)
    for _, chain in pairs(disintegration) do
        if chain == 0 then
            safe = safe + 1
        end
    end
    return safe
end

---@param input string[]
---@return AocResult
local function part2(input)
    local bricks = parse(input)
    let_bricks_fall(bricks)

    local sum = 0
    local disintegration = compute_disintegration_chain(bricks)
    for _, chain in pairs(disintegration) do
        sum = sum + chain
    end
    return sum
end

return { part1 = part1, part2 = part2 }

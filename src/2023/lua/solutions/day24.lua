local tablex = require("pl.tablex")
local linear = require("linear")
local numbers = require("lib.lua.input").numbers

---@alias Vec3 {x: integer, y: integer, z: integer}
---@alias Hailstone {pos: Vec3, vel: Vec3}

---@class LineIntersection
---@field kind "Intersection"
---@field x number
---@field y number
---@field s number
---@field t number

---@alias LineRelation LineIntersection|{kind: "Parallel"|"Collinear"}

---@param input string[]
---@return Hailstone[]
local function parse(input)
    return tablex.imap(function(line)
        local v = numbers(line)
        return { pos = { x = v[1], y = v[2], z = v[3] }, vel = { x = v[4], y = v[5], z = v[6] } }
    end, input)
end

---@param hail1 Hailstone
---@param hail2 Hailstone
---@return LineRelation
local function intersecting(hail1, hail2)
    local a, u = hail1.pos, hail1.vel
    local b, v = hail2.pos, hail2.vel
    local uv = u.x * v.y - u.y * v.x
    local dx, dy = b.x - a.x, b.y - a.y
    if uv == 0 then
        -- Possible divide by zero, could also use cross products
        if -dx / v.x == -dy / v.y then
            return { kind = "Collinear" }
        end
        return { kind = "Parallel" }
    end

    -- A + s*U = B + t*V, as in Rust
    local t = (dy * u.x - dx * u.y) / -uv
    local s = (dx + t * v.x) / u.x
    return { kind = "Intersection", x = a.x + s * u.x, y = a.y + s * u.y, s = s, t = t }
end

---@param input string[]
---@param sample boolean
---@return AocResult
local function part1(input, sample)
    local low, high = sample and 7 or 200000000000000, sample and 27 or 400000000000000
    local hailstones = parse(input)
    local count = 0
    for i = 1, #hailstones do
        for j = i + 1, #hailstones do
            local relation = intersecting(hailstones[i], hailstones[j])
            if relation.kind == "Intersection" then
                if
                    relation.s >= 0
                    and relation.t >= 0
                    and relation.x >= low
                    and relation.x <= high
                    and relation.y >= low
                    and relation.y <= high
                then
                    count = count + 1
                end
            end
        end
    end
    return count
end

---Solve A*x = b with LAPACK, then round the integer solution
---@param a integer[][]
---@param b integer[]
---@return integer[]
local function solve_system(a, b)
    local matrix = linear.tolinear(a)
    local rhs = linear.tolinear(tablex.imap(function(value)
        return { value }
    end, b))
    linear.gesv(matrix, rhs)
    return tablex.imap(function(row)
        return math.floor(row[1] + 0.5)
    end, linear.totable(rhs))
end

---@param input string[]
---@return AocResult
local function part2(input)
    local hailstones = parse(input)

    -- Pick the first three hailstones
    local p0, p1, p2 = hailstones[1].pos, hailstones[2].pos, hailstones[3].pos
    local q0, q1, q2 = hailstones[1].vel, hailstones[2].vel, hailstones[3].vel

    -- Subtract cross-product equations to eliminate nonlinear terms
    -- Unknowns are [P.x, P.y, P.z, Q.x, Q.y, Q.z]
    local a = {
        { 0, -q0.z + q1.z, q0.y - q1.y, 0, p0.z - p1.z, -p0.y + p1.y },
        { q0.z - q1.z, 0, -q0.x + q1.x, -p0.z + p1.z, 0, p0.x - p1.x },
        { -q0.y + q1.y, q0.x - q1.x, 0, p0.y - p1.y, -p0.x + p1.x, 0 },
        { 0, -q0.z + q2.z, q0.y - q2.y, 0, p0.z - p2.z, -p0.y + p2.y },
        { q0.z - q2.z, 0, -q0.x + q2.x, -p0.z + p2.z, 0, p0.x - p2.x },
        { -q0.y + q2.y, q0.x - q2.x, 0, p0.y - p2.y, -p0.x + p2.x, 0 },
    }
    local b = {
        p0.z * q0.y - p0.y * q0.z - p1.z * q1.y + p1.y * q1.z,
        p0.x * q0.z - p0.z * q0.x - p1.x * q1.z + p1.z * q1.x,
        p0.y * q0.x - p0.x * q0.y - p1.y * q1.x + p1.x * q1.y,
        p0.z * q0.y - p0.y * q0.z - p2.z * q2.y + p2.y * q2.z,
        p0.x * q0.z - p0.z * q0.x - p2.x * q2.z + p2.z * q2.x,
        p0.y * q0.x - p0.x * q0.y - p2.y * q2.x + p2.x * q2.y,
    }

    local solution = solve_system(a, b)
    return solution[1] + solution[2] + solution[3]
end

return { part1 = part1, part2 = part2 }

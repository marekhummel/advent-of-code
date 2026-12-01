local maths = {}

---Return the nonnegative greatest common divisor, including zero for gcd(0, 0)
---@param a integer
---@param b integer
---@return integer
function maths.gcd(a, b)
    while b ~= 0 do
        a, b = b, a % b
    end
    return math.abs(a)
end

---Return the nonnegative least common multiple, or zero if either argument is zero
---@param a integer
---@param b integer
---@return integer
function maths.lcm(a, b)
    if a == 0 or b == 0 then
        return 0
    end
    return math.abs((a // maths.gcd(a, b)) * b)
end

---Twice the signed area of a lattice polygon, including its closing edge
---Pass vertices in boundary order; use the absolute value for an unsigned area
---@param vertices AocIndex[]
---@return integer
function maths.area2(vertices)
    local area = 0
    for i, vertex in ipairs(vertices) do
        local next_vertex = vertices[i % #vertices + 1]
        area = area + vertex.x * next_vertex.y - vertex.y * next_vertex.x
    end
    return area
end

return maths

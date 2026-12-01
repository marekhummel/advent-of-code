local stringx = require("pl.stringx")

---@param input string[]
---@return string[]
local function parse(input)
    return stringx.split(table.concat(input), ",")
end

---@param step string
---@return string, string, integer?
local function split_step(step)
    local label, action, focal = step:match("(%a+)([=-])(%d*)")
    return assert(label), assert(action), tonumber(focal)
end

---@param value string
---@return integer
local function hash(value)
    local digest = 0
    for i = 1, #value do
        digest = (digest + value:byte(i)) * 17 % 256
    end
    return digest
end

---@param input string[]
---@return AocResult
local function part1(input)
    local sum = 0
    for _, step in ipairs(parse(input)) do
        sum = sum + hash(step)
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local boxes = {}
    for box_no = 1, 256 do
        boxes[box_no] = {}
    end
    for _, step in ipairs(parse(input)) do
        local label, action, focal = split_step(step)
        local b = boxes[hash(label) + 1]
        local slot_no
        for i, lens in ipairs(b) do
            if lens.label == label then
                slot_no = i
                break
            end
        end

        if slot_no and action == "=" then
            b[slot_no] = { label = label, focal = assert(focal) }
        elseif slot_no and action == "-" then
            table.remove(b, slot_no)
        elseif not slot_no and action == "=" then
            table.insert(b, { label = label, focal = assert(focal) })
        else
            assert(action == "-", "Unexpected lens action")
        end
    end

    local focus_power = 0
    for box_no, lenses in ipairs(boxes) do
        for slot_no, lens in ipairs(lenses) do
            focus_power = focus_power + box_no * slot_no * lens.focal
        end
    end
    return focus_power
end

return { part1 = part1, part2 = part2 }

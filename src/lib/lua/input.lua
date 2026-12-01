local tablex = require("pl.tablex")

local input = {}

---Extract signed decimal integers in the order they appear, ignoring surrounding text
---@param text string
---@return integer[]
function input.numbers(text)
    local values = {}
    for value in text:gmatch("%-?%d+") do
        table.insert(values, assert(math.tointeger(value)))
    end
    return values
end

---Split lines at empty strings, omitting empty sections and preserving line order
---@param lines string[]
---@return string[][]
function input.sections(lines)
    local sections = { {} }
    for _, line in ipairs(lines) do
        if line == "" then
            table.insert(sections, {})
        else
            table.insert(sections[#sections], line)
        end
    end
    return tablex.filter(sections, function(section)
        return #section > 0
    end)
end

return input

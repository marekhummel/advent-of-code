---@alias SchematicNumber {value: integer, row: integer, col_start: integer, col_end: integer}
---@alias SchematicSymbol {value: string, row: integer, col: integer}

---@param input string[]
---@return SchematicNumber[], SchematicSymbol[]
local function parse(input)
    local numbers, symbols = {}, {}
    for i, line in ipairs(input) do
        local num_str, number_start = "", 1
        for j = 1, #line do
            local ch = line:sub(j, j)
            if ch:match("%d") then
                if num_str == "" then
                    number_start = j
                end
                num_str = num_str .. ch
            else
                if num_str ~= "" then
                    table.insert(numbers, {
                        value = tonumber(num_str),
                        row = i,
                        col_start = number_start,
                        col_end = j - 1,
                    })
                    num_str = ""
                end
                if ch ~= "." and ch ~= "\n" then
                    table.insert(symbols, { value = ch, row = i, col = j })
                end
            end
        end

        if num_str ~= "" then
            table.insert(numbers, {
                value = tonumber(num_str),
                row = i,
                col_start = number_start,
                col_end = #line,
            })
        end
    end

    return numbers, symbols
end

---@param num SchematicNumber
---@param symbols SchematicSymbol[]
---@return boolean
local function is_part(num, symbols)
    for _, sym in ipairs(symbols) do
        if sym.row == num.row and (sym.col + 1 == num.col_start or sym.col == num.col_end + 1) then
            return true
        end

        if
            (sym.row + 1 == num.row or sym.row == num.row + 1)
            and num.col_start <= sym.col + 1
            and sym.col <= num.col_end + 1
        then
            return true
        end
    end

    return false
end

---@param sym SchematicSymbol
---@param numbers SchematicNumber[]
---@return integer
local function gear_ratio(sym, numbers)
    if sym.value ~= "*" then
        return 0
    end

    local part_numbers = {}
    for _, num in ipairs(numbers) do
        if sym.row == num.row and (sym.col + 1 == num.col_start or sym.col == num.col_end + 1) then
            table.insert(part_numbers, num.value)
        elseif
            (sym.row + 1 == num.row or sym.row == num.row + 1)
            and num.col_start <= sym.col + 1
            and sym.col <= num.col_end + 1
        then
            table.insert(part_numbers, num.value)
        end
    end

    return #part_numbers == 2 and part_numbers[1] * part_numbers[2] or 0
end

---@param input string[]
---@return AocResult
local function part1(input)
    local numbers, symbols = parse(input)
    local sum = 0
    for _, number in ipairs(numbers) do
        if is_part(number, symbols) then
            sum = sum + number.value
        end
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local numbers, symbols = parse(input)
    local sum = 0
    for _, symbol in ipairs(symbols) do
        sum = sum + gear_ratio(symbol, numbers)
    end
    return sum
end

return { part1 = part1, part2 = part2 }

local tablex = require("pl.tablex")

---@alias CamelHand {hand: string, bet: integer}

---@param input string[]
---@return CamelHand[]
local function parse(input)
    return tablex.imap(function(line)
        local hand, bet = line:match("(%S+) (%d+)")
        return { hand = hand, bet = tonumber(bet) }
    end, input)
end

local kinds = {
    ["5"] = 6,
    ["1,4"] = 5,
    ["2,3"] = 4,
    ["1,1,3"] = 3,
    ["1,2,2"] = 2,
    ["1,1,1,2"] = 1,
    ["1,1,1,1,1"] = 0,
    ["4"] = 6,
    ["1,3"] = 5,
    ["2,2"] = 4,
    ["1,1,2"] = 3,
    ["1,1,1,1"] = 1,
    ["3"] = 6,
    ["1,2"] = 5,
    ["1,1,1"] = 3,
    ["2"] = 6,
    ["1,1"] = 5,
    ["1"] = 6,
    [""] = 6,
}

---@param hand string
---@param with_joker boolean
---@return integer
local function eval_hand(hand, with_joker)
    local groups = {}
    for char in hand:gmatch(".") do
        if not with_joker or char ~= "J" then
            groups[char] = (groups[char] or 0) + 1
        end
    end
    local values = tablex.values(groups)
    table.sort(values)
    return assert(kinds[table.concat(values, ",")], "Invalid hand")
end

---@param hand string
---@param with_joker boolean
---@return integer[]
local function eval_cards_single(hand, with_joker)
    local function closure(c)
        local digit = tonumber(c)
        if digit then
            return digit
        end
        if not with_joker then
            return assert(("TJQKA"):find(c, 1, true)) + 9
        end
        local i = ("TQKA"):find(c, 1, true)
        return i and i + 9 or 1
    end
    local cards = {}
    for c in hand:gmatch(".") do
        table.insert(cards, closure(c))
    end
    return cards
end

---@param input string[]
---@param with_joker boolean
---@return integer
local function solve(input, with_joker)
    local hands = parse(input)
    table.sort(hands, function(a, b)
        local first, second = eval_hand(a.hand, with_joker), eval_hand(b.hand, with_joker)
        if first ~= second then
            return first < second
        end
        local first_cards = eval_cards_single(a.hand, with_joker)
        local second_cards = eval_cards_single(b.hand, with_joker)
        for i = 1, 5 do
            if first_cards[i] ~= second_cards[i] then
                return first_cards[i] < second_cards[i]
            end
        end
        return false
    end)

    local sum = 0
    for rank, hand in ipairs(hands) do
        sum = sum + rank * hand.bet
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part1(input)
    return solve(input, false)
end

---@param input string[]
---@return AocResult
local function part2(input)
    return solve(input, true)
end

return { part1 = part1, part2 = part2 }

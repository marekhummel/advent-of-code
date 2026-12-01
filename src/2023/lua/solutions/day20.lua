local tablex = require("pl.tablex")
local stringx = require("pl.stringx")
local lcm = require("lib.lua.maths").lcm
local Status = require("lib.lua.solution").Status

---@alias Pulse {from: string, to: string, high: boolean}
---@alias ModuleState {kind: string, state: boolean, memory: table<string, boolean>}
---@class PulseModule
---@field name string
---@field kind string
---@field targets string[]
---@field state boolean
---@field memory table<string, boolean>
local Module = {}
Module.__index = Module

---@param from string
---@param high boolean
---@return Pulse[]
function Module:receive_pulse(from, high)
    local output = high
    if self.kind == "%" then
        if high then
            return {}
        end
        self.state = not self.state
        output = self.state
    elseif self.kind == "&" then
        self.memory[from] = high
        output = false
        for _, value in pairs(self.memory) do
            if not value then
                output = true
                break
            end
        end
    end

    local responses = {}
    for _, target in ipairs(self.targets) do
        table.insert(responses, { from = self.name, to = target, high = output })
    end
    return responses
end

---@param input string[]
---@return table<string, PulseModule>
local function parse(input)
    local modules = {}
    for _, line in ipairs(input) do
        local source, targets = line:match("(.-) %-> (.*)")
        local kind = source:sub(1, 1)
        local typed = kind == "%" or kind == "&"
        local name = typed and source:sub(2) or source
        modules[name] = setmetatable({
            name = name,
            kind = kind,
            targets = stringx.split(targets, ", "),
            state = false,
            memory = {},
        }, Module)
    end

    for name, module in pairs(modules) do
        for _, target in ipairs(module.targets) do
            if modules[target] and modules[target].kind == "&" then
                modules[target].memory[name] = false
            end
        end
    end

    return modules
end

---@param modules table<string, PulseModule>
---@return Pulse[]
local function press_button(modules)
    local all_pulses = {}
    local pulses = { { from = "button", to = "broadcaster", high = false } }
    while #pulses > 0 do
        local new_pulses = {}
        for _, pulse in ipairs(pulses) do
            table.insert(all_pulses, pulse)
            local receiver = modules[pulse.to]
            if receiver then
                for _, response in ipairs(receiver:receive_pulse(pulse.from, pulse.high)) do
                    table.insert(new_pulses, response)
                end
            end
        end
        pulses = new_pulses
    end

    return all_pulses
end

---@param modules table<string, PulseModule>
---@return table<string, ModuleState>
local function compute_state(modules)
    return tablex.map(function(module)
        return { kind = module.kind, state = module.state, memory = tablex.copy(module.memory) }
    end, modules)
end

---@param input string[]
---@return AocResult
local function part1(input)
    local modules = parse(input)
    local states, pulse_counts = {}, {}
    for _ = 1, 1000 do
        local state = compute_state(modules)

        local repeated = false
        for _, previous in ipairs(states) do
            if tablex.deepcompare(previous, state) then
                repeated = true
                break
            end
        end
        if repeated then
            break
        end

        table.insert(states, state)
        local lows, highs = 0, 0
        for _, pulse in ipairs(press_button(modules)) do
            if pulse.high then
                highs = highs + 1
            else
                lows = lows + 1
            end
        end
        table.insert(pulse_counts, { lows = lows, highs = highs })
    end

    local lows, highs = 0, 0
    for i = 1, 1000 do
        local counts = pulse_counts[(i - 1) % #pulse_counts + 1]
        lows, highs = lows + counts.lows, highs + counts.highs
    end
    return lows * highs
end

---@param input string[]
---@param sample boolean
---@return AocResult
local function part2(input, sample)
    if sample then
        return Status.NoSample
    end
    local modules = parse(input)
    -- Locate the final conjunction ("cs" in the Rust input)
    local final
    for name, module in pairs(modules) do
        if tablex.find(module.targets, "rx") then
            assert(not final, "Expected a single input to rx")
            final = name
        end
    end
    assert(final and modules[final].kind == "&", "Expected a conjunction before rx")

    local inputs = modules[final].memory
    local first_high, presses = {}, 0
    while tablex.size(first_high) < tablex.size(inputs) do
        presses = presses + 1
        for _, pulse in ipairs(press_button(modules)) do
            if
                pulse.high
                and pulse.to == final
                and inputs[pulse.from] ~= nil
                and not first_high[pulse.from]
            then
                first_high[pulse.from] = presses
            end
        end
    end

    local result = 1
    for _, period in pairs(first_high) do
        result = lcm(result, period)
    end
    return result
end

return { part1 = part1, part2 = part2 }

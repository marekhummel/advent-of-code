local stringx = require("pl.stringx")
local tablex = require("pl.tablex")
local sections = require("lib.lua.input").sections

---@alias RulePredicate {field: string, operator: string, threshold: integer}
---@alias Rule {predicate: RulePredicate?, action: string}
---@alias Workflows table<string, Rule[]>
---@alias Part {x: integer, m: integer, a: integer, s: integer}
---@alias WorkflowRange {from: integer, to: integer}
---@alias PartRanges table<string, WorkflowRange>
---@class RuleExec
---@field predicate? fun(part: Part): boolean
---@field action string

---@param input string[]
---@return Part[], Workflows
local function parse(input)
    local groups = sections(input)
    local workflows, parts = {}, {}

    for _, line in ipairs(groups[1]) do
        local name, body = line:match("(%a+){(.*)}")
        local rules = {}
        for _, text in ipairs(stringx.split(body, ",")) do
            local field, operator, threshold, action = text:match("(%a)([<>])(%d+):(%a+)")
            local predicate
            if field then
                predicate = { field = field, operator = operator, threshold = tonumber(threshold) }
            end
            table.insert(rules, { predicate = predicate, action = action or text })
        end
        workflows[name] = rules
    end

    for _, line in ipairs(groups[2]) do
        local part = {}
        for field, value in line:gmatch("(%a)=(%d+)") do
            part[field] = tonumber(value)
        end
        table.insert(parts, part)
    end

    return parts, workflows
end

---@param rule Rule
---@return RuleExec
local function rule_to_executable(rule)
    local pred = rule.predicate
    if not pred then
        return { action = rule.action }
    end

    return {
        action = rule.action,
        predicate = function(part)
            if pred.operator == "<" then
                return part[pred.field] < pred.threshold
            elseif pred.operator == ">" then
                return part[pred.field] > pred.threshold
            end
            assert(false, "Unexpected workflow operator")
        end,
    }
end

---@param part Part
---@param workflows table<string, RuleExec[]>
---@return boolean
local function check_part(part, workflows)
    local workflow = workflows["in"]
    while true do
        local action
        for _, rule in ipairs(workflow) do
            if not rule.predicate or rule.predicate(part) then
                action = rule.action
                break
            end
        end

        assert(action, "No matching workflow rule")
        if action == "A" then
            return true
        elseif action == "R" then
            return false
        end
        workflow = workflows[action]
    end
end

---@param part PartRanges
---@param field string
---@param from integer
---@param to integer
---@return PartRanges?
local function update_part(part, field, from, to)
    from, to = math.max(from, part[field].from), math.min(to, part[field].to)
    if from > to then
        return nil
    end

    local new_part = tablex.copy(part)
    new_part[field] = { from = from, to = to }
    return new_part
end

---@param input string[]
---@return AocResult
local function part1(input)
    local parts, workflows = parse(input)
    local exec_workflows = tablex.map(function(rules)
        return tablex.imap(rule_to_executable, rules)
    end, workflows)

    local sum = 0
    for _, part in ipairs(parts) do
        if check_part(part, exec_workflows) then
            sum = sum + part.x + part.m + part.a + part.s
        end
    end
    return sum
end

---@param input string[]
---@return AocResult
local function part2(input)
    local _, workflows = parse(input)
    local initial_part = {
        x = { from = 1, to = 4000 },
        m = { from = 1, to = 4000 },
        a = { from = 1, to = 4000 },
        s = { from = 1, to = 4000 },
    }

    local completed_ranges = {}
    local ranged_parts = { { part = initial_part, workflow = "in", rule_index = 1 } }
    while #ranged_parts > 0 do
        local state = table.remove(ranged_parts)
        local part, workflow_name, rule_index = state.part, state.workflow, state.rule_index

        if workflow_name == "A" then
            table.insert(completed_ranges, part)
        elseif workflow_name ~= "R" then
            local workflow = workflows[workflow_name]
            local rule = workflow[rule_index]
            local pred = rule.predicate
            if not pred then
                table.insert(ranged_parts, { part = part, workflow = rule.action, rule_index = 1 })
            else
                local curr = part[pred.field]
                if pred.operator == "<" then
                    local new = update_part(part, pred.field, curr.from, pred.threshold - 1)
                    if new then
                        table.insert(
                            ranged_parts,
                            { part = new, workflow = rule.action, rule_index = 1 }
                        )
                    end
                    new = update_part(part, pred.field, pred.threshold, curr.to)
                    if new then
                        table.insert(ranged_parts, {
                            part = new,
                            workflow = workflow_name,
                            rule_index = rule_index + 1,
                        })
                    end
                elseif pred.operator == ">" then
                    local new = update_part(part, pred.field, pred.threshold + 1, curr.to)
                    if new then
                        table.insert(
                            ranged_parts,
                            { part = new, workflow = rule.action, rule_index = 1 }
                        )
                    end
                    new = update_part(part, pred.field, curr.from, pred.threshold)
                    if new then
                        table.insert(ranged_parts, {
                            part = new,
                            workflow = workflow_name,
                            rule_index = rule_index + 1,
                        })
                    end
                else
                    error("Unexpected workflow operator")
                end
            end
        end
    end

    local sum = 0
    for _, r in ipairs(completed_ranges) do
        local product = 1
        for _, range in pairs(r) do
            product = product * (range.to - range.from + 1)
        end
        sum = sum + product
    end
    return sum
end

return { part1 = part1, part2 = part2 }

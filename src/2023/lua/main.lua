package.path = "src/?.lua;" .. package.path

local runner = require("lib.lua.runner")
local Solution = require("lib.lua.solution")
local day01 = require("2023.lua.solutions.day01")
local day02 = require("2023.lua.solutions.day02")
local day03 = require("2023.lua.solutions.day03")
local day04 = require("2023.lua.solutions.day04")
local day05 = require("2023.lua.solutions.day05")
local day06 = require("2023.lua.solutions.day06")
local day07 = require("2023.lua.solutions.day07")
local day08 = require("2023.lua.solutions.day08")
local day09 = require("2023.lua.solutions.day09")
local day10 = require("2023.lua.solutions.day10")
local day11 = require("2023.lua.solutions.day11")
local day12 = require("2023.lua.solutions.day12")
local day13 = require("2023.lua.solutions.day13")
local day14 = require("2023.lua.solutions.day14")
local day15 = require("2023.lua.solutions.day15")
local day16 = require("2023.lua.solutions.day16")
local day17 = require("2023.lua.solutions.day17")
local day18 = require("2023.lua.solutions.day18")
local day19 = require("2023.lua.solutions.day19")
local day20 = require("2023.lua.solutions.day20")
local day21 = require("2023.lua.solutions.day21")
local day22 = require("2023.lua.solutions.day22")
local day23 = require("2023.lua.solutions.day23")
local day24 = require("2023.lua.solutions.day24")
local day25 = require("2023.lua.solutions.day25")
-- aoc:imports

runner.run(2023, {
    [1] = Solution.from(day01),
    [2] = Solution.from(day02),
    [3] = Solution.from(day03),
    [4] = Solution.from(day04),
    [5] = Solution.from(day05),
    [6] = Solution.from(day06),
    [7] = Solution.from(day07),
    [8] = Solution.from(day08),
    [9] = Solution.from(day09),
    [10] = Solution.from(day10),
    [11] = Solution.from(day11),
    [12] = Solution.from(day12),
    [13] = Solution.from(day13),
    [14] = Solution.from(day14),
    [15] = Solution.from(day15),
    [16] = Solution.from(day16),
    [17] = Solution.from(day17),
    [18] = Solution.from(day18),
    [19] = Solution.from(day19),
    [20] = Solution.from(day20),
    [21] = Solution.from(day21),
    [22] = Solution.from(day22),
    [23] = Solution.from(day23),
    [24] = Solution.from(day24),
    [25] = Solution.from(day25),
    -- aoc:solutions
}, arg)

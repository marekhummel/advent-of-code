#include "runner.hpp"
#include "solutions/day01.hpp" // IWYU pragma: keep
#include "solutions/day02.hpp" // IWYU pragma: keep
#include "solutions/day03.hpp" // IWYU pragma: keep
#include "solutions/day04.hpp" // IWYU pragma: keep
#include "solutions/day05.hpp" // IWYU pragma: keep
#include "solutions/day06.hpp" // IWYU pragma: keep
#include "solutions/day07.hpp" // IWYU pragma: keep
#include "solutions/day08.hpp" // IWYU pragma: keep
#include "solutions/day09.hpp" // IWYU pragma: keep
// aoc:imports

int main(int argc, char *argv[]) {
    return aoc::run(argc, argv, 2026,
                    {
                        {1, AOC_SOLUTION(day01)},
                        {2, AOC_SOLUTION(day02)},
                        {3, AOC_SOLUTION(day03)},
                        {4, AOC_SOLUTION(day04)},
                        {5, AOC_SOLUTION(day05)},
                        {6, AOC_SOLUTION(day06)},
                        {7, AOC_SOLUTION(day07)},
                        {8, AOC_SOLUTION(day08)},
                        {9, AOC_SOLUTION(day09)},
                        // aoc:solutions
                    });
}

#include "runner.hpp"
#include "solutions/day01.hpp" // IWYU pragma: keep
#include "solutions/day02.hpp" // IWYU pragma: keep
// aoc:imports

int main(int argc, char *argv[]) {
    return aoc::run(argc, argv, 2026,
                    {
                        {1, AOC_SOLUTION(day01)},
                        {2, AOC_SOLUTION(day02)},
                        // aoc:solutions
                    });
}

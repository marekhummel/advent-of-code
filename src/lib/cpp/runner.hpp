#pragma once

#include <cstdint>
#include <iosfwd>
#include <ranges>
#include <string>
#include <unordered_map>
#include <variant>
#include <vector>

namespace aoc {

using Input = std::vector<std::string>;

inline std::string single(const Input &input) {
    return input | std::views::join | std::ranges::to<std::string>();
}

inline std::vector<std::vector<char>> grid(const Input &input) {
    return input | std::ranges::to<std::vector<std::vector<char>>>();
}

enum class Status {
    NoSample,
    NoPartTwo,
    // An implemented solution deliberately declines this particular case
    Unsolved
};
using Signed = std::intmax_t;
using Unsigned = std::uintmax_t;
using Result = std::variant<Signed, Unsigned, std::string, Status>;
using Part = Result (*)(const Input &, bool);

struct Solution {
    Part part1;
    Part part2;

    Solution(Part first, Part second) : part1(first), part2(second) {}
};

std::ostream &operator<<(std::ostream &output, Status status);

// Run DAY PART MODE (real|sample). Missing registrations fail; errors go to stderr.
int run(int argc, char *argv[], int year, const std::unordered_map<int, Solution> &solutions);

} // namespace aoc

#define AOC_SOLUTION(day)                                                                          \
    ::aoc::Solution { day::part1, day::part2 }

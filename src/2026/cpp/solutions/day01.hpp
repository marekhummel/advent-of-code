#pragma once

#include "runner.hpp"

#include <algorithm>
#include <cstddef>
#include <functional>
#include <ranges>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

namespace day01 {

inline int solve(const aoc::Input &input, auto compare) {
    std::unordered_map<unsigned int, std::size_t> counts;
    for (const auto &line : input) {
        ++counts[std::stoi(line)];
    }

    using Entry = std::pair<unsigned int, std::size_t>;
    std::vector<Entry> containers(counts.begin(), counts.end());
    std::ranges::sort(containers, compare, &Entry::second);

    auto values = containers | std::views::take(3) | std::views::keys;
    return std::ranges::fold_left(values, 1, std::multiplies{});
}

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    return solve(input, std::ranges::greater{});
}

inline aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    return solve(input, std::ranges::less{});
}

} // namespace day01

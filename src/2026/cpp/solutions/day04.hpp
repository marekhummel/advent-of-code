#pragma once

#include "runner.hpp"
#include <algorithm>
#include <cstddef>
#include <functional>
#include <ranges>
// #include <set>
#include <utility>

namespace day04 {

inline std::size_t shortest_sequence(const std::string &barcode) {
    // Check increasingly longer patterns
    for (std::size_t pattern_len = 1; pattern_len <= barcode.size(); ++pattern_len) {
        // Validate if pattern is possible
        bool is_valid = true;
        for (std::size_t i = 0; i < pattern_len && is_valid; ++i) {
            // Check if all characters in barcode from pattern is the same (or ?)
            char instruction = '?';
            for (std::size_t j = i; j < barcode.size(); j += pattern_len) {
                if (barcode[j] == '?')
                    continue;

                if (instruction != '?' && barcode[j] != instruction) {
                    is_valid = false;
                    break;
                }

                instruction = barcode[j];
            }

            // Alternatively, with functional style
            // auto instructions = barcode | std::views::drop(i) | std::views::stride(pattern_len) |
            //                     std::views::filter([](char c) { return c != '?'; }) |
            //                     std::ranges::to<std::set<char>>();
            // is_valid &= instructions.size() <= 1;
        }

        // Pattern of this length works
        if (is_valid) {
            return pattern_len;
        }
    }

    // The last iteration means the pattern is the entire barcode, which is always valid
    std::unreachable();
}

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    auto lengths = input | std::views::transform(shortest_sequence);
    return std::ranges::fold_left(lengths, std::size_t{0}, std::plus{});
}

inline aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    return shortest_sequence(aoc::single(input));
}

} // namespace day04

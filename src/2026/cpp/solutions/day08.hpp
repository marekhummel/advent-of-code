#pragma once

#include "util.hpp"

namespace day08 {

inline std::tuple<std::string, size_t, size_t> parse(const aoc::Input &input) {
    const auto value = [](const std::string &line) { return line.substr(line.find(": ") + 2); };
    return {value(input.at(0)), std::stoul(value(input.at(1))), std::stoul(value(input.at(2)))};
}

/* Idea: Just consider the string after the seed. New section starts at the triangular
numbers, as we start with appending 1 char, then 2 chars etc. Convert requested index to the kth
triangular number t_k. In that section, the string is reversed, so its the <offset>th char of the
original section. Per construction, that reversed string comes from the kth position.
*/
inline char letter(const std::string &seed, size_t index) {
    while (index >= seed.length()) {
        const auto index_normalized = index - seed.length();
        const auto k = static_cast<size_t>((std::sqrt(1 + 8 * index_normalized) - 1) / 2);
        const auto tk = k * (k + 1) / 2;
        const auto offset = tk + k - index_normalized;

        index = k + offset;
    }

    return seed.at(index);
}

inline std::string password(const std::string &seed, const size_t start, const size_t length) {
    return std::views::iota(start - 1, start - 1 + length) |
           std::views::transform([&seed](size_t index) { return letter(seed, index); }) |
           std::ranges::to<std::string>();
}

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    const auto [seed, start, length] = parse(input);
    return password(seed, start, length);
}

inline aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    const auto [seed, start, length] = parse(input);
    return password(seed, 100'000'000'000'000UL + start, length);
}

} // namespace day08

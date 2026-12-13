#pragma once

#include "cartesian.hpp"
#include "runner.hpp"

#include <ranges>
#include <string>
#include <vector>

namespace aoc {

inline std::string single(const Input &input) {
    return input | std::views::join | std::ranges::to<std::string>();
}

// Nonempty blocks separated by empty lines, excluding the separators
inline std::vector<Input> blocks(const Input &input) {
    return input
           | std::views::split(std::string{})
           | std::views::filter([](auto block) { return !std::ranges::empty(block); })
           | std::ranges::to<std::vector<Input>>();
}

// Read each input character into a grid cell
inline Grid<char> grid(const Input &input) {
    return Grid<char>{input | std::ranges::to<std::vector<std::vector<char>>>()};
}

} // namespace aoc

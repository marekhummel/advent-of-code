#pragma once

#include "runner.hpp"

// IWYU pragma: begin_exports
#include <algorithm>
#include <array>
#include <cstddef>
#include <functional>
#include <ranges>
#include <set>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>
// IWYU pragma: end_exports

namespace aoc {

inline std::string single(const Input &input) {
    return input | std::views::join | std::ranges::to<std::string>();
}

inline std::vector<std::vector<char>> grid(const Input &input) {
    return input | std::ranges::to<std::vector<std::vector<char>>>();
}

} // namespace aoc

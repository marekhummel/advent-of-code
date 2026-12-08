#pragma once

#include "runner.hpp"

// IWYU pragma: begin_exports
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <format>
#include <functional>
#include <queue>
#include <ranges>
#include <regex>
#include <set>
#include <sstream>
#include <string>
#include <string_view>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>
// IWYU pragma: end_exports

namespace aoc {

inline std::string single(const Input &input) {
    return input | std::views::join | std::ranges::to<std::string>();
}

// Zero-based coordinates: i is the column, j is the row
struct Index {
    std::size_t i, j;

    bool operator==(const Index &) const = default;
};

template <typename T> struct Grid {
    std::vector<std::vector<T>> rows;

    // Create a grid filled with value, defaulting to T{} in every cell
    static Grid empty(std::size_t width, std::size_t height, const T &value = T{}) {
        return Grid{std::vector<std::vector<T>>(height, std::vector<T>(width, value))};
    }

    std::size_t width() const { return rows.empty() ? 0 : rows.front().size(); }
    std::size_t height() const { return rows.size(); }

    // Access a cell, throwing std::out_of_range for an invalid index
    typename std::vector<T>::reference get(Index index) { return rows.at(index.j).at(index.i); }
    typename std::vector<T>::const_reference get(Index index) const {
        return rows.at(index.j).at(index.i);
    }

    typename std::vector<T>::reference operator[](Index index) { return get(index); }

    typename std::vector<T>::const_reference operator[](Index index) const { return get(index); }

    void set(Index index, T value) { get(index) = std::move(value); }
};

// Read each input character into a grid cell
inline Grid<char> grid(const Input &input) {
    return Grid<char>{input | std::ranges::to<std::vector<std::vector<char>>>()};
}

} // namespace aoc

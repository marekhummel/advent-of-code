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
    size_t i, j;

    bool operator==(const Index &) const = default;
};

class Direction {
    enum class Value { North, East, South, West };
    Value value;

    constexpr explicit Direction(Value value) : value(value) {}

    constexpr Direction turn(unsigned steps) const {
        return Direction{static_cast<Value>((static_cast<unsigned>(value) + steps) % 4)};
    }

  public:
    static const Direction North, East, South, West;

    constexpr Direction left() const { return turn(3); }
    constexpr Direction right() const { return turn(1); }
    constexpr Direction inverse() const { return turn(2); }

    bool operator==(const Direction &) const = default;

    // North decreases j; check Grid::contains before accessing the resulting index
    friend Index operator+(Index index, Direction direction) {
        switch (direction.value) {
        case Value::North:
            return {index.i, index.j - 1};
        case Value::East:
            return {index.i + 1, index.j};
        case Value::South:
            return {index.i, index.j + 1};
        case Value::West:
            return {index.i - 1, index.j};
        }
        std::unreachable();
    }
};

inline constexpr Direction Direction::North{Value::North};
inline constexpr Direction Direction::East{Value::East};
inline constexpr Direction Direction::South{Value::South};
inline constexpr Direction Direction::West{Value::West};

inline constexpr std::array compass{
    Direction::North,
    Direction::East,
    Direction::South,
    Direction::West,
};

template <typename T> struct Grid {
    std::vector<std::vector<T>> rows;

    // Create a grid filled with value, defaulting to T{} in every cell
    static Grid empty(std::size_t width, std::size_t height, const T &value = T{}) {
        return Grid{std::vector<std::vector<T>>(height, std::vector<T>(width, value))};
    }

    std::size_t width() const { return rows.empty() ? 0 : rows.front().size(); }
    std::size_t height() const { return rows.size(); }

    bool contains(Index index) const {
        return index.j < rows.size() && index.i < rows[index.j].size();
    }

    // Visit rows (j) first, then columns (i), preserving access to each cell
    auto enumerate(this auto &self) {
        using std::views::enumerate;
        using std::views::join;
        using std::views::transform;

        const auto enumerate_row = [](auto indexed_row) {
            const auto [j, row] = indexed_row;
            const auto enumerate_cell = [j](auto indexed_cell) {
                auto [i, cell] = indexed_cell;
                const Index index{static_cast<size_t>(i), static_cast<size_t>(j)};
                return std::pair<Index, decltype(cell)>{index, cell};
            };
            return row | enumerate | transform(enumerate_cell);
        };

        return self.rows | enumerate | transform(enumerate_row) | join;
    }

    // Access a cell, throwing std::out_of_range for an invalid index
    typename std::vector<T>::reference operator[](Index index) {
        return rows.at(index.j).at(index.i);
    }

    typename std::vector<T>::const_reference operator[](Index index) const {
        return rows.at(index.j).at(index.i);
    }

    // The returned reference is valid while the selected cell or fallback remains alive
    typename std::vector<T>::const_reference get(Index index, const T &fallback) const {
        return contains(index) ? (*this)[index] : fallback;
    }
};

// Read each input character into a grid cell
inline Grid<char> grid(const Input &input) {
    return Grid<char>{input | std::ranges::to<std::vector<std::vector<char>>>()};
}

} // namespace aoc

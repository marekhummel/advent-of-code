#pragma once

#include <algorithm>
#include <array>
#include <cstddef>
#include <optional>
#include <ranges>
#include <stdint.h>
#include <utility>
#include <vector>

namespace aoc {

// Zero-based coordinates: i is the column, j is the row
struct Index {
    size_t i, j;

    bool operator==(const Index &) const = default;
    auto operator<=>(const Index &) const = default;

    // Lazy north, east, south and west neighbours; check grid bounds before access
    auto neighbours() const;
};

class Direction {
    enum class Value { North, East, South, West };
    Value value;

    constexpr explicit Direction(Value value) : value(value) {}

    constexpr Direction turn(uint32_t steps) const {
        return Direction{static_cast<Value>((static_cast<uint32_t>(value) + steps) % 4)};
    }

  public:
    static const Direction North, East, South, West;

    constexpr size_t index() const { return static_cast<size_t>(value); }

    constexpr Direction left() const { return turn(3); }
    constexpr Direction right() const { return turn(1); }
    constexpr Direction inverse() const { return turn(2); }

    bool operator==(const Direction &) const = default;
    auto operator<=>(const Direction &) const = default;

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

inline auto Index::neighbours() const {
    return compass
           | std::views::transform([index = *this](auto direction) { return index + direction; });
}

template <typename T> struct Grid {
    std::vector<std::vector<T>> rows;

    // Create a grid filled with value, defaulting to T{} in every cell
    static Grid empty(size_t width, size_t height, const T &value = T{}) {
        return Grid{std::vector<std::vector<T>>(height, std::vector<T>(width, value))};
    }

    size_t width() const { return rows.empty() ? 0 : rows.front().size(); }
    size_t height() const { return rows.size(); }

    // Row-major position in a flattened rectangular grid
    size_t index_1d(Index index) const { return index.j * width() + index.i; }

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

// Inclusive integer interval; low > high represents an empty range
struct Range {
    int64_t low = 0, high = -1;

    bool operator==(const Range &) const = default;

    bool empty() const { return low > high; }
    int64_t length() const { return empty() ? 0 : high - low + 1; }
    bool contains(int64_t value) const { return low <= value && value <= high; }

    // Sharing an endpoint counts as overlap; adjacency does not
    bool overlaps(Range other) const {
        return !empty() && !other.empty() && low <= other.high && other.low <= high;
    }

    Range intersection(Range other) const {
        return {std::max(low, other.low), std::min(high, other.high)};
    }

    // Merge overlapping or adjacent ranges without filling gaps
    std::optional<Range> merge(Range other) const {
        if (empty())
            return other;
        if (other.empty())
            return *this;
        if ((high < other.low && high + 1 < other.low)
            || (other.high < low && other.high + 1 < low))
            return std::nullopt;
        return Range{std::min(low, other.low), std::max(high, other.high)};
    }
};

} // namespace aoc

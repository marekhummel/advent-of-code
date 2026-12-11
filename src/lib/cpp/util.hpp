#pragma once

#include "runner.hpp"

// IWYU pragma: begin_exports
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <format>
#include <functional>
#include <map>
#include <optional>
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

// Nonempty blocks separated by empty lines, excluding the separators
inline std::vector<Input> blocks(const Input &input) {
    return input
           | std::views::split(std::string{})
           | std::views::filter([](auto block) { return !std::ranges::empty(block); })
           | std::ranges::to<std::vector<Input>>();
}

// Zero-based coordinates: i is the column, j is the row
struct Index {
    size_t i, j;

    bool operator==(const Index &) const = default;
    auto operator<=>(const Index &) const = default;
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

    constexpr std::size_t index() const { return static_cast<std::size_t>(value); }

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

    // Row-major position in a flattened rectangular grid
    std::size_t index_1d(Index index) const { return index.j * width() + index.i; }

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

// Distances from one or more starts through unit-cost moves, optionally depth-limited
template <typename State, typename Neighbours>
std::map<State, unsigned long> bfs(const std::vector<State> &starts, Neighbours neighbours,
                                   std::optional<unsigned long> max_steps = std::nullopt) {

    // Collect all visited states in map and mark start states as 0 steps
    std::map<State, unsigned long> distance;
    std::queue<State> open;
    for (const auto &start : starts)
        if (distance.emplace(start, 0).second)
            open.push(start);

    // Explore all reachable states, stopping at max_steps
    while (!open.empty()) {
        const auto current = std::move(open.front());
        open.pop();

        const auto steps = distance.at(current);
        if (max_steps && steps == *max_steps)
            continue;

        for (auto next : neighbours(current))
            if (distance.emplace(next, steps + 1).second)
                open.push(std::move(next));
    }

    // Return map of reached states and their distance from nearest start
    return distance;
}

// Path finding with heuristic, returns distance to goal or std::nullopt if unreachable.
// The heuristic must be admissible (never overestimate the true distance.
template <typename State, typename Neighbours, typename Goal, typename Heuristic>
std::optional<unsigned long> astar(const State &start, Neighbours neighbours, Goal is_goal,
                                   Heuristic heuristic) {

    // Frontier of exploration requires state and scores
    struct Entry {
        State state;
        unsigned long g_score; // Actual steps from the start to this state
        unsigned long f_score; // Estimated total steps: g_score + heuristic(state)
    };
    const auto comparator = [](const Entry &a, const Entry &b) {
        return a.f_score > b.f_score || (a.f_score == b.f_score && a.g_score < b.g_score);
    };
    std::priority_queue<Entry, std::vector<Entry>, decltype(comparator)> open(comparator);
    open.push({start, 0, heuristic(start)});

    // Keep track of min steps to each visited state, to avoid revists
    std::map<State, unsigned long> g_score_map{{start, 0}};

    while (!open.empty()) {
        // Check next with best heuristic estimate (best f_score)
        const auto current = open.top();
        open.pop();

        // Same state has different entry with better g_score, skip this one
        if (current.g_score != g_score_map.at(current.state))
            continue;

        // Sentinel
        if (is_goal(current.state))
            return current.g_score;

        // Check neighbours
        for (auto next : neighbours(current.state)) {
            const auto g_score = current.g_score + 1;
            // If we've already found a better path to this neighbour, skip it
            auto [entry, inserted] = g_score_map.try_emplace(next, g_score);
            if (!inserted && entry->second <= g_score)
                continue;

            // Better route found, try those next
            entry->second = g_score;
            const auto f_score = g_score + heuristic(next);
            open.push({std::move(next), g_score, f_score});
        }
    }

    // Goal not found, no more states to explore
    return std::nullopt;
}

// Inclusive integer interval; low > high represents an empty range
struct Range {
    long long low = 0, high = -1;

    bool operator==(const Range &) const = default;

    bool empty() const { return low > high; }
    long long length() const { return empty() ? 0 : high - low + 1; }
    bool contains(long long value) const { return low <= value && value <= high; }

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

#pragma once

#include "util.hpp"
#include <stdexcept>

namespace day09 {

struct Trace {
    std::vector<aoc::Direction> openings;
    unsigned long time;

    bool compatible_with(const Trace &neighbour, aoc::Direction direction) const {
        return std::ranges::contains(openings, direction)
               == std::ranges::contains(neighbour.openings, direction.inverse());
    }
};

inline const std::unordered_map<char, Trace> traces{
    {'|', {{aoc::Direction::North, aoc::Direction::South}, 2}},
    {'-', {{aoc::Direction::East, aoc::Direction::West}, 3}},
    {'F', {{aoc::Direction::East, aoc::Direction::South}, 5}},
    {'7', {{aoc::Direction::South, aoc::Direction::West}, 7}},
    {'L', {{aoc::Direction::North, aoc::Direction::East}, 11}},
    {'J', {{aoc::Direction::North, aoc::Direction::West}, 13}},
    {'.', {{}, 0}},
    {'#', {{}, 0}},
};

inline std::vector<char> trace_candidates(const aoc::Grid<char> &mainboard, aoc::Index index) {
    const auto fits = [&](char trace) {
        for (const auto direction : aoc::compass) {
            const auto neighbour = mainboard.get(index + direction, '#');
            if (neighbour == '.')
                continue;

            if (!traces.at(trace).compatible_with(traces.at(neighbour), direction))
                return false;
        }

        return true;
    };

    return std::string_view("|-F7LJ") | std::views::filter(fits)
           | std::ranges::to<std::vector<char>>();
}

inline bool deduced_repair(aoc::Grid<char> &mainboard) {
    bool changed = true;
    while (changed) {
        changed = false;
        for (auto [index, trace] : mainboard.enumerate()) {
            if (trace != '.')
                continue;

            const auto candidates = trace_candidates(mainboard, index);
            if (candidates.empty())
                return false; // Board is impossible

            if (candidates.size() == 1) {
                trace = candidates.front();
                changed = true;
            }
        }
    }

    return true;
}

// Open paths may still join; a closed loop must already contain every non-obstructed cell
inline bool no_closed_loop(const aoc::Grid<char> &mainboard) {
    const auto total_traces = std::ranges::count_if(mainboard.rows | std::views::join,
                                                    [](char trace) { return trace != '#'; });

    // Check all possible segments or loops on the mainboard
    auto visited = aoc::Grid<bool>::empty(mainboard.width(), mainboard.height());
    for (const auto [start, cell] : mainboard.enumerate()) {
        if (cell == '#' || cell == '.' || visited[start])
            continue;

        visited[start] = true;

        // Found a new unchecked trace, walk the segment, find out if its closed and how long it is
        size_t connected = 1;
        bool closed = false;
        // Walk both ways from the start cause we are likely not at an end of the segment
        for (auto direction : traces.at(cell).openings) {
            auto index = start + direction;
            while (mainboard[index] != '.') {
                if (index == start) {
                    closed = true;
                    break;
                }

                visited[index] = true;
                ++connected;
                const auto &openings = traces.at(mainboard[index]).openings;
                const auto incoming = direction.inverse();
                direction = openings.front() == incoming ? openings.back() : openings.front();
                index = index + direction;
            }

            // Loop is closed, no need to check the other direction
            if (closed)
                break;
        }

        // If loop is closed, it has to match the full length of the mainboard
        if (closed && connected != static_cast<size_t>(total_traces))
            return false;
    }

    return true;
}

inline bool full_repair(aoc::Grid<char> &mainboard) {
    if (!deduced_repair(mainboard) || !no_closed_loop(mainboard)) {
        return false;
    }

    // Repair the first broken trace found
    for (const auto [index, trace] : mainboard.enumerate()) {
        if (trace != '.')
            continue;

        for (const auto candidate : trace_candidates(mainboard, index)) {
            auto repaired = mainboard;
            repaired[index] = candidate;
            if (full_repair(repaired)) {
                mainboard = std::move(repaired);
                return true;
            }
        }
        return false;
    }

    // No broken traces remain, and the connections form one loop
    return true;
}

inline unsigned long build_time(const aoc::Grid<char> &mainboard) {
    auto total = 0UL;
    for (const auto [index, trace] : mainboard.enumerate()) {
        const auto trace_time = traces.at(trace).time;
        total += trace_time * (1 + index.j + index.i * 1000);
    }
    return total;
}

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    auto mainboard = aoc::grid(input);
    if (!deduced_repair(mainboard)) {
        throw std::runtime_error("Board has no valid repair");
    }
    return build_time(mainboard);
}

inline aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    auto mainboard = aoc::grid(input);
    if (!full_repair(mainboard)) {
        throw std::runtime_error("Board has no single-loop repair");
    }
    return build_time(mainboard);
}

} // namespace day09

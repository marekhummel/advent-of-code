#pragma once

#include "runner.hpp"
#include <array>
#include <cstddef>
#include <string_view>

namespace day02 {

inline constexpr std::string_view waypoints = "roygbv";

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    const auto program = aoc::single(input);

    std::size_t position = 0;
    std::size_t distance = 0;
    for (char dest : program) {
        const auto next = waypoints.find(dest);
        const auto steps = (waypoints.size() + next - position) % waypoints.size();
        distance += steps == 0 ? waypoints.size() : steps;
        position = next;
    }

    return distance;
}

inline aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    const auto program = aoc::single(input);
    std::array<std::size_t, waypoints.size()> available{};
    for (char dest : program) {
        ++available[waypoints.find(dest)];
    }

    std::size_t position = 0;
    std::size_t distance = 0;
    for (std::size_t i = 0; i < program.size(); i++) {
        for (auto steps = waypoints.size(); steps > 0; steps--) {
            const auto next = (position + steps) % waypoints.size();
            if (available[next] == 0)
                continue;

            distance += steps;
            --available[next];
            position = next;
            break;
        }
    }

    return distance;
}

} // namespace day02

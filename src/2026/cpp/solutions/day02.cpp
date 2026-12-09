#include "../solutions.hpp"
#include "util.hpp"

namespace day02 {

constexpr std::string_view waypoints = "roygbv";

aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    const auto program = aoc::single(input);

    size_t position = 0;
    size_t distance = 0;
    for (char dest : program) {
        const auto next = waypoints.find(dest);
        const auto steps = (waypoints.size() + next - position) % waypoints.size();
        distance += steps == 0 ? waypoints.size() : steps;
        position = next;
    }

    return distance;
}

aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    const auto program = aoc::single(input);
    std::array<size_t, waypoints.size()> available{};
    for (char dest : program) {
        ++available[waypoints.find(dest)];
    }

    size_t position = 0;
    size_t distance = 0;
    for (size_t i = 0; i < program.size(); i++) {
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

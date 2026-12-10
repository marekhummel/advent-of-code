#include "../solutions.hpp"
#include "util.hpp"

namespace day10 {

std::vector<aoc::Grid<char>> parse(const aoc::Input &input) {
    return aoc::blocks(input)
           | std::views::transform(aoc::grid)
           | std::ranges::to<std::vector<aoc::Grid<char>>>();
}

// Find all cells in the region that contain the target character (for robots and shelters)
std::vector<aoc::Index> find(const aoc::Grid<char> &region, char target) {
    return region.enumerate()
           | std::views::filter([target](auto cell) { return cell.second == target; })
           | std::views::keys
           | std::ranges::to<std::vector<aoc::Index>>();
}

std::map<aoc::Index, unsigned long> shelter_distances(const aoc::Grid<char> &region) {
    // Define robot movement, which is blocked by walls
    const auto neighbours = [&region](aoc::Index current) {
        return aoc::compass
               | std::views::transform([current](auto direction) { return current + direction; })
               | std::views::filter([&region](aoc::Index index) { return region[index] != '#'; });
    };

    // BFS from all shelters to find the shortest distance to each cell
    auto shelters = find(region, 'S');
    return aoc::bfs(shelters, neighbours);
}

unsigned long shelter_unicast(const aoc::Grid<char> &region) {
    // Shelter distances are enough, so just find the robots and sum their distances
    const auto distances = shelter_distances(region);

    auto sum = 0UL;
    for (const auto robot : find(region, '@'))
        sum += distances.at(robot);
    return sum;
}

unsigned long shelter_multicast(const aoc::Grid<char> &region) {
    using State = std::vector<aoc::Index>;

    // Define neighbour function, is_goal definition, and heuristic for A* search
    const auto neighbours = [&](const State &current) {
        std::array<State, 4> next;
        for (const auto direction : aoc::compass) {
            auto &state = next[direction.index()];
            state = current;
            for (auto &robot : state) {
                const auto neighbour = robot + direction;
                if (region.contains(neighbour) && region[neighbour] != '#')
                    robot = neighbour;
            }
        }
        return next;
    };

    // Final state is the one where all robots are in a shelter
    const auto is_goal = [&](const State &state) {
        return std::ranges::all_of(state, [&](auto robot) { return region[robot] == 'S'; });
    };

    // Heuristic is based on the bfs results from all shelters
    const auto distances = shelter_distances(region);
    const auto heuristic = [&](const State &state) {
        auto state_distances
            = state | std::views::transform([&](aoc::Index cell) { return distances.at(cell); });
        return std::ranges::max(state_distances);
    };

    // Run A*
    auto robots = find(region, '@');
    const auto steps = aoc::astar(robots, neighbours, is_goal, heuristic);
    if (!steps)
        throw std::runtime_error("No shared route to shelter");
    return *steps;
}

aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    const auto map = parse(input);
    return std::ranges::fold_left(map | std::views::transform(shelter_unicast), 1UL,
                                  std::multiplies{});
}

aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    const auto map = parse(input);
    return std::ranges::fold_left(map | std::views::transform(shelter_multicast), 1UL,
                                  std::multiplies{});
}

} // namespace day10

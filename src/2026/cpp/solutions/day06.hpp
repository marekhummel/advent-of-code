#pragma once

#include "util.hpp"

namespace day06 {

using Light = unsigned long;

inline std::unordered_map<Light, std::unordered_set<Light>> parse(const aoc::Input &input) {
    std::unordered_map<Light, std::unordered_set<Light>> cables;
    for (const auto &line : input) {
        std::istringstream stream(line);
        Light a, b;
        char separator;

        stream >> a;
        while (stream >> separator >> b) {
            cables[a].insert(b);
            cables[b].insert(a);
        }
    }
    return cables;
}

inline aoc::Grid<Light> untangle(const aoc::Input &input) {
    const auto cables = parse(input);

    const auto size = (size_t)std::sqrt(cables.size());
    auto grid = aoc::Grid<Light>::empty(size, size);

    // Loop over grid top to bottom, left to right, and place first fitting light in each cell
    auto available = cables | std::views::keys | std::ranges::to<std::unordered_set>();
    for (size_t j = 0; j < size; ++j) {
        for (size_t i = 0; i < size; ++i) {
            const size_t num_neighbors = (j != 0) + (j != size - 1) + (i != 0) + (i != size - 1);

            for (const auto light : available) {
                const auto &light_neighbors = cables.at(light);

                // Check if the candidate is compatible with the neighbors already placed
                // in the grid, and if the light is corner / edge / center compatible
                if (light_neighbors.size() != num_neighbors)
                    continue;
                if (j > 0 && !light_neighbors.contains(grid[{i, j - 1}]))
                    continue;
                if (i > 0 && !light_neighbors.contains(grid[{i - 1, j}]))
                    continue;

                // Light can be placed here
                grid[{i, j}] = light;
                available.erase(light);
                break;
            }
        }
    }

    return grid;
}

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    auto grid = untangle(input);
    return grid[{grid.width() / 2, grid.height() / 2}];
}

inline aoc::Result part2(const aoc::Input &input, bool sample) {
    // Sample input context (reference coordinates)
    using Cell = std::pair<long, long>;
    const auto preset =
        sample ? std::unordered_map<Light, Cell>{{1, {11, 20}}, {2, {10, 22}}, {3, {12, 20}}}
               : std::unordered_map<Light, Cell>{{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}};
    const Light target = sample ? 7 : 2026;

    // Untangle
    const auto grid = untangle(input);

    // Get grid indices of target and presets
    std::unordered_map<Light, Cell> grid_map;
    for (size_t j = 0; j < grid.height(); ++j) {
        for (size_t i = 0; i < grid.width(); ++i) {
            const auto light = grid[{i, j}];
            if (preset.contains(light) || light == target)
                grid_map[light] = {static_cast<long>(i), static_cast<long>(j)};
        }
    }

    // Find orientation (8 possibles) - solvable with lin alg, but less clear
    const auto anchor = grid_map.at(1);
    const auto anchor_ref = preset.at(1);

    for (bool swap_axes : {false, true}) {
        for (long sign_x : {-1L, 1L}) {
            for (long sign_y : {-1L, 1L}) {
                // Transform grid position to reference position, based on anchor and orientation
                auto transform = [=](Cell position) -> Cell {
                    auto dx = position.first - anchor.first;
                    auto dy = position.second - anchor.second;
                    if (swap_axes)
                        std::swap(dx, dy);

                    return {anchor_ref.first + sign_x * dx, anchor_ref.second + sign_y * dy};
                };

                // Validate that this orientation works with the preset references
                // then apply same transformation to the target to solve
                if (transform(grid_map.at(2)) == preset.at(2) &&
                    transform(grid_map.at(3)) == preset.at(3)) {
                    const auto [x, y] = transform(grid_map.at(target));
                    return std::to_string(x) + "," + std::to_string(y);
                }
            }
        }
    }

    return aoc::Status::Unsolved;
}

} // namespace day06

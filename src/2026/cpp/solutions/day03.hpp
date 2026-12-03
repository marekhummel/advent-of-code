#pragma once

#include "runner.hpp"

namespace day03 {

inline aoc::Unsigned find_squares(const aoc::Input &grid, bool allow_rotation) {
    auto squares = 0;
    for (std::size_t i = 0; i < grid.size(); ++i) {
        for (std::size_t j = 0; j < grid[i].size(); ++j) {
            // Find start corner of grid
            if (grid[i][j] != '#')
                continue;

            // Test all possible squares (towards bottom and right(ish))
            for (std::size_t di = 1; di < grid.size(); ++di) {
                for (std::size_t dj = 0; dj < grid[i].size(); ++dj) {
                    // Verify its in grid bounds
                    if (i < dj || i + di >= grid.size() || j + dj + di >= grid[i].size())
                        break;

                    // Check square
                    const auto i2 = i + di, j2 = j + dj;
                    const auto i3 = i + di - dj, j3 = j + dj + di;
                    const auto i4 = i - dj, j4 = j + di;
                    if (grid[i2][j2] == '#' && grid[i3][j3] == '#' && grid[i4][j4] == '#')
                        ++squares;

                    // Only allow dj > 0 if allow_rotation flag is true
                    if (!allow_rotation)
                        break;
                }
            }
        }
    }

    return squares;
}

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    return find_squares(input, false);
}

inline aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    return find_squares(input, true);
}

} // namespace day03

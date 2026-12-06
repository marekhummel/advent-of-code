#pragma once

#include "util.hpp"

namespace day03 {

inline aoc::Unsigned find_squares(const aoc::Grid<char> &grid, bool allow_rotation) {
    auto squares = 0;
    for (size_t j = 0; j < grid.height(); ++j) {
        for (size_t i = 0; i < grid.width(); ++i) {
            // Find start corner of grid
            if (grid.get({i, j}) != '#')
                continue;

            // Test all possible squares (towards bottom and right(ish))
            for (size_t di = 1; di < grid.width(); ++di) {
                for (size_t dj = 0; dj < grid.height(); ++dj) {
                    // Verify its in grid bounds
                    if (j < dj || j + di >= grid.height() || i + dj + di >= grid.width())
                        break;

                    // Check square
                    const aoc::Index second{i + dj, j + di};
                    const aoc::Index third{i + dj + di, j + di - dj};
                    const aoc::Index fourth{i + di, j - dj};
                    if (grid[second] == '#' && grid[third] == '#' && grid[fourth] == '#')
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
    return find_squares(aoc::grid(input), false);
}

inline aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    return find_squares(aoc::grid(input), true);
}

} // namespace day03

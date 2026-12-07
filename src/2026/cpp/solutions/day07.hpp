#pragma once

#include "util.hpp"
#include <Eigen/Dense>
#include <cmath>
#include <set>
#include <stdexcept>
#include <unordered_map>
#include <variant>
#include <vector>

namespace day07 {

struct Direct { long x, y; };
struct Relative {
    long dx, dy;
    std::string reference;
};
struct Between { std::string first, second; };
using Instruction = std::variant<Direct, Relative, Between>;
using EmergencyMap = std::unordered_map<std::string, std::vector<Instruction>>;

inline EmergencyMap parse(const aoc::Input &input) {
    static const std::regex direct(R"((\w+) is at ([+-]?\d+),([+-]?\d+))");
    static const std::regex relative(R"((\w+) is ([+-]?\d+),([+-]?\d+) from (\w+))");
    static const std::regex between(R"((\w+) is between (\w+) and (\w+))");

    EmergencyMap instructions;
    for (const auto &line : input) {
        std::smatch match;
        if (std::regex_match(line, match, direct)) {
            instructions[match[1].str()].push_back(
                Direct{std::stol(match[2]), std::stol(match[3])});
        } else if (std::regex_match(line, match, relative)) {
            instructions[match[1].str()].push_back(
                Relative{std::stol(match[2]), std::stol(match[3]), match[4].str()});
        } else if (std::regex_match(line, match, between)) {
            instructions[match[1].str()].push_back(Between{match[2].str(), match[3].str()});
        } else {
            throw std::invalid_argument("Invalid instruction: " + line);
        }
    }
    return instructions;
}

/* Locate a target by solving a system of linear equations */
inline std::optional<Direct> locate(const std::string &target, const EmergencyMap &instructions) {
    // Collect all mentioned names and assign them to columns in the matrix
    std::set<std::string> names;
    Eigen::Index rows = 0;
    for (const auto &[name, options] : instructions) {
        names.insert(name);
        for (const auto &instruction : options) {
            ++rows;
            if (const auto *relative = std::get_if<Relative>(&instruction)) {
                names.insert(relative->reference);
            } else if (const auto *between = std::get_if<Between>(&instruction)) {
                names.insert(between->first);
                names.insert(between->second);
            }
        }
    }
    if (!names.contains(target))
        return std::nullopt;

    const auto columns = std::views::zip(names, std::views::iota(Eigen::Index{0})) |
                         std::ranges::to<std::unordered_map<std::string, Eigen::Index>>();

    // One column per name, one row per instruction, and two right-hand sides for x and y
    Eigen::MatrixXd matrix = Eigen::MatrixXd::Zero(rows, columns.size());
    Eigen::MatrixXd rhs = Eigen::MatrixXd::Zero(rows, 2);
    Eigen::Index row = 0;
    for (const auto &[name, options] : instructions) {
        for (const auto &instruction : options) {
            matrix(row, columns.at(name)) += 1;
            if (const auto *direct = std::get_if<Direct>(&instruction)) {
                // name = x,y
                rhs(row, 0) = static_cast<double>(direct->x);
                rhs(row, 1) = static_cast<double>(direct->y);
            } else if (const auto *relative = std::get_if<Relative>(&instruction)) {
                // name = reference + dx,dy  =>  name - reference = dx,dy
                matrix(row, columns.at(relative->reference)) -= 1;
                rhs(row, 0) = static_cast<double>(relative->dx);
                rhs(row, 1) = static_cast<double>(relative->dy);
            } else if (const auto *between = std::get_if<Between>(&instruction)) {
                // name = (first + second) / 2  =>  2*name - first - second = 0
                matrix(row, columns.at(name)) += 1;
                matrix(row, columns.at(between->first)) -= 1;
                matrix(row, columns.at(between->second)) -= 1;
            }
            ++row;
        }
    }

    // Solve the system of equations and check for consistency
    Eigen::FullPivLU<Eigen::MatrixXd> solver(matrix);
    const Eigen::MatrixXd locations = solver.solve(rhs);
    if (!(matrix * locations).isApprox(rhs, 1e-10))
        throw std::runtime_error("Inconsistent or numerically inaccurate position system");

    // The target is unique if no freedom in the system can change its coordinates
    const auto target_column = columns.at(target);
    const Eigen::MatrixXd freedom = solver.kernel();
    if (!freedom.row(target_column).isZero(1e-9))
        return std::nullopt;

    // Extract result
    const double x = locations(target_column, 0), y = locations(target_column, 1);
    if (std::abs(x - std::round(x)) > 1e-6 || std::abs(y - std::round(y)) > 1e-6)
        throw std::runtime_error("Target position is not integral");
    return Direct{std::lround(x), std::lround(y)};
}

inline aoc::Result solve(const aoc::Input &input, const std::string &target) {
    auto instructions = parse(input);

    if (const auto position = locate(target, instructions)) {
        return std::to_string(position->x) + "," + std::to_string(position->y);
    } else {
        return aoc::Status::Unsolved;
    }
}

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    return solve(input, "SHOVEL");
}

inline aoc::Result part2(const aoc::Input &input, bool sample) {
    return sample ? aoc::Status::NoSample : solve(input, "X");
}

} // namespace day07

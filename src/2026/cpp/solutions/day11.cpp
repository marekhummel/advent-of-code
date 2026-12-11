#include "../solutions.hpp"
#include "util.hpp"

namespace day11 {

struct Operation {
    char op;
    long long value;

    long long apply(long long acc) const { return op == '+' ? acc + value : value - acc; }
    Operation inverse() const { return op == '+' ? Operation{'+', -value} : *this; }
};

struct Condition {
    char op = '\0';
    long long limit = 0;

    bool matches(long long acc) const {
        return op == '\0' || (op == '<' && acc < limit) || (op == '>' && acc > limit);
    }
};

using Instruction = std::pair<Operation, Condition>;

std::vector<Instruction> parse(const aoc::Input &input) {
    std::vector<Instruction> instructions;
    for (const auto &line : input) {
        std::istringstream stream(line);
        std::string ignored, first, second;
        char op;
        stream >> ignored >> ignored >> first >> op >> second;

        Operation operation{op, std::stoll(op == '+' ? second : first)};
        Condition condition;
        if (stream >> ignored)
            stream >> ignored >> condition.op >> condition.limit;

        instructions.emplace_back(operation, condition);
    }
    return instructions;
}

aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    auto acc = 2026LL;
    for (const auto &[operation, condition] : parse(input)) {
        if (condition.matches(acc))
            acc = operation.apply(acc);
    }
    return acc;
}

aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    std::vector<aoc::Range> ranges{{2026, 2026}};
    // Go backwards through the instructions, keeping track of all possible ranges
    for (const auto &[operation, condition] : parse(input) | std::views::reverse) {
        std::vector<aoc::Range> next;

        // Check each range with inverse operation
        const auto inverse = operation.inverse();
        for (auto range : ranges) {
            // Consider pre operation range and current (when condition was not met)
            const auto [low, high]
                = std::minmax({inverse.apply(range.low), inverse.apply(range.high)});
            aoc::Range inverted{low, high};

            // The inverted branch must satisfy the condition; the skipped branch must not
            if (condition.op == '<') {
                inverted.high = std::min(inverted.high, condition.limit - 1);
                range.low = std::max(range.low, condition.limit);
            } else if (condition.op == '>') {
                inverted.low = std::max(inverted.low, condition.limit + 1);
                range.high = std::min(range.high, condition.limit);
            }

            // Append to list
            if (!inverted.empty())
                next.push_back(inverted);
            if (condition.op != '\0' && !range.empty())
                next.push_back(range);
        }

        // Merge overlapping and adjacent ranges for speedup
        std::ranges::sort(next, {}, &aoc::Range::low);
        std::vector<aoc::Range> merged;
        for (const auto range : next) {
            if (!merged.empty()) {
                if (const auto combined = merged.back().merge(range)) {
                    merged.back() = *combined;
                    continue;
                }
            }
            merged.push_back(range);
        }
        ranges = std::move(merged);
    }

    auto range_lengths = ranges | std::views::transform(&aoc::Range::length);
    return std::ranges::fold_left(range_lengths, 0LL, std::plus{});
}

} // namespace day11

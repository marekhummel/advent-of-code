#pragma once

#include "util.hpp"
#include <climits>
#include <format>
#include <queue>
#include <regex>

namespace day05 {

struct Number { unsigned long value; };
struct Multiply { unsigned long factor; };
struct Divide { unsigned long divisor; };
struct Map { char from, to; };
struct Octal {};
struct Backspace {};
using Button = std::variant<Number, Multiply, Divide, Map, Octal, Backspace>;

struct Microwave {
    std::vector<Button> buttons;
    unsigned long max_value;

    static Microwave from_input(const aoc::Input &input, unsigned long max_value) {
        const auto text = aoc::single(input);
        std::regex btn_regex(R"(\[(.*?)\])");
        auto begin = std::sregex_token_iterator(text.begin(), text.end(), btn_regex, 1);
        auto end = std::sregex_token_iterator();

        Microwave microwave{.buttons = {}, .max_value = max_value};
        for (const auto &match : std::ranges::subrange(begin, end)) {
            const auto button = match.str();
            if (button.starts_with("*")) {
                microwave.buttons.emplace_back(Multiply{.factor = std::stoul(button.substr(1))});
            } else if (button.starts_with("/")) {
                microwave.buttons.emplace_back(Divide{.divisor = std::stoul(button.substr(1))});
            } else if (button.contains("->")) {
                microwave.buttons.emplace_back(Map{.from = button[0], .to = button[3]});
            } else if (button == "oct") {
                microwave.buttons.emplace_back(Octal{});
            } else if (button == "bksp") {
                microwave.buttons.emplace_back(Backspace{});
            } else {
                microwave.buttons.emplace_back(Number{.value = std::stoul(button)});
            }
        }

        return microwave;
    }
};

struct Display {
    unsigned long value;

    unsigned long operator()(Number btn) const { return value * 10 + btn.value; }
    unsigned long operator()(Multiply btn) const { return value * btn.factor; }
    unsigned long operator()(Divide btn) const { return value / btn.divisor; }
    unsigned long operator()(Map btn) const {
        auto digits = std::to_string(value);
        std::ranges::replace(digits, btn.from, btn.to);
        return std::stoul(digits);
    }
    unsigned long operator()(Octal) const { return std::stoul(std::format("{:o}", value)); }
    unsigned long operator()(Backspace) const { return value / 10; }
};

inline unsigned long solve(const Microwave &microwave, std::size_t max_presses) {
    unsigned long sum = 0;
    std::set<unsigned long> seen{0};
    std::queue<std::pair<unsigned long, std::size_t>> queue;
    queue.emplace(0, 0);

    while (!queue.empty()) {
        const auto [display, presses] = queue.front();
        queue.pop();

        sum += display;

        if (presses == max_presses) {
            continue;
        }

        for (const auto &button : microwave.buttons) {
            const auto next_display = std::visit(Display{display}, button);
            if (next_display <= microwave.max_value && seen.insert(next_display).second) {
                queue.emplace(next_display, presses + 1);
            }
        }
    }

    return sum;
}

inline aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    return solve(Microwave::from_input(input, ULONG_MAX), 3);
}

inline aoc::Result part2(const aoc::Input &input, bool /*sample*/) {
    return solve(Microwave::from_input(input, 9999), ULONG_MAX);
}

} // namespace day05

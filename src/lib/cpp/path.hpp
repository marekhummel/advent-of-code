#pragma once

#include <cstddef>
#include <map>
#include <optional>
#include <queue>
#include <stdint.h>
#include <type_traits>
#include <utility>
#include <vector>

namespace aoc {

// Distances from one or more starts through unit-cost moves, optionally depth-limited
template <typename State, typename Neighbours>
std::map<State, uint64_t> bfs(const std::vector<State> &starts, Neighbours neighbours,
                              std::optional<uint64_t> max_steps = std::nullopt) {

    // Collect all visited states in map and mark start states as 0 steps
    std::map<State, uint64_t> distance;
    std::queue<State> open;
    for (const auto &start : starts)
        if (distance.emplace(start, 0).second)
            open.push(start);

    // Explore all reachable states, stopping at max_steps
    while (!open.empty()) {
        const auto current = std::move(open.front());
        open.pop();

        const auto steps = distance.at(current);
        if (max_steps && steps == *max_steps)
            continue;

        for (auto next : neighbours(current))
            if (distance.emplace(next, steps + 1).second)
                open.push(std::move(next));
    }

    // Return map of reached states and their distance from nearest start
    return distance;
}

// With a goal, return its shortest distance or std::nullopt; otherwise return all distances
// Neighbours yield states (cost 1) or (state, cost) pairs/tuples
// Edge costs must be nonnegative; for a goal search the heuristic must be admissible
template <typename State, typename Neighbours, typename Heuristic, typename Goal = std::nullptr_t>
auto astar(const State &start, Neighbours neighbours, Heuristic heuristic, Goal is_goal = nullptr) {
    // A state may itself be a pair or tuple, so recognise it before unpacking an edge
    const auto ensure_cost = [](auto neighbour) -> std::pair<State, uint64_t> {
        if constexpr (std::is_same_v<std::remove_cvref_t<decltype(neighbour)>, State>) {
            return {std::move(neighbour), 1};
        } else {
            auto [next, cost] = std::move(neighbour);
            return {std::move(next), static_cast<uint64_t>(cost)};
        }
    };
    // Frontier of exploration requires state and scores
    struct Entry {
        State state;
        uint64_t g_score; // Actual steps from the start to this state
        uint64_t f_score; // Estimated total steps: g_score + heuristic(state)
    };
    const auto comparator = [](const Entry &a, const Entry &b) {
        return a.f_score > b.f_score || (a.f_score == b.f_score && a.g_score < b.g_score);
    };
    std::priority_queue<Entry, std::vector<Entry>, decltype(comparator)> open(comparator);
    open.push({start, 0, heuristic(start)});

    // Keep track of min steps to each visited state, to avoid revists
    std::map<State, uint64_t> g_score_map{{start, 0}};

    while (!open.empty()) {
        // Check next with best heuristic estimate (best f_score)
        const auto current = open.top();
        open.pop();

        // Same state has different entry with better g_score, skip this one
        if (current.g_score != g_score_map.at(current.state))
            continue;

        if constexpr (!std::is_same_v<Goal, std::nullptr_t>) {
            if (is_goal(current.state))
                return std::optional<uint64_t>{current.g_score};
        }

        // Check neighbours
        for (auto neighbour : neighbours(current.state)) {
            auto [next, cost] = ensure_cost(std::move(neighbour));
            const auto g_score = current.g_score + cost;
            // If we've already found a better path to this neighbour, skip it
            auto [entry, inserted] = g_score_map.try_emplace(next, g_score);
            if (!inserted && entry->second <= g_score)
                continue;

            // Better route found, try those next
            entry->second = g_score;
            const auto f_score = g_score + heuristic(next);
            open.push({std::move(next), g_score, f_score});
        }
    }

    if constexpr (std::is_same_v<Goal, std::nullptr_t>)
        return g_score_map;
    else
        return std::optional<uint64_t>{};
}

// Dijkstra accepts the same neighbour forms and optional goal, with a zero heuristic
template <typename State, typename Neighbours, typename Goal = std::nullptr_t>
auto dijkstra(const State &start, Neighbours neighbours, Goal is_goal = nullptr) {
    return astar(start, neighbours, [](const State &) -> uint64_t { return 0; }, is_goal);
}

} // namespace aoc

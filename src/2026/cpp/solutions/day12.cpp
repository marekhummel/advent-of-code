#include "../solutions.hpp"
#include "util.hpp"

namespace day12 {

// Room definintions
struct RoomDef { aoc::Grid<char> recursive, mundane; };

// A boundary opening relative to one room: side and offset along that side
struct Port {
    aoc::Direction side;
    size_t offset;

    bool operator==(const Port &) const = default;
    auto operator<=>(const Port &) const = default;
};

// Search state: the inner room index and the current opening relative to that room
struct SearchState {
    aoc::Index room_index;
    Port opening;

    bool operator==(const SearchState &) const = default;
    auto operator<=>(const SearchState &) const = default;
};

// Information about room after traversal: size, boundary ports, and distances between ports
struct RoomTraversal {
    size_t room_size = 0;
    std::vector<Port> ports;
    std::map<Port, std::map<Port, uint64_t>> distances;
};

// Room distances indexed by room name and depth (-1 contains the floor and wall cells)
using Cache = std::map<std::pair<char, int32_t>, RoomTraversal>;

// ============================

std::unordered_map<char, RoomDef> parse(const aoc::Input &input) {
    const auto blocks = aoc::blocks(input);
    std::unordered_map<char, RoomDef> rooms;
    for (size_t i = 0; i < blocks.size(); i += 3) {
        const auto name = blocks.at(i).front().at(6);
        rooms.emplace(name, RoomDef{aoc::grid(blocks.at(i + 1)), aoc::grid(blocks.at(i + 2))});
    }
    return rooms;
}

// Every grid cell is a child room, from a single floor cell to a cached expanded room
RoomTraversal solve_room(const aoc::Grid<char> &grid, const Cache &cache, int32_t depth) {
    const auto child_size = cache.at({grid[{0, 0}], depth - 1}).room_size;
    // Find child ports that lie on the outside of the current room
    std::map<Port, SearchState> port_state_map;
    for (const auto [index, name] : grid.enumerate()) {
        for (const auto &[entrance, _] : cache.at({name, depth - 1}).distances) {
            // Only consider entrances that are on the boundary of the current room
            if (grid.contains(index + entrance.side))
                continue;

            const bool horizontal
                = entrance.side == aoc::Direction::North || entrance.side == aoc::Direction::South;
            const auto offset = (horizontal ? index.i : index.j) * child_size + entrance.offset;
            port_state_map.emplace(Port{entrance.side, offset}, SearchState{index, entrance});
        }
    }

    // Define neighbours of state
    const auto neighbours = [&](const SearchState &state) {
        std::vector<std::pair<SearchState, uint64_t>> next;
        // Walk through the current child from its entrance port to another port
        const auto &child = cache.at({grid[state.room_index], depth - 1});
        if (const auto found = child.distances.find(state.opening); found != child.distances.end())
            for (const auto &[exit, distance] : found->second)
                next.emplace_back(SearchState{state.room_index, exit}, distance);

        // Cross into the adjacent child at the same offset on the opposite side
        const auto adjacent_room = state.room_index + state.opening.side;
        if (grid.contains(adjacent_room)) {
            const auto expected_port = Port{state.opening.side.inverse(), state.opening.offset};
            const auto &adjacent_ports = cache.at({grid[adjacent_room], depth - 1}).ports;
            if (std::ranges::contains(adjacent_ports, expected_port))
                next.emplace_back(SearchState{adjacent_room, expected_port}, 1);
        }

        return next;
    };

    // Build traversal entry for this room
    auto ports = port_state_map | std::views::keys | std::ranges::to<std::vector>();
    RoomTraversal room{grid.height() * child_size, std::move(ports), {}};
    // Loop over all ports of this room, use dijksta to find all reachable ports and their distances
    for (const auto &[room_entrance, start] : port_state_map) {
        const auto distances = aoc::dijkstra(start, neighbours);
        for (const auto &[room_exit, end] : port_state_map) {
            if (const auto found = distances.find(end);
                found != distances.end() && room_entrance != room_exit)
                room.distances[room_entrance][room_exit] = found->second;
        }
    }

    return room;
}

aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    const auto rooms = parse(input);

    // Mundane Grid: Treat . and # as recursive rooms too, with immediate traversal costs
    // Crossing within a floor cell costs 0, walls have no ports and cannot be crossed
    RoomTraversal floor{1, {}, {}};
    for (const auto side : aoc::compass)
        floor.ports.push_back({side, 0});
    for (const auto entrance : floor.ports)
        for (const auto exit : floor.ports)
            floor.distances[entrance][exit] = 0;
    Cache cache{{{'.', -1}, floor}, {{'#', -1}, RoomTraversal{1, {}, {}}}};

    // Solve depths 0 through 9, caching the results for each room and depth
    for (int32_t depth = 0; depth <= 9; ++depth) {
        for (const auto &[name, room] : rooms) {
            const auto &grid = depth == 0 ? room.mundane : room.recursive;
            cache[{name, depth}] = solve_room(grid, cache, depth);
        }
    }

    // Find the shortest connection from any west opening to any east opening of T
    std::vector<uint64_t> west_to_east;
    for (const auto &[entrance, exits] : cache.at({'T', 9}).distances) {
        if (entrance.side != aoc::Direction::West)
            continue;
        for (const auto &[exit, distance] : exits)
            if (exit.side == aoc::Direction::East)
                west_to_east.push_back(distance);
    }

    return std::ranges::min(west_to_east);
}

aoc::Result part2(const aoc::Input & /*input*/, bool /*sample*/) { return aoc::Status::NoPartTwo; }

} // namespace day12

#include "../solutions.hpp"
#include "util.hpp"

namespace day12 {

// Room definintions
using RoomId = char;
struct RoomDef { aoc::Grid<char> recursive, mundane; };

// A boundary opening relative to one room: side and offset along that side
struct Port {
    aoc::Direction side;
    size_t offset;

    bool operator==(const Port &) const = default;
    auto operator<=>(const Port &other) const {
        return std::pair{side.index(), offset} <=> std::pair{other.side.index(), other.offset};
    }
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
    std::map<std::pair<Port, Port>, uint64_t> distances;
};

// Room distances indexed by room name and recursion depth (0 is the mundane grid)
using Depth = uint32_t;
using Cache = std::map<std::pair<RoomId, Depth>, RoomTraversal>;

// ============================

std::unordered_map<RoomId, RoomDef> parse(const aoc::Input &input) {
    const auto blocks = aoc::blocks(input);
    std::unordered_map<RoomId, RoomDef> rooms;
    for (size_t i = 0; i < blocks.size(); i += 3) {
        const auto name = blocks.at(i).front().at(6);
        rooms.emplace(name, RoomDef{aoc::grid(blocks.at(i + 1)), aoc::grid(blocks.at(i + 2))});
    }
    return rooms;
}

// Every grid cell is a child room, from a single floor cell to a cached expanded room (via deploy)
RoomTraversal solve_room(const aoc::Grid<char> &grid, auto deploy) {
    const auto child_size = deploy({0, 0}).room_size;
    // Find child ports that lie on the outside of the current room
    std::map<Port, SearchState> ports;
    for (const auto [index, name] : grid.enumerate()) {
        for (const auto &[child_ports, distance] : deploy(index).distances) {
            const auto &[entrance, exit] = child_ports;
            // Only consider entrances that are on the boundary of the current room, and actually
            // connect to another child room
            if (entrance == exit || grid.contains(index + entrance.side))
                continue;

            const bool horizontal
                = entrance.side == aoc::Direction::North || entrance.side == aoc::Direction::South;
            const auto offset = (horizontal ? index.i : index.j) * child_size + entrance.offset;
            ports.emplace(Port{entrance.side, offset}, SearchState{index, entrance});
        }
    }

    // Define neighbours of state
    const auto neighbours = [&](const SearchState &current) {
        std::vector<std::pair<SearchState, uint64_t>> next;
        // Walk through the current child from its entrance port to another port
        for (const auto &[child_ports, distance] : deploy(current.room_index).distances) {
            const auto &[entrance, exit] = child_ports;
            if (entrance == current.opening && exit != entrance)
                next.emplace_back(SearchState{current.room_index, exit}, distance);
        }

        // Cross into the adjacent child at the same offset on the opposite side
        const SearchState opposite{current.room_index + current.opening.side,
                                   {current.opening.side.inverse(), current.opening.offset}};
        if (grid.contains(opposite.room_index)
            && std::ranges::contains(deploy(opposite.room_index).ports, opposite.opening))
            next.emplace_back(opposite, 1);

        return next;
    };

    // Build traversal entry for this room
    RoomTraversal room{
        grid.height() * child_size, ports | std::views::keys | std::ranges::to<std::vector>(), {}};
    // Loop over all ports of this room, use dijksta to find all reachable ports and their distances
    for (const auto &[room_entrance, start] : ports) {
        const auto distances = aoc::dijkstra(start, neighbours);
        for (const auto &[room_exit, end] : ports) {
            if (const auto found = distances.find(end); found != distances.end())
                room.distances[{room_entrance, room_exit}] = found->second;
        }
    }

    return room;
}

aoc::Result part1(const aoc::Input &input, bool /*sample*/) {
    const auto rooms = parse(input);
    Cache cache;

    // Mundane Grid: Treat . and # as recursive rooms too, with immediate traversal costs
    // Crossing within a floor cell costs 0, walls have no ports and cannot be crossed
    const RoomTraversal wall{1, {}, {}};
    RoomTraversal floor{1, {}, {}};
    for (const auto side : aoc::compass)
        floor.ports.push_back({side, 0});
    for (const auto entrance : floor.ports)
        for (const auto exit : floor.ports)
            floor.distances[{entrance, exit}] = 0;

    // Solve depths 0 through 9, caching the results for each room and depth
    for (Depth depth = 0; depth <= 9; ++depth) {
        for (const auto &[name, room] : rooms) {
            const auto &grid = depth == 0 ? room.mundane : room.recursive;
            const auto deploy = [&](aoc::Index index) -> const RoomTraversal & {
                if (depth == 0)
                    return grid[index] == '.' ? floor : wall;
                return cache.at({grid[index], depth - 1});
            };
            cache[{name, depth}] = solve_room(grid, deploy);
        }
    }

    // Find the shortest connection from any west opening to any east opening of T
    std::optional<uint64_t> shortest;
    for (const auto &[ports, distance] : cache.at({'T', 9}).distances) {
        const auto &[entrance, exit] = ports;
        if (entrance.side != aoc::Direction::West || exit.side != aoc::Direction::East)
            continue;

        if (!shortest || distance < *shortest)
            shortest = distance;
    }

    if (shortest)
        return *shortest;
    return aoc::Status::Unsolved;
}

aoc::Result part2(const aoc::Input & /*input*/, bool /*sample*/) { return aoc::Status::NoPartTwo; }

} // namespace day12

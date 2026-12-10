from concurrent.futures import ThreadPoolExecutor
from functools import reduce
from itertools import combinations
from operator import xor

from lib.python import ProblemInput, ProblemResult

type Joltages = list[int]
type Buttons = list[list[int]]
type Machine = tuple[int, int, Buttons, Joltages]


def part1(data: ProblemInput, is_sample: bool) -> ProblemResult:
    total = 0
    for _, target, buttons, _ in parse(data):
        masks = [sum(1 << i for i in button) for button in buttons]

        total += next(
            count
            for count in range(len(masks) + 1)
            if any(reduce(xor, comb, 0) == target for comb in combinations(masks, count))
        )

    return total


def part2(data: ProblemInput, is_sample: bool) -> ProblemResult:
    machines = parse(data)
    with ThreadPoolExecutor() as executor:
        results = executor.map(joltage_config, machines)
        return sum(results)


def parse(data: ProblemInput) -> list[Machine]:
    parsed = []
    for i, line in enumerate(data):
        diagram, *button_strings, joltage_string = line.split()
        target = sum(1 << pos for pos, light in enumerate(diagram[1:-1]) if light == "#")
        buttons = [[int(x) for x in button[1:-1].split(",")] for button in button_strings]
        joltages = [int(x) for x in joltage_string[1:-1].split(",")]

        parsed.append((i, target, buttons, joltages))

    return parsed


def joltage_config(machine: Machine) -> int:
    """Solve via ILP. Find mininum of sum(x) subject to A*x = j"""
    import pulp  # Import here to avoid unnecessary start up times

    # Setup
    ident, _, buttons, joltages = machine
    prob = pulp.LpProblem(f"AOC2025_DAY10_{ident}", pulp.LpMinimize)

    # Decision variables: x[i] = number of times button i is pressed
    x = [prob.add_variable(f"x{i}", lowBound=0, cat="Integer") for i in range(len(buttons))]

    # Objective: minimize sum of x
    prob += pulp.lpSum(x)

    # Constraints: A*x = j
    # For each wire, sum of button presses affecting it must equal the target joltage
    for j, trg_joltage in enumerate(joltages):
        ones = (x[i] for i, btn_wires in enumerate(buttons) if j in btn_wires)
        prob += pulp.lpSum(ones) == trg_joltage

    # Solve
    stats = prob.solve(pulp.COIN_CMD(msg=False))
    assert stats.status_str == "Optimal"

    # Return the sum of button presses (== objective value)
    obj_value = pulp.value(prob.objective)
    assert isinstance(obj_value, float)
    return int(obj_value)

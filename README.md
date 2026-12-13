# Advent of Code

My [Advent of Code](https://adventofcode.com/) solutions in Rust, Python, Go, Zig, Elixir, C++, Lua and Dart, with shared libraries and tasks for running and verifying answers.

<img src="./progress/total.png" alt="Total Advent of Code progress" width="1037">

| Year                       | Rust  | Dart  | Lua   | Zig   | Elixir | C++   | Python        | Golang |
| ---                        | :---: | :---: | :---: | :---: | :---:  | :---: | :---:         | :---:  |
| [2015](src/2015/README.md) | ✓     | -     | -     | -     | -      | -     | -             | 07     |
| [2016](src/2016/README.md) | ✓     | -     | -     | -     | -      | -     | -             | 10     |
| [2017](src/2017/README.md) | ✓     | -     | -     | -     | -      | -     | -             | -      |
| [2018](src/2018/README.md) | ✓     | -     | -     | -     | -      | -     | -             | -      |
| [2019](src/2019/README.md) | ✓     | -     | -     | -     | -      | -     | -             | -      |
| [2020](src/2020/README.md) | ✓     | -     | -     | -     | -      | -     | -             | -      |
| [2021](src/2021/README.md) | ✓     | -     | -     | -     | -      | -     | -             | -      |
| [2022](src/2022/README.md) | ✓     | ✓     | -     | -     | -      | -     | -             | -      |
| [2023](src/2023/README.md) | ✓     | -     | ✓     | -     | -      | -     | 01-06, 12, 24 | -      |
| [2024](src/2024/README.md) | 06    | -     | -     | ✓     | -      | -     | -             | 24     |
| [2025](src/2025/README.md) | -     | -     | -     | -     | ✓*     | -     | 10            | -      |
| [2026](src/2026/README.md) | -     | -     | -     | -     | -      | ✓     | -             | 07     |

\* Elixir 2025 is complete except D10 P2, which is solved in Python

See [progress/](progress/) for yearly screenshots and the linked year READMEs for individual summaries.

## Repo Overview

| Folder / files | Language | Purpose |
| --- | --- | --- |
| `src/YEAR/LANGUAGE/` | All | Yearly solutions and entry points |
| `src/lib/` | All | Shared libraries and runners |
| `inputs/YEAR/` | All | Puzzle inputs (not committed), samples and `sample_solutions.json` |
| `progress/` | All | Overall progress image and yearly screenshots |
| `Taskfile.yml`, `scripts/` | All | Commands, helper scripts and day templates |
| `.taskrc.yml` | All | Task settings; local cache in `build/task/` |
| `.devcontainer/` | All | Tool installation and VS Code settings |
| `Cargo.toml`, `Cargo.lock`, `.cargo/`, `.rustfmt.toml` | Rust | Packages, dependencies, compiler and formatter configuration |
| `requirements.txt`, `pyproject.toml` | Python | Dependencies, linting, formatting and type-check configuration |
| `go.mod` | Go | Module and language version |
| `.clang-format`, `.clangd` | C++ | Formatting, compiler flags and language-server settings |
| `build.zig`, `build.zig.zon` | Zig | Build steps and dependencies |
| `mix.exs`, `mix.lock`, `.elixir_ls/`  | Elixir | Mix project, build steps and dependencies, local cache |
| `rockspec`, `.stylua.toml`, `.luarc.json` | Lua | Dependencies, formatting and language-server settings; shared runner in `src/lib/lua/` |
| `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml` | Dart | Dependencies and static analysis; builds and package cache in `build/dart/`, local package configuration in `.dart_tool/` |
| `build/` | All | Local binaries, object files, package caches and tool output |
| `.gitignore` | All | Git exclusions for generated files, puzzle inputs and the session token |

## Usage

[Taskfile.yml](Taskfile.yml) and the helper [scripts](scripts/) handle builds, runs, verification and input files.
Use `task` or `task --list` to list public tasks.
Language suffixes are `rust`, `python`, `golang`, `zig`, `elixir`, `cpp`, `lua` and `dart`.

| Task | Required variables | Optional variables | Purpose |
| --- | --- | --- | --- |
| `task list` | — | `YEAR` | List days with solution files by year and language |
| `task list:<language>` | — | `YEAR` | List days with solution files for one language |
| `task run:<language>` | `YEAR` | `DAY`, `PART`, `MODE`, `OPTIMIZE` | Build, run, time and verify solutions |
| `task verify:<language>` | — | `YEAR`, `DAY`, `PART`, `MODE` | Verify one language across selected years |
| `task verify` | — | `YEAR`, `DAY`, `PART`, `MODE` | Verify all languages across selected years |
| `task build:<language>` | `YEAR` except Python and Lua | `OPTIMIZE` where supported | Build a year or install dependencies |
| `task solutions` | `YEAR`, `DAY` | — | Show sample and accepted answers |
| `task input` | `YEAR` | `DAY` | Download one day or a whole year |
| `task cookie` | — | — | Import a Firefox session on the host with Firefox closed |
| `task check:<language>` | — | `YEAR` except Elixir | Format and check source code |
| `task newday:<language>` | `YEAR`, `DAY` | — | Create and register a day, prepare samples and download input |
| `task devcontainer` | — | — | Build the development image using Docker |

Pass variables as `NAME=value`, for example `task run:cpp YEAR=2026 DAY=9 PART=2 MODE=sample`.

| Variable | Values and defaults |
| --- | --- |
| `YEAR` | Existing year directory; omitted verification years means all years |
| `DAY` | `1`–`25` through 2024, `1`–`12` from 2025; leading zeros accepted; omitted means all available days |
| `PART` | `1` or `2`; omitted means both |
| `MODE` | `sample`, `real` or `both`; defaults to `both` |
| `OPTIMIZE` | `debug` or `fast` for a debug or release build; runs and builds default to `debug`; verification always uses `fast` |

Runs show all results and routine build output.
Verification hides passing cases and routine build output, then prints a final tally.
Use `--silent` to hide command echoes and routine build output, or `--verbose` with verification to show all cases and build output.
Errors and the final tally remain visible.
`NO_COLOR` disables styling.
Timings include program startup and execution, excluding builds, Task overhead and answer verification.

Only days with solution files are selected; projects without a matching day are skipped.
A selection with no matching files fails.
Each selected year/language is built once before its cases run.
Sample answers come from `inputs/YEAR/sample_solutions.json`; real answers come from accepted Advent of Code submissions using `scripts/aoc_cookie.txt`.
Accepted answers are cached under `build/answers/`.

| Result | Meaning | Fails the task? |
| --- | --- | --- |
| `PASS` | Matching answer, `<No Sample Defined>` or `<No Part Two>` | No |
| `FAILED` | Answer differs from the reference | Yes |
| `ERROR` | Build or execution failed | Yes |
| `UNSOLVED` | Part returned `<Unsolved>` | No |
| `UNKNOWN` | Reference missing, `null` or unavailable, including cookie and network errors | No |

## Development

### Installation

The host needs Docker, VS Code and its Dev Containers extension.
The devcontainer installs Task, Git, download and build tools, all eight language toolchains, their package managers, formatters, analysers and VS Code extensions.
Shared VS Code settings and extensions live in `.devcontainer/devcontainer.json`; `.vscode/` is reserved for untracked local overrides.
Dependencies are installed globally or in the configured package caches; no host language installations are required.

Checks format files in place and run the language's configured linting, analysis or tests.
Install project dependencies with `task build:<language>` before checking; Python and Lua need no `YEAR`.
Elixir checks always cover the whole project; Lua's type check also covers the whole workspace.

New days use `scripts/templates/`, require an existing year/language skeleton and return `Unsolved` until implemented.
The task adds registrations, creates an empty `sampleDD.txt`, adds `null` sample answers and downloads the real input.
Existing inputs and sample answers are preserved.
Sample answers are strings keyed by two-digit day and part, for example `{"01": {"1": "42", "2": null}}`.

New years are added manually with an entry point, a solution map and the registration markers used by `scripts/new_day.py`.
Add Rust binaries to `Cargo.toml` and Zig years to `build.zig`; the other build tasks use the year directories.
C++ days live in `solutions/dayNN.cpp`, with declarations in the year's `solutions.hpp` and registrations in `main.cpp`.
Task compiles changed C++ files separately and links one executable per year.
Go days remain packages under `solutions/dayNN/`, with exported parts in `solution.go` and helpers alongside it.

### Library Contract

Each `src/lib/LANGUAGE/` provides input and result types, a typed two-part solution container, result formatting and a runner.
The year's entry point supplies its year and a day-to-solution map.
Days expose ordinary part functions; registration binds them without a separate type per day.
Both functions are required, with no default implementation; templates explicitly return `Unsolved`.
Helpers and algorithm state stay local to the day unless shared across solutions.

Parts receive input lines through the language's input type and a sample boolean; Zig also receives an allocator.
Results contain an integer, text or an informational status; null and floating-point results are unsupported.
Format fractional answers explicitly as strings.
`NoSample` means the case has no sample, `NoPartTwo` means it has no second part, and `Unsolved` means it is not solved yet.

| Language | Registration and enforcement | Answers |
| --- | --- | --- |
| Rust | `solution!(day01)` checks function pointers at compile time | Signed/unsigned 128-bit integers, `BigInt` and text, converted with `.into()` |
| Python | `Solution.from_module(day01)` uses a typed module protocol | Integer, text or `Status`, returned directly |
| Zig | `Solution.from(day01)` checks function pointers at compile time | Signed/unsigned 128-bit integers and text via `Result.from`; parts return an error union |
| Elixir | `Solution.from(Day01)` checks both exported functions at registration; specs support static analysis | Integer, string or status atom, returned directly |
| Lua | `Solution.from(day01)` validates both functions in the returned module table; LuaLS checks annotations | Integer, string or labelled status value, returned directly |
| Dart | `Solution(part1: ..., part2: ...)` requires two typed functions | Sealed `Result.integer`, `Result.text` and status variants |
| C++ | `AOC_SOLUTION(day01)` checks function pointers at compile time | `intmax_t`, `uintmax_t`, string or `Status` in a variant |
| Go | `lib.NewSolution(part1, part2)` requires typed, non-nil functions | `Signed`/`Unsigned` widen to 64 bits; `Text` and status results; parts also return an error |

Each runner executes exactly one `DAY PART MODE`, where mode is `real` or `sample`.
It reads `inputs/YEAR/inputDD.txt` or `sampleDD.txt`, falling back to the corresponding `DD_PART.txt` file when the shared file is absent.
Missing input, missing registrations and execution failures exit non-zero; informational statuses exit successfully.
Batch selection, timing and verification belong to the scripts.

The final stdout line is the answer or status; earlier stdout lines are diagnostic output displayed below the result.
Answers must fit on one line, and errors go to stderr.
Status labels are `<No Sample Defined>`, `<No Part Two>` and `<Unsolved>`.

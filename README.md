# Advent of Code

My [Advent of Code](https://adventofcode.com/) solutions in Rust, Python, Go,
Zig, Elixir, C++, Lua and Dart, with shared libraries and tasks for running and verifying answers.

<img src="./progress/total.png" alt="Total Advent of Code progress" width="1037">

| Year | Rust | Dart | Lua | Zig | Elixir | C++ | Python | Golang |
| --- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| [2015](src/2015/README.md) | ✓ | - | - | - | - | - | - | 07 |
| [2016](src/2016/README.md) | ✓ | - | - | - | - | - | - | 10 |
| [2017](src/2017/README.md) | ✓ | - | - | - | - | - | - | - |
| [2018](src/2018/README.md) | ✓ | - | - | - | - | - | - | - |
| [2019](src/2019/README.md) | ✓ | - | - | - | - | - | - | - |
| [2020](src/2020/README.md) | ✓ | - | - | - | - | - | - | - |
| [2021](src/2021/README.md) | ✓ | - | - | - | - | - | - | - |
| [2022](src/2022/README.md) | ✓ | ✓ | - | - | - | - | - | - |
| [2023](src/2023/README.md) | ✓ | - | 01 | - | - | - | 01-06, 12, 24 | - |
| [2024](src/2024/README.md) | 06 | - | - | ✓ | - | - | - | 24 |
| [2025](src/2025/README.md) | - | - | - | - | ✓ | - |10 | - |
| [2026](src/2026/README.md) | - | - | - | - | - | - | - | - |

See [progress/](progress/) for yearly screenshots and the linked year READMEs
for individual summaries.

## Repo Overview

| Folder / files | Language | Purpose |
| --- | --- | --- |
| `src/YEAR/LANGUAGE/` | All | Yearly solutions and entry points |
| `src/lib/` | All | Shared libraries and runners |
| `inputs/YEAR/` | All | Puzzle inputs (not commited), samples and `sample_solutions.json` |
| `progress/` | All | Overall progress image and yearly screenshots |
| `Taskfile.yml`, `scripts/` | All | Commands, helper scripts and day templates |
| `.taskrc.yml` | All | Task settings; local cache in `build/task/` |
| `.devcontainer/` | All | Tool installation and VS Code settings |
| `Cargo.toml`, `Cargo.lock`, `.cargo/`, `.rustfmt.toml` | Rust | Packages, dependencies, compiler and formatter configuration |
| `requirements.txt`, `pyproject.toml` | Python | Dependencies, linting, formatting and type-check configuration |
| `go.mod` | Go | Module and language version |
| `.clang-format` | C++ | Formatting; Taskfile builds C++23 into `build/cpp/` |
| `build.zig`, `build.zig.zon` | Zig | Build steps and dependencies |
| `mix.exs`, `mix.lock`, `.elixir_ls/`  | Elixir | Mix project, build steps and dependencies, local cache |
| `rockspec`, `.stylua.toml`, `.luarc.json` | Lua | Dependencies, formatting and language-server settings; shared runner in `src/lib/lua/` |
| `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml` | Dart | Dependencies and static analysis; builds and package cache in `build/dart/`, local package configuration in `.dart_tool/` |
| `.gitignore`| All | Git exclusions (build, inputs and session token) |

## Usage

[Taskfile.yml](Taskfile.yml) and the helper [scripts](scripts/) handle running,
verification and inputs. Use `task --list` to list available tasks.

| Task | Purpose |
| --- | --- |
| `task list` | List all year/language directories |
| `task run:<language>` | Run solutions with timing and check their answers |
| `task verify:<language>` | Run one language, hiding passing cases and showing a final tally |
| `task verify` | Run all languages, hiding passing cases and showing a final tally |
| `task solutions YEAR=2023 DAY=1` | Show sample and accepted answers for a day |
| `task input` | Download puzzle inputs |
| `task cookie` | Import a Firefox session; run on the host |
| `task devcontainer` | Builds the image for the devcontainer |

Languages are named `rust`, `python`, `golang`, `zig`, `elixir`, `cpp`, `lua` and `dart` in task names.
Arguments select the year, day, part and input mode with `YEAR`, `DAY`, `PART`, and `MODE`,
`OPTIMIZE` selects a release (`fast`) or debug (`debug`) build. Runs default to debug builds with verbose build output; verification always use release builds. Use `--silent` to hide routine build output.

Timings include program startup and execution, excluding Task overhead, building and answer verification.
Verification only shows non-passed cases, use `--verbose` to show every case.
Both tasks compare sample answers with `inputs/YEAR/sample_solutions.json` and real answers with accepted answers from Advent of Code. Unfinished solutions and missing references are counted separately without failing; mismatches and execution errors fail. `FAILED` means a wrong answer; `ERROR` means a build, execution or reference-reading error.
`--silent` hides command echoes and routine build output; errors and run results remain visible.
Each result appears before any solution output, which is indented below it. The final stdout
line is the answer; preceding lines are diagnostic output. Answers must fit on a single line. `NO_COLOR` disables styling.
`solutions` requires `YEAR` and `DAY`, with optional `PART` and `MODE=sample|real|both`.

## Development

### Installation

The devcontainer installs common shell, Git, download and C build tools, Task,
Rust/Cargo, Go, Zig with ZLS, Elixir/Erlang/Mix, Python, Lua with LuaRocks, StyLua, Luacheck and LuaLS, the stable Dart SDK, and Clang/LLVM with libc++ for C++, together with formatters, linters, type checkers and editor extensions.
The host needs Docker, VS Code and its Dev Containers extension.

| Task | Purpose |
| --- | --- |
| `task build:<language>` | Build a year; for Python and Lua, install project dependencies |
| `task check:<language>` | Format, lint and check source code |
| `task newday:<language>` | Create and register a day, prepare samples and download its input |

New days get an empty `sampleDD.txt` and `null` answers in `sample_solutions.json`.
Input downloads use `scripts/aoc_cookie.txt`; existing inputs and sample answers are preserved.

### Library Contract

Each `src/lib/LANGUAGE/` must provide typed inputs and results, a representation of a day's two parts, and a runner with a day-to-solution map. Each day defines ordinary `part1` and `part2` functions; the year's entry point registers them in a common solution container. Helpers and algorithm state stay local to the day; no day-specific solution types are needed. Part functions receive input lines and a sample flag; Zig additionally receives an allocator.
Results distinguish integer answers, text answers and informational statuses.
Floating-point answers must be explicitly formatted as strings by the part.

Go keeps each day in its own `solutions/dayNN/` package, with the parts in `solution.go` and any additional helper files alongside it, because members are local to packages (directories) in golang, not files.

| Language | Day registration and part contract | Result representation |
| --- | --- | --- |
| Rust | `solution!(day01)`; function pointers checked at compile time | `Signed(i128)`, `Unsigned(u128)`, big integer, text and statuses |
| Python | `Solution.from_module(day01)`; module checked against a typed protocol | Integer/text/status enum union |
| Zig | `Solution.from(day01)`; function pointers checked at compile time | `Signed(i128)`, `Unsigned(u128)`, text and status union |
| Elixir | `Solution.from(Day01)`; both exported functions checked at registration | Integer/string/status atom union |
| Lua | `Solution.from(day01)` validates both functions in a plain module table | Integer/string answers; status enum values contain their output labels |
| Dart | Common `Solution` class with typed function fields; map of instances | Sealed integer/text/status variants |
| C++ | `AOC_SOLUTION(day01)`; function pointers checked at compile time | `intmax_t`/`uintmax_t`, text and status variant |
| Go | `lib.NewSolution(part1, part2)` requires two typed, non-nil functions | Generic `Signed`/`Unsigned` constructors widen to 64 bits; formatted answer or status |

Batch runs discover days from solution files, including when filtering by day.
Projects without that day's file are skipped; invalid days and selections with no
matching solution files are errors. An existing solution file without a registration,
or a direct runner request for an unregistered day, is an execution error.

An explicit part function can deliberately return `Unsolved`, including the placeholders created by `task newday:<language>` and special cases such as Elixir 2025 day 12's sample. Unexpected search failures are execution errors. Verification counts `UNSOLVED` separately without failing.
Rust converts integer and text answers with `.into()`.
Every registered day must provide both part functions. New-day templates explicitly return `Unsolved`; no default functions are supplied.

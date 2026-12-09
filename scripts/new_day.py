"""Create and register a day, prepare sample files and download its input."""

import json
import subprocess
from pathlib import Path

LANGUAGES = {
    "rust": "rs",
    "python": "py",
    "zig": "zig",
    "elixir": "ex",
    "golang": "go",
    "cpp": "cpp",
    "lua": "lua",
    "dart": "dart",
}


def insert(text: str, marker: str, entry: str) -> str:
    lines = text.splitlines(keepends=True)
    matches = [line for line in lines if line.strip() == marker]
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {marker} marker")
    if entry in (line.strip() for line in lines):
        raise ValueError(f"Already registered: {entry}")
    line = matches[0]
    indent = line[: line.index(marker)]
    return text.replace(line, f"{indent}{entry}\n{line}", 1)


def create_day(root: Path, lang: str, year: int, day: int) -> None:
    directory = root / "src" / str(year) / lang
    name = f"day{day:02}"
    destination = (
        directory / "solutions" / name / "solution.go"
        if lang == "golang"
        else directory / "solutions" / f"{name}.{LANGUAGES[lang]}"
    )
    if not directory.is_dir():
        raise ValueError("Create the year's language directory first; see README")
    if destination.exists() or destination.is_symlink():
        raise ValueError(f"Refusing to overwrite day {day:02}")
    registrations = {
        "dart": [
            ("main.dart", "// aoc:imports", f"import 'solutions/{name}.dart' as {name};"),
            (
                "main.dart",
                "// aoc:solutions",
                f"{day}: Solution(part1: {name}.part1, part2: {name}.part2),",
            ),
        ],
        "lua": [
            (
                "main.lua",
                "-- aoc:imports",
                f'local {name} = require("{year}.lua.solutions.{name}")',
            ),
            (
                "main.lua",
                "-- aoc:solutions",
                f"[{day}] = Solution.from({name}),",
            ),
        ],
        "cpp": [
            (
                "solutions.hpp",
                "// aoc:declarations",
                (
                    f"namespace {name} {{\n"
                    "aoc::Result part1(const aoc::Input &input, bool sample);\n"
                    "aoc::Result part2(const aoc::Input &input, bool sample);\n"
                    f"}} // namespace {name}"
                ),
            ),
            (
                "main.cpp",
                "// aoc:solutions",
                f"{{{day}, AOC_SOLUTION({name})}},",
            ),
        ],
        "rust": [
            ("main.rs", "// aoc:imports", f"use solutions::{name};"),
            (
                "main.rs",
                "// aoc:solutions",
                f"({day}, solution!({name})),",
            ),
            ("solutions/mod.rs", "// aoc:modules", f"pub mod {name};"),
        ],
        "python": [
            ("main.py", "# aoc:imports", f"from solutions import {name}"),
            (
                "main.py",
                "# aoc:solutions",
                f"{day}: Solution.from_module({name}),",
            ),
        ],
        "zig": [
            ("main.zig", "// aoc:imports", f'const {name} = @import("solutions/{name}.zig");'),
            (
                "main.zig",
                "// aoc:solutions",
                f".{{ {day}, Solution.from({name}) }},",
            ),
        ],
        "elixir": [
            (
                "main.ex",
                "# aoc:solutions",
                f"{day} => Solution.from(Day{day:02}),",
            ),
        ],
        "golang": [
            ("main.go", "// aoc:imports", f'"aoc/src/{year}/golang/solutions/{name}"'),
            (
                "main.go",
                "// aoc:solutions",
                f"{day}: lib.NewSolution({name}.Part1, {name}.Part2),",
            ),
        ],
    }
    template = root / "scripts/templates" / f"day_template.{LANGUAGES[lang]}"
    content = template.read_text().replace("XX", f"{day:02}").replace("YYYY", str(year))
    changes: dict[Path, str] = {}
    for filename, marker, entry in registrations[lang]:
        path = directory / filename
        text = changes[path] if path in changes else path.read_text()
        changes[path] = insert(text, marker, entry)

    inputs = root / "inputs" / str(year)
    answers_path = inputs / "sample_solutions.json"
    answers = json.loads(answers_path.read_text()) if answers_path.exists() else {}
    if not isinstance(answers, dict):
        raise TypeError(f"Expected an object in {answers_path}")
    parts = answers.setdefault(f"{day:02}", {})
    if not isinstance(parts, dict):
        raise TypeError(f"Expected a part/answer object for day {day:02} in {answers_path}")
    for part in ("1", "2"):
        parts.setdefault(part, None)

    # Validate every registration before creating or changing any files.
    destination.parent.mkdir(parents=True, exist_ok=True)
    with destination.open("x") as output:
        output.write(content)
    for path, text in changes.items():
        path.write_text(text)
    inputs.mkdir(parents=True, exist_ok=True)
    sample = inputs / f"sample{day:02}.txt"
    if not sample.exists():
        sample.touch()
    answers_path.write_text(json.dumps(answers, indent=2) + "\n")
    print(f"Created and registered {lang}/{year} day {day:02}")
    if not (inputs / f"input{day:02}.txt").exists():
        try:
            subprocess.run(
                ["bash", str(root / "scripts/download_inputs.sh"), str(year), str(day)],
                check=True,
            )
        except subprocess.CalledProcessError as error:
            raise ValueError(
                "Day created, but input download failed; "
                f"retry with task input YEAR={year} DAY={day}"
            ) from error


if __name__ == "__main__":
    import sys

    try:
        lang, year, day = sys.argv[1:]
        create_day(Path(__file__).resolve().parents[1], lang, int(year), int(day))
    except (ValueError, TypeError, OSError) as error:
        sys.exit(f"Error: {error}")

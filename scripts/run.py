"""List available solutions, or build, time and verify them against reference answers."""

import argparse
import os
import signal
import subprocess
import sys
import time
from collections import Counter
from dataclasses import dataclass
from pathlib import Path
from urllib.error import URLError

from answers import get_answer  # type: ignore

ENTRY_POINTS = {
    "rust": "main.rs",
    "python": "main.py",
    "golang": "main.go",
    "zig": "main.zig",
    "elixir": "main.ex",
    "cpp": "main.cpp",
    "lua": "main.lua",
    "dart": "main.dart",
}

STATUS_COLORS = {"PASS": "32", "FAILED": "31", "ERROR": "31", "UNSOLVED": "33", "UNKNOWN": "33"}


def styled(text: str, code: str) -> str:
    if sys.stdout.isatty() and "NO_COLOR" not in os.environ and os.environ.get("TERM") != "dumb":
        return f"\033[{code}m{text}\033[0m"
    return text


@dataclass
class CaseResult:
    status: str
    detail: str
    elapsed: float
    stdout: str = ""
    stderr: str = ""


def execute(command: list[str]) -> subprocess.CompletedProcess[str]:
    """Keep the task and its children in a group that can be cancelled together."""
    with subprocess.Popen(
        command,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        start_new_session=True,
    ) as process:
        try:
            stdout, stderr = process.communicate()
        except BaseException:
            if process.poll() is None:
                try:
                    os.killpg(process.pid, signal.SIGTERM)
                    process.communicate(timeout=5)
                except subprocess.TimeoutExpired:
                    os.killpg(process.pid, signal.SIGKILL)
                    process.communicate()
                except ProcessLookupError:
                    process.communicate()
            raise

    return subprocess.CompletedProcess(command, process.returncode, stdout or "", stderr or "")


def run_case(year: int, command: str, day: int, part: int, mode: str) -> CaseResult:
    # Run solution
    start = time.perf_counter()
    result = execute(["bash", "-c", command, "--", f"{day:02}", str(part), mode])
    elapsed = time.perf_counter() - start
    output = result.stdout.removesuffix("\n")
    stdout, _, actual = output.rpartition("\n")

    # Fatal return
    if result.returncode in (-signal.SIGINT, -signal.SIGTERM, 130, 143):
        raise SystemExit(result.returncode if result.returncode > 0 else 128 - result.returncode)

    # Non zero error
    if result.returncode:
        return CaseResult(
            "ERROR",
            f"runner exited with {result.returncode}",
            elapsed,
            output,
            result.stderr.rstrip(),
        )

    # Classify and verify output
    if actual == "<Unsolved>":
        status, detail = "UNSOLVED", actual
    elif actual in ("<No Part Two>", "<No Sample Defined>"):
        status, detail = "PASS", actual
    else:
        try:
            expected = get_answer(year, day, part, mode)
        except (FileNotFoundError, URLError) as error:
            status, detail = "UNKNOWN", f"{actual}; reference unavailable: {error}"
        except (ValueError, TypeError, OSError) as error:
            status, detail = "UNKNOWN", f"cannot read reference: {error}; got: {actual!r}"
        else:
            if expected is None:
                reason = "no sample defined" if mode == "sample" else "no solution submitted yet"
                status, detail = "UNKNOWN", f"{actual} ({reason})"
            elif actual == expected:
                status, detail = "PASS", actual
            else:
                status, detail = "FAILED", f'{actual} (expected was "{expected}")'

    return CaseResult(status, detail, elapsed, stdout, result.stderr.rstrip())


def print_case(prefix: str, day: int, part: int, mode: str, result: CaseResult) -> None:
    label = "SAMP" if mode == "sample" else "REAL"
    context = styled(f"{prefix}D{day:02} P{part} {label}", "1")
    timing = styled(f"({result.elapsed:8.5f} secs)", "2")
    status = styled(f"[{result.status}]", STATUS_COLORS[result.status])
    spacing = " " * (max(map(len, STATUS_COLORS)) - len(result.status) + 1)
    lines = result.detail.splitlines() or [""]
    print(f"{context} {timing} {status}:{spacing}{lines[0]}", flush=True)
    for output in ("\n".join(lines[1:]), result.stdout):
        for line in output.splitlines():
            print(f"    {line}", flush=True)
    if result.stderr:
        print(styled("    stderr:", "2"), flush=True)
        for line in result.stderr.splitlines():
            print(f"        {line}", flush=True)


def _solution_file(project: Path, language: str, day: int) -> Path:
    folder = project / "solutions"

    match language:
        case "golang":
            return folder / f"day{day:02}/solution.go"

    return folder / f"day{day:02}{Path(ENTRY_POINTS[language]).suffix}"


def _last_day(year: int) -> int:
    return 25 if year < 2025 else 12


def main() -> int:
    # Args
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--list", action="store_true", help="List days without building or running"
    )
    parser.add_argument("--lang", choices=ENTRY_POINTS)
    parser.add_argument("--year", type=int)
    parser.add_argument("--day", type=int)
    parser.add_argument("--part", type=int, choices=(1, 2))
    parser.add_argument("--mode", choices=("real", "sample", "both"), default="both")
    parser.add_argument("--optimize", choices=("debug", "fast"), default="debug")
    parser.add_argument("--verbose", action="store_true", help="Show build commands and progress")
    parser.add_argument(
        "--hide-passed",
        action="store_true",
        help="Hide passing cases but show all other results and totals",
    )
    args = parser.parse_args()

    # Get all projects (year language combination)
    os.chdir(Path(__file__).resolve().parents[1])
    projects = [
        (int(directory.name), language, directory / language)
        for directory in sorted(Path("src").glob("[0-9][0-9][0-9][0-9]"))
        if args.year is None or int(directory.name) == args.year
        for language, entry in ENTRY_POINTS.items()
        if (args.lang is None or language == args.lang)
        and (directory / language / entry).is_file()
    ]
    if not projects:
        parser.error("No matching year/language entry points found")

    # Valdiate
    max_day = max(_last_day(year) for year, _, _ in projects)
    if args.day is not None and not 1 <= args.day <= max_day:
        parser.error(f"Day must be between 1 and {max_day} for the selected projects")

    # Run each project
    totals: Counter[str] = Counter()
    modes = ("sample", "real") if args.mode == "both" else (args.mode,)
    parts = (args.part,) if args.part is not None else (1, 2)
    for year, language, project_path in projects:
        # Get available days
        last_day = _last_day(year)
        days = [args.day] if args.day is not None else list(range(1, last_day + 1))
        days = [
            day
            for day in days
            if 1 <= day <= last_day and _solution_file(project_path, language, day).is_file()
        ]
        if args.list:
            print(f"{year} {language:6}: {' '.join(f'{day:02}' for day in days) or '-'}")
            continue
        if not days:
            continue

        # Build
        prefix = f"[{language:6}] {year} " if len(projects) > 1 else ""
        build = execute(
            [
                "task",
                *([] if args.verbose else ["--silent"]),
                "--exit-code",
                f"build:{language}",
                f"YEAR={year}",
                f"OPTIMIZE={args.optimize}",
            ]
        )
        for output in (build.stdout, build.stderr):
            if output:
                print(output.rstrip(), file=sys.stderr, flush=True)
        if build.stdout or build.stderr:
            print(styled("─" * 60, "2"), flush=True)
        if build.returncode in (130, 143):
            raise SystemExit(build.returncode)
        if build.returncode:
            print(f"{prefix}BUILD FAILED: exited with {build.returncode}", flush=True)
            totals["ERROR"] += 1
            continue

        # Get executable command
        launch = execute(
            [
                "task",
                "--silent",
                "--exit-code",
                f"command:{language}",
                f"YEAR={year}",
                f"OPTIMIZE={args.optimize}",
            ]
        )
        if launch.returncode in (130, 143):
            raise SystemExit(launch.returncode)
        if launch.returncode:
            print(f"{prefix}ERROR: {launch.stderr.rstrip()}", flush=True)
            totals["ERROR"] += 1
            continue
        command = launch.stdout.strip()

        # Run all days
        if args.day is None:
            print(styled(f">>> RUNNING {year} in {language}", "1"), flush=True)
        for day in days:
            for part in parts:
                for mode in modes:
                    result = run_case(year, command, day, part, mode)
                    totals[result.status] += 1
                    if not args.hide_passed or result.status != "PASS":
                        print_case(prefix, day, part, mode, result)
    if args.list:
        return 0
    if not totals:
        parser.error("No matching solution files found")

    print(
        styled("> VERIFIED:", "1")
        + f" {totals['PASS']} passed, {totals['FAILED']} failed, {totals['ERROR']} errors, "
        f"{totals['UNSOLVED']} unsolved, {totals['UNKNOWN']} unknown",
        flush=True,
    )
    return int(totals["FAILED"] + totals["ERROR"] > 0)


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, lambda signum, _frame: sys.exit(128 + signum))

    try:
        sys.exit(main())
    except KeyboardInterrupt:
        sys.exit(130)
    except (ValueError, TypeError, OSError) as error:
        sys.exit(f"Error: {error}")

#!/usr/bin/env python3
"""Compare an RTL commit stream against the sequential emulator.

The RTL may retire independent instructions out of order.  Hardware commits
are therefore placed by cntr in a fixed-size window.  The emulator advances
only when the current window head has arrived, which is the same protocol used
by an online difftest bridge.
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass
from pathlib import Path
from typing import Iterator, Optional


FIELD_NAMES = (
    "cntr", "PC", "inst", "NPC", "addr", "len", "wen", "sign", "data", "rd"
)


@dataclass(frozen=True)
class Commit:
    values: tuple[int, ...]
    line: int

    @property
    def cntr(self) -> int:
        return self.values[0]


def read_commits(path: Path) -> Iterator[Commit]:
    with path.open(encoding="ascii") as stream:
        for line_no, raw in enumerate(stream, 1):
            text = raw.strip()
            if not text:
                continue
            fields = text.split()
            if len(fields) != len(FIELD_NAMES):
                raise ValueError(
                    f"{path}:{line_no}: expected {len(FIELD_NAMES)} fields, "
                    f"got {len(fields)}"
                )
            try:
                values = tuple(int(field, 16 if index else 10)
                               for index, field in enumerate(fields))
            except ValueError as exc:
                raise ValueError(f"{path}:{line_no}: invalid commit: {text}") from exc
            yield Commit(values, line_no)


def format_commit(commit: Commit) -> str:
    return " ".join(
        f"{value:08x}" if index not in (0, 5, 6, 7, 9) else str(value)
        for index, value in enumerate(commit.values)
    )


def compare_one(expected: Commit, actual: Commit, expected_path: Path,
                actual_path: Path) -> None:
    for name, want, got in zip(FIELD_NAMES, expected.values, actual.values):
        # A load/ALU/branch with rd==0 has no architectural register result;
        # its transient execution data is intentionally not part of the
        # comparison. Store data remains checked because it is the memory
        # write payload, not a register result.
        if name == "data" and expected.values[9] == 0 and expected.values[6] == 0:
            continue
        if want != got:
            raise AssertionError(
                f"commit cntr {expected.cntr} mismatch in {name}: "
                f"emu={want:#x}, rtl={got:#x}\n"
                f"  emu {expected_path}:{expected.line}: {format_commit(expected)}\n"
                f"  rtl {actual_path}:{actual.line}: {format_commit(actual)}"
            )


def compare(rtl_path: Path, emu_path: Path, window_size: int) -> int:
    if window_size <= 0:
        raise ValueError("window size must be positive")

    rtl_count = 0
    emu_count = 0
    next_cntr = 0
    head = 0
    ring: list[Optional[Commit]] = [None] * window_size
    emu = iter(read_commits(emu_path))
    max_rtl_cntr: Optional[int] = None

    def drain() -> None:
        nonlocal next_cntr, head, emu_count
        while ring[head] is not None:
            rtl_commit = ring[head]
            ring[head] = None
            head = (head + 1) % window_size
            try:
                emu_commit = next(emu)
            except StopIteration as exc:
                raise AssertionError(
                    f"RTL committed cntr {next_cntr}, but emulator trace ended"
                ) from exc
            compare_one(emu_commit, rtl_commit, emu_path, rtl_path)
            emu_count += 1
            next_cntr += 1

    for rtl_commit in read_commits(rtl_path):
        rtl_count += 1
        cntr = rtl_commit.cntr
        max_rtl_cntr = cntr if max_rtl_cntr is None else max(max_rtl_cntr, cntr)
        if cntr < next_cntr or cntr >= next_cntr + window_size:
            raise AssertionError(
                f"RTL commit cntr {cntr} is outside window "
                f"[{next_cntr}, {next_cntr + window_size - 1}] "
                f"at {rtl_path}:{rtl_commit.line}"
            )
        index = (head + cntr - next_cntr) % window_size
        if ring[index] is not None:
            raise AssertionError(
                f"duplicate RTL commit cntr {cntr} at "
                f"{rtl_path}:{rtl_commit.line}"
            )
        ring[index] = rtl_commit
        drain()

    if any(commit is not None for commit in ring):
        pending = [commit.cntr for commit in ring if commit is not None]
        raise AssertionError(
            f"RTL trace ended before window head {next_cntr} arrived; "
            f"pending cntrs={pending}"
        )
    if max_rtl_cntr is not None and next_cntr != max_rtl_cntr + 1:
        raise AssertionError(
            f"RTL trace has a commit-number gap: next={next_cntr}, "
            f"max={max_rtl_cntr}"
        )
    try:
        extra = next(emu)
    except StopIteration:
        extra = None
    if extra is not None:
        raise AssertionError(
            f"emulator has extra commit cntr {extra.cntr} at "
            f"{emu_path}:{extra.line}"
        )

    print(f"[DIFFTEST] PASS: {emu_count} commits, window={window_size}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("rtl_trace", type=Path)
    parser.add_argument("emu_trace", type=Path)
    parser.add_argument("--window", type=int, default=32)
    args = parser.parse_args()
    try:
        return compare(args.rtl_trace, args.emu_trace, args.window)
    except (AssertionError, OSError, ValueError) as exc:
        parser.error(str(exc))
        return 2


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Produce a lightweight scan report for an SMS ROM."""

from __future__ import annotations

import argparse
from pathlib import Path


VECTOR_OFFSETS = (0x0000, 0x0038, 0x0066, 0x0100)
ASCII_MIN_RUN = 4


def hexdump_line(data: bytes) -> str:
    return " ".join(f"{byte:02X}" for byte in data)


def printable_runs(data: bytes, min_len: int) -> list[tuple[int, str]]:
    runs: list[tuple[int, str]] = []
    start = None
    chars: list[str] = []

    for index, byte in enumerate(data):
        if 32 <= byte <= 126:
            if start is None:
                start = index
            chars.append(chr(byte))
            continue

        if start is not None and len(chars) >= min_len:
            runs.append((start, "".join(chars)))

        start = None
        chars = []

    if start is not None and len(chars) >= min_len:
        runs.append((start, "".join(chars)))

    return runs


def candidate_ff_runs(data: bytes, threshold: int = 32) -> list[tuple[int, int]]:
    runs: list[tuple[int, int]] = []
    start = None

    for index, byte in enumerate(data):
        if byte == 0xFF:
            if start is None:
                start = index
            continue

        if start is not None and index - start >= threshold:
            runs.append((start, index - start))
        start = None

    if start is not None and len(data) - start >= threshold:
        runs.append((start, len(data) - start))

    return runs


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom", type=Path, help="Path to ROM image")
    parser.add_argument("--strings", type=int, default=20, help="Number of printable runs to show")
    parser.add_argument("--ff-runs", type=int, default=20, help="Number of 0xFF runs to show")
    args = parser.parse_args()

    data = args.rom.read_bytes()

    print("== Vectors / Key Offsets ==")
    for offset in VECTOR_OFFSETS:
        print(f"0x{offset:04X}: {hexdump_line(data[offset:offset + 16])}")

    print("\n== Printable Runs ==")
    for offset, text in printable_runs(data, ASCII_MIN_RUN)[: args.strings]:
        print(f"0x{offset:05X}: {text}")

    print("\n== Long 0xFF Runs ==")
    for offset, length in candidate_ff_runs(data)[: args.ff_runs]:
        print(f"0x{offset:05X}: len=0x{length:X} ({length})")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())

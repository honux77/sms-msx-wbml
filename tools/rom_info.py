#!/usr/bin/env python3
"""Dump basic metadata for an SMS ROM image."""

from __future__ import annotations

import argparse
import hashlib
from pathlib import Path


HEADER_OFFSET = 0x7FF0
HEADER_SIZE = 16


def format_hex(data: bytes) -> str:
    return " ".join(f"{byte:02X}" for byte in data)


def sha1sum(path: Path) -> str:
    digest = hashlib.sha1()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom", type=Path, help="Path to a Sega Master System ROM")
    args = parser.parse_args()

    data = args.rom.read_bytes()
    header = data[HEADER_OFFSET : HEADER_OFFSET + HEADER_SIZE]

    print(f"Path: {args.rom}")
    print(f"Size: {len(data)} bytes")
    print(f"SHA1: {sha1sum(args.rom)}")
    print(f"Header offset: 0x{HEADER_OFFSET:04X}")
    print(f"Header bytes: {format_hex(header)}")

    if header.startswith(b'TMR SEGA'):
        print("Header signature: TMR SEGA")
    else:
        print("Header signature: unexpected")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Split an SMS ROM into 16 KiB banks and disassemble each bank with z80dasm."""

from __future__ import annotations

import argparse
import shutil
import subprocess
from pathlib import Path


BANK_SIZE = 0x4000


def chunked(data: bytes, size: int) -> list[bytes]:
    return [data[index : index + size] for index in range(0, len(data), size)]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom", type=Path, help="Path to the SMS ROM")
    parser.add_argument(
        "--out-dir",
        type=Path,
        default=Path("disasm/generated"),
        help="Output directory for bank binaries and assembly listings",
    )
    parser.add_argument(
        "--origin",
        default="0x0000",
        help="Origin to pass to z80dasm for each bank listing (default: 0x0000)",
    )
    args = parser.parse_args()

    z80dasm = shutil.which("z80dasm")
    if not z80dasm:
        raise SystemExit("z80dasm not found in PATH")

    data = args.rom.read_bytes()
    banks = chunked(data, BANK_SIZE)
    args.out_dir.mkdir(parents=True, exist_ok=True)

    for index, bank in enumerate(banks):
        bank_bin = args.out_dir / f"bank_{index:02d}.bin"
        bank_asm = args.out_dir / f"bank_{index:02d}.asm"
        bank_sym = args.out_dir / f"bank_{index:02d}.sym"
        bank_bin.write_bytes(bank)

        subprocess.run(
            [
                z80dasm,
                "-a",
                "-l",
                "-g",
                args.origin,
                "-s",
                str(bank_sym),
                "-o",
                str(bank_asm),
                str(bank_bin),
            ],
            check=True,
        )

    print(f"Wrote {len(banks)} banks to {args.out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

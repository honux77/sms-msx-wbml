# Disassembly Workspace

This directory stores human-written reverse engineering notes, labels, and generated analysis artifacts.

## Files

- `labels.txt`: stable symbolic names for known ROM and RAM addresses
- `worklog.md`: chronological reverse engineering notes
- `ram-watch-template.md`: runtime variables to verify in an emulator

## Conventions

- ROM addresses use plain hexadecimal like `0x503A`.
- RAM addresses should be marked explicitly as RAM when first introduced.
- When an address has only partial confidence, suffix the label with `?`.
- Prefer small, verified notes over speculative bulk disassembly.

## Current Starting Points

- Reset/setup path begins at `0x0000`.
- RST `0x0038` jumps to `0x0100`.
- NMI `0x0066` jumps to `0x503A`.

## Banking Note

The ROM is `256 KiB`, so `z80dasm` cannot disassemble it as a single 16-bit image.
Work on it in `16 KiB` banks and track the intended visible CPU window for each bank.

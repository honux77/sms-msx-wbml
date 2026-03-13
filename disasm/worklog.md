# Reverse Engineering Worklog

## 2026-03-13

- Confirmed ROM SHA-1: `51715db7a49a18452292dadb2bba0108aa6d6402`
- Confirmed SMS header signature `TMR SEGA` at `0x7FF0`
- Observed reset/setup bytes at `0x0000`: `F3 31 7F C0 ED 56 18 61`
- Observed `JP 0x0100` at `0x0038`
- Observed `JP 0x503A` at `0x0066`
- Installed `z80dasm` and `openMSX`
- Generated 16 bank-local disassemblies under `disasm/generated/`
- Observed `0x0100` prologue saving all registers, reading from port `0xBF`, and dispatching a long per-frame call chain
- Observed `0x503A` as a short handler touching `0xC0A0`, `0xC090`, `0xC091`, and `0xC254`
- Early boot/init writes seen for `0xC000`, `0xFFFB`, `0xFFFC`, `0xFFFD`
- Identified `0x00D4` as a frame wait loop using `0xC096` as a semaphore set by the main thread and cleared in the IRQ path
- Identified `0x00E7` as a dispatch using `0xC090` as a top-level game state selector
- `0xC091` is read as a secondary dispatch/state value in multiple high-level flows
- `sub_02B9` reads controller port `0xDC` and updates input state in RAM around `0xC097`
- `sub_03FE` uploads shadow sprite attribute data from RAM `0xC300`/`0xC360` to VRAM `0x7F00`/`0x7F80`
- `sub_0459` builds sprite attribute data from object tables around `0xC400`, `0xC4C0`, `0xCA00`, and `0xCCC0`
- `sub_39A8`, `sub_3A45`, and `sub_3B37` are deferred VRAM update jobs gated by flags in `0xC0BE`, `0xC19A`, and `0xC1B0`
- `sub_07C8` iterates object tables and dispatches per-object update handlers
- `sub_1022` appears to be the main player update routine and runs with `IY = 0xC400`
- `0xC401` behaves like the player action/state selector used inside the player update state machine
- `0xC407` and `0xC40A` behave like player world X/Y coordinates
- `IY+0x07` and `IY+0x0A` are strong object-local coordinate fields; for the player object they align with `0xC407` and `0xC40A`
- `0xC413`/`0xC414` act like signed motion deltas; `sub_1962` applies them and updates derived position fields `0xC106`, `0xC107`, `0xC111`, `0xC112`
- `0xC111` and `0xC112` are likely player screen-space coordinates used for sprite upload in `sub_19F5`

## Next Verification Tasks

- Confirm whether `0x0100` is VBlank or generic IRQ work.
- Trace writes to RAM around `0xC000` during boot.
- Identify where stage setup begins after title or attract mode.
- Classify RAM around `0xC090` to `0xC0A0` as frame/event state.
- Verify `0xC097`/`0xC098` against live controller input in an emulator.
- Confirm whether state `1` at `0x0E34` is the first playable setup path.
- Verify that `0xC400` is the player object and map `IY` field offsets to semantics.
- Confirm `0xC407`/`0xC40A` and `0xC111`/`0xC112` against live movement.

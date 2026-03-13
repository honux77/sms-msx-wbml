# MSX2+ Skeleton

This repository now includes a minimal MSX cartridge ROM skeleton built with `sjasmplus`.

## Files

- `src/main.asm`: cartridge entry and minimal frame loop
- `Makefile`: build and run targets

## Build

```sh
make
```

Output:

- `build/wbml-msx2p.rom`
- `build/main.lst`
- `build/main.sym`

## Run

```sh
make run
```

Current behavior:

- boots as a cartridge ROM
- switches to `SCREEN 1`
- initializes VRAM name, color, pattern, sprite pattern, and sprite attribute data
- polls joystick and trigger state every frame
- updates a player-object RAM block with facing, action, timer, coordinates, and trigger-edge input
- renders both a coarse tile marker and a sprite marker that move with the stick
- changes sprite color by player action to make state transitions visible during bring-up

## Why This Exists

This ROM is not the port yet. It is the lowest-risk bring-up step for:

- confirming the assembler toolchain
- validating cartridge boot on MSX2+
- testing a VDP-oriented frame-loop structure
- establishing a place to integrate future input, VRAM, and game-state modules

## Next Steps

1. Replace BIOS-heavy rendering with direct VDP helpers and shadow buffers.
2. Define RAM layout for player state, map state, and sprite shadow buffers.
3. Split the current single-file runtime into `vdp`, `input`, and `game` modules.
4. Replace the temporary player-state values with a port-oriented object/state model derived from the SMS analysis.

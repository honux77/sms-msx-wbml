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
- sets a simple text screen
- prints a startup banner
- polls joystick and trigger state every frame

## Why This Exists

This ROM is not the port yet. It is the lowest-risk bring-up step for:

- confirming the assembler toolchain
- validating cartridge boot on MSX2+
- testing frame-loop structure
- establishing a place to integrate future input, VRAM, and game-state modules

## Next Steps

1. Replace text-mode output with an explicit VDP initialization layer.
2. Add a structured frame loop with input, simulation, and render phases.
3. Define RAM layout for player state, map state, and sprite shadow buffers.
4. Add a simple player marker in VRAM before attempting map rendering.

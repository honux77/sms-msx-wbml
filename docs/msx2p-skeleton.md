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
- updates a player-object RAM block with facing, action, timer, velocity, flags, and coordinates
- renders a sprite marker that reflects action state changes during bring-up
- loads stage background, collision, and spawn data from `src/stage01.asm`
- supports jump, gravity, landing, wall collision, ceiling collision, and respawn after falling off the stage

## Why This Exists

This ROM is not the port yet. It is the lowest-risk bring-up step for:

- confirming the assembler toolchain
- validating cartridge boot on MSX2+
- testing a VDP-oriented frame-loop structure
- establishing a place to integrate future input, VRAM, and game-state modules

## Next Steps

1. Replace BIOS-heavy rendering with direct VDP helpers and a more explicit shadow-buffer model.
2. Add a stage loader layer that can switch background, collision, and spawn data.
3. Extend the player model with attack hitboxes and basic enemy interaction.
4. Replace placeholder stage data with SMS-derived map and collision data.

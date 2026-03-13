# Wonder Boy in Monster Land SMS ROM Map

Source ROM:
- `sms-bin/Wonder Boy in Monster Land (UE) (V1.1) [!].sms`
- SHA-1: `51715db7a49a18452292dadb2bba0108aa6d6402`
- Size: `262144 bytes (256 KiB)`

## Header

Observed at `0x7FF0`:

```
54 4D 52 20 53 45 47 41 00 00 B2 10 07 70 01 40
```

Decoded notes:
- Signature: `TMR SEGA`
- Revision marker in header appears to match `Rev.01`
- Product/version/region bytes still need to be decoded against the SMS header spec

## Known Facts

- ROM is a Sega Master System cartridge image.
- Reset vector starts at `0x0000`.
- `0x0038` contains `JP 0x0100`, which is a strong candidate for the main interrupt entry.
- `0x0066` contains `JP 0x503A`, which is a strong candidate for the NMI entry.
- Banking model is not confirmed yet.
- No extracted assets or labels exist yet in this repository.

## Early Code Observations

### `0x0000`

```
F3 31 7F C0 ED 56 18 61
```

Initial interpretation:
- `DI`
- `LD SP,0xC07F`
- `IM 1`
- relative jump forward into setup code

### `0x0038`

```
C3 00 01
```

Initial interpretation:
- `JP 0x0100`

### `0x0066`

```
C3 3A 50
```

Initial interpretation:
- `JP 0x503A`

### `0x0100`

First bytes:

```
F3 F5 DB BF E5 C5 D5 DD E5 FD E5 3A 96 C0 B7 28
```

Initial interpretation:
- Interrupt-style prologue: disable interrupts and save registers
- Reads from VDP-related port `0xBF`
- Appears to dispatch a per-frame chain of subsystem updates
- Clears `0xC096` before returning, which matches a frame semaphore model

### `0x503A`

First bytes:

```
F5 3A A0 C0 B7 20 1F 3A 90 C0 3D 20 16 3A 91 C0
```

Initial interpretation:
- Short handler that tests and updates RAM around `0xC090` to `0xC0A0`
- Strong candidate for NMI or asynchronous event handling

## Confirmed Runtime Structure

- `0x00D4`: main thread waits for a frame by setting `0xC096 = 1` and spinning until the interrupt path clears it.
- `0x00E7`: main state dispatch keyed by `0xC090`.
- `0xC091`: secondary state/submode variable used by multiple state handlers.
- `0x02B9`: controller polling routine; reads port `0xDC` and updates RAM around `0xC097`.
- `0x03FE`: uploads sprite attribute shadow buffers from RAM `0xC300` and `0xC360` into VRAM `0x7F00` and `0x7F80`.
- `0x0459`: builds sprite attribute data from object tables in RAM.
- `0x07C8`: iterates object tables and dispatches per-object handlers.
- `0x1022`: likely main player update routine, running on object entry `0xC400`.

## Observed State Values

These are observations from static analysis only and still need emulator verification.

- `0xC090 = 2` is set after early boot setup at `0x00CF`.
- `0xC090 = 1` is set by the handler at `0x0E34`, which also initializes several gameplay-facing RAM fields.
- `0xC090 = 5` is written at `0x0650`.
- `0xC090 = 4` is written at `0x0658` and is treated specially by input and dispatch code.
- `0xC090 = 0` is written at `0x0162` and `0x36EB`.

## Player Runtime Candidates

These are still hypotheses from static analysis and need debugger confirmation.

- `0xC400`: player object base entry
- `0xC401`: player action/state
- `0xC407`: player world X
- `0xC40A`: player world Y
- `0xC413`/`0xC414`: signed motion delta, likely vertical
- `0xC111`/`0xC112`: sprite upload coordinates, likely player screen-space Y/X

## Analysis Targets

### Execution
- Reset entry point
- VBlank handler
- Main game loop
- Bank switching routine

### Data
- Pattern/tile data blocks
- Sprite pattern blocks
- Palette or color conversion tables
- Map or metatile definitions
- Text and message tables
- Item, enemy, and shop tables

### Runtime State
- Player coordinates and velocity
- HP, gold, equipment, and magic state
- Scroll position
- Enemy slots and state machine variables
- Stage transition state

## Next Pass

1. Identify executable regions and likely data blocks.
2. Find the first-stage map load path.
3. Trace player position writes during gameplay.
4. Confirm whether any data is compressed.

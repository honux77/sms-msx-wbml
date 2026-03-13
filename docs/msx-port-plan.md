# MSX2+ Port Plan

## Goal

Recreate the Sega Master System version of *Wonder Boy in Monster Land* for MSX2+ with matching gameplay rules and a platform-appropriate engine.

## Working Assumptions

- The port will be a clean-room style reimplementation informed by ROM analysis.
- The target CPU remains Z80, but rendering, memory layout, and I/O will be redesigned for MSX2+ hardware.
- Gameplay accuracy has priority over perfect low-level equivalence.

## Phases

### Phase 1: Reverse Engineering Baseline
- Record ROM metadata and header details.
- Locate core code paths: reset, interrupts, main loop, map loading.
- Identify asset and table regions.
- Produce notes for key RAM/state variables observed in emulation.

Exit criteria:
- We know where the main loop starts.
- We can name the most important data blocks and runtime variables.

### Phase 2: Asset and Data Extraction
- Build scripts to extract candidate tile, sprite, map, and text data.
- Validate extracted data against emulator screenshots.
- Document compression or encoding schemes if present.

Exit criteria:
- First stage background and player graphics can be exported in a reusable format.

### Phase 3: MSX2+ Runtime Skeleton
- Create a bootable MSX2+ program with interrupt setup, VRAM init, input read, and a simple frame loop.
- Add a tile renderer and sprite upload path compatible with the chosen memory map.
- Define portable data formats for maps and entities.

Exit criteria:
- A test scene renders on MSX2+ and accepts player input.

Current status:
- A minimal `sjasmplus`-built cartridge ROM skeleton exists and boots through BIOS-oriented startup code.
- The current skeleton now has a simple VDP-oriented frame loop with tile and sprite marker rendering.
- Rendering still relies on BIOS helpers and is not yet using a fully game-ready shadow-buffer architecture.
- Background, collision, and spawn data are now separated into a stage data file instead of being hardcoded directly in logic.
- The player runtime now supports jump, gravity, landing, wall collision, ceiling collision, and respawn to stage spawn.

### Phase 4: Vertical Slice
- Implement first-stage map streaming or loading.
- Implement player movement, collision, attack, one enemy, and basic HUD.
- Tune timing against the SMS original.

Exit criteria:
- First playable section feels recognizably correct.

### Phase 5: Full Content Port
- Add all stages, enemies, shops, bosses, text, and progression logic.
- Integrate audio.
- Test difficulty and progression parity.

Exit criteria:
- Full game can be completed on MSX2+.

## Technical Workstreams

### Reverse Engineering
- Disassembly notes
- RAM watch tables
- Data format decoding

### Engine
- Main loop
- Entity system
- Collision
- Scroll and rendering
- HUD/UI
- Sound

### Tooling
- ROM metadata dump
- Asset extraction
- Build pipeline

### Validation
- Side-by-side gameplay checks
- Timing comparisons
- Regression checklist by stage/system

## Immediate Tasks

1. Validate the current stage platforms and collision feel in `openMSX`.
2. Add a stage loader layer so map/collision/spawn data can switch per stage.
3. Identify stage 1 map and player state variables in the SMS ROM.
4. Start replacing placeholder tile art and collision with extracted SMS-derived data.

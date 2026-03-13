# SMS Runtime Verification Checklist

Use this checklist in an SMS emulator with a debugger, RAM watch window, and breakpoints.

## Goal

Confirm the current static-analysis hypotheses for:

- main mode and submode state
- controller bit layout
- player object base and field layout
- player world coordinates vs. screen coordinates
- jump / attack / collision state transitions

## Priority Watch List

Add these RAM addresses first.

| Address | Expected Meaning | Why It Matters |
| --- | --- | --- |
| `0xC090` | main game state | top-level dispatch at `0x00E7` |
| `0xC091` | substate / modal state | menu, event, or object gating |
| `0xC096` | frame semaphore | confirms main-thread/IRQ handshake |
| `0xC097` | input hold bits | current controller state |
| `0xC098` | input edge bits | pressed-this-frame state |
| `0xC401` | player action state | core player state machine |
| `0xC407` | player world X | candidate horizontal position |
| `0xC40A` | player world Y | candidate vertical position |
| `0xC111` | player screen Y | sprite upload candidate |
| `0xC112` | player screen X | sprite upload candidate |
| `0xC413` | player delta low byte | motion/jump candidate |
| `0xC414` | player delta high byte | motion/jump sign and carry |

## Optional Watch List

Use these once the core list is stable.

| Address | Expected Meaning |
| --- | --- |
| `0xC095` | area / room / stage-local mode |
| `0xC106` | world/camera X coarse value |
| `0xC107` | derived coarse X helper |
| `0xC105` | sprite update request flag |
| `0xC113` | axis selector for sprite upload |
| `0xC254` | system or scene status |

## Session 1: Boot to Gameplay

1. Start from power-on and let the game reach the first controllable gameplay segment.
2. Record every value observed in `0xC090` during boot, title, transition, and gameplay.
3. Record every value observed in `0xC091` during the same path.
4. Note the exact moment when control is handed to the player.

Expected outcomes:

- `0xC090 = 2` should appear during early boot/setup.
- `0xC090 = 1` is expected near first playable setup.
- `0xC091` should drop to `0` when gameplay becomes fully interactive.

## Session 2: Input Bit Mapping

Keep the player standing still in a safe area and press one input at a time.

Tests:

1. No input for 2 seconds.
2. Hold left only.
3. Hold right only.
4. Tap jump only.
5. Tap attack only.
6. Hold left + jump.
7. Hold right + attack.

Record:

- `0xC097` value while held
- `0xC098` value on the first pressed frame
- resulting `0xC401` value

Expected outcomes:

- left/right should appear in `0xC097 & 0x0C`
- jump should affect `bit 4`
- attack should affect `bit 5`

## Session 3: Position Verification

Walk left and right without jumping.

Record:

- `0xC407`
- `0xC40A`
- `0xC111`
- `0xC112`

Expected outcomes:

- horizontal walking changes `0xC407`
- `0xC40A` stays mostly stable on flat ground
- `0xC112` tracks player sprite X
- `0xC111` tracks player sprite Y

Interpretation rule:

- If `0xC407` changes while the player moves but `0xC112` only changes with camera motion, `0xC407` is world-space and `0xC112` is screen-space.

## Session 4: Jump / Fall Verification

Perform short jump, full jump, walk-off ledge, and landing.

Record:

- `0xC401`
- `0xC413`
- `0xC414`
- `0xC40A`
- `0xC111`

Expected outcomes:

- jump start should set a distinct `0xC401` state
- `0xC413`/`0xC414` should change sign or magnitude across ascent/descent
- `0xC40A` and `0xC111` should move consistently with vertical motion

## Session 5: Attack Verification

Attack while standing, walking, and jumping if allowed.

Record:

- `0xC401`
- `0xC098`
- `0xC097`
- any temporary change to `0xC091`

Expected outcomes:

- attack button edge should trigger a new `0xC401` state
- `0xC098` should pulse on the first frame of attack input

## Session 6: Collision and Transition Verification

Walk into walls, approach doors or shops, and trigger a room transition if possible.

Record:

- `0xC401`
- `0xC090`
- `0xC091`
- `0xC095`
- `0xC407`
- `0xC40A`

Expected outcomes:

- wall contact should clamp coordinate changes without corrupting state
- room or modal transitions should produce `0xC091` changes before `0xC090` changes

## Suggested Breakpoints

If the emulator supports execution breakpoints, add these ROM addresses.

| Address | Purpose |
| --- | --- |
| `0x0100` | frame/IRQ handler |
| `0x02B9` | controller poll |
| `0x07C8` | object update pass |
| `0x1022` | player update |
| `0x1738` | forward collision check |
| `0x1808` | jump-button handling |
| `0x1861` | attack-button handling |
| `0x1962` | vertical motion application |

## Logging Template

Use one row per observed event.

| Scene | Input | `C090` | `C091` | `C097` | `C098` | `C401` | `C407` | `C40A` | `C111` | `C112` | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| first field | idle |  |  |  |  |  |  |  |  |  |  |

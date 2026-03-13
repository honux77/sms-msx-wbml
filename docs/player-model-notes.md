# Player Model Notes

This file is a staging area for turning debugger observations into a stable player model.

## Current Hypothesis

- Object base: `0xC400`
- State field: `0xC401`
- Local X field: `IY+0x07`
- Local Y field: `IY+0x0A`
- World X alias: `0xC407`
- World Y alias: `0xC40A`
- Motion delta: `0xC413`/`0xC414`
- Screen Y: `0xC111`
- Screen X: `0xC112`

## Candidate Input Bits

- `0xC097 & 0x0C`: left/right
- `0xC098 bit 4`: jump edge candidate
- `0xC098 bit 5`: attack edge candidate
- `0xC097 bit 5`: sustained attack candidate

## Questions To Resolve

1. Does `0xC401` encode both facing direction and action, or only action?
2. Are `0xC111`/`0xC112` final sprite coordinates or pre-camera values?
3. Is `0xC413`/`0xC414` strictly vertical velocity, or a generic motion vector reused by state handlers?
4. Which `0xC401` values correspond to idle, walk-left, walk-right, jump, fall, attack, damage, and door/shop interaction?

## Fill-In Table

| `0xC401` value | Observed behavior | Notes |
| --- | --- | --- |
| `0x01` |  |  |
| `0x02` |  |  |
| `0x03` |  |  |
| `0x04` |  |  |
| `0x05` |  |  |
| `0x06` |  |  |
| `0x07` |  |  |
| `0x08` |  |  |
| `0x09` |  |  |
| `0x0A` |  |  |
| `0x0B` |  |  |
| `0x0C` |  |  |

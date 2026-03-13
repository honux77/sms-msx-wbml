# Game Systems Breakdown

This file tracks the game-level behavior that must survive the MSX2+ port.

## Core Systems

### Player
- Horizontal movement
- Jump, fall, and gravity
- Attack and hit detection
- Damage, knockback, and invulnerability

### World
- Side scrolling
- Tile collision
- Doors, shops, and scene transitions
- Stage scripting and progression gates

### Enemies
- Spawn rules
- Update cadence
- AI/state machine per enemy type
- Projectile behavior where applicable

### Economy and Progression
- Gold collection
- Equipment purchase/equip flow
- Magic acquisition and use
- Life/continue behavior

### UI
- HUD layout
- Dialog and shop text
- Inventory and status display

### Audio
- Music sequencing
- SFX triggers
- Priority rules when music and SFX overlap

## Port Priorities

### Must Match Closely
- Player movement feel
- Collision rules
- Enemy timing and hit windows
- Stage progression logic
- Shop pricing and item behavior

### Can Be Adapted
- Sprite composition details
- Some animation cadence if required by VRAM bandwidth
- Sound driver implementation

### Deferred Until Core Loop Works
- Music fidelity
- Optional visual flourishes
- Intro/ending polish

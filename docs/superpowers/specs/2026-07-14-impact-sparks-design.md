# Spec: Impact Sparks Feature

## Goal
Add impact spark particles when a player successfully kicks an enemy.

## Design Details
- On kick hit in [game.gd](file:///c:/dev/kickdude/scenes/game/game.gd), spawn a dynamic `CPUParticles3D` node at the kicked enemy's current global position.
- Configure particles:
  - 12-18 particles.
  - Explosive emission (`explosiveness = 1.0`, `one_shot = true`).
  - Velocity: upward and outward.
  - Color: Gold/yellow (`Color(1.0, 0.8, 0.0)`).
  - Material: Unshaded for high brightness.
  - Auto-destruction: queue_free after particle lifetime completes.

## Verification Plan
- Launch game, kick enemies, verify gold sparks spawn at the kick impact location and clean themselves up.

# Impact Sparks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Spawn a CPUParticles3D spark explosion at an enemy's position when they are kicked.

**Architecture:**
- Inside [game.gd](file:///c:/dev/kickdude/scenes/game/game.gd), create `spawn_sparks(pos: Vector3)` to construct a temporary `CPUParticles3D` system.
- Call `spawn_sparks(enemy.global_position)` inside `_on_enemy_kicked` callback.

**Architecture Diagram:**

```mermaid
graph TD
    Player[Player] -->|enemy_kicked signal| Game[Game Scene]
    Game -->|spawns| Sparks[CPUParticles3D]
```

**Tech Stack:** Godot 4.6 GDScript

---

### Task 1: Add Spark Spawning Method to Game Controller

**Files:**
- Modify: `c:/dev/kickdude/scenes/game/game.gd`

- [ ] **Step 1: Add spawn_sparks method to game.gd**

Add the following method to [game.gd](file:///c:/dev/kickdude/scenes/game/game.gd):

```gdscript
func spawn_sparks(pos: Vector3):
	var particles = CPUParticles3D.new()
	particles.emitting = true
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 15
	particles.lifetime = 0.4
	particles.direction = Vector3.UP
	particles.spread = 180.0
	particles.gravity = Vector3(0, -9.8, 0)
	particles.initial_velocity_min = 4.0
	particles.initial_velocity_max = 8.0
	
	var mat = StandardMaterial3D.new()
	mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.8, 0.0) # Gold sparks
	particles.material_override = mat
	
	var box = BoxMesh.new()
	box.size = Vector3(0.08, 0.08, 0.08)
	particles.mesh = box
	
	add_child(particles)
	particles.global_position = pos + Vector3(0, 0.8, 0) # Offset to enemy torso height
	
	get_tree().create_timer(particles.lifetime + 0.1).timeout.connect(particles.queue_free)
```

- [ ] **Step 2: Trigger spawn_sparks in _on_enemy_kicked**

Modify `_on_enemy_kicked` in [game.gd](file:///c:/dev/kickdude/scenes/game/game.gd):

```diff
 func _on_enemy_kicked(enemy):
 	score += 1
 	combo += 1
 	combo_timer = COMBO_DURATION
 	Global.current_score = score
 	
 	update_hud()
+	spawn_sparks(enemy.global_position)
```

- [ ] **Step 3: Commit changes**

Run:
```powershell
git add scenes/game/game.gd; git commit -m "feat: add impact sparks to kicked enemies"
```

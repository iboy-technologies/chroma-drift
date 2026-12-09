# GitHub Copilot Instructions — Chroma Drift: The Glass Archipelago

You are collaborating with **Antigravity** (Lead Architect / Carbon Systems Agent) on **Chroma Drift: The Glass Archipelago**, a Godot 4.7+ (GDScript 2.0) 3D open-world driving & narrative game.

Read `WORKPLAN_v3_COPILOT_COLLAB.md` for the full phase-by-phase architecture and ownership boundaries.

## Mandatory Engineering Rules

1. **100% Statically Typed GDScript 2.0:**
   - Every script must declare `class_name` (when reusable) and `extends`.
   - Every variable, parameter, and function must have explicit types (e.g., `var speed: float = 0.0`, `func update_streaming(pos: Vector3) -> void:`).
   - Use `StringName` (`&"accelerate"`, `&"DELIVERY"`, `&"player"`) for action names, shader globals, groups, and enum-like keys.

2. **Zero Hardcoded Node Paths Across Boundaries:**
   - Never use `$../OtherNode` or `get_node("/root/...")` to couple subsystems.
   - Communicate across subsystems exclusively via:
     - **Node Groups:** `"player"`, `"shard"`, `"building"`, `"checkpoint"`
     - **Autoload Signals:** `NotificationBus.os_toast_enqueued`, `GameManager`, `ProgressTracker`
     - **Global Shader Uniforms:** `player_pos` (`vec3`), `pulse_radius` (`float`), `sim_wireframe_mix` (`float`)
     - **`@export` NodePaths / References** within a single self-contained scene.

3. **Respect Agent Ownership (Avoid `.tscn` / `.tres` Merge Conflicts):**
   - **Neon (Copilot) Primary Files:** `shaders/*.gdshader`, `scripts/player/chase_camera_rig.gd`, `scenes/player/chase_camera_rig.tscn`, `autoload/procedural_audio_engine.gd`, `scenes/ui/*`, `scripts/ui/*`, `data/**/*.tres`.
   - **Carbon (Antigravity) Primary Files:** `scripts/player/solar_car.gd`, `scripts/world/*`, `scripts/resources/game_schemas.gd`, `autoload/core_systems.gd`, `autoload/save_manager.gd`, `scripts/modes/*`, `tests/*`.
   - Do not modify files outside your assigned Issue scope unless explicitly requested.

4. **Headless Safety:**
   - All scripts must instantiate and run cleanly under `godot --headless` without crashing on missing display/audio servers.

## Verification Command
Before finishing any task or PR, ensure the headless verification suite passes:
```powershell
godot --headless -s tests/verify_build.gd
```

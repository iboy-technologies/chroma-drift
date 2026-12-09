# CHROMA DRIFT: THE GLASS ARCHIPELAGO — Production Workplan v3.0
**Tuned for Dual-Agent Co-Development: Antigravity + GitHub Copilot (Local & GitHub Cloud)**

---

## 1. Collaboration Architecture: Antigravity × GitHub Copilot

This workplan upgrades the v2.0 blueprint ([Chroma_Drift_Godot_Production_Plan-v2_261209_124059.pdf](file:///c:/Users/DANNY/Documents/chroma%20drift/Chroma_Drift_Godot_Production_Plan-v2_261209_124059.pdf)) into an execution-ready, stage-by-stage engineering plan. It maps the blueprint's **Carbon (Systems)** and **Neon (Creative/UX)** split onto **Antigravity** and **GitHub Copilot** so both agents can build in parallel without `.tscn` / `.tres` merge conflicts or broken node paths.

### 1.1 Agent Role Mapping

| Role | Primary Agent | Owned Subsystems | Collaboration Mode |
| :--- | :--- | :--- | :--- |
| **Lead Architect & Carbon (Systems/CI)** | **Antigravity** | Repo scaffolding, typed schemas (`game_schemas.gd`), Autoloads (`GameManager`, `ProgressTracker`, `NotificationBus`, `InventoryManager`), `ChunkStreamer`, `ObjectPool`, `SolarCar` physics, `tests/verify_build.gd`, branch integration & PR verification | Runs headless Godot CLI tests, reviews/merges Copilot PRs or local branches, maintains `.github/copilot-instructions.md` |
| **Neon (Shaders/UX/Audio) & Content** | **GitHub Copilot** | GLSL shaders (`lumenite_glass.gdshader`, `memory_tide.gdshader`, salt crust, car paint), `ChaseCameraRig`, `ProceduralAudioEngine`, HUD / OS Toast UI scenes, `.tres` data catalogs (12 Contracts, 6 Tracks, Upgrades, 24 Shards, Lore Logs) | Works from scoped GitHub Issues / PRs (via GitHub Copilot Coding Agent) or locally in IDE/CLI on non-overlapping files |

### 1.2 Two Supported Collaboration Workflows

> [!NOTE]
> **Environment Status (Checked):** `git` is available on this machine, `gh` (GitHub CLI) is not yet installed, and `c:\Users\DANNY\Documents\chroma drift` is not yet initialized as a git repository. Both workflows below are supported; **Workflow A** is active immediately, and **Workflow B** unlocks as soon as you push to a GitHub remote.

#### Workflow A: Local PC Hybrid (Zero-Setup, Works Immediately)
1. **Shared Local Repo, Separate Branches:** Antigravity initializes git and creates feature branches (`feat/carbon-*` for systems, `feat/neon-*` for shaders/UI/content).
2. **File-Ownership Lock:** Antigravity and local GitHub Copilot (in VS Code / Copilot CLI) never edit the same `.tscn` or `.gd` file simultaneously. All cross-agent communication uses **Autoload Signals**, **Node Groups** (`"player"`, `"shard"`, `"building"`, `"checkpoint"`), and **Global Shader Uniforms** (`player_pos`, `pulse_radius`, `sim_wireframe_mix`).
3. **Local Gate:** Before any branch merges to `main`, Antigravity runs:
   ```powershell
   godot --headless --check-only -s tests/verify_build.gd
   godot --headless -s tests/verify_build.gd
   ```

#### Workflow B: Direct GitHub Cloud Collaboration (Recommended for Async Parallelism)
1. **GitHub Remote + Copilot Coding Agent:** Push the repo to GitHub. Assign scoped Issues (tagged `copilot` + `phase-X`) to GitHub Copilot on GitHub.com; Copilot opens draft PRs automatically.
2. **Automated CI Gate (`.github/workflows/godot-ci.yml`):** Every PR from Copilot or Antigravity triggers headless Godot 4.3+ verification in GitHub Actions.
3. **Antigravity Review & Integration:** Antigravity pulls Copilot's PR branch, verifies scene/resource integrity locally, resolves any schema mismatches, and merges. (Installing `gh` CLI via `winget install GitHub.cli` lets Antigravity also manage Issues/PRs directly from terminal.)

### 1.3 Non-Negotiable Engineering Contracts (For `.github/copilot-instructions.md`)
Every file written by either Antigravity or GitHub Copilot **must** obey:
1. **100% Statically Typed GDScript 2.0:** `class_name`, explicit parameter types, explicit return types (`-> void`, `-> float`), and `StringName` (`&"accelerate"`, `&"DELIVERY"`) for hot-path identifiers.
2. **Zero Hardcoded Node Paths:** Never use `$../SomeNode` or `get_node("/root/World/...")` across subsystem boundaries. Use `@export` node references, Node Groups, or Autoload Signals.
3. **Headless-Safe Initialization:** Scripts must not crash when instantiated under `godot --headless` (guard visual/audio-only calls if `DisplayServer.get_name() == "headless"` where needed).
4. **Data-Driven Content:** All Contracts, Tracks, Upgrade Parts, and Lore Logs must be `.tres` resources inheriting from `scripts/resources/game_schemas.gd`.

---

## 2. Stage-by-Stage Production Workplan

---

### Phase 0: Repository, CI Harness & Copilot Grounding (Days 1–2)
**Goal:** Establish the Godot 4.3+ project skeleton, Git repository, GitHub Actions headless CI, and Copilot instruction files so both agents share identical contracts from commit #1.

#### Deliverables & Exact File Paths
- `project.godot` (Godot 4.3+, InputMap actions: `accelerate`, `brake`, `steer_left`, `steer_right`, `handbrake`, `boost`, `resonance_horn`; Global Shader Uniforms: `player_pos` `vec3`, `pulse_radius` `float`, `sim_wireframe_mix` `float`; Autoloads registered)
- `.gitignore` (Godot 4 standard: `.godot/`, `*.tmp`, `export_presets.cfg`)
- `.github/copilot-instructions.md` (Codifies GDScript 2.0 typing, zero hardcoded paths, signal/group contracts, and test commands)
- `.github/ISSUE_TEMPLATE/copilot_task.md` (Structured issue template: Scope, Owned Files, Handoff Contract, Headless Acceptance Criteria)
- `.github/workflows/godot-ci.yml` (Runs `godot --headless -s tests/verify_build.gd` on push/PR)
- `tests/verify_build.gd` (Initial SceneTree test runner with assertion helper & exit codes `0` / `1`)

#### Agent Split
| Task | Owner | Notes |
| :--- | :--- | :--- |
| Initialize Git repo, `project.godot`, InputMap, Global Shader Uniforms | **Antigravity** | Ensures exact uniform names (`player_pos`, `pulse_radius`, `sim_wireframe_mix`) |
| Author `.github/copilot-instructions.md` & Issue templates | **Antigravity** | Tuned so Copilot writes compliant Godot 4.3+ code |
| Verify local `godot --headless` & push initial `main` branch | **Antigravity + User** | User connects GitHub remote if using Workflow B |

#### Verification Gate (Phase 0)
- `godot --headless -s tests/verify_build.gd` exits with code `0` and prints `[CI] ALL ASSERTIONS PASSED. Exit 0.`

---

### Phase 1: Core Physics, Spatial Streaming & Tidal Buffer (Weeks 1–2)
**Goal:** Deliver a responsive 60+ FPS greybox driving loop across a 3×3 km streamed archipelago with 4-wheel raycast suspension, object pooling, dynamic chase camera, and the 10-minute tidal cycle.

#### Deliverables & Exact File Paths
- **Carbon (Antigravity):**
  - `scripts/player/solar_car.gd` (`class_name SolarCar extends RigidBody3D`)
  - `scripts/world/chunk_streamer.gd` (`class_name ChunkStreamer extends Node3D`)
  - `scripts/world/object_pool.gd` (`class_name ObjectPool extends Node`)
  - `scripts/world/tidal_manager.gd` (`class_name TidalManager extends Node3D` — 10-min cycle curve, flood threshold `3.8 m`, peak `4.8 m`)
  - `scenes/solar_car.tscn` (RigidBody3D + 4 `RayCast3D` wheels + collision + group `"player"`)
  - `scenes/world/world_root.tscn` (Greybox 5-zone topology: Solis Cay, North Salt Flats, Prism Docks, Sunken Causeway, Core Lighthouse)
- **Neon (GitHub Copilot):**
  - `scripts/player/chase_camera_rig.gd` (`class_name ChaseCameraRig extends Node3D`)
  - `scenes/player/chase_camera_rig.tscn` (`SpringArm3D` + `Camera3D`)
  - `scenes/world/chunks/chunk_template.tscn` (500×500 m greybox terrain tile with collision layer & surface friction metadata)
  - `scripts/vfx/drift_particles_pool_item.gd` (Pooled skid/dust VFX stub)

#### Granular Sub-Tasks
1. **Raycast Suspension & Drift Physics (`solar_car.gd`):**
   - Implement 4-wheel `RayCast3D` spring-damper force: `comp = 1.0 - (hit_dist / rest_length)`, `spring_f = comp * stiffness - rel_vel * damping`.
   - Implement lateral slip friction with surface multiplier `mu` (Salt Flat vs. Wet Causeway) and handbrake grip scalar (`0.45` when drifting).
   - Implement Solar + Drift battery regeneration: `-28.0 * delta` when boosting; `+(3.5 + drift_bonus) * regen_rate * delta` otherwise (`drift_bonus = 12.0` when drifting at speed `> 15.0`).
   - Implement Resonance Horn pulse broadcast: increments `pulse_radius` at `28.0 m/s` up to `35.0 m` (or `55.0 m` with `Harmonic Sub-Woofer`), updating `RenderingServer.global_shader_parameter_set(&"player_pos", ...)` and `&"pulse_radius"`.
2. **3×3 Spatial Chunk Streamer (`chunk_streamer.gd`):**
   - Divide 3×3 km world into `500.0 m` cells (`Vector2i`).
   - On cell change, compute 3×3 `desired` dictionary (`active_radius = 1`), `queue_free()` out-of-range chunks, and load newly entered chunks.
   - Add async/deferred loading option (`ResourceLoader.load_threaded_request`) to prevent frame hitches.
3. **Object Pool (`object_pool.gd`):**
   - Pre-allocate pools for checkpoint gates, drift dust particles, acoustic ring decals, and shard pickup VFX.
   - Expose `acquire(pool_id: StringName) -> Node` and `release(pool_id: StringName, node: Node) -> void`.
4. **Chase Camera (`chase_camera_rig.gd` — Copilot Issue #1):**
   - Critically damped position lerp (`1.0 - exp(-12.0 * delta)`).
   - Speed-responsive FOV (`72.0` to `95.0`) and `spring_length` (`5.5` to `7.3`).
   - Trauma decay (`maxf(0.0, trauma - 1.5 * delta)`) driving `camera.h_offset` / `v_offset`.
5. **10-Minute Tidal Cycle (`tidal_manager.gd`):**
   - Model 600-second cycle with flood threshold at `y = 3.8 m` (min 4–6) and peak `~4.8 m`, emitting `tide_level_changed(height_m: float, is_flooded: bool)`.

#### Verification Gate (Phase 1)
Extend `tests/verify_build.gd` to assert:
- `SolarCar` instantiates with `max_engine_force == 2800.0`, `boost_charge == 100.0`, and 4 wheel raycasts.
- Simulating 60 physics frames of throttle increases `linear_velocity.length() > 0.0`; simulating boost drains `boost_charge`; simulating drift regenerates `boost_charge`.
- `ChunkStreamer.update_streaming(Vector3.ZERO)` loads exactly 9 chunks (`3×3`), and moving to `(600, 0, 0)` unloads 3 old chunks and loads 3 new chunks without orphans.
- `ObjectPool` acquire/release returns the same instance without leaks.

---

### Phase 2: Autoloads, Data Schemas, Persistence & OS UI (Weeks 3–4)
**Goal:** Build the progression brain (`ProgressTracker`), typed resource schemas, JSON save/load, garage upgrade application, and the diegetic OS Toast notification system.

#### Deliverables & Exact File Paths
- **Carbon (Antigravity):**
  - `scripts/resources/game_schemas.gd` (`ContractResource`, `TrackResource`, `PartResource`, `LoreLogResource`, `ShardResource`)
  - `autoload/core_systems.gd` (`GameManager`, `ProgressTracker`, `NotificationBus`, `InventoryManager`)
  - `autoload/save_manager.gd` (`SaveManager` — atomic JSON serialization to `user://save_slot_0.json`)
- **Neon (GitHub Copilot):**
  - `scenes/ui/hud_overlay.tscn` & `scripts/ui/hud_overlay.gd` (Speedometer, Boost bar, Tidal Buffer meter, Act indicator, Minimap/Zone label)
  - `scenes/ui/os_toast_banner.tscn` & `scripts/ui/os_toast_banner.gd` (Slide-in OS toast subscribing to `NotificationBus.os_toast_enqueued`, styled for `info`, `warn`, and `system_glitch`)
  - `scenes/ui/garage_inventory_ui.tscn` & `scripts/ui/garage_inventory_ui.gd` (Equip/purchase upgrades, display credits & reputation)

#### Granular Sub-Tasks
1. **Typed Resource Schemas (`game_schemas.gd`):**
   - Implement `ContractResource` (`id`, `title`, `contract_type` in `&"DELIVERY"`, `&"SCAVENGE"`, `&"RESONANCE_SCAN"`, `act_required`, `target_position`, `time_limit_sec`, `reward_credits`, `reward_reputation`).
   - Implement `PartResource` (`id`, `display_name`, `cost_credits`, `unlock_condition`, `stat_modifiers: Dictionary`).
   - Implement `TrackResource` (`id`, `display_name`, `checkpoints: Array[Vector3]`, `par_time_sec`, `reward_credits`, `act_required`).
   - Implement `LoreLogResource` (`id`, `title`, `vault_id`, `transcript_text`, `act_required`).
2. **Weighted Progression & Act Triggers (`ProgressTracker`):**
   - Implement exact formula:
     $$P_{\text{total}} = 40 \cdot \frac{S_{\text{col}}}{24} + 35 \cdot \frac{C_{\text{done}}}{12} + 15 \cdot \frac{Z_{\text{disc}}}{5} + 10 \cdot \frac{R_{\text{par}}}{6}$$
   - `evaluate_act_progression()`: unlocks Act II at `>= 30.0%` (`"FREQUENCY UNLOCKED"`) and Act III at `>= 70.0%` (`"ANOMALY DETECTED"`, sets `simulation_glitch_level = 0.65`, `sim_wireframe_mix = 0.45`).
3. **Diegetic OS Notification Bus (`NotificationBus` + Copilot UI Issue #2):**
   - `push(title, body, severity, duration)` maintains a `history` ring buffer of max 40 entries and emits `os_toast_enqueued`.
   - In Act III, probabilistic glitch rewrite (`randf() < simulation_glitch_level`) transforms severity to `&"system_glitch"`, wraps title in `[KERNEL_OVERRIDE // ...]`, and appends `:: VRAM_TIDAL_GC=ACTIVE`.
   - Copilot builds the slide-in `Tween` UI banner (`os_toast_banner.tscn`) that listens strictly to `NotificationBus.os_toast_enqueued`.
4. **JSON Save/Load & Garage Upgrades (`SaveManager` & `InventoryManager`):**
   - Serialize `discovered_zones`, `collected_shards`, `completed_contracts`, `race_best_times`, `credits`, `reputation`, `owned_parts`, `equipped_parts`, `act_stage`.
   - Recompute `SolarCar.current_stats` dynamically from base stats + equipped `PartResource` modifiers.

#### Verification Gate (Phase 2)
Extend `tests/verify_build.gd` to assert:
- Fresh `ProgressTracker` with 1/5 zones (`Solis Cay`) equals `3.0%` (`is_equal_approx`).
- Completing 24 shards + 12 contracts yields `>= 75.0%` and triggers `GameManager.act_stage == 3` and `sim_wireframe_mix == 0.45`.
- `SaveManager.save_game()` -> `SaveManager.load_game()` round-trips `credits`, `collected_shards`, and `race_best_times` identically.
- Equipping `Salt-Bite Cryo Tires` increases `SolarCar.current_stats["drift_grip"]` by `+0.18`.

---

### Phase 3: Shaders, Procedural Audio & Full Content Catalog (Weeks 5–6)
**Goal:** Replace greybox visuals and silence with custom GLSL shaders, procedural `AudioStreamGenerator` synth/foley, and the full Career/Race/Shard/Lore content catalog.

#### Deliverables & Exact File Paths
- **Neon (GitHub Copilot — Shaders & Audio):**
  - `shaders/lumenite_glass.gdshader` (Acoustic resonance alpha `0.88 -> 0.16`, Fresnel rim `#4FF2E6`, Act III `sim_wireframe_mix` grid emission)
  - `shaders/memory_tide.gdshader` (Deep Indigo `#090D24`, Scanline Foam `#5E60CE`, dual-scrolling normals, depth-intersection wireframe shoreline foam)
  - `shaders/salt_flat_crust.gdshader` (World-space triplanar mapping, Voronoi normal, roughness `0.78` dropping to `0.08` below `y = 3.8 m`)
  - `shaders/solar_ion_chassis.gdshader` (Iridescent Cobalt `#1B3B6F` to Amber `#FF9F1C`, Fresnel shift, battery-scaled emissive side strips)
  - `autoload/procedural_audio_engine.gd` (`ProceduralAudioEngine` using `AudioStreamGenerator`: dual-oscillator motor pitch from wheel RPM, filtered white-noise tire skid from `lateral_slip_ratio`, harmonic chimes on resonance pulse)
- **Carbon (Antigravity — Mission & Race Systems) + Copilot (Data Catalog `.tres`):**
  - `scripts/modes/contract_manager.gd` (Handles `DELIVERY`, `SCAVENGE`, `RESONANCE_SCAN` timers, waypoints, and rewards)
  - `scripts/modes/quick_race_manager.gd` (Checkpoint ring activation via `ObjectPool`, lap/run timer, Par time check, CR payout)
  - `data/parts/*.tres` (3+ upgrade parts: `Salt-Bite Cryo Tires`, `Dual-Junction Solar Array`, `Harmonic Sub-Woofer`)
  - `data/tracks/*.tres` (6 Quick Races including `Solis Salt Sprint`, `Prism Viaduct Loop`, `Tide-Run Gauntlet`)
  - `data/contracts/*.tres` (12 Career contracts across Acts I–III)
  - `data/shards/*.tres` & `data/lore/*.tres` (24 Prismatic Shards + Lore Logs including `Log #09: "Observer Culling"`)

#### Granular Sub-Tasks
1. **Shader Suite (Copilot Issues #3–#6):**
   - Each shader gets its own Copilot Issue with exact `uniform` names, color hex codes, and global uniforms (`player_pos`, `pulse_radius`, `sim_wireframe_mix`) so shaders compile cleanly in isolation.
   - Verify shader compilation in Godot headless/editor import pass (zero GLSL syntax errors).
2. **Procedural Audio (`procedural_audio_engine.gd` — Copilot Issue #7):**
   - Subscribes to `SolarCar` telemetry (via group `"player"` or signal) without modifying `solar_car.gd` physics.
   - Generates continuous buffer frames in `_process` using `AudioStreamGeneratorPlayback`.
3. **Career Contracts & Quick Races (`contract_manager.gd`, `quick_race_manager.gd`):**
   - Validate all 12 contracts, 6 tracks, 24 shards, and upgrade `.tres` files parse cleanly and have unique IDs.
   - Ensure `Tide-Run Gauntlet` fails/warns if `TidalManager` exceeds `3.8 m` flood threshold before finish.

#### Verification Gate (Phase 3)
Extend `tests/verify_build.gd` to assert:
- All `.gdshader` files load without shader compilation errors.
- Data integrity audit: `data/contracts/` has `12` valid `ContractResource` files, `data/tracks/` has `6` valid `TrackResource` files, `data/shards/` has `24` unique shard IDs, and all `PartResource` items have positive costs.
- `QuickRaceManager` awards Par bonus when simulated finish time `< par_time_sec` and updates `ProgressTracker.race_best_times`.

---

### Phase 4: Act III Twist, Core Lighthouse Breach & Full QA (Weeks 7–8)
**Goal:** Implement the Act III narrative climax (Core Lighthouse Master Save-State Terminal, diegetic frustum-culling reveal, kernel-hijack OS alerts, camera trauma FX) and pass a full 100% headless completion soak test.

#### Deliverables & Exact File Paths
- **Carbon + Neon (Co-Verification):**
  - `scenes/world/core_lighthouse_vault.tscn` & `scripts/world/core_lighthouse_terminal.gd` (Low-tide anomaly entry gate, Master Save-State Terminal interaction, triggers Act III ending sequence)
  - `scripts/world/lumenite_culling_validator.gd` (Diegetic frustum/resonance visibility logic for Lumenite vaults)
  - `shaders/act3_glitch_post.gdshader` (Optional screen-space scanline/chromatic glitch overlay driven by `GameManager.simulation_glitch_level`)
  - `tests/verify_full_run.gd` (End-to-end headless simulation: Act I -> Act II -> Act III -> 100% completion, save/load persistence, zero memory leaks/orphan nodes)

#### Granular Sub-Tasks
1. **Core Lighthouse Breach (`core_lighthouse_terminal.gd`):**
   - Gate entry behind `GameManager.act_stage >= 3` AND `TidalManager` low-tide window (`height_m < 3.8`).
   - On terminal breach, push Nadia's final kernel-override OS sequence (`NotificationBus.push`) and ramp `sim_wireframe_mix` from `0.45` to `1.0`.
2. **Camera Trauma & Glitch FX:**
   - Hook `NotificationBus.os_toast_enqueued` (when `severity == &"system_glitch"`) to `ChaseCameraRig.trauma += 0.45` and `act3_glitch_post.gdshader` intensity.
3. **100% Headless Completion & Soak Test (`tests/verify_full_run.gd`):**
   - Simulate discovering all 5 zones, collecting all 24 shards, completing all 12 contracts, beating Par on all 6 tracks -> assert `ProgressTracker.get_completion_percent() == 100.0`.
   - Assert zero orphan nodes (`Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) == 0`) after chunk streaming stress test.

#### Verification Gate (Phase 4 / Final Ship Gate)
- `godot --headless -s tests/verify_build.gd` -> Exit `0`
- `godot --headless -s tests/verify_full_run.gd` -> Exit `0`
- Manual playtest checklist in Godot Editor: 60+ FPS across 3×3 chunk boundaries, Resonance Horn reveals Prism Vault B (`Log #09`), Act III wireframe transition at 70%+, Core Lighthouse breach at low tide.

---

## 3. Ready-to-Use GitHub Copilot Collaboration Checklist

To start executing **Phase 0** right now:
1. **Initialize Git & Scaffold Phase 0:** Ask Antigravity to initialize the git repository, create `project.godot`, `.github/copilot-instructions.md`, `.github/workflows/godot-ci.yml`, and `tests/verify_build.gd`.
2. **Choose Sync Mode:**
   - **Local PC Hybrid:** Open this folder in VS Code with GitHub Copilot enabled; Antigravity and Copilot work on separate branches/owned files and verify with `tests/verify_build.gd`.
   - **Direct GitHub Cloud (Optional):** Create a GitHub repo, `git push -u origin main`, and assign Issues #1–#7 above to GitHub Copilot Coding Agent on GitHub.com.

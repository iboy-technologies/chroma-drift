---
name: Copilot Task (Neon / Content)
about: Scoped task for GitHub Copilot with clear file ownership and headless verification
title: "[Phase X] "
labels: ["copilot"]
assignees: []
---

## Objective
<!-- Describe what this task builds and how it fits the phase -->

## Owned Files (Only modify these)
- `...`

## Handoff Contracts (Signals / Groups / Shader Uniforms)
- Groups used: `"player"` / ...
- Global shader uniforms: `player_pos`, `pulse_radius`, `sim_wireframe_mix`
- Autoload signals: ...

## Acceptance Criteria & Headless Verification
- [ ] 100% statically typed GDScript 2.0 (`class_name`, explicit parameter/return types)
- [ ] Zero hardcoded cross-scene node paths
- [ ] `godot --headless -s tests/verify_build.gd` exits with code `0`

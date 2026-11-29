# Tank Chaos gameplay and QA report

P5.7–P5.11 are implemented and verified against the runtime. P5.12 has automated gameplay, full-match, and peak-combat verification. Human assessment of difficulty and match pacing remains open before P6.

## Baseline and changes

| Milestone | Baseline | Verified result |
| --- | --- | --- |
| P5.7 Camera and tanks | Vertical 90° view at 18 world units, small box silhouettes | 80° at 13 units, 28% less vertical coverage and about 38% more pixels per world unit. The turret has a faceted profile, a thicker barrel and independent aim. Tank collision stays at 0.84 × 0.65 × 0.84. |
| P5.8 Exploration | Repeated quadrants and broad cross roads | A safe southwest staging area with two Energy routes, a western forest, a southern supply yard, a central clearing and a northeastern fortress. A destructible southern divider connects the yard and clearing by a shorter route. |
| P5.9 Energy | Eight types with shared pickup shapes, hard-coded loot tables and guaranteed NPC drops | Twelve authored pickups, eight distinct mesh shapes with labels, separate configurable crate and tank loot tables, bounded upgrades and deterministic loot randomness. |
| P5.10 Combat | Automatic aim and shooting by default, distant NPCs stopped patrolling | Mouse aim and held fire by default, acceleration and braking, active zone patrols, aim delay, a tougher fortress NPC, swept projectile collisions, shell colors by team, recoil, hit flashes, bursts and four procedural audio cues. |
| P5.11 Interface | Dense white text, full minimap reveal and play began immediately | Dark color-coded HUD, HP gauge, pickup and shield feedback, scoped minimap markers, projected camera footprint, last-enemy marker and an explicit Start button. |
| P5.12 QA | Scene and system coverage with limited encounter testing | Added driving collection, actual held fire, consecutive-target piercing, camera clamps at multiple aspects, reachable patrols and Energy, a verified wall shortcut, two complete scripted matches and a peak combat fixture. |

The base asset sheet informed team colors, modular tank silhouettes, destructible cover, and distinct terrain props. The early scene concepts are preserved in the [archive](../archive/scene_references/). The playable layout lives in the Godot arena. The camera comparison held zoom at 13 and evaluated 70°, 80°, and 90° at spawn. At 80° the hull and barrel showed more depth than at 90°, with less perspective displacement of elevated items than at 70°.

## Architecture and balance

The existing scenes, health and weapon components, AStarGrid2D and arena lifecycle remain the integration points. The map keeps its 1×1 grid and supports 40, 80 and 100 unit presets. The authored layout scales across presets and the seed varies forest clusters as well as initializing the separate loot RNG. Destroyed cover updates the navigation grid and minimap from the same cell change. Projectile sweeps start at the turret on the first tick and traverse each pierced body along the full segment. Rendering and sound effects use arena-owned nodes that follow match cleanup.

| Parameter | Default |
| --- | --- |
| Arena | 80×80, five enemy tanks, 12 authored pickups |
| Camera | 80° pitch, 13-unit default, 10–24 wheel zoom subject to viewport fit, 12% dead zone |
| Player | 120 HP, 6 units/s, 0.36 s cooldown, 28 center-shell damage, 18 units/s shell speed |
| Standard enemy | 90 HP, 3.8 units/s, 1.15 s cooldown, 20 damage, 13 units/s shells |
| Fortress enemy | 130 HP, 3.4 units/s, 1.0 s cooldown, 24 damage, 13 units/s shells |
| Enemy behavior | 17-unit detection, 12-unit attack range, 5.5-unit preferred minimum, 0.35 s aim delay, 60% patrol speed, 4.5 s search memory |
| Rapid Fire | 25 percentage points per level, 200% cap |
| Movement Speed | 15 percentage points per level, 160% cap |
| Damage and Bullet Speed | 15 percentage points per level, each capped at 160% |
| Multi-Shot | 1, 3, or 5 projectiles, 12° between adjacent shells, side shells deal 50% center damage |
| Shield and Repair | 5 s shield, Repair restores up to 25% max HP |
| Piercing | Up to two extra targets, stops against indestructible terrain |
| Loot | Tanks 85%, crates 65%, configurable weighted tables using repeated entries |
| Minimap | Enemy proximity 19 units, pickups 15 units, final enemy globally revealed |

With every permanent upgrade maxed, the player moves at 9.6 units/s and fires a five-way volley every 0.18 s, with 28.8 units/s shell speed, 44.8 center and 22.4 side damage, and two extra penetrations.

## Verification

Run with Godot 4.7.2 from the project root.

```sh
godot --headless --path . --import
godot --headless --path . --quit-after 120
godot --headless --path . --script res://tests/test_gameplay.gd
godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd
TANK_QA=docs/references/visual_qa godot --path . --script res://tests/test_match_smoke.gd
TANK_STRESS=1 TANK_QA=docs/references/visual_qa godot --path . --script res://tests/test_match_smoke.gd
```

- The baseline suite passed before implementation. The expanded suite passed 81 assertions. It covers Ready, Pause, Victory, Defeat and two restarts, along with input, visibility, shooting, progression, deterministic loot with fixture tables, navigation and stuck recovery, swept collisions, and 40/80/100-unit grid reachability across three seeds.
- The full-match driver uses the normal movement and weapon controller, collects Rapid Fire, Movement Speed and Multi-Shot through physics, takes damage and wins through projectile hits. Both headless matches won in about 28–29 seconds of simulation. The final rendered run won in 27.85 and 31.00 simulated seconds, with no runtime warnings or errors recorded. Its combat sample averaged 137.3 FPS, with an 8.33 ms p95 script frame delta and 355 peak draw calls. The driver uses direct access to pickup and enemy positions with aim prediction. These times measure a scripted route and carry no human pacing estimate.
- The six-second rendered stress fixture kept all five enemies firing against a max-upgraded player. It measured 32 player volleys, 26 NPC shots, 49 simultaneous projectiles, approximately 110 FPS average, 9.09 ms p95 script frame delta and 455 peak draw calls at 1280×720 on an Apple M5 Pro using OpenGL Compatibility. The fixture uses extra NPC health and a temporary player shield to sustain the load.
- Rendered captures reviewed at 1280×720, 1920×540 and 900×900. Human keyboard-and-mouse matches and listening-based audio checks were outside the validation performed. Runtime measurements cover the local Mac. The graphical harness uses the game’s close path and drains active audio on shutdown.

### Screenshots

- [P5.6 baseline](references/visual_qa/p5_6_baseline.png)
- [P5.12 starting area](references/visual_qa/p5_12_spawn.png)
- [Live combat](references/visual_qa/p5_12_combat.png)
- [Maximum-upgrade stress](references/visual_qa/p5_12_stress.png)
- [Widescreen](references/visual_qa/p5_12_wide.png) and [square](references/visual_qa/p5_12_square.png)

## Changed files

- Arena and lifecycle — `scripts/Arena.gd`, `scripts/Arena/MapGenerator.gd`, `scripts/Main.gd`, `scenes/Arena.tscn`
- Camera and tanks — `scripts/camera/GameCamera.gd`, `scripts/controllers/PlayerController.gd`, `scripts/controllers/NPCController.gd`, `scripts/components/MovementComponent.gd`, `scripts/tanks/BaseTank.gd`, `scenes/tanks/BaseTank.tscn`
- Progression and combat — `scripts/components/TankProgressionComponent.gd`, `scripts/components/WeaponComponent.gd`, `scripts/combat/EnergyPickup.gd`, `scripts/combat/Projectile.gd`, `scripts/combat/CombatFeedback.gd`, `scripts/environment/DestructibleObstacle.gd`, `scripts/resources/EnergyType.gd`, `scripts/resources/EnergyCatalog.gd`
- Balance — `scripts/resources/ArenaBalance.gd`, `resources/arena_balance.tres`, `resources/player_tank_stats.tres`, `resources/enemy_tank_stats.tres`, `resources/fortress_tank_stats.tres`
- Interface — `scripts/ui/HUD.gd`, `scripts/ui/Minimap.gd`, `scenes/ui/HUD.tscn`
- Validation and documentation — `tests/test_gameplay.gd`, `tests/test_match_smoke.gd`, `README.md`, `docs/GDD.md`, `docs/VISUAL_QA.md`, screenshots in `docs/references/visual_qa/`, and Godot UID metadata for new scripts

## P6 readiness

The scene boundaries, tank pivots, collision footprints and resource configuration are ready for asset replacement. The release gate for P6 remains human gameplay validation. Check whether first-time players find and understand the three core upgrades, use both approach and retreat routes, and face meaningful resistance in the fortress and final hunt. The 5–10 minute target and the desired feel of progression remain unverified.

## Environmental layout refinement

The terrain pass replaces scattered props with adjacent groups of 3–8 objects. The seed affects group shape, extent, and primitive variation. Candidate positions preserve roads and an extra cell around spawn points, patrol waypoints and Energy. Hard cover is concentrated in the eastern rocky zone, where short ridges have open ends for flanking. The western forest mixes trunks and traversable understory along a curved branch. The southern yard connects to the central clearing through the existing brick shortcut. Fortress walls shield the northeastern rewards and can be breached.

Movement Speed in the western forest and Repair on the eastern loop reward exploration. Dense bushes conceal a tank from NPCs beyond 4 units until it fires, which reveals it for 1.3 seconds. Trees and rocks block shells and movement. Leaves fade near tanks. A camera verge extends the existing clamp by 2.25 units, keeping the hull clear of the screen edge without moving the boundary walls.

### Before and after

| Location | Before | After |
| --- | --- | --- |
| Western forest | [Before](references/visual_qa/terrain_forest_before.png) | [After](references/visual_qa/terrain_forest_after.png) |
| Rocky loop | [Before](references/visual_qa/terrain_rocky_before.png) | [After](references/visual_qa/terrain_rocky_after.png) |
| Western boundary | [Before](references/visual_qa/terrain_edge_before.png) | [After](references/visual_qa/terrain_edge_after.png) |

[Concealment](references/visual_qa/terrain_concealment.png) · [Wide camera framing](references/visual_qa/terrain_edge_1920x540.png) · [Square camera framing](references/visual_qa/terrain_edge_900x900.png)

### Validation

Terrain assertions check seed reproducibility, compact group placement, all walkable cells, reachable Energy and patrol waypoints, tree and rock collision, concealment, firing reveal, and camera framing. Grid coverage spans three seeds at each of 40×40, 80×80 and 100×100. All 106 gameplay assertions passed. The match-smoke driver exercised pickups, combat and restart through the live controller and reached victory twice headless and twice with rendering. The final logs contained no runtime errors or warnings. The rendered combat sample averaged 93.8 FPS with a 22.95 ms p95 frame delta and 398 peak draw calls on the local Mac. Human judgment of route preference and difficulty remains open.

## First-match introduction

The first match starts with one patrol. Holding W reaches the yellow Rapid Fire pickup. The HUD explains the upgrade and guides the player along the road. The patrol displays an exclamation mark while aiming and stops to shoot. Defeating it brings the other four tanks into play. A restart after completion enters the full match for the rest of that game session.

The movement-only regression test collects Rapid Fire through normal input, observes the warning before the patrol fires, defeats the patrol with automatic fire, and verifies arena activation and restart. All 116 gameplay checks passed. The full-match smoke test reached victory on both the introductory match and the restart. New-player timing and ease of use still need human playtesting.

[Spawn with the introduction disabled](references/visual_qa/intro_before.png) · [Introduction at 1280×720](references/visual_qa/intro_1280x720.png) · [1920×540](references/visual_qa/intro_1920x540.png) · [900×900](references/visual_qa/intro_900x900.png) · [Patrol warning](references/visual_qa/intro_warning.png)

## P8 — Eight selectable 3D arenas

The Start panel shows the selected arena. Click its Map button, browse, select and press Start Match. Pause and result screens include Map menu. Restart retains the current arena. Green Frontier retains the tutorial and adds a woodland loop. The seven other maps use authored coarse stamps on the same 1×1 collision and navigation grid.

| Arena | Implemented mechanic | Render |
| --- | --- | --- |
| Green Frontier | Woodland concealment, two lanes around a mossy rock formation and stone cover near the northeast yard | [Overview](references/visual_qa/p8_playable_01.png) · [Tank camera](references/visual_qa/p8_detail_01.png) |
| Desert Outpost | Layered sandstone cover breaks sightlines. Gusts shorten detection and auto-target range, and three marked mines warn before detonation. | [Overview](references/visual_qa/p8_playable_02.png) · [Tank camera](references/visual_qa/p8_detail_02.png) |
| Frozen Valley | Ice shelves provide solid cover around a curved lake. Lake ice lowers acceleration and braking. The snow loop offers Repair Energy. | [Overview](references/visual_qa/p8_playable_03.png) · [Tank camera](references/visual_qa/p8_detail_03.png) |
| Industrial Zone | Chevron-marked eastbound conveyor, solid industrial machinery for cover and breakable drums with delayed blast warnings | [Overview](references/visual_qa/p8_playable_04.png) · [Tank camera](references/visual_qa/p8_detail_04.png) |
| Volcanic Wasteland | A winding lava channel divides basalt cover. The steel crossing offers Multi-Shot Energy. | [Overview](references/visual_qa/p8_playable_05.png) · [Tank camera](references/visual_qa/p8_detail_05.png) |
| Abandoned City | Side streets loop around varied concrete ruins. Amber lines mark a low wall that can be breached to open a short route. | [Overview](references/visual_qa/p8_playable_06.png) · [Tank camera](references/visual_qa/p8_detail_06.png) |
| Toxic Swamp | Mud slows tanks and toxic pools deal periodic damage. A timber boardwalk crosses the northern pool with Repair Energy at its eastern end. | [Overview](references/visual_qa/p8_playable_07.png) · [Tank camera](references/visual_qa/p8_detail_07.png) |
| Iron Fortress | Breachable steel gate, armored walls, side approaches and stationary firing emplacements | [Overview](references/visual_qa/p8_playable_08.png) · [Tank camera](references/visual_qa/p8_detail_08.png) |

Each arena has a marked encounter yard occupied by the existing fortress tank. Green Frontier uses its existing northeast yard. The other maps place the fortress tank in the center of their authored encounter yard. The P9 boss AI and phase mechanics remain a separate task.

### Reproduce verification

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/test_gameplay.gd
TANK_ALL_MAPS=1 godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd
TANK_ALL_MAPS=1 TANK_PLAYER_INPUT=1 godot --path . --disable-vsync --fixed-fps 60 --script res://tests/test_match_smoke.gd
```

All 198 gameplay assertions passed. The additional 63 checks cover the seven biome layouts at 40×40, 80×80 and 100×100 with three seeds per size. They verify that every walkable tile is reachable and that NPC waypoints and Energy land on walkable tiles. This caught two patrol waypoints inside facades on the 40×40 City layout and a Swamp patrol inside the reshaped northern pool. Patrol routes select adjacent walkable cells after terrain placement, and the Swamp patrol starts on the northern bank.

The full input driver also won all eight maps at each of the three arena sizes on the default seed and passed their mechanic checks. Walls and gates use the dimensions of their layout stamps, so smaller maps retain the intended openings. The 80×80 layouts have identical tile hashes before and after the scaling fix. The 40×40 Fortress run initially stalled because the test changed Repair targets at its decision radius. The driver now follows a chosen Repair pickup until it is collected. Set `TANK_MAP_SIZE=40` or `TANK_MAP_SIZE=100` with the all-map input command to repeat the preset runs.

The all-map smoke test selects each map through the gallery, validates NPC and pickup reachability, runs combat to Victory, verifies that Restart retains the selection, and exercises each arena's terrain and obstacle mechanics. It checks encounter occupancy, the Desert Outpost mine count, terrain and structure colliders, and the grid connection of both decks. It drives the tank across the steel and timber decks and verifies that the adjacent hazards still damage it. The tank shoots an Iron Fortress gate panel and an Abandoned City breach panel. Raycasts verify that the panels block shots before breaking, and navigation checks verify that clearing them opens a direct route. Review captures show rendered Arena geometry at whole-map scale and from the normal player camera.

The rendered input test sends movement actions and cursor events through the normal controller. It relies on automatic fire without pressing Shoot. All eight maps finished in 30–41 simulated seconds. The driver reads map and opponent positions, so human difficulty still needs playtesting. The first run took 69 seconds in Volcanic Wasteland, where the bridge redesign had removed the route's Multi-Shot pickup. Restoring that pickup on the far end of the deck brought the same scripted run to 35 seconds.

The headless input matrix uses the same controller with three layout seeds. The default profile prioritizes Rapid Fire, Movement Speed and Multi-Shot. The direct profile pursues opponents first and collects incidental Energy or nearby Repair when damaged.

| Layout seed | Upgrade-first wins | Direct wins |
| --- | ---: | ---: |
| 20261127 | 8/8 | 8/8 |
| 123 | 8/8 | 5/8 |
| 1234 | 8/8 | 8/8 |

The default seed's direct run initially lost in Frozen Valley and Toxic Swamp. Repair pickups added to the snow path and the eastern end of the boardwalk turned both into wins. Seed 123's direct losses were Frozen Valley, Volcanic Wasteland and Abandoned City. The direct run provides evidence about the cost of skipping upgrades. It also uses scripted movement and aim.

```sh
TANK_ALL_MAPS=1 TANK_PLAYER_INPUT=1 TANK_MAP_SEED=123 godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd
TANK_ALL_MAPS=1 TANK_PLAYER_INPUT=1 TANK_COMBAT_PROFILE=direct godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd
```

A 1280×720 pass of 90 frames per arena with the player firing and vsync disabled measured p95 intervals of 1.87–3.83 ms on a Mac with M5 Pro and OpenGL Compatibility. The sample covers one position per map. At the same position, Abandoned City dropped from 608 to 219 peak draw calls after replacing its four-piece facades with single-surface meshes and opening up the building rows. The current full rendered input run measured a 3.17 ms p95 wall-clock interval across 9,376 combat frames and peaked at 598 draw calls. The driver uses a fixed simulation step and disables vsync, so these are local throughput results. Target-platform performance remains to be measured.

A single-thread Web release export booted over localhost in headless Chrome with WebGL software rendering. It passed an initial start-and-move check for all eight arenas. A second test used an instrumented export and the rendered input driver through eight full victories. All eight also passed Restart and the map-specific mechanic check. The first full browser pass exposed a mismatch between the drum blast timer and the physics frame used to check damage. The blast and ground warning now use physics time, and the browser rerun passed Industrial Zone.

The browser test used SwiftShader and advanced physics at 180 ticks per wall-clock second with time scale 3 to retain a 60 Hz simulation step. That configuration was slow in software rendering, with 3.3 sampled wall-clock FPS. It establishes compatibility and match completion in the browser. A hardware-accelerated Web performance test and device testing remain open.

### P8 surface textures & visual upgrade

All 72 P8 surface textures (`assets/textures/tex_p8_*.png`) from the eight 3×3 biome atlases were generated, adapted through `tools/adapt_assets.py`, and wired into `Arena.gd`, `BiomeDressing.gd`, `BiomeSurface.gdshader`, `ExplosiveDrum.tscn`, and `FortressGate.tscn`:

- **World-space tiled ground & micro-relief:** Maps 1–7 sample their dedicated P8 ground, road, shore/mud, and hazard/conveyor surfaces using world-space UVs (`tex_scale = 0.55`, `0.75` for Industrial conveyor) with luminance-derived normal/roughness micro-relief in `BiomeSurface.gdshader`, eliminating 1×1 tile seams while preserving Frozen Valley snow-path contrast, animated Industrial Zone charcoal conveyor treads, glowing Volcanic Wasteland lava, and Toxic Swamp pools.
- **Tanks, foliage & props:** `BaseTank.tscn`/`BaseTank.gd` apply triplanar armor/track/barrel/steel-trim textures and enlarged mechanical decals (`GlacisDetail`, `VentDetail`, `TreadDetail`, `MantletDetail`, `HatchDetail`, `RoleDetail`); `Tree.tscn`, `Bush.tscn`, `DenseBush.tscn`, and `WoodenCrate.tscn` use triplanar needle-cluster, pine-bark, reed, and crate-timber textures; `BiomeDressing.gd` adds perimeter outpost roofs, cacti, frozen pines, industrial pipes, floor grates, volcanic crystals, roundabout stone, and swamp stumps on already-solid/flush cells.
- **Refreshed 1280×720 captures (`p8_playable_01..08.png` and `p8_detail_01..08.png`):** Measured 112–283 peak draw calls across Maps 2–8 (871 in Green Frontier's dense forest center) and 2.88–14.28 ms p95 frame intervals on Apple M5 Pro (OpenGL Compatibility).

### P10 · HUB, Garage, Shop, Weapons & Active Abilities

Implemented HUB-01 through HUB-08 with full P10 asset integration, atomic `user://` profile persistence, live 3D tank preview (`TankPreviewRig`), 3 modular chassis, all 8 weapons, 3 active abilities (`Q`/`E`), 3 passives, and high-contrast HUD ability bar:

- **Headless verification (all exit code 0):**
  - `godot --headless --path . --import`
  - `godot --headless --path . --script res://tests/test_gameplay.gd`
  - `godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd`
  - `TANK_ALL_MAPS=1 godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd` (8/8 victories & map mechanics verified)
  - `godot --headless --path . --fixed-fps 60 --script res://tests/test_hub_garage_shop_abilities.gd` (save/recovery, shop purchase/rollback, single-award rewards, HUB/Garage/Shop flow, 3 chassis, 8 weapons, Q/E abilities, passives, Pause/Restart)
- **Visual QA captures:**
  - HUB responsive layouts: [1280×720](references/visual_qa/p10_hub_1280x720.png) · [900×900](references/visual_qa/p10_hub_900x900.png) · [1920×540](references/visual_qa/p10_hub_1920x540.png)
  - Garage, Shop, Missions, Settings & Map Selector: [Garage 1280×720](references/visual_qa/p10_garage_1280x720.png) · [Shop 1280×720](references/visual_qa/p10_shop_1280x720.png) · [Missions 1280×720](references/visual_qa/p10_missions_1280x720.png) · [Settings 1280×720](references/visual_qa/p10_settings_1280x720.png) · [Map Selector 1280×720](references/visual_qa/p10_map_selector_1280x720.png)
  - Combat HUD readability on snow & factory concrete: [Frozen Valley](references/visual_qa/p10_combat_hud_snow.png) · [Industrial Zone](references/visual_qa/p10_combat_hud_industrial.png)

### Premium Stylized Toy-like tank models

- [Primary art reference](references/tank_shape/premium_toy_vanguard_reference.png) · [Vanguard close-up using the Garage rig](references/visual_qa/toy_review_vanguard_close.png).
- [HUB before](references/visual_qa/p10_review_hub.png) · [HUB after](references/visual_qa/toy_review_hub.png) · [Chassis preview](references/visual_qa/toy_review_garage.png) · [Weapon preview](references/visual_qa/toy_review_arsenal.png). The HUB camera angle and lighting were revised as part of the finish.
- [Player, patrol and fortress silhouettes in Industrial Zone](references/visual_qa/toy_review_teams.png) · [Ability HUD and shield in combat](references/visual_qa/toy_review_combat.png). The team comparison places the three vehicles together in a review fixture using the standard match camera.
- The rendered all-map input run used 1280×720 on Apple M5 Pro with OpenGL Compatibility, a fixed 60 Hz simulation step and vsync disabled. All eight maps reached Victory and passed their mechanic checks. Across 9,376 sampled combat frames for each version, peak draw calls went from 622 to 568 and measured wall-clock p95 went from 3.87 ms to 3.38 ms. This is local throughput for the sampled route.
- Godot import, 198 gameplay assertions and the 57-check HUB suite verified the runtime paths including hit flash, the collision fixture, weapon behavior, abilities and Restart. The HUB suite's invalid JSON fixture intentionally logs a parse error while testing recovery.

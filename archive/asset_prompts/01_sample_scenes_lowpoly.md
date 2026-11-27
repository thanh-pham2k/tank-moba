# 01 — Sample Scenes & Gameplay Concept (Low-Poly 3D) — Prompts

- **Mục đích:** Tạo ảnh concept đấu trường (Arena Sample Scene), bảng 8 cảnh gameplay flow (`Gameplay Preview`), và bảng tiến hóa đồ họa (`Visual Evolution`) theo đúng phong cách **Full Low-poly 3D + Top-down Orthographic 90°** của **Tank Chaos**.
- **Thư mục lưu kết quả tham khảo:** `docs/references/`

---

## 1. Arena Sample Scene — Single Key Art (`scene_arena_keyart.png`)

Dùng để hình dung toàn cảnh 1 trận đấu **1 Blue Player Tank vs 5 Red NPC Tanks** trên đấu trường nhỏ, camera Top-down Orthographic 90° (hoặc hơi nghiêng nhẹ để thấy rõ khối 3D).

```text
Output file: archive/scene_references/scene_arena_keyart.png
Asset: Tank Chaos — Single-Player PvE Low-Poly 3D Arena Key Art (Top-Down Orthographic)
Aspect Ratio: 16:9

Prompt:
Create a stylized toy-like low-poly 3D arcade tank battle scene viewed from a clean top-down 90-degree orthographic camera (with subtle crisp 3D depth on walls and tanks).
Arena Layout: A compact square battle arena on a 1x1 grid floor made of vibrant low-poly green grass tiles and warm ochre dirt paths, surrounded by sturdy dark-slate indestructible fortress boundary walls.
Gameplay Action:
- In the lower-left area, 1 bright cobalt-blue Player Tank maneuvers around a wooden crate, rotating its turret toward the center while firing a glowing golden shell with a crisp muzzle flash.
- Across the arena, 5 crimson-red NPC Tanks are positioned in tactical combat: two advancing down dirt lanes, one firing back from behind a destructible terracotta brick wall, one flanking near faceted gray rocks and emerald low-poly bushes, and one exploding into a stylized orange low-poly fireball.
- Several destructible brick walls show broken gaps with scattered low-poly brick debris on the grass.
Art Style: Toy-like low-poly 3D game art inspired by classic arcade tank shooters (Bang Bang Online vibe), flat-shaded crisp geometry, bright cheerful daylight lighting, soft grounded contact shadows, high gameplay readability.
Clean Output: Pure game viewport composition, strictly NO UI overlay, NO HUD, NO text, NO watermarks.
```

---

## 2. Gameplay Flow Preview — 8 Scenes (`scene_gameplay_flow_8panel.png`)

Kiểm chứng trực quan toàn bộ vòng lặp gameplay V0.1: `Start → Movement → Shooting → Dodging → Destruction → 1v5 Combat → Victory → Defeat`.

```text
Output file: archive/scene_references/scene_gameplay_flow_8panel.png
Asset: Tank Chaos — 8-Scene Gameplay Flow Preview Sheet (Low-Poly 3D Top-Down)
Grid: 4 columns × 2 rows (8 cleanly separated equal-sized rectangular 16:9 panels, read left-to-right, top-to-bottom)

Prompt:
Create an 8-panel game design storyboard sheet for a toy-like low-poly 3D top-down arcade tank shooter ("Tank Chaos") arranged in a strict 4 columns by 2 rows grid (8 cleanly separated panels, read left-to-right, top-to-bottom).
Every panel uses a consistent top-down orthographic camera, vibrant low-poly 3D graphics, cobalt-blue Player Tank, and crimson-red NPC Tanks in a compact grass-and-dirt arena.

Subimages (8 gameplay scenes):
- Panel 1 (row 1, col 1 -> Start): Clean arena overview at match start; 1 Blue Player Tank spawned at bottom-left, 5 Red NPC Tanks spawned across the top and right behind brick walls and crates.
- Panel 2 (row 1, col 2 -> Movement): Blue Player Tank driving along a dirt lane leaving subtle tread dust puffs while its turret rotates independently toward a nearby Red Tank.
- Panel 3 (row 1, col 3 -> Aiming & Shooting): Blue Tank firing a bright glowing shell with a crisp yellow low-poly muzzle flash toward an enemy tank.
- Panel 4 (row 1, col 4 -> Dodging & Cover): Blue Tank weaving around a faceted rock and wooden crate to dodge incoming red enemy shells zipping past.
- Panel 5 (row 2, col 1 -> Wall Destruction): A shell impacting a terracotta brick wall, shattering it into low-poly brick debris to open a new flanking path.
- Panel 6 (row 2, col 2 -> Intense Combat): Chaotic mid-match 1v3 firefight in the arena center with multiple shells in flight, muzzle flashes, and smoke puffs.
- Panel 7 (row 2, col 3 -> Victory): The last Red NPC Tank exploding into a stylized orange low-poly fireball while the Blue Player Tank stands victorious in the arena.
- Panel 8 (row 2, col 4 -> Defeat): The Blue Player Tank smoking and disabled in the center surrounded by surviving Red NPC Tanks.

Composition & Technical Rules: Crisp thin white gutters separating the 8 panels evenly, consistent low-poly scale and color palette across all 8 panels.
Clean Output: Pure visual gameplay frames only, strictly NO text, NO UI buttons, NO labels, NO numbers, NO watermarks.
```

---

## 3. Visual Evolution Sheet — 6 Stages (`scene_visual_evolution_6panel.png`)

Minh họa lộ trình nâng cấp đồ họa từ **P0 Graybox** → **P5 Low-poly MVP** → **P6 Texture & VFX Polish**.

```text
Output file: archive/scene_references/scene_visual_evolution_6panel.png
Asset: Tank Chaos — 6-Stage Visual Evolution Sheet (Graybox to Polished Low-Poly 3D)
Grid: 3 columns × 2 rows (6 cleanly separated equal-sized 16:9 panels, read left-to-right, top-to-bottom)

Prompt:
Create a 6-panel visual development progression sheet for the same top-down 90-degree low-poly 3D tank arena scene, arranged in a strict 3 columns by 2 rows grid (read left-to-right, top-to-bottom).
Keep the exact same camera angle, 1 Blue Tank, 2 Red Tanks, brick walls, and crates across all 6 panels, evolving only the visual fidelity:
- Panel 1 (row 1, col 1 -> P0 Graybox): Pure neutral gray untextured blockout primitives (boxes and cylinders) on a flat grid floor, simple directional lighting.
- Panel 2 (row 1, col 2 -> P1 Color Block): Clean flat primary color coding (blue tank, red tanks, green floor, orange walls) with crisp unshaded low-poly silhouettes.
- Panel 3 (row 1, col 3 -> P3 Low-Poly Base): Full toy-like low-poly 3D geometry with beveled tank tracks, faceted rocks, bushes, and warm daylight shadows.
- Panel 4 (row 2, col 1 -> P5 Playable MVP): Added glowing projectiles, brick wall destruction debris, and clean contact shadows.
- Panel 5 (row 2, col 2 -> P6 Texture & VFX Polish): Rich stylized PNG surface textures on grass, dirt, bricks, and tanks, plus vibrant low-poly explosions, muzzle flashes, and ambient lighting glow.
- Panel 6 (row 2, col 3 -> Final Gameplay Feel): Polished toy-like low-poly 3D arena with crisp depth, dynamic combat particles, and high-contrast arcade clarity.

Composition & Technical Rules: Clean white gutters between the 6 panels, identical framing in every panel.
Clean Output: Strictly NO text, NO labels, NO numbers, NO UI overlays, NO watermarks.
```

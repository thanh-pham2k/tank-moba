# 00 — Base Asset Sheet & Batch Packs (Low-Poly 3D) — Prompts

- **Phong cách:** Toy-like Low-poly 3D, hình khối sắc nét (flat-shaded / crisp faceted low-poly), màu sắc arcade tươi sáng, dễ phân biệt trên nền đấu trường top-down.
- **Quy chuẩn chung:** Standalone text-to-image, nền trắng phẳng `#FFFFFF`, không đường kẻ lưới, không chữ, không số, không watermark.
- **Thư mục nhận raw:** `inbox/` (sau khi adapt xong chuyển cả raw và prompt sang `archive/`).

---

## 1. Master Base Asset Sheet — 12 Low-Poly Assets (`base_assetsheet_lowpoly.png`) — [Reference]

Dùng để tạo bảng tham chiếu tổng thể 12 asset cốt lõi của **Tank Chaos V0.1** (1 Tank + 7 Environment + 4 Combat & VFX).

```text
Output file: docs/references/base_assetsheet_lowpoly.png
Asset: Tank Chaos Master Base Asset Sheet (12 Low-Poly 3D Toy-like Assets)
Grid: 4 columns × 3 rows (12 cleanly separated equal-sized square cells, 4:3 aspect ratio, read left-to-right, top-to-bottom)

Prompt:
Create a clean, stylized toy-like low-poly 3D game asset sheet for an arcade tank shooter ("Tank Chaos") arranged in a strict 4 columns by 3 rows grid (12 cleanly separated equal-sized square cells, read left-to-right, top-to-bottom).
Every asset must share a consistent chunky low-poly 3D faceted geometry style, soft studio top-down 60-degree isometric lighting, vibrant saturated toy-like colors, and clean silhouettes.

Subimages (12 base assets):
- Cell 1 (row 1, col 1 -> base_tank_blue.png): Blue Player Tank — chunky toy-like low-poly 3D tank with cobalt-blue armored chassis, dark-gray treads, rotatable turret, and short thick gun barrel.
- Cell 2 (row 1, col 2 -> base_tank_red.png): Red NPC Tank — identical low-poly 3D tank silhouette in crimson-red and dark-charcoal armor variant.
- Cell 3 (row 1, col 3 -> env_grass_ground.png): Grass Ground — 1x1 square low-poly 3D grass terrain block with stylized faceted bright-green turf and tiny triangular grass blades.
- Cell 4 (row 1, col 4 -> env_dirt_ground.png): Dirt Ground — 1x1 square low-poly 3D warm-ochre packed earth terrain block with subtle faceted pebbles.
- Cell 5 (row 2, col 1 -> env_brick_wall.png): Destructible Brick Wall — modular low-poly 3D terracotta-orange brick wall segment with chunky staggered bricks and light mortar lines.
- Cell 6 (row 2, col 2 -> env_boundary_wall.png): Indestructible Boundary Wall — heavy dark-slate and reinforced steel low-poly 3D fortress perimeter block with beveled metallic trim.
- Cell 7 (row 2, col 3 -> env_wooden_crate.png): Wooden Crate — chunky low-poly 3D warm-oak supply crate with diagonal wooden cross-braces.
- Cell 8 (row 2, col 4 -> env_rock.png): Rock — faceted low-poly 3D cool-gray boulder cluster with crisp angular planes.
- Cell 9 (row 3, col 1 -> env_bush.png): Bush — clustered low-poly 3D vibrant emerald-green polyhedral foliage shrub.
- Cell 10 (row 3, col 2 -> vfx_projectile.png): Projectile — glowing golden-orange low-poly 3D tank shell with a short bright energy tail.
- Cell 11 (row 3, col 3 -> vfx_explosion.png): Muzzle Flash & Explosion — stylized low-poly 3D spiky orange-yellow starburst fireball with puffs of faceted cream smoke.
- Cell 12 (row 3, col 4 -> vfx_debris.png): Debris — scattered low-poly 3D broken brick chunks, wood splinters, and dust pebbles.

Composition & Technical Rules: Centered cleanly inside each square cell with at least 16% generous white margin around every asset, zero overlapping between cells, consistent scale across all 12 items.
Art Style: Toy-like low-poly 3D game art, flat-shaded crisp facets, clean studio lighting, no realistic PBR grime.
Clean Output: Pure flat solid white background (#FFFFFF), no drop shadow cast onto background, strictly NO grid lines, NO borders, NO text, NO labels, NO numbers, NO watermarks.
```

---

## 2. Batch Pack: Environment & Tank Textures (`tex_environment_pack.png`) — [P0]

Dùng nếu muốn áp Optional PNG Texture lên các khối Low-poly 3D (`PlaneMesh` / `BoxMesh`) trong Godot 4.

```text
Output file: inbox/tex_environment_pack.png
Asset: Seamless Top-Down Low-Poly Surface Textures Pack (Grass, Dirt, Brick, Wood Crate)
Grid: 2 columns × 2 rows (4 cleanly separated equal-sized square cells, 1:1 aspect ratio, read left-to-right, top-to-bottom)

Prompt:
Create a stylized toy-like low-poly 3D game texture pack arranged in a strict 2 columns by 2 rows grid (4 cleanly separated equal-sized square tiles, read left-to-right, top-to-bottom).
Subimages (4 flat top-down 90-degree square material tiles):
- Cell 1 (row 1, col 1 -> tex_grass_ground.png): Stylized low-poly vibrant green grass tile with subtle geometric facets and soft color variation.
- Cell 2 (row 1, col 2 -> tex_dirt_ground.png): Stylized low-poly warm sandy-brown dirt ground tile with minimal geometric stone flecks.
- Cell 3 (row 2, col 1 -> tex_brick_wall.png): Stylized low-poly terracotta red-orange brick wall surface with clean chunky mortar gaps.
- Cell 4 (row 2, col 2 -> tex_wooden_crate.png): Stylized low-poly warm cedar wooden crate panel with clean plank seams and diagonal brace.
Composition & Technical Rules: Each cell is a crisp flat orthographic 90-degree square tile separated by generous solid white margins, zero perspective distortion.
Art Style: Clean toy-like low-poly stylized game textures, crisp shapes, bright arcade palette.
Clean Output: Pure flat solid white background (#FFFFFF) between cells, strictly NO grid lines, NO borders, NO text, NO numbers, NO watermarks.
```

---

## 3. Batch Pack: Combat VFX (`vfx_combat_pack.png`) — [P0]

```text
Output file: inbox/vfx_combat_pack.png
Asset: Low-Poly Arcade Tank Combat VFX Pack (Muzzle Flash, Explosion, Hit Spark, Smoke Puff)
Grid: 2 columns × 2 rows (4 cleanly separated equal-sized square cells, 1:1 aspect ratio, read left-to-right, top-to-bottom)

Prompt:
Create a stylized low-poly arcade tank combat VFX pack arranged in a strict 2 columns by 2 rows grid (4 cleanly separated equal-sized square cells, read left-to-right, top-to-bottom).
Subimages (4 centered VFX elements):
- Cell 1 (row 1, col 1 -> vfx_muzzle_flash.png): Bright golden-yellow and white low-poly spiky cone muzzle flash burst facing right.
- Cell 2 (row 1, col 2 -> vfx_explosion.png): Vibrant orange-red and yellow faceted low-poly explosion fireball with rounded polyhedral smoke clouds.
- Cell 3 (row 2, col 1 -> vfx_hit_spark.png): Crisp electric-cyan and yellow low-poly impact starburst shards.
- Cell 4 (row 2, col 2 -> vfx_smoke_puff.png): Soft light-gray faceted low-poly dust and smoke puff cluster.
Composition & Technical Rules: Center-center aligned inside each square cell with at least 18% generous white margin on all sides, zero overlapping.
Art Style: Toy-like low-poly 3D stylized VFX, crisp flat-shaded facets, high readability.
Clean Output: Pure flat solid white background (#FFFFFF), no drop shadow on background, strictly NO grid lines, NO borders, NO text, NO numbers, NO watermarks.
```

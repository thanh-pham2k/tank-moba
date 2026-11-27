# Tank Chaos — Prompt tạo atlas 3×3 cho P6

## Bối cảnh cho agent tạo ảnh

Tank Chaos là game xe tăng PvE low-poly 3D kiểu đồ chơi. Camera gameplay orthographic nghiêng 80° so với mặt đất. Bản đồ mặc định là 80×80 ô, mỗi ô 1×1 đơn vị. Người chơi lái xe xanh, NPC thường màu đỏ và NPC cứ điểm màu cam sẫm. Ảnh cần ưu tiên khả năng đọc xe, đạn, Energy và lối đi từ góc camera gần thẳng đứng.

- [Ảnh toàn map chụp từ Godot](../references/visual_qa/full_map.png) xác định bố cục và cách các khu nối với nhau.
- [Base Asset Sheet](../references/base_assetsheet_lowpoly.png) tham chiếu hình dáng và màu từng asset.
- [Ảnh ẩn nấp trong Godot](../references/visual_qa/terrain_concealment.png) cho thấy tỷ lệ giữa xe, bụi và đường.
- [Arena.tscn](../../scenes/Arena.tscn) và [MapGenerator.gd](../../scripts/Arena/MapGenerator.gd) xác định bố cục, vị trí và lưới gameplay.

Bàn giao atlas từng nhóm asset. Pack props là ảnh tham chiếu để dựng mesh 3D dựa trên footprint va chạm của prefab hiện tại. Bắt đầu với Pack 01 và thử trên một đoạn rìa rừng có đường đất, bụi và đá trước khi áp dụng rộng.

## Quy cách bàn giao

- Một ảnh vuông cho mỗi pack, đúng **3 cột × 3 hàng**, thứ tự từ trái sang phải rồi từ trên xuống. Ưu tiên PNG **3072×3072** hoặc **1536×1536** nếu công cụ hỗ trợ. Dùng độ phân giải chia hết cho 3 để có thể cắt đều.
- Giữ lưới vô hình, không chữ, số, watermark hoặc viền trang trí. Mỗi ô có khoảng đệm ít nhất 15% ở mỗi cạnh. Các mẫu địa hình và vật liệu nằm trong vùng vuông giữa ô. Phần đệm là vùng bỏ khi cắt.
- Xuất PNG gốc, lưu đúng tên trong [inbox](../../inbox/). Ưu tiên alpha thật cho VFX. Nếu phải dùng nền trắng, giữ nét hiệu ứng đủ khác nền và tránh quầng trắng sát biên.
- Với texture, kiểm tra lặp 2×2 sau khi cắt bỏ lề, rồi xuất tile vuông 256 hoặc 512 px. Với VFX, giữ pivot và tỷ lệ chung cho cả chín khung hình, xuất RGBA và giữ nguyên độ dịch chuyển trong clip.
- Pipeline hiện có dùng cho pack 2×2. Cần thêm chế độ cắt 3×3 khi adapt các atlas này. Các tên file trong bảng là tên đầu ra dự kiến.

## Pack 01 — Texture địa hình

**PNG gốc** `inbox/p6_01_terrain_3x3.png`

```text
Create ONE square PNG atlas of 9 seamless ground textures for Tank Chaos,
a toy-like low-poly 3D tank game with a near-overhead camera. Use a strict,
invisible 3-column by 3-row grid. Every cell is equal. Place one square
texture swatch in the exact center of each cell with 15% pure white
(#FFFFFF) padding on each side. Aim for 3072 x 3072 pixels if supported.

Show flat, orthographic color textures. Each cropped swatch must tile on
all four edges without a seam. Use matte colors, broad irregular shapes,
and sparse details. Keep value variation low enough that blue and red
tanks, bright shells, and colorful energy pickups stay readable. Use a
muted green forest palette and a warm tan road palette.

Row 1, left to right:
1. Meadow grass, muted medium green with sparse broad grass patches.
2. Forest floor, darker olive green with a few subdued leaf shapes.
3. Packed dirt road, warm muted tan with faint compacted grains.

Row 2, left to right:
4. Rocky ground, cool gray-green with sparse flat stone flecks.
5. Supply-yard dirt, ochre-brown compacted soil with subtle wear.
6. Fortress paving, weathered gray stone with broad low-contrast joints.

Row 3, left to right:
7. Fine gravel, sparse rounded grains on a neutral gray-beige base.
8. Mossy ground, muted moss patches on dark earthy green.
9. Bare earth, cool brown soil with occasional small muted pebbles.

No road curves, path borders, wheel tracks, lighting gradients, cast
shadows, terrain transitions, tanks, props, letters, grid lines or labels.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `tex_meadow_grass.png` | `tex_forest_floor.png` | `tex_packed_dirt.png` |
| 2 | `tex_rocky_ground.png` | `tex_supply_dirt.png` | `tex_fortress_paving.png` |
| 3 | `tex_fine_gravel.png` | `tex_mossy_ground.png` | `tex_bare_earth.png` |

Dùng grass, forest floor, packed dirt và rocky ground cho đoạn thử đầu tiên. Các ô còn lại là lựa chọn dự phòng hoặc dành cho kho tiếp tế và cứ điểm.

## Pack 02 — Tham chiếu prop 3D

**PNG gốc** `inbox/p6_02_props_3x3.png`

```text
Create ONE square 3x3 PNG reference atlas for toy-like low-poly 3D tank
game props. Use nine equal cells, one fully visible isolated object per
cell, with at least 15% padding and a pure white (#FFFFFF) background.
Aim for 3072 x 3072 pixels if supported. Use a consistent elevated
three-quarter orthographic view, neutral soft lighting, solid matte
colors and simple readable facets. Keep the base of each object visible.
Omit cast shadows, pedestals, scenery, text, grid lines and labels.

Row 1, left to right:
1. Low decorative bush. A flat, airy light-green silhouette of a few
   simple lobes. A tank should visibly read as able to drive through it.
2. Dense concealment bush. Wider, fuller overlapping deep-green lobes.
   The foliage should read as soft and traversable, with no woody trunk.
3. Short tree. A solid, visible brown trunk and compact two-tier crown.
   Keep the trunk centered so the collision footprint is easy to read.

Row 2, left to right:
4. Rounded gray boulder with a broad grounded base and large facets.
5. Angular slate outcrop, low enough to read near an overhead camera.
6. Flat slab boulder with an obvious solid footprint and distinct edge.

Row 3, left to right:
7. Straight warm terracotta brick wall segment, readable as breakable.
8. Straight cool-slate reinforced boundary wall segment, heavier in shape.
9. Wooden supply crate with a simple cross brace and a square footprint.

Model each wall as one modular repeatable segment. Keep the crate and
hard-cover props compact so they can fit the existing Godot grid and
collision dimensions. Avoid long overhangs and tiny visual details.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `ref_bush_low.png` | `ref_bush_dense.png` | `ref_tree_short.png` |
| 2 | `ref_rock_round.png` | `ref_rock_angular.png` | `ref_rock_slab.png` |
| 3 | `ref_wall_brick.png` | `ref_wall_boundary.png` | `ref_crate_supply.png` |

## Pack 03 — Chất liệu xe tăng

**PNG gốc** `inbox/p6_03_tank_materials_3x3.png`

```text
Create ONE square PNG atlas with 9 flat material swatches for the
existing 3D meshes of Tank Chaos, a toy-like low-poly tank game.
Use a strict invisible 3x3 grid and one centered square swatch per cell.
Leave 15% pure white (#FFFFFF) padding on each side. Aim for
3072 x 3072 pixels if supported. Use orthographic flat-color material
previews with no baked lighting, bevels, shadows, text or full vehicles.
Any texture intended for repetition should tile at its cropped edges.

Row 1: bold blue player armor | warm red enemy armor | burnt-orange fortress armor.
Row 2: dark matte rubber tread | muted near-black gunmetal barrel |
dark steel track links with a broad repeating pattern.
Row 3: medium neutral steel trim | light cyan-blue player accent |
warm pale-red enemy accent.

Preserve clear blue versus red team silhouettes over green grass and
tan dirt. Keep markings broad and sparse. Avoid camouflage, text,
numbers, logos, strong reflections and high-frequency scratches.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `tex_armor_player.png` | `tex_armor_enemy.png` | `tex_armor_fortress.png` |
| 2 | `tex_tread_rubber.png` | `tex_barrel_gunmetal.png` | `tex_track_links.png` |
| 3 | `tex_trim_steel.png` | `tex_accent_player.png` | `tex_accent_enemy.png` |

## Pack 04 — VFX flipbook, ba PNG riêng

Chạy prompt bên dưới **ba lần**. Mỗi lần thay `[EFFECT]` bằng một mô tả trong bảng. Mỗi PNG là một clip chín frame, đọc theo thứ tự từ trái sang phải, từ trên xuống dưới.

| Tên PNG gốc trong `inbox/` | Nội dung thay `[EFFECT]` |
| --- | --- |
| `p6_04a_muzzle_flash_3x3.png` | compact warm yellow-orange muzzle flash, spreading to the right from the center pivot with a short amber fading tail |
| `p6_04b_shell_impact_stone_3x3.png` | shell impact on stone, with brief orange sparks and a few gray fragments moving outward from the center |
| `p6_04c_brick_break_3x3.png` | brick wall break, with a compact terracotta debris burst and a short tan dust tail |

```text
Create ONE square 3x3 PNG sprite flipbook of [EFFECT] for Tank Chaos,
a toy-like low-poly tank game viewed from near overhead. Use nine
equal cells with a fixed center pivot, scale, and camera. Frame order
is left to right, top to bottom. Maintain at least 15% transparent
padding within each cell and keep the largest frame inside its cell.

Frames 1–3: show onset, quick growth, then peak intensity.
Frames 4–6: show expansion and visible dissipation.
Frames 7–9: show diminishing fragments or smoke, ending near empty.

Animate one continuous event. Preserve the origin as the effect expands.
Keep edges clean, shapes chunky and effects compact so the nearby tank
and shells remain readable. Use transparent RGBA if supported.
Otherwise use pure white (#FFFFFF) as the background and use warm pale
yellow in the brightest parts of the effect. No baked checkerboard,
floor plane, cast shadows, labels, outlines of cells or camera motion.
```

Đầu ra dự kiến là ba flipbook RGBA riêng theo tên hiệu ứng, mỗi flipbook giữ grid 3×3 và dùng ô 128×128 px sau khi adapt nếu chi tiết vẫn rõ. Với muzzle flash, lưu hướng gốc sang phải để binder quay theo nòng súng trong Godot.

## Kiểm tra trước khi gửi PNG

1. Đếm đủ chín ô và đối chiếu từng hàng với prompt.
2. Kiểm tra lề, mép crop và kích thước ảnh. Với texture, nhìn thử một bản lặp 2×2 ở kích thước nhỏ.
3. Kiểm tra thứ tự frame và điểm gốc clip VFX, nhất là frame lớn nhất.
4. Bàn giao PNG gốc theo đúng tên. Ghi lại nếu công cụ đã đổi thứ tự ô, mất alpha hoặc buộc dùng độ phân giải khác.

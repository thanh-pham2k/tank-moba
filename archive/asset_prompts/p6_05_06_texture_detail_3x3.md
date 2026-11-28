# Tank Chaos — Hai atlas texture bổ sung 3×3

## Bối cảnh cho agent tạo ảnh

Tank Chaos là game xe tăng low-poly 3D kiểu đồ chơi. Camera orthographic nghiêng 80° so với mặt đất và dùng lưới 1×1 đơn vị. Xe xanh, xe đỏ, đạn và Energy phải nổi bật trên cả nền rừng lẫn đường đất. Prop đã có mesh, collider và kích thước trong Godot. Hai atlas dưới đây cung cấp màu bề mặt để gắn lên mesh và biến thể nền để giảm cảm giác lặp ô.

- [Góc nhìn người chơi ở rừng](../../docs/references/visual_qa/p6_player_forest.png) cho thấy mật độ chi tiết đọc được ở zoom thực tế.
- [Vùng đá](../../docs/references/visual_qa/p6_player_rocks.png) và [kho tiếp tế](../../docs/references/visual_qa/p6_player_supply.png) cho thấy tỷ lệ vật cản so với xe.
- [Bộ ảnh prop](../../docs/references/props/) dùng để đối chiếu chất liệu và màu chủ đạo. Bố cục map lấy từ [ảnh Godot toàn map](../../docs/references/visual_qa/p6_full_map_wide.png).

Mỗi khối tiếng Anh là một prompt hoàn chỉnh cho **một PNG**. Làm Pack 05 trước để thử trên tường, thùng, đá và thân cây. Pack 06 tạo biến thể cho các texture nền đã adapt. Ưu tiên họa tiết thưa, kích thước vừa đủ nhìn ở khoảng cách camera mặc định.

## Pack 05 — Bề mặt props

**PNG gốc** `inbox/p6_05_prop_surfaces_3x3.png`

```text
Create ONE square PNG atlas of nine flat color textures for the existing
3D props in Tank Chaos, a toy-like low-poly tank game viewed from 80 degrees
above the ground. Use exactly 3 columns and 3 rows of equal invisible cells.
Place one centered square swatch in each cell with 15% pure white (#FFFFFF)
padding on each edge. Output 3072×3072 pixels if supported, otherwise
1536×1536. Keep swatch edges clean and straight for cropping.

Render straight-on flat albedo swatches with consistent diffuse color.
Use broad readable shapes, muted colors, and light stylized wear. Make
the cropped patterns repeat at opposite edges. Show surfaces only:
no complete objects, perspective, geometry silhouettes, cast shadows,
baked highlights, depth effects, labels, borders, watermarks, or grid lines.

Row 1, left to right:
1. Destructible wall brick face: warm terracotta brick courses, broad
   rectangular bricks, thin darker mortar, and restrained chips.
2. Boundary wall steel: cool blue-gray matte panels with broad joints
   and sparse wear. Keep the palette cooler than the brick face.
3. Crate timber: honey-brown parallel wooden planks with broad grain
   and muted dark seams. Leave the cross brace to the existing mesh.

Row 2, left to right:
4. Round boulder stone: neutral gray with softly mottled broad patches.
5. Angular outcrop stone: cool slate with occasional subdued veins.
6. Slab stone: muted gray with a few broad, layered striations.

Row 3, left to right:
7. Short tree bark: warm brown with broad vertical grain and faint grooves.
8. Low bush foliage tint: light olive-green clusters with sparse,
   soft tonal variation. Keep the swatch opaque.
9. Dense bush foliage tint: deeper forest green with subtle broad
   mottling. Keep the swatch opaque and clearly darker than cell 8.

Save the original PNG as p6_05_prop_surfaces_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `tex_prop_brick_face.png` | `tex_prop_boundary_steel.png` | `tex_prop_crate_timber.png` |
| 2 | `tex_prop_rock_round.png` | `tex_prop_rock_angular.png` | `tex_prop_rock_slab.png` |
| 3 | `tex_prop_tree_bark.png` | `tex_prop_bush_low.png` | `tex_prop_bush_dense.png` |

**Khi adapt:** Giữ hình khối và collider của prefab. Ưu tiên một hoặc hai họa tiết lớn cho mỗi mặt nhìn thấy từ trên. Màu bụi thấp và bụi ẩn nấp cần phân biệt được theo cả sắc độ và silhouette của mesh.

## Pack 06 — Biến thể nền theo khu vực

**PNG gốc** `inbox/p6_06_ground_variants_3x3.png`

```text
Create ONE square PNG texture atlas of nine seamless ground variants for
Tank Chaos, a toy-like low-poly 3D tank game with a near-overhead camera.
Use exactly 3 columns by 3 rows in left-to-right, top-to-bottom order.
Use nine equally sized invisible cells. Center one square swatch per cell
with 15% pure white (#FFFFFF) padding around it. Output 3072×3072 pixels
if supported, otherwise 1536×1536.

Make each cropped swatch tile cleanly on all four sides. Each row is a
family of related variants. Keep its three variants close in average
brightness, hue, and visual scale so they can appear next to one another.
Use broad matte color patches, subdued contrast, and a few groups of
details. Keep blue and red tanks, bright projectiles, and Energy pickups
easy to recognize. Avoid isolated large features that reveal repetition.

Row 1, left to right:
1. Western forest floor with sparse olive leaf clusters.
2. Western forest floor with smaller scattered leaves and broad muted moss.
3. Western forest floor with a few soft dark-green patches and sparse litter.
Use the same dark olive-green base across row 1.

Row 2, left to right:
4. Packed dirt road with broad warm tan variation and faint compacted grain.
5. Packed dirt road with a few tiny muted pebble clusters.
6. Packed dirt road with subtle compacted soil patches.
Use the same medium warm tan base across row 2.

Row 3, left to right:
7. Eastern rocky ground with sparse pale gray stone flecks.
8. Eastern rocky ground with a few small flattened gravel clusters.
9. Eastern rocky ground with sparse slate chips and muted gray-green soil patches.
Use the same cool gray-green base across row 3. Keep stones flat in color
so they read differently from solid boulder props in the game.

No actual roads, track marks, road curves, terrain borders, foliage props,
raised rocks, painted shadow, lighting gradients, labels, or full scenes.
Save the original PNG as p6_06_ground_variants_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `tex_forest_floor_a.png` | `tex_forest_floor_b.png` | `tex_forest_floor_c.png` |
| 2 | `tex_packed_dirt_a.png` | `tex_packed_dirt_b.png` | `tex_packed_dirt_c.png` |
| 3 | `tex_rocky_ground_a.png` | `tex_rocky_ground_b.png` | `tex_rocky_ground_c.png` |

**Khi adapt:** Lấy mẫu màu nền ở pack gốc nếu cần cân chỉnh. Kiểm tra cả lặp 2×2 của từng tile lẫn ghép các biến thể cùng hàng. Chọn biến thể theo seed của map và thử ở camera mặc định. Vị trí đường và các khu vẫn lấy từ dữ liệu Arena.

## Bàn giao

1. Đặt hai PNG gốc đúng tên trong `inbox/`. Giữ nguyên thứ tự 9 ô.
2. Bàn giao texture màu. Godot dùng ánh sáng hiện có để tạo khối.
3. Khi nhận atlas, cắt từng ô, bỏ lề trắng, kiểm tra mép lặp rồi xuất tile RGB 256 hoặc 512 px. Sau khi gắn thử, đối chiếu bằng ảnh toàn map và ảnh từ góc người chơi.
